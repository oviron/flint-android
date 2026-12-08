import 'dart:convert';
import 'dart:io';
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

/// Whether a provider can be loaded from a file: it has a file. A node
/// provider is handed to the core, which writes the file itself; a rule
/// provider is checked, written and reloaded by the app (see
/// [importRuleFile]).
bool canSideLoad(ExternalProvider provider) =>
    (provider.type == 'Proxy' || provider.type == 'Rule') &&
    (provider.path ?? '').isNotEmpty;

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

/// Asks for a file and loads it into the provider of the profile the core
/// runs. That profile is pinned before the picker opens: the cards show what
/// the core runs, while a network rule may already have selected another
/// profile that is not applied yet. After the pick, [stillTarget] checks the
/// pinned profile is still the applied one and the core still has this
/// provider at this path; the check and [load] are one task in [serialize],
/// the queue profile applies take, so no apply lands between them.
/// Returns null when the pick is cancelled, [changed] when the target moved,
/// otherwise what [load] returns.
Future<String?> importPinned({
  required Future<int?> Function() appliedProfileId,
  required Future<Uint8List?> Function() pick,
  required Future<String> Function(Future<String> Function() task) serialize,
  required Future<bool> Function(int pinned) stillTarget,
  required Future<String> Function(Uint8List bytes, int pinned) load,
  required String changed,
}) async {
  final pinned = await appliedProfileId();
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

/// Why a picked file cannot be a rule set.
sealed class RuleSetProblem {
  const RuleSetProblem();
}

/// A format the app cannot check (`mrs` is binary) or a behavior it does not
/// know.
final class RuleSetUnsupported extends RuleSetProblem {
  final String format;
  const RuleSetUnsupported(this.format);
}

/// No rules in the file, or not text, or not the YAML of a rule set.
final class RuleSetEmpty extends RuleSetProblem {
  const RuleSetEmpty();
}

/// The first entry that does not fit the behavior.
final class RuleSetBadEntry extends RuleSetProblem {
  final int line;
  final String entry;
  const RuleSetBadEntry(this.line, this.entry);
}

final _ruleType = RegExp(r'^[A-Z][A-Z0-9-]*$');

/// Checks [text] the way the core will read it for [spec]: `yaml` is a map
/// with a `payload` list, `text` one entry per line with `#` comments; each
/// entry fits the behavior (`domain`, `ipcidr`, `classical`). Null when it
/// fits.
RuleSetProblem? checkRuleSet(String text, RuleSetSpec spec) {
  final List<String> entries;
  switch (spec.format) {
    case 'yaml':
      final Object? doc;
      try {
        doc = loadYaml(text);
      } on Exception {
        return const RuleSetEmpty();
      }
      final payload = doc is Map ? doc['payload'] : null;
      if (payload is! List) return const RuleSetEmpty();
      entries = [for (final e in payload) '${e ?? ''}'.trim()];
    case 'text':
      entries = [
        for (final line in const LineSplitter().convert(text))
          if (!line.trimLeft().startsWith('#')) line.trim(),
      ];
    default:
      return RuleSetUnsupported(spec.format);
  }
  if (!const {'domain', 'ipcidr', 'classical'}.contains(spec.behavior)) {
    return RuleSetUnsupported(spec.behavior);
  }
  var count = 0;
  for (var i = 0; i < entries.length; i++) {
    final entry = entries[i];
    if (entry.isEmpty) continue;
    count++;
    if (!_fitsBehavior(entry, spec.behavior)) {
      return RuleSetBadEntry(i + 1, entry);
    }
  }
  return count == 0 ? const RuleSetEmpty() : null;
}

bool _fitsBehavior(String entry, String behavior) {
  switch (behavior) {
    case 'domain':
      return !entry.contains(RegExp(r'[\s,/]'));
    case 'ipcidr':
      final parts = entry.split('/');
      if (parts.length > 2) return false;
      final address = InternetAddress.tryParse(parts.first);
      if (address == null) return false;
      if (parts.length == 1) return true;
      final prefix = int.tryParse(parts[1]);
      final max = address.type == InternetAddressType.IPv6 ? 128 : 32;
      return prefix != null && prefix >= 0 && prefix <= max;
    default:
      final fields = entry.split(',');
      return fields.length >= 2 &&
          _ruleType.hasMatch(fields.first.trim()) &&
          fields[1].trim().isNotEmpty;
  }
}

/// Replaces a rule provider's file and makes the core read it. The core has
/// no side-load for rule sets, so the app checks the file itself, writes it
/// over the provider file only once it fits, and applies the profile again
/// through the usual queue. If the core then does not hold the rules
/// ([accepted] is false), the previous file comes back and the profile is
/// applied once more. Returns [problem] text, [refused], or ''.
Future<String> importRuleFile({
  required Uint8List bytes,
  required RuleSetSpec? spec,
  required String Function(RuleSetProblem problem) describe,
  required Future<Uint8List?> Function() readCurrent,
  required Future<void> Function(Uint8List bytes) write,
  required Future<void> Function() removeFile,
  required Future<void> Function() reapply,
  required Future<bool> Function() accepted,
  required String refused,
}) async {
  if (spec == null) return describe(const RuleSetUnsupported(''));
  final String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    return describe(const RuleSetEmpty());
  }
  final problem = checkRuleSet(text, spec);
  if (problem != null) return describe(problem);
  final previous = await readCurrent();
  await write(bytes);
  await reapply();
  if (await accepted()) return '';
  if (previous == null) {
    await removeFile();
  } else {
    await write(previous);
  }
  await reapply();
  return refused;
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
