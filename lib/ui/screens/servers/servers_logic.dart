import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flint/common/color.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/views/proxies/group_chain.dart';
import 'package:flint/ui/iskra/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:yaml/yaml.dart';

/// The group type in the user's words.
String groupTypeLabel(AppLocalizations l10n, GroupType type) => switch (type) {
  GroupType.Selector => l10n.srvTypeSelect,
  GroupType.URLTest => l10n.srvTypeUrlTest,
  GroupType.Fallback => l10n.srvTypeFallback,
  GroupType.LoadBalance => l10n.srvTypeLoadBalance,
  GroupType.Relay => l10n.srvTypeRelay,
};

/// The routing mode in the user's words.
String modeLabel(AppLocalizations l10n, Mode mode) => switch (mode) {
  Mode.rule => l10n.srvModeRule,
  Mode.global => l10n.srvModeGlobal,
  Mode.direct => l10n.srvModeDirect,
};

/// The member order in the user's words.
String sortLabel(AppLocalizations l10n, ProxiesSortType type) => switch (type) {
  ProxiesSortType.none => l10n.srvSortProfile,
  ProxiesSortType.delay => l10n.srvSortDelay,
  ProxiesSortType.name => l10n.srvSortName,
};

/// The route the strip shows. In «Всё через прокси» traffic goes through
/// GLOBAL whatever group comes first in the profile.
List<String> routeChain(Mode mode, List<Group> visible, List<Group> all) {
  final global = GroupName.GLOBAL.name;
  if (mode == Mode.global && visible.any((group) => group.name == global)) {
    return resolveChain(all, global);
  }
  return activeChain(visible, all);
}

/// The group that is open. [stored] is the last one the user opened: an empty
/// string means they collapsed every group, null that they never chose, and a
/// name not on screen (a group of another mode) falls back to the top group.
String? openGroupOf(List<Group> visible, String? stored) {
  if (stored == '') return null;
  if (stored != null && visible.any((group) => group.name == stored)) {
    return stored;
  }
  return visible.firstOrNull?.name;
}

/// What a group routes through, read from the full group list: the visible
/// list has `now` blanked.
@immutable
class GroupRoute {
  /// The member the group goes through: the chosen one in a manual group, the
  /// one the core picked in an auto group. Empty when there is none.
  final String choice;

  /// The node a user pinned in an auto (url-test or fallback) group.
  final String pin;

  /// [choice] and the hops it leads to, down to the node.
  final List<String> chain;

  const GroupRoute({
    required this.choice,
    required this.pin,
    required this.chain,
  });

  bool get pinned => pin.isNotEmpty;

  /// The core skips a pinned node until it passes a health check, so the
  /// traffic can go elsewhere.
  bool get pinTakenUp => !pinned || choice == pin;

  /// The node at the end of the route; empty when the group picked nothing.
  String get leaf => chain.isEmpty ? '' : chain.last;
}

GroupRoute routeOf(
  Group group, {
  required List<Group> all,
  required Map<String, String> selectedMap,
}) {
  final full = all.getGroup(group.name) ?? group;
  final stored = selectedMap[group.name] ?? '';
  final choice = full.getCurrentSelectedName(stored);
  return GroupRoute(
    choice: choice,
    pin: full.type.isComputedSelected ? stored : '',
    chain: choice.isEmpty ? const [] : resolveChain(all, choice),
  );
}

/// A member's second line: where a nested group leads («→ qde → node»), or
/// a node's protocol.
String? memberNote(Proxy proxy, List<Group> all) {
  if (all.getGroup(proxy.name) == null) {
    return proxy.type.isEmpty ? null : proxy.type;
  }
  final hops = resolveChain(all, proxy.name).skip(1);
  return hops.isEmpty ? null : '→ ${hops.join(' → ')}';
}

/// The groups whose members match [query], each with only those members.
List<Group> searchGroups(List<Group> groups, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return const [];
  return [
    for (final group in groups)
      if (group.all.any((p) => p.name.toLowerCase().contains(needle)))
        group.copyWith(
          all: [
            for (final proxy in group.all)
              if (proxy.name.toLowerCase().contains(needle)) proxy,
          ],
        ),
  ];
}

/// Updates every provider at once and collects the refusals by name. A
/// provider whose update throws is reported, not lost.
Future<List<UpdatingMessage>> updateEveryProvider(
  Iterable<ExternalProvider> providers,
  Future<String> Function(ExternalProvider provider) update,
) async {
  final messages = <UpdatingMessage>[];
  await Future.wait(
    providers.map((provider) async {
      String message;
      try {
        message = await update(provider);
      } catch (e) {
        message = '$e';
      }
      if (message.isNotEmpty) {
        messages.add(UpdatingMessage(label: provider.name, message: message));
      }
    }),
  );
  return messages;
}

/// The quota bar colour: accent, warning from [kQuotaWarnAt] used, danger
/// when the traffic is spent.
Color quotaTone(IskraTokens t, double used) {
  if (used >= 1) return t.danger;
  if (used >= kQuotaWarnAt) return t.warn;
  return t.accent;
}

/// Whether a provider can be loaded from a file: it has a file, and a rule
/// provider is in a format the core reads from a file, known from the config
/// the core runs ([spec]): `yaml` and `text`, whose entries the app counts,
/// or `mrs` when its load can be confirmed ([mrsVerifiable]).
bool canSideLoad(ExternalProvider provider, {RuleSetSpec? spec}) {
  if ((provider.path ?? '').isEmpty) return false;
  return switch (provider.type) {
    'Proxy' => true,
    'Rule' =>
      spec != null &&
          (const {'yaml', 'text'}.contains(spec.format) ||
              spec.format == 'mrs' && mrsVerifiable(provider, spec)),
    _ => false,
  };
}

/// An `mrs` list is compressed, and the app cannot read its rules or their
/// number; the core reports only a count. That count proves the new file
/// only when nothing else can fill the provider: a file provider (an HTTP
/// one downloads its list when the file does not parse) with no inline
/// `payload` fallback. Any other `mrs` load cannot be checked, so it is not
/// offered.
bool mrsVerifiable(ExternalProvider provider, RuleSetSpec spec) =>
    provider.vehicleType == 'File' && spec.fallback == 0;

/// The one rule every provider action reports by: success is the core's
/// empty answer **and** the provider's load time ([loadedAt]) moving. The
/// core answers '' both when it did the work and when no answer came (a
/// service that went away); mihomo stamps the load time on every update and
/// side-load that succeeds, even with identical data. Returns the refusal
/// from [act], [noAnswer], or ''. A rule-list import confirms the same way
/// and more ([importRuleFile]).
Future<String> confirmedProviderAction({
  required Future<DateTime?> Function() loadedAt,
  required Future<String> Function() act,
  required String noAnswer,
}) async {
  final before = await loadedAt();
  final refused = await act();
  if (refused.isNotEmpty) return refused;
  final after = await loadedAt();
  if (after == null || before != null && !after.isAfter(before)) {
    return noAnswer;
  }
  return '';
}

/// Whether a provider has a source to update from: an HTTP one. An inline
/// list (`payload` in the profile) or a local file has nothing to fetch,
/// and the core does not stamp a load time on it to confirm by.
bool canUpdate(ExternalProvider provider) => provider.vehicleType == 'HTTP';

/// «Обновить все»: every provider that can be updated ([canUpdate]) ends in
/// the result; the others are left out, not counted as failures. One
/// already busy (its own «Обновить» or «Из файла») is waited for and its
/// answer counts; the rest are started with [start]. Returns the refusals
/// by name.
Future<List<UpdatingMessage>> updateAll(
  Iterable<ExternalProvider> providers,
  ProviderLocks locks,
  Future<String> Function(ExternalProvider provider) start,
) => updateEveryProvider(
  providers.where(canUpdate),
  (provider) => locks.running(provider.updatingKey) ?? start(provider),
);

/// Hands a picked file to the core; returns the refusal, or ''.
Future<String> sideLoadProviderData({
  required Uint8List bytes,
  required Future<String> Function(String data) load,
}) async {
  final String data;
  try {
    data = utf8.decode(bytes);
  } on FormatException catch (e) {
    return e.message;
  }
  return load(data);
}

/// Asks for a file and loads it into a provider of [pinned], the profile the
/// card on screen came from (published with the provider list). After the
/// pick, [stillTarget] checks that profile is still the one the core runs
/// and the core still has this provider at this path; the check and [load]
/// are one task in [serialize], the queue profile applies take, so no apply
/// lands between them. Returns null when the pick is cancelled, [changed]
/// when the target moved, otherwise what [load] returns.
Future<String?> importPinned({
  required int? pinned,
  required Future<Uint8List?> Function() pick,
  required Future<String> Function(Future<String> Function() task) serialize,
  required Future<bool> Function(int pinned) stillTarget,
  required Future<String> Function(Uint8List bytes, int pinned) load,
  required String changed,
}) async {
  final bytes = await pick();
  if (bytes == null) return null;
  if (pinned == null) return changed;
  return serialize(
    () async => await stillTarget(pinned) ? await load(bytes, pinned) : changed,
  );
}

/// How the core reads a rule provider, from its `rule-providers` entry in
/// the config the core runs: `behavior`, `format`, and how many inline
/// `payload` rules it falls back to when its file does not parse.
typedef RuleSetSpec = ({String behavior, String format, int fallback});

RuleSetSpec? ruleSetSpec(Object? config, String name) {
  if (config is! Map) return null;
  final providers = config['rule-providers'];
  if (providers is! Map) return null;
  final entry = providers[name];
  if (entry is! Map) return null;
  final payload = entry['payload'];
  return (
    behavior: '${entry['behavior'] ?? ''}'.toLowerCase(),
    format: '${entry['format'] ?? 'yaml'}'.toLowerCase(),
    fallback: payload is List ? payload.length : 0,
  );
}

/// The entries the core will try, read the way mihomo 1.19 reads a rule
/// file (`rules/provider/provider.go`): `text` is one entry per line without
/// blank, `#` and `//` lines; `yaml` is read line by line: the head is the
/// first line that, followed by `  - ''`, is YAML with a `payload` or
/// `rules` list (so `payload: # domains` is one and the one-line flow list
/// `payload: [a]` is not), then each line is read under that head on its
/// own. Null when the file is no such list; empty when it holds no entries.
List<String>? ruleSetEntries(String text, String format) {
  final lines = const LineSplitter().convert(text);
  switch (format) {
    case 'text':
      return [
        for (final raw in lines)
          if (raw.trim() case final line
              when line.isNotEmpty &&
                  !line.startsWith('#') &&
                  !line.startsWith('//'))
            line,
      ];
    case 'yaml':
      String? head;
      final entries = <String>[];
      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
        if (head == null) {
          if (_ruleLists(line, "  - ''").isNotEmpty) head = line;
          continue;
        }
        final lists = _ruleLists(head, line);
        // As mihomo: `payload` wins over `rules` when a line fills both.
        final entry = lists.lastOrNull?.firstOrNull;
        if (entry != null && '$entry' != '') entries.add('$entry');
      }
      return head == null ? null : entries;
    default:
      return null;
  }
}

/// The non-empty `rules` and `payload` lists, in that order, of [head]
/// followed by [line] read as YAML; none when it is not.
List<List<Object?>> _ruleLists(String head, String line) {
  final Object? doc;
  try {
    doc = loadYaml('$head\n$line');
  } on Exception {
    return const [];
  }
  if (doc is! Map) return const [];
  return [
    for (final key in const ['rules', 'payload'])
      if (doc[key] case final List<Object?> list when list.isNotEmpty) list,
  ];
}

/// A binary `mrs` list is a zstd frame (mihomo compresses its `MRS\x01`
/// header and rules); anything else is not one.
bool looksLikeMrs(Uint8List bytes) =>
    bytes.length > 4 &&
    bytes[0] == 0x28 &&
    bytes[1] == 0xB5 &&
    bytes[2] == 0x2F &&
    bytes[3] == 0xFD;

/// What the core reports for a rule provider: its rule count and when it
/// last loaded it.
typedef RuleSetState = ({int count, DateTime updatedAt});

/// Replaces a rule provider's file and makes the core read it. The core has
/// no side-load for rule sets, so the app writes the file over the provider
/// file and applies the profile again through the usual queue; the core's
/// parser is the judge, and only a confirmed new set stays:
/// - the provider was loaded again ([held] `updatedAt` moved);
/// - it holds rules, and for `text`/`yaml` exactly as many as the file has
///   entries (a dropped rule would send its traffic by the next rule);
/// - the count is not that of the inline fallback, which the core keeps when
///   the file does not parse: the app cannot tell the two apart then.
/// An `mrs` list goes only to a file provider without a fallback
/// ([fileVehicle], [mrsVerifiable]); any other is [unverifiable] before the
/// disk is touched. Otherwise the previous file comes back (or the new one goes), the profile
/// is applied again, and the answer says why.
Future<String> importRuleFile({
  required Uint8List bytes,
  required RuleSetSpec? spec,
  required bool fileVehicle,
  required Future<Uint8List?> Function() readCurrent,
  required Future<void> Function(Uint8List bytes) write,
  required Future<void> Function() removeFile,
  required Future<void> Function() reapply,
  required Future<RuleSetState?> Function() held,
  required String notList,
  required String empty,
  required String Function(int held, int total) partial,
  required String unconfirmed,
  required String unverifiable,
  required String refused,
}) async {
  if (spec == null) return notList;
  final int? expected;
  if (spec.format == 'mrs') {
    // Only a file provider without a fallback has no source but this file.
    if (!fileVehicle || spec.fallback > 0) return unverifiable;
    if (!looksLikeMrs(bytes)) return notList;
    expected = null;
  } else {
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      return notList;
    }
    final entries = ruleSetEntries(text, spec.format);
    if (entries == null) return notList;
    if (entries.isEmpty) return empty;
    expected = entries.length;
  }
  final before = await held();
  final previous = await readCurrent();
  await write(bytes);
  await reapply();
  final after = await held();
  final reloaded =
      after != null && after.updatedAt != before?.updatedAt && after.count > 0;
  final counted =
      after != null && (expected == null || after.count == expected);
  final notFallback =
      after != null && (spec.fallback == 0 || after.count != spec.fallback);
  if (reloaded && counted && notFallback) return '';
  if (previous == null) {
    await removeFile();
  } else {
    await write(previous);
  }
  await reapply();
  if (after == null) return refused;
  if (!counted) return partial(after.count, expected!);
  return unconfirmed;
}

/// One operation per provider at a time, whichever button started it: a
/// single update, «Обновить все» or a load from a file.
class ProviderLocks {
  final _running = <String, Future<String>>{};

  bool isBusy(String key) => _running.containsKey(key);

  /// The answer of the operation holding [key], to wait for; null if none.
  Future<String>? running(String key) => _running[key];

  /// Runs [task] while holding [key]; [onBusy] mirrors the hold for the UI.
  /// Returns [busy] without running when another operation holds the key,
  /// and the error text when [task] throws.
  Future<String> run(
    String key,
    Future<String> Function() task, {
    required String busy,
    required void Function(bool busy) onBusy,
  }) async {
    if (isBusy(key)) return busy;
    final done = Completer<String>();
    _running[key] = done.future;
    onBusy(true);
    try {
      done.complete(await task());
    } catch (e) {
      done.complete('$e');
    } finally {
      onBusy(false);
      _running.removeWhere((held, _) => held == key);
    }
    return done.future;
  }
}
