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
/// provider is in a text format the core reads line by line ([spec] from
/// the config the core runs). An `mrs` list is binary: the app cannot count
/// its rules, so it does not offer a load it could not confirm.
bool canSideLoad(ExternalProvider provider, {RuleSetSpec? spec}) {
  if ((provider.path ?? '').isEmpty) return false;
  return switch (provider.type) {
    'Proxy' => true,
    'Rule' => spec != null && const {'yaml', 'text'}.contains(spec.format),
    _ => false,
  };
}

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

/// How the core reads a rule provider: `behavior` and `format` from the
/// `rule-providers` entry of the config it runs.
typedef RuleSetSpec = ({String behavior, String format});

RuleSetSpec? ruleSetSpec(Object? config, String name) {
  if (config is! Map) return null;
  final providers = config['rule-providers'];
  if (providers is! Map) return null;
  final entry = providers[name];
  if (entry is! Map) return null;
  final behavior = '${entry['behavior'] ?? ''}'.toLowerCase();
  final format = '${entry['format'] ?? 'yaml'}'.toLowerCase();
  return (behavior: behavior, format: format);
}

/// The entries the core will try, read as it reads them: `text` is one
/// entry per line without blank, `#` and `//` lines; `yaml` is the
/// `payload` and `rules` lists. Null when the file is not such a list (not
/// YAML, no list, or a binary format); empty when it holds no entries. Which
/// entries the core accepts is its parser's call, confirmed after loading by
/// comparing its rule count with this one.
List<String>? ruleSetEntries(String text, String format) {
  switch (format) {
    case 'text':
      return [
        for (final raw in const LineSplitter().convert(text))
          if (raw.trim() case final line
              when line.isNotEmpty &&
                  !line.startsWith('#') &&
                  !line.startsWith('//'))
            line,
      ];
    case 'yaml':
      final Object? doc;
      try {
        doc = loadYaml(text);
      } on Exception {
        return null;
      }
      if (doc is! Map) return null;
      final lists = [doc['payload'], doc['rules']].whereType<List<Object?>>();
      if (lists.isEmpty) return null;
      return [
        for (final list in lists)
          for (final entry in list)
            if (entry != null && '$entry'.isNotEmpty) '$entry',
      ];
    default:
      return null;
  }
}

/// Replaces a rule provider's file and makes the core read it. The core has
/// no side-load for rule sets, so the app writes the file over the provider
/// file and applies the profile again through the usual queue; the core's
/// parser is the judge. The file stays only if the core then holds exactly
/// as many rules as the file has entries ([heldCount]): a rule it dropped
/// would send that traffic by the next rule. Otherwise the previous file
/// comes back, the profile is applied again, and the answer says how many
/// were taken. Returns '', or the reason through [notList], [empty],
/// [partial] or [refused].
Future<String> importRuleFile({
  required Uint8List bytes,
  required RuleSetSpec? spec,
  required Future<Uint8List?> Function() readCurrent,
  required Future<void> Function(Uint8List bytes) write,
  required Future<void> Function() removeFile,
  required Future<void> Function() reapply,
  required Future<int?> Function() heldCount,
  required String notList,
  required String empty,
  required String Function(int held, int total) partial,
  required String refused,
}) async {
  if (spec == null) return notList;
  final String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    return notList;
  }
  final entries = ruleSetEntries(text, spec.format);
  if (entries == null) return notList;
  if (entries.isEmpty) return empty;
  final previous = await readCurrent();
  await write(bytes);
  await reapply();
  final held = await heldCount();
  if (held == entries.length) return '';
  if (previous == null) {
    await removeFile();
  } else {
    await write(previous);
  }
  await reapply();
  return held == null ? refused : partial(held, entries.length);
}

/// One operation per provider at a time, whichever button started it: a
/// single update, «Обновить все» or a load from a file.
class ProviderLocks {
  final _busy = <String>{};

  bool isBusy(String key) => _busy.contains(key);

  /// Runs [task] while holding [key]; [onBusy] mirrors the hold for the UI.
  /// Returns [busy] without running when another operation holds the key,
  /// and the error text when [task] throws.
  Future<String> run(
    String key,
    Future<String> Function() task, {
    required String busy,
    required void Function(bool busy) onBusy,
  }) async {
    if (!_busy.add(key)) return busy;
    onBusy(true);
    try {
      return await task();
    } catch (e) {
      return '$e';
    } finally {
      onBusy(false);
      _busy.remove(key);
    }
  }
}
