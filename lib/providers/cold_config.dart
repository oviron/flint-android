// The settings a running core takes only with a full apply of the profile.
// The hot ones (`updateParamsProvider`: tunnel, LAN, process lookup, mode,
// log level, IPv6, TCP concurrency, mixed port) go through `updateConfig`;
// everything else that shapes the built config is gathered here, so one
// listener can re-apply the profile when any of it changes.

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/inbound_auth.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

/// What the built config depends on beyond the hot parameters, with the
/// profile it was built for.
typedef ColdConfigInputs = ({int? profileId, Object inputs});

/// False while Flint's DNS has an emptied server list in use; the config
/// build then uses other servers, and the DNS page says so.
bool dnsComplete({
  required bool overrideDns,
  required Dns dns,
  required Set<String> keys,
}) {
  if (!overrideDns || !dns.enable) return true;
  return !emptyDnsServerKeys(dns).any(keys.contains);
}

final coldConfigInputsProvider = Provider<ColdConfigInputs>((ref) {
  final patch = ref.watch(patchClashConfigProvider);
  final setup = ref.watch(currentSetupStateProvider);
  final overrideDns = ref.watch(overrideDnsProvider);
  return (
    profileId: setup?.profileId,
    inputs: (
      // The hot fields are set to their defaults, so changing them alone
      // does not count here.
      _cold(patch),
      setup,
      overrideDns,
      ref.watch(networkSettingProvider.select((s) => s.appendSystemDns)),
      ref.watch(vpnSettingProvider.select((s) => s.systemProxy)),
      // The LAN is hot, but whether the port goes without a login follows
      // it: a change of that is built in full.
      inboundAuthExempt(
        systemProxy: ref.watch(vpnSettingProvider.select((s) => s.systemProxy)),
        lan: patch.allowLan,
      ),
      ref.watch(appSettingProvider.select((s) => s.userAgent)),
      ref.watch(appSettingProvider.select((s) => s.geoUpdateInterval)),
    ),
  );
});

/// Whether a change of [coldConfigInputsProvider] calls for a re-apply: the
/// same profile with other inputs. A new profile is applied by its own
/// switch (`fullSetup`). An emptied DNS server list does not hold anything
/// back: the config build puts other servers in its place.
bool needsColdApply(ColdConfigInputs? previous, ColdConfigInputs next) =>
    previous != null &&
    previous.profileId != null &&
    previous.profileId == next.profileId &&
    previous.inputs != next.inputs;

/// The listener `CoreManager` puts on [coldConfigInputsProvider]: runs
/// [apply] (the debounced full apply) when [needsColdApply] says so.
void reapplyOnColdChange(
  ColdConfigInputs? previous,
  ColdConfigInputs next,
  void Function() apply,
) {
  if (needsColdApply(previous, next)) apply();
}

typedef ProviderReader = T Function<T>(ProviderListenable<T> provider);

/// One cold setting: how to read it and how to put a value back.
class _Field {
  final Object? Function(ColdSettings s) get;
  final void Function(ProviderReader read, Object? value) put;

  const _Field(this.get, this.put);
}

void _patch(ProviderReader read, ClashConfig Function(ClashConfig) f) =>
    read(patchClashConfigProvider.notifier).update(f);

final _fields = <_Field>[
  // DNS key by key, so taking back one key keeps another changed with it.
  for (final key in allDnsKeys)
    _Field(
      (s) => s.patch.dns.toJson()[key],
      (r, v) => _patch(
        r,
        (p) => p.copyWith(dns: Dns.fromJson({...p.dns.toJson(), key: v})),
      ),
    ),
  _Field(
    (s) => s.patch.dnsOverrideKeys,
    (r, v) => _patch(r, (p) => p.copyWith(dnsOverrideKeys: v as Set<String>)),
  ),
  _Field(
    (s) => s.patch.sniffer,
    (r, v) => _patch(r, (p) => p.copyWith(sniffer: v as SnifferSettings)),
  ),
  _Field(
    (s) => s.patch.hosts,
    (r, v) => _patch(r, (p) => p.copyWith(hosts: v as Map<String, String>)),
  ),
  _Field(
    (s) => s.patch.onDemandLists,
    (r, v) => _patch(r, (p) => p.copyWith(onDemandLists: v as bool)),
  ),
  _Field(
    (s) => s.patch.geoXUrl,
    (r, v) => _patch(r, (p) => p.copyWith(geoXUrl: v as GeoXUrl)),
  ),
  _Field(
    (s) => s.patch.geodataLoader,
    (r, v) => _patch(r, (p) => p.copyWith(geodataLoader: v as GeodataLoader)),
  ),
  _Field(
    (s) => s.patch.port,
    (r, v) => _patch(r, (p) => p.copyWith(port: v as int)),
  ),
  _Field(
    (s) => s.patch.socksPort,
    (r, v) => _patch(r, (p) => p.copyWith(socksPort: v as int)),
  ),
  _Field(
    (s) => s.overrideDns,
    (r, v) => r(overrideDnsProvider.notifier).value = v as bool,
  ),
  _Field(
    (s) => s.appendSystemDns,
    (r, v) => r(
      networkSettingProvider.notifier,
    ).update((n) => n.copyWith(appendSystemDns: v as bool)),
  ),
  _Field(
    (s) => s.systemProxy,
    (r, v) => r(
      vpnSettingProvider.notifier,
    ).update((n) => n.copyWith(systemProxy: v as bool)),
  ),
  _Field(
    (s) => s.userAgent,
    (r, v) => r(
      appSettingProvider.notifier,
    ).update((n) => n.copyWith(userAgent: v as String)),
  ),
  _Field(
    (s) => s.geoUpdateInterval,
    (r, v) => r(
      appSettingProvider.notifier,
    ).update((n) => n.copyWith(geoUpdateInterval: v as GeoUpdateInterval)),
  ),
];

/// The cold settings kept in providers, to put a refused change back.
/// Rules and scripts live in the database; their screens record how to
/// undo a change in [SettingsUndoJournal].
class ColdSettings {
  final ClashConfig patch;
  final bool overrideDns;
  final bool appendSystemDns;
  final bool systemProxy;
  final String userAgent;
  final GeoUpdateInterval geoUpdateInterval;

  const ColdSettings({
    required this.patch,
    required this.overrideDns,
    required this.appendSystemDns,
    required this.systemProxy,
    required this.userAgent,
    required this.geoUpdateInterval,
  });

  factory ColdSettings.read(ProviderReader read) => ColdSettings(
    patch: read(patchClashConfigProvider),
    overrideDns: read(overrideDnsProvider),
    appendSystemDns: read(networkSettingProvider).appendSystemDns,
    systemProxy: read(vpnSettingProvider).systemProxy,
    userAgent: read(appSettingProvider).userAgent,
    geoUpdateInterval: read(appSettingProvider).geoUpdateInterval,
  );
}

/// What the core made of a full apply: it took the config, it refused it
/// (and runs the one before), or it never answered, so what it runs is not
/// known.
enum ApplyVerdict { accepted, refused, unknown }

/// How a recorded database change ended.
enum ColdSettlement {
  /// The core took a config with it.
  kept,

  /// The core refused the config with it, and it was taken back.
  undone,

  /// It was to be taken back, but a later change of the same rule or script
  /// had replaced what it wrote: that one is left as it is.
  superseded,

  /// The last apply with it was refused, yet it was not the one to take
  /// back (the core had taken a config with it before): it stays, and the
  /// next apply decides.
  refused,

  /// The core never answered the apply with it: nothing is taken back on a
  /// guess, and it stays as written.
  unknown,

  /// No apply can tell: the change does not touch the profile in use, or
  /// another profile came into use before its change was seen. That
  /// profile's own apply runs it in full.
  unvalidated,
}

/// One database change (rules for all profiles, a script) recorded by the
/// screen that makes it, with how to take it back. Its [revision] orders it
/// among the others; it stays open until an apply settles it.
class ColdCommand {
  final int revision;

  /// The profile in use when it was recorded: only that profile's apply
  /// can show what the core makes of it.
  final int? profileId;
  final Set<int> rules;
  final int? script;
  final Future<void> Function() undo;

  /// Whether what is stored is still what this change wrote; its [undo]
  /// runs only then, so it never takes back a later save of the same thing.
  final Future<bool> Function() written;
  final Lane _lane;
  ColdSettlement? _settlement;

  ColdCommand._(
    this.revision, {
    required this.profileId,
    required this.rules,
    required this.script,
    required this.undo,
    required this.written,
    required Lane lane,
  }) : _lane = lane;

  /// Takes the change back if the store still holds what it wrote: the
  /// check and the undo are one step of the profile lane, where every save
  /// runs too, so a save cannot land between them and be overwritten. False
  /// when a later save replaced it.
  Future<bool> takeBack() => _lane(() async {
    if (!await written()) return false;
    await undo();
    return true;
  });

  /// How it ended; null while it waits for its change to be applied.
  ColdSettlement? get settlement => _settlement;

  bool get _names => rules.isNotEmpty || script != null;

  void _settle(ColdSettlement settlement) => _settlement ??= settlement;
}

/// The database changes waiting for the apply that shows whether the core
/// takes them. A screen records the change just before making it; the
/// settings apply takes a record only when the change of the setup it sees
/// moves what the record names, so a record never rides along with a change
/// of something else, however close in time the two come.
class SettingsUndoJournal {
  /// The setup of the profile in use, as the settings apply sees it.
  final SetupState? Function() inUse;

  /// The profile lane, where a take-back and every save run one at a time.
  final Lane lane;
  final _pending = <ColdCommand>[];
  var _revision = 0;

  SettingsUndoJournal({required this.inUse, Lane? lane})
    : lane = lane ?? _direct;

  static Future<T> _direct<T>(Future<T> Function() step) => step();

  /// Records a change of [rules] or [script] about to be made, with its
  /// [undo]; [adds] for a rule that is new, which every profile takes in.
  /// [written] says whether the store still holds what the change wrote
  /// (always, when not given).
  /// A change the profile in use cannot see (a script it does not run, a
  /// rule it leaves out) is settled at once: no apply would carry it. One
  /// that names nothing goes with the next change.
  ColdCommand record(
    Future<void> Function() undo, {
    Set<int> rules = const {},
    int? script,
    bool adds = false,
    Future<bool> Function()? written,
  }) {
    final setup = inUse();
    final command = ColdCommand._(
      ++_revision,
      profileId: setup?.profileId,
      rules: rules,
      script: script,
      undo: undo,
      written: written ?? () async => true,
      lane: lane,
    );
    if (command._names && !adds && !_touches(setup, command)) {
      command._settle(ColdSettlement.unvalidated);
    } else {
      _pending.add(command);
    }
    return command;
  }

  /// The records of a change of the setup that moved [rules] or [script]
  /// (as [storedChange] says), oldest first, and those that name nothing.
  /// The rest wait for their own change.
  List<ColdCommand> take({Set<int> rules = const {}, int? script}) {
    bool ours(ColdCommand c) =>
        !c._names ||
        c.rules.any(rules.contains) ||
        (c.script != null && c.script == script);
    final taken = _pending.where(ours).toList();
    _pending.removeWhere(ours);
    return taken;
  }

  /// Another profile is in use: the records of the last one are settled,
  /// as its apply can no longer show anything of them.
  void settleOutside(int? profileId) {
    bool other(ColdCommand c) => c.profileId != profileId;
    for (final command in _pending.where(other)) {
      command._settle(ColdSettlement.unvalidated);
    }
    _pending.removeWhere(other);
  }

  static bool _touches(SetupState? setup, ColdCommand command) =>
      setup != null &&
      ((command.script != null && setup.script?.id == command.script) ||
          setup.addedRules.any((r) => command.rules.contains(r.id)));
}

final settingsUndoJournalProvider = Provider<SettingsUndoJournal>(
  (ref) => SettingsUndoJournal(
    inUse: () => ref.read(currentSetupStateProvider),
    lane: ref.read(profileQueueProvider).run,
  ),
);

/// Runs a step alone in its lane.
typedef Lane = Future<T> Function<T>(Future<T> Function() step);

/// One settings change waiting to be applied: the state before and after
/// it, and the database changes that came with it.
class ColdChange {
  final ColdSettings before;
  final ColdSettings after;
  final List<ColdCommand> commands;

  const ColdChange(this.before, this.after, this.commands);
}

/// Applies settings changes, each kept with its own snapshot. Changes made
/// close together go to the core at once; when it refuses them, the queue
/// goes back to the state before them and brings them in one by one, so only
/// the changes the core refuses on their own are taken back. Database
/// changes (rules, scripts) are undone only when the core refuses even the
/// state without the other changes, newest first until it takes one; each
/// is settled by the batch it went with.
class ColdApplyQueue {
  final ProviderReader read;

  /// The full apply and what the core made of it. It must not stop the
  /// tunnel on a refusal.
  final Future<ApplyVerdict> Function() apply;

  /// The full apply that may stop the tunnel, after a take-back.
  final Future<ApplyVerdict> Function() applyFinal;
  final void Function() onRolledBack;
  final Duration delay;

  /// Whether the profile still needs applying, asked in the profile lane
  /// before a batch with no settings change in it: an edit of the profile
  /// (a file, an override, a subscription update) applies itself, and once
  /// it has, there is nothing left to apply here.
  final Future<bool> Function()? needed;

  final _items = <ColdChange>[];
  ColdSettings _last;

  /// The profile's setup as last seen.
  SetupState? _lastSetup;
  Timer? _timer;
  bool _running = false;
  // The settings a take-back left, when they differ from the ones before
  // it: their change is heard next, and is not one of its own. Only a net
  // change is heard, so only then is one waited for.
  ColdSettings? _leftByTakeBack;

  ColdApplyQueue({
    required this.read,
    required this.apply,
    required this.applyFinal,
    required this.onRolledBack,
    this.delay = const Duration(milliseconds: 600),
    this.needed,
  }) : _last = ColdSettings.read(read),
       _lastSetup = read(currentSetupStateProvider);

  /// Called when the cold inputs changed.
  void changed() {
    final now = ColdSettings.read(read);
    final setup = read(currentSetupStateProvider);
    // A record of the journal goes with the change of its own rules or
    // script: an edit of the profile alone takes none along.
    final moved = storedChange(_lastSetup, setup);
    final commands = profileEditOnly(_lastSetup, setup)
        ? const <ColdCommand>[]
        : read(
            settingsUndoJournalProvider,
          ).take(rules: moved.rules, script: moved.script);
    _lastSetup = setup;
    // A take-back moving the settings is not a change of its own: [run]
    // applies after it. A database change (rules, scripts) brings records.
    final left = _leftByTakeBack;
    _leftByTakeBack = null;
    if (left != null && commands.isEmpty && _sameFields(now, left)) return;
    _items.add(ColdChange(_last, now, commands));
    _last = now;
    _timer?.cancel();
    _timer = Timer(delay, run);
  }

  /// Notes the profile's setup as it is now, also after a change that needs
  /// no apply of its own (a switch to another profile, which settles the
  /// records of the last one).
  void seen() {
    final setup = _lastSetup = read(currentSetupStateProvider);
    if (setup != null) {
      read(settingsUndoJournalProvider).settleOutside(setup.profileId);
    }
  }

  /// Applies what is queued; also called by [changed] after [delay]. All
  /// queued changes go to the core at once; when it refuses them, they are
  /// sorted out one by one and only those it refuses alone are taken back.
  Future<void> run() async {
    if (_running) return;
    _running = true;
    try {
      while (_items.isNotEmpty) {
        final batch = [..._items];
        _items.clear();
        final profileOnly = batch.every(
          (c) => c.commands.isEmpty && _sameFields(c.before, c.after),
        );
        if (profileOnly && needed != null && !await needed!()) continue;
        final commands = [for (final item in batch) ...item.commands];
        final verdict = await apply();
        final last = verdict == ApplyVerdict.refused
            ? await _isolate(batch, commands)
            : verdict;
        // What the batch did not take back is settled by the last apply it
        // was in.
        for (final command in commands) {
          command._settle(switch (last) {
            ApplyVerdict.accepted => ColdSettlement.kept,
            ApplyVerdict.refused => ColdSettlement.refused,
            ApplyVerdict.unknown => ColdSettlement.unknown,
          });
        }
      }
    } finally {
      _running = false;
    }
  }

  /// Sorts out a batch the core refused; the verdict of the last apply made,
  /// which every record not taken back was in. No answer stops it at once:
  /// what the core runs is not known, so nothing more is sent and nothing
  /// is taken back on a guess; the settings stay as last sent.
  Future<ApplyVerdict> _isolate(
    List<ColdChange> batch,
    List<ColdCommand> commands,
  ) async {
    final sent = ColdSettings.read(read);
    // Back to the state before the batch for the settings kept in providers;
    // the database changes stay, as they can be undone but not redone.
    for (final item in batch.reversed) {
      _putFields(item, back: true);
    }
    var last = await apply();
    // Then a database change is the one refused: they go back newest first
    // until the core takes what is left. One whose write a later save
    // replaced is not taken back: the store holds that save now.
    final newestFirst = [...commands]
      ..sort((a, b) => b.revision.compareTo(a.revision));
    for (final command in newestFirst) {
      if (last != ApplyVerdict.refused) break;
      if (!await command.takeBack()) {
        command._settle(ColdSettlement.superseded);
        continue;
      }
      command._settle(ColdSettlement.undone);
      onRolledBack();
      last = await apply();
    }
    // Each provider change on its own, kept only if the core takes it.
    for (final item in batch) {
      if (last == ApplyVerdict.unknown) break;
      if (!_putFields(item, back: false)) continue;
      last = await apply();
      if (last != ApplyVerdict.refused) continue;
      _putFields(item, back: true);
      onRolledBack();
    }
    _last = ColdSettings.read(read);
    _leftByTakeBack = _sameFields(sent, _last) ? null : _last;
    // The core must end on the state the settings now show; this apply may
    // stop the tunnel if even that is refused.
    if (last == ApplyVerdict.refused) last = await applyFinal();
    return last;
  }

  /// Moves the fields [item] changed back to their values before it, or
  /// forward to its values; a field a later change has moved is left alone.
  /// True when something moved.
  bool _putFields(ColdChange item, {required bool back}) {
    final now = ColdSettings.read(read);
    var moved = false;
    for (final field in _fields) {
      final before = field.get(item.before);
      final after = field.get(item.after);
      if (_eq.equals(before, after)) continue;
      final from = back ? after : before;
      if (!_eq.equals(field.get(now), from)) continue;
      field.put(read, back ? before : after);
      moved = true;
    }
    return moved;
  }

  void dispose() => _timer?.cancel();
}

bool _sameFields(ColdSettings a, ColdSettings b) =>
    _fields.every((f) => _eq.equals(f.get(a), f.get(b)));

const _eq = DeepCollectionEquality();

ClashConfig _cold(ClashConfig patch) => patch.copyWith(
  tun: defaultTun,
  allowLan: false,
  findProcessMode: defaultClashConfig.findProcessMode,
  mode: defaultClashConfig.mode,
  logLevel: defaultClashConfig.logLevel,
  ipv6: false,
  tcpConcurrent: defaultClashConfig.tcpConcurrent,
  mixedPort: defaultClashConfig.mixedPort,
);

/// The rules (by ID) and the script that differ between [previous] and
/// [next]: what a settings change of the database moved.
({Set<int> rules, int? script}) storedChange(
  SetupState? previous,
  SetupState? next,
) {
  final before = {for (final r in previous?.addedRules ?? const <Rule>[]) r};
  final after = {for (final r in next?.addedRules ?? const <Rule>[]) r};
  return (
    rules: {
      for (final r in before.difference(after)) r.id,
      for (final r in after.difference(before)) r.id,
    },
    script: previous?.script == next?.script
        ? null
        : next?.script?.id ?? previous?.script?.id,
  );
}

/// Whether [next] differs from [previous] only by an edit of the profile
/// itself (its file, its override mode), which applies itself: its rules
/// and script stay as they were.
bool profileEditOnly(SetupState? previous, SetupState? next) =>
    previous != null &&
    next != null &&
    previous.profileId == next.profileId &&
    (previous.profileLastUpdateDate != next.profileLastUpdateDate ||
        previous.overwriteType != next.overwriteType) &&
    ruleListEquality.equals(previous.addedRules, next.addedRules) &&
    previous.script == next.script;
