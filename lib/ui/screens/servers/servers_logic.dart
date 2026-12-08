import 'dart:convert';

import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/views/proxies/group_chain.dart';
import 'package:flutter/foundation.dart';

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

/// Loads a provider from a picked file. The core gets the data first and the
/// file at [path] is replaced only once the core took it: a refused file must
/// not be what the core reads at its next start. Returns the refusal, or ''.
Future<String> sideLoadProviderFile({
  required String path,
  required Uint8List bytes,
  required Future<String> Function(String data) load,
  required Future<void> Function(String path, Uint8List bytes) write,
}) async {
  final String data;
  try {
    data = utf8.decode(bytes);
  } on FormatException catch (e) {
    return e.message;
  }
  final message = await load(data);
  if (message.isNotEmpty) return message;
  await write(path, bytes);
  return '';
}
