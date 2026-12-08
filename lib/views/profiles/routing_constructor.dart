import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ingest/pipeline.dart';
import 'package:flint/ingest/registry.dart';
import 'package:flint/models/models.dart';
import 'package:flint/pages/editor.dart';
import 'package:flint/providers/provider_quota.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/services/country_codes.dart';
import 'package:flint/services/quickstart_config_service.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/state.dart';
import 'package:flint/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaml/yaml.dart';

// What is left of the first routing constructor: the node and group pages
// and the list form, reached from the new profile editor until their own
// screens replace them. Each reads and writes the profile through
// [RoutingModel].

mixin _RoutingSectionState<T extends StatefulWidget> on State<T> {
  RoutingModel? _model;

  int get profileId;

  Future<void> _load() async {
    final loaded = await appController.readRoutingModel(profileId);
    if (mounted) setState(() => _model = loaded);
  }

  Future<void> _write(RoutingModel next) async {
    final error = await appController.writeRoutingModel(profileId, next);
    if (!mounted) return;
    if (error != null) {
      context.showNotifier('${appLocalizations.routingApplyFailed}: $error');
    } else {
      setState(() => _model = next);
    }
  }

  // A destructive edit writes to the YAML immediately (no staging, no undo), so
  // guard every delete/reset with one confirm.
  Future<bool> _confirmDelete(String label) async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.deleteTip(label)),
    );
    return res == true;
  }
}

// ===========================================================================
// List form
// ===========================================================================

// Adds a list (by link, pasted domains or a country) when [listId] is null;
// otherwise changes how the list matches or deletes it.
Future<void> showRoutingListForm(
  BuildContext context,
  int profileId, {
  String? listId,
}) async {
  final model = await appController.readRoutingModel(profileId);
  if (!context.mounted) return;
  final form = _ListForm(context, profileId, model);
  if (listId == null) return form.add();
  for (final l in model.lists) {
    if (l.id == listId) return form.edit(l);
  }
}

enum _ListSource { link, paste, country }

class _ListForm {
  final BuildContext context;
  final int profileId;
  final RoutingModel model;

  _ListForm(this.context, this.profileId, this.model);

  Future<void> _write(RoutingModel next) async {
    final error = await appController.writeRoutingModel(profileId, next);
    if (error != null && context.mounted) {
      context.showNotifier('${appLocalizations.routingApplyFailed}: $error');
    }
  }

  Future<void> _addLists(List<RoutingList> lists) async {
    final byId = {for (final l in model.lists) l.id: l};
    for (final l in lists) {
      byId[l.id] = l;
    }
    await _write(model.copyWith(lists: byId.values.toList()));
  }

  Future<void> add() async {
    final source = await showSheet<_ListSource>(
      context: context,
      builder: (context, type) => AdaptiveSheetScaffold(
        type: type,
        title: appLocalizations.routingAddList,
        body: ListView(
          shrinkWrap: true,
          children: [
            ListItem(
              leading: const Icon(Icons.link_outlined),
              title: Text(appLocalizations.routingSourceLink),
              onTap: () => Navigator.pop(context, _ListSource.link),
            ),
            ListItem(
              leading: const Icon(Icons.content_paste_outlined),
              title: Text(appLocalizations.routingSourcePaste),
              onTap: () => Navigator.pop(context, _ListSource.paste),
            ),
            ListItem(
              leading: const Icon(Icons.flag_outlined),
              title: Text(appLocalizations.routingSourceCountry),
              onTap: () => Navigator.pop(context, _ListSource.country),
            ),
          ],
        ),
      ),
    );
    if (source == null || !context.mounted) return;
    switch (source) {
      case _ListSource.link:
        await _addByLink();
      case _ListSource.paste:
        await _addByPaste();
      case _ListSource.country:
        await _addByCountry();
    }
  }

  Future<void> _addByLink() async {
    final url = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.routingSourceLink,
        value: '',
        hintText: 'https://example.com/list',
      ),
    );
    if (url == null || url.trim().isEmpty || !context.mounted) return;
    final name = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.routingListName,
        value: '',
        hintText: appLocalizations.routingListName,
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    final trimmed = url.trim();
    await _addLists([
      RoutingList(
        id: routingSlug(name),
        name: name.trim(),
        kind: ListKind.url,
        url: trimmed,
        behavior: 'domain',
        format: listFormatFromUrl(trimmed),
      ),
    ]);
  }

  Future<void> _addByPaste() async {
    final domains = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.routingSourcePaste,
        value: '',
        hintText: appLocalizations.routingPasteHint,
      ),
    );
    if (domains == null || domains.trim().isEmpty || !context.mounted) return;
    final name = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.routingListName,
        value: '',
        hintText: appLocalizations.routingListName,
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    final payload = domains
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    await _addLists([
      RoutingList(
        id: routingSlug(name),
        name: name.trim(),
        kind: ListKind.paste,
        behavior: 'domain',
        payload: payload,
      ),
    ]);
  }

  Future<void> _addByCountry() async {
    final locale = _locale(context);
    final code = await showSheet<String>(
      context: context,
      builder: (context, type) => AdaptiveSheetScaffold(
        type: type,
        title: appLocalizations.routingSourceCountry,
        body: ListView(
          shrinkWrap: true,
          children: [
            for (final c in routingCountries)
              ListItem(
                leading: Text(c.flag, style: const TextStyle(fontSize: 22)),
                title: Text(localeLabel(c.labels, locale)),
                onTap: () => Navigator.pop(context, c.code),
              ),
          ],
        ),
      ),
    );
    if (code == null || !context.mounted) return;
    await _addLists([countryList(code, locale: locale)]);
  }

  String _behaviorLabel(String? b) => switch (b) {
    'domain' => appLocalizations.routingBehaviorDomain,
    'ipcidr' => appLocalizations.routingBehaviorIpcidr,
    'classical' => appLocalizations.routingBehaviorClassical,
    _ => b ?? '',
  };

  // Changes how a list matches (domain / IP ranges / mixed) or deletes it;
  // country lists carry no behavior.
  Future<void> edit(RoutingList l) async {
    const delete = '';
    final behavior = await showSheet<String>(
      context: context,
      builder: (context, type) => AdaptiveSheetScaffold(
        type: type,
        title: l.name,
        body: ListView(
          shrinkWrap: true,
          children: [
            if (l.kind != ListKind.country)
              for (final b in const ['domain', 'ipcidr', 'classical'])
                ListItem(
                  title: Text(_behaviorLabel(b)),
                  trailing: l.behavior == b
                      ? Icon(Icons.check, color: context.colorScheme.primary)
                      : null,
                  onTap: () => Navigator.pop(context, b),
                ),
            ListItem(
              leading: Icon(
                Icons.delete_outline,
                color: context.colorScheme.error,
              ),
              title: Text(appLocalizations.delete),
              onTap: () => Navigator.pop(context, delete),
            ),
          ],
        ),
      ),
    );
    if (behavior == null || !context.mounted) return;
    if (behavior == delete) {
      final res = await globalState.showMessage(
        title: appLocalizations.tip,
        message: TextSpan(text: appLocalizations.deleteTip(l.name)),
      );
      if (res == true) await _write(model.removeList(l.id));
      return;
    }
    await _addLists([l.copyWith(behavior: behavior)]);
  }
}

// A searchable single-pick sheet: the full list lives here (label + optional
// detail per row), so a screen shows only what is selected + an "Add" that opens
// this. Returns the chosen `value` (which may differ from the shown `label`).
Future<String?> _pickFromList(
  BuildContext context, {
  required String title,
  required List<({String value, String label, String detail})> options,
  String? searchHint,
  IconData leading = Icons.dns_outlined,
  Widget? header,
}) => showSheet<String>(
  context: context,
  props: const SheetProps(isScrollControlled: true),
  builder: (context, type) => _SearchPickBody(
    type: type,
    title: title,
    options: options,
    searchHint: searchHint,
    leading: leading,
    header: header,
  ),
);

class _SearchPickBody extends StatefulWidget {
  final SheetType type;
  final String title;
  final List<({String value, String label, String detail})> options;
  final String? searchHint;
  final IconData leading;
  final Widget? header;

  const _SearchPickBody({
    required this.type,
    required this.title,
    required this.options,
    this.searchHint,
    this.leading = Icons.dns_outlined,
    this.header,
  });

  @override
  State<_SearchPickBody> createState() => _SearchPickBodyState();
}

class _SearchPickBodyState extends State<_SearchPickBody> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.toLowerCase();
    final filtered = widget.options
        .where(
          (o) =>
              q.isEmpty ||
              o.value.toLowerCase().contains(q) ||
              o.label.toLowerCase().contains(q) ||
              o.detail.toLowerCase().contains(q),
        )
        .toList();
    // Full-height, keyboard-safe: the sheet grows to ~85% and lifts above the
    // keyboard (viewInsets) so the search field and list are never covered.
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    return AdaptiveSheetScaffold(
      type: widget.type,
      title: widget.title,
      body: Padding(
        padding: EdgeInsets.only(bottom: insets),
        child: SizedBox(
          height: (maxHeight - insets).clamp(240.0, maxHeight),
          child: Column(
            children: [
              ?widget.header,
              Padding(
                padding: EdgeInsets.all(16.mAp),
                child: TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText:
                        widget.searchHint ??
                        appLocalizations.appRoutingSearchHint,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _q = v),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(child: Text(appLocalizations.noData))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final o = filtered[i];
                          return ListItem(
                            leading: Icon(widget.leading),
                            title: Text(o.label),
                            subtitle: o.detail.isEmpty ? null : Text(o.detail),
                            onTap: () => Navigator.pop(context, o.value),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// Proxies (import nodes + subscriptions)
// ===========================================================================

class RoutingProxiesView extends ConsumerStatefulWidget {
  final int profileId;

  const RoutingProxiesView({super.key, required this.profileId});

  @override
  ConsumerState<RoutingProxiesView> createState() => _ProxiesViewState();
}

class _ProxiesViewState extends ConsumerState<RoutingProxiesView>
    with _RoutingSectionState<RoutingProxiesView> {
  @override
  int get profileId => widget.profileId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _fail() {
    if (mounted) context.showNotifier(appLocalizations.routingImportFailed);
  }

  Future<void> _addServer() async {
    final input = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.routingAddServer,
        value: '',
        hintText: appLocalizations.routingServerHint,
      ),
    );
    if (input == null || input.trim().isEmpty || !mounted) return;
    // Resolve a wrapper (e.g. Happ /happ -> /api/sub) up front so the concrete
    // subscription URL is what gets stored and later fetched.
    final t = resolveInput(input.trim());
    final m = _model!;
    if (isSubscriptionUrl(t)) {
      await _addSubscription(m, t);
      return;
    }
    // Inline content (share link, base64 list, pasted xray/SIP008/sing-box):
    // one pipeline, no fetch, added as individual servers.
    final Ingested ingested;
    try {
      ingested = await ingest(t);
    } catch (_) {
      return _fail();
    }
    if (!mounted) return;
    final n = ingested.normalized;
    if (n.proxies.isEmpty) return _fail();
    await _addNodes(m, n.proxies);
    if (n.skipped > 0 && mounted) {
      context.showNotifier(appLocalizations.routingSkippedNodes);
    }
  }

  Future<void> _addNodes(
    RoutingModel m,
    List<Map<String, dynamic>> proxies,
  ) async {
    final used = {for (final s in m.servers) s.name};
    final added = <ServerSource>[];
    for (final p in proxies) {
      var base = (p['name'] as String?)?.trim();
      if (base == null || base.isEmpty) base = 'node';
      var unique = base;
      var n = 2;
      while (used.contains(unique)) {
        unique = '$base-${n++}';
      }
      used.add(unique);
      added.add(ServerSource.node(name: unique, proxy: {...p, 'name': unique}));
    }
    await _write(m.copyWith(servers: [...m.servers, ...added]));
    if (mounted) context.showNotifier(appLocalizations.routingServerAdded);
  }

  Future<void> _addSubscription(RoutingModel m, String url) async {
    final probe = await _probeSubscription(url);
    if (!mounted) return;
    // The provider key and its `<name>-auto` group name must both be free.
    final taken = {
      for (final s in m.servers) s.name,
      for (final g in m.groups) g.name,
    };
    var name = probe.name;
    var n = 2;
    while (taken.contains(name) || taken.contains('$name-auto')) {
      name = '${probe.name}-${n++}';
    }
    // A fresh subscription gets an auto (url-test) group over it, so it is
    // usable as an exit immediately; the user can refine it in Groups. This is
    // also the clean parent injectRemarkGroups rewires into per-remark groups.
    final group = SmartGroup(
      name: '$name-auto',
      behavior: GroupBehavior.autoFastest,
      use: [name],
      interval: 300,
      extra: const {'url': 'http://www.gstatic.com/generate_204'},
    );
    await _write(
      m.copyWith(
        servers: [
          ...m.servers,
          ServerSource.subscription(name: name, url: url, xray: probe.xray),
        ],
        groups: [...m.groups.where((g) => g.name != group.name), group],
        exitGroup: m.groups.any((g) => g.name == m.exitGroup)
            ? m.exitGroup
            : group.name,
      ),
    );
    if (mounted) {
      context.showNotifier(appLocalizations.routingSubscriptionAdded);
    }
  }

  // Fetches through the pipeline (which handles the Happ identity) to read a
  // human name and pick a materialize marker: `by-remark` for grouped xray (the
  // materializer splits it into hidden per-remark groups), `flat` for any other
  // non-clash body the core cannot serve as a live provider, and none for a
  // clash body (left for the core to fetch natively). A fetch failure degrades
  // to a plain sub named by host.
  Future<({Map<String, dynamic>? xray, String name})> _probeSubscription(
    String url,
  ) async {
    String? title;
    String? dispositionFilename;
    Map<String, dynamic>? marker;
    try {
      final ingested = await ingest(url);
      title = ingested.meta.title;
      dispositionFilename = utils.getFileNameForDisposition(
        ingested.meta.disposition,
      );
      final n = ingested.normalized;
      if (n.groups != null) {
        marker = const {'groups': 'by-remark'};
      } else if (n.proxies.isNotEmpty) {
        marker = const {'groups': 'flat'};
      }
    } catch (_) {}
    return (
      xray: marker,
      name: deriveSubscriptionName(
        profileTitle: title,
        dispositionFilename: dispositionFilename,
        url: url,
      ),
    );
  }

  Future<void> _removeServer(ServerSource s) async {
    if (_model!.isReferencedByRule(s.name) ||
        _model!.isReferencedByProxyChain(s.name)) {
      context.showNotifier(appLocalizations.routingDeleteInUse);
      return;
    }
    if (!await _confirmDelete(s.name)) return;
    await _write(_model!.removeServer(s.name));
  }

  ({Map<String, dynamic>? proxy, String error}) _parseProxy(String text) {
    try {
      final doc = loadYaml(text);
      if (doc is YamlMap) {
        return (
          proxy: (yamlToDart(doc) as Map).cast<String, dynamic>(),
          error: '',
        );
      }
      return (proxy: null, error: 'expected a YAML map');
    } catch (e) {
      return (proxy: null, error: '$e');
    }
  }

  // A node's config is edited as its own YAML (syntax-highlighted), so every
  // field, including nested ones (reality-opts, xhttp-opts), is fully editable.
  Future<void> _editNode(NodeSource s) async {
    final editor = EditorPage(
      title: appLocalizations.routingEditProxy,
      content: yaml.encode(s.proxy),
      onSave: (ctx, _, text) async {
        final parsed = _parseProxy(text);
        final proxy = parsed.proxy;
        if (proxy == null) {
          ctx.showNotifier(
            '${appLocalizations.routingApplyFailed}: ${parsed.error}',
          );
          return;
        }
        if ((proxy['name'] ?? '').toString().trim().isEmpty) {
          ctx.showNotifier('${appLocalizations.routingApplyFailed}: name');
          return;
        }
        final error = await appController.writeRoutingModel(
          widget.profileId,
          _model!.updateNode(s.name, proxy),
        );
        if (!ctx.mounted) return;
        if (error != null && error.isNotEmpty) {
          ctx.showNotifier('${appLocalizations.routingApplyFailed}: $error');
        } else {
          Navigator.of(ctx).pop(text);
        }
      },
      onPop: (ctx, _, text) async => true,
    );
    await BaseNavigator.push<String>(context, editor);
    await _load();
  }

  Future<void> _editSubscription(SubscriptionSource s) async {
    final url = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.routingSubscriptionUrl,
        value: s.url ?? '',
        hintText: 'https://example.com/sub.yaml',
      ),
    );
    if (url == null || url.trim().isEmpty || !mounted) return;
    // Re-probe the new URL so the grouping marker reflects it (no manual toggle).
    final resolved = resolveInput(url.trim());
    final probe = await _probeSubscription(resolved);
    if (!mounted) return;
    await _write(
      _model!.updateSubscription(s.name, url: resolved, xray: probe.xray),
    );
  }

  Widget _rowActions(
    ServerSource s, {
    required VoidCallback onEdit,
    bool latency = false,
  }) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (latency) LatencyBadge(ref.watch(getDelayProvider(proxyName: s.name))),
      IconButton(icon: const Icon(Icons.edit_outlined), onPressed: onEdit),
      IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: () => _removeServer(s),
      ),
    ],
  );

  Widget _subscriptionSubtitle(
    SubscriptionSource s,
    Map<String, SubscriptionInfo> quota,
  ) {
    final info = quota[providerQuotaKey(profileId, s.name)];
    if (info != null && (info.total != 0 || info.expire != 0)) {
      return SubscriptionInfoView(subscriptionInfo: info);
    }
    return Text(appLocalizations.routingSubscription);
  }

  @override
  Widget build(BuildContext context) {
    final m = _model;
    final quota = ref.watch(providerQuotaProvider);
    return CommonScaffold(
      title: appLocalizations.routingProxies,
      floatingActionButton: CommonFloatingActionButton(
        icon: const Icon(Icons.add),
        label: appLocalizations.routingAddServer,
        onPressed: m == null ? null : _addServer,
      ),
      body: m == null
          ? const Center(child: CircularProgressIndicator())
          : m.servers.isEmpty
          ? Padding(
              padding: EdgeInsets.all(24.mAp),
              child: NullStatus(
                label: appLocalizations.routingNoServers,
                illustration: const ProxyEmptyIllustration(),
              ),
            )
          : ListView(
              padding: EdgeInsets.only(bottom: 88.mAp),
              children: [
                for (final s in m.servers)
                  if (s is NodeSource)
                    ListItem(
                      leading: const Icon(Icons.dns_outlined),
                      title: Text(
                        s.name,
                        maxLines: 1,
                        style: const TextStyle(overflow: TextOverflow.ellipsis),
                      ),
                      subtitle: Text(_nodeSubtitle(s)),
                      onTap: () => _editNode(s),
                      trailing: _rowActions(
                        s,
                        latency: true,
                        onEdit: () => _editNode(s),
                      ),
                    ),
                for (final s in m.servers)
                  if (s is SubscriptionSource)
                    ListItem(
                      leading: const Icon(Icons.cloud_outlined),
                      title: Text(s.name),
                      subtitle: _subscriptionSubtitle(s, quota),
                      onTap: () => _editSubscription(s),
                      trailing: _rowActions(
                        s,
                        onEdit: () => _editSubscription(s),
                      ),
                    ),
              ],
            ),
    );
  }

  String _nodeSubtitle(NodeSource s) {
    final p = s.proxy;
    final type = (p['type'] ?? '').toString();
    final server = p['server']?.toString();
    return server == null || server.isEmpty ? type : '$type · $server';
  }
}

// ===========================================================================
// Groups (behavior + members/subscription source, choose the exit)
// ===========================================================================

class RoutingGroupsView extends ConsumerStatefulWidget {
  final int profileId;

  const RoutingGroupsView({super.key, required this.profileId});

  @override
  ConsumerState<RoutingGroupsView> createState() => _GroupsViewState();
}

class _GroupsViewState extends ConsumerState<RoutingGroupsView>
    with _RoutingSectionState<RoutingGroupsView> {
  @override
  int get profileId => widget.profileId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _createGroup() async {
    final m = _model!;
    final behavior = await showSheet<GroupBehavior>(
      context: context,
      builder: (context, type) => AdaptiveSheetScaffold(
        type: type,
        title: appLocalizations.routingCreateGroup,
        body: ListView(
          shrinkWrap: true,
          children: [
            ListItem(
              leading: const Icon(Icons.bolt),
              title: Text(appLocalizations.routingGroupAuto),
              onTap: () => Navigator.pop(context, GroupBehavior.autoFastest),
            ),
            ListItem(
              leading: const Icon(Icons.shield_outlined),
              title: Text(appLocalizations.routingGroupFailover),
              onTap: () => Navigator.pop(context, GroupBehavior.failover),
            ),
            ListItem(
              leading: const Icon(Icons.touch_app_outlined),
              title: Text(appLocalizations.routingGroupManual),
              onTap: () => Navigator.pop(context, GroupBehavior.manual),
            ),
          ],
        ),
      ),
    );
    if (behavior == null || !mounted) return;
    final name = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.routingCreateGroup,
        value: '',
        hintText: appLocalizations.routingGroupNameHint,
      ),
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    final gname = uniqueRoutingName(name.trim(), {
      for (final s in m.servers) s.name,
      for (final g in m.groups) g.name,
    });
    final nodes = [
      for (final s in m.servers)
        if (s is NodeSource) s.name,
    ];
    await _write(
      m.copyWith(
        groups: [
          ...m.groups.where((g) => g.name != gname),
          SmartGroup(name: gname, behavior: behavior, members: nodes),
        ],
        exitGroup: m.groups.any((g) => g.name == m.exitGroup)
            ? m.exitGroup
            : gname,
      ),
    );
    if (mounted) await _openEditor(gname);
  }

  Future<void> _openEditor(String groupName) async {
    await BaseNavigator.push(
      context,
      _GroupEditorView(profileId: widget.profileId, groupName: groupName),
    );
    await _load();
  }

  Future<void> _tap(ServerGroup g) async {
    if (g is RawGroup) {
      context.showNotifier(appLocalizations.routingRawGroupHint);
      return;
    }
    await _openEditor(g.name);
  }

  Future<void> _delete(ServerGroup g) async {
    if (_model!.isReferencedByRule(g.name) ||
        _model!.isReferencedByProxyChain(g.name)) {
      context.showNotifier(appLocalizations.routingDeleteInUse);
      return;
    }
    if (!await _confirmDelete(g.name)) return;
    await _write(_model!.removeGroup(g.name));
  }

  String _subtitle(ServerGroup g) {
    final behavior = switch (g) {
      SmartGroup(:final behavior) => switch (behavior) {
        GroupBehavior.autoFastest => appLocalizations.routingGroupAuto,
        GroupBehavior.failover => appLocalizations.routingGroupFailover,
        GroupBehavior.manual => appLocalizations.routingGroupManual,
      },
      RawGroup() => appLocalizations.routingAdvanced,
    };
    final source = switch (g) {
      SmartGroup(:final use) when use.isNotEmpty =>
        appLocalizations.routingGroupVia(use.join(', ')),
      SmartGroup(:final members) => appLocalizations.routingServerCount(
        members.length,
      ),
      RawGroup() => '',
    };
    return source.isEmpty ? behavior : '$behavior · $source';
  }

  @override
  Widget build(BuildContext context) {
    final m = _model;
    return CommonScaffold(
      title: appLocalizations.routingGroups,
      floatingActionButton: CommonFloatingActionButton(
        icon: const Icon(Icons.add),
        label: appLocalizations.routingCreateGroup,
        onPressed: m == null ? null : _createGroup,
      ),
      body: m == null
          ? const Center(child: CircularProgressIndicator())
          : m.groups.isEmpty
          ? Padding(
              padding: EdgeInsets.all(24.mAp),
              child: NullStatus(
                label: appLocalizations.routingNoGroups,
                illustration: const ProxyEmptyIllustration(),
              ),
            )
          : ListView(
              padding: EdgeInsets.only(bottom: 88.mAp),
              children: [
                for (final g in m.groups)
                  ListItem(
                    leading: Icon(
                      Icons.hub_outlined,
                      color: context.colorScheme.tertiary,
                    ),
                    title: Text(g.name),
                    subtitle: Text(_subtitle(g)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(g),
                    ),
                    onTap: () => _tap(g),
                  ),
              ],
            ),
    );
  }
}

// ===========================================================================
// Group editor (behavior, source, health-check, advanced keys, exit)
// ===========================================================================

class _GroupEditorView extends ConsumerStatefulWidget {
  final int profileId;
  final String groupName;

  const _GroupEditorView({required this.profileId, required this.groupName});

  @override
  ConsumerState<_GroupEditorView> createState() => _GroupEditorViewState();
}

class _GroupEditorViewState extends ConsumerState<_GroupEditorView>
    with _RoutingSectionState<_GroupEditorView> {
  @override
  int get profileId => widget.profileId;
  late final String _original = widget.groupName;
  final _nameController = TextEditingController();
  final _filterController = TextEditingController();
  final _intervalController = TextEditingController();
  final _urlController = TextEditingController();
  final _toleranceController = TextEditingController();
  GroupBehavior _behavior = GroupBehavior.autoFastest;
  bool _fromSub = false;
  final Set<String> _members = {};
  final Set<String> _use = {};
  bool? _lazy;
  bool _hidden = false;
  Map<String, dynamic> _extra = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _filterController.dispose();
    _intervalController.dispose();
    _urlController.dispose();
    _toleranceController.dispose();
    super.dispose();
  }

  @override
  Future<void> _load() async {
    final loaded = await appController.readRoutingModel(profileId);
    final matches = loaded.groups.whereType<SmartGroup>().where(
      (x) => x.name == widget.groupName,
    );
    if (!mounted) return;
    setState(() {
      _model = loaded;
      if (matches.isNotEmpty) {
        final g = matches.first;
        _nameController.text = g.name;
        _behavior = g.behavior;
        _members
          ..clear()
          ..addAll(g.members);
        _use
          ..clear()
          ..addAll(g.use);
        _fromSub = g.use.isNotEmpty;
        _filterController.text = g.filter ?? '';
        _intervalController.text = g.interval?.toString() ?? '';
        _urlController.text = g.url ?? '';
        _toleranceController.text = g.tolerance?.toString() ?? '';
        _lazy = g.lazy;
        _hidden = g.hidden;
        _extra = g.extra;
      }
    });
  }

  Future<void> _save() async {
    final model = _model;
    if (model == null) return;
    // A group name is a verbatim mihomo reference, not a slug: store it as
    // typed (only de-duplicated), so a rename never lowercases or mangles it.
    final typed = _nameController.text.trim();
    final name = typed == _original
        ? _original
        : uniqueRoutingName(typed, {
            for (final s in model.servers) s.name,
            for (final g in model.groups)
              if (g.name != _original) g.name,
          });
    if (name.isEmpty) {
      context.showNotifier(appLocalizations.routingGroupNameHint);
      return;
    }
    final filter = _filterController.text.trim();
    final url = _urlController.text.trim();
    final healthCheck = _behavior != GroupBehavior.manual;
    final edited = SmartGroup(
      name: name,
      behavior: _behavior,
      members: _fromSub ? const [] : _members.toList(),
      use: _fromSub ? _use.toList() : const [],
      filter: _fromSub && filter.isNotEmpty ? filter : null,
      interval: int.tryParse(_intervalController.text.trim()),
      lazy: _lazy,
      url: healthCheck && url.isNotEmpty ? url : null,
      hidden: _hidden,
      tolerance: _behavior == GroupBehavior.autoFastest
          ? int.tryParse(_toleranceController.text.trim())
          : null,
      extra: _extra,
    );
    var next = model;
    if (name != _original) next = next.renameGroup(_original, name);
    next = next.copyWith(
      groups: [for (final g in next.groups) g.name == name ? edited : g],
    );
    final error = await appController.writeRoutingModel(widget.profileId, next);
    if (!mounted) return;
    if (error != null) {
      context.showNotifier('${appLocalizations.routingApplyFailed}: $error');
    } else {
      Navigator.of(context).pop();
    }
  }

  String _behaviorLabel(GroupBehavior b) => switch (b) {
    GroupBehavior.autoFastest => appLocalizations.routingGroupAuto,
    GroupBehavior.failover => appLocalizations.routingGroupFailover,
    GroupBehavior.manual => appLocalizations.routingGroupManual,
  };

  // A member's hint: "type · server" for a node, or "Groups" when it is itself
  // a group referenced as a member.
  String _memberHint(RoutingModel m, String name) {
    final node = m.servers.whereType<NodeSource>().where((s) => s.name == name);
    if (node.isEmpty) return appLocalizations.routingGroups;
    final p = node.first.proxy;
    final type = (p['type'] ?? '').toString();
    final server = p['server']?.toString();
    return server == null || server.isEmpty ? type : '$type · $server';
  }

  Future<void> _addMember() async {
    final m = _model;
    if (m == null) return;
    final options = <({String value, String label, String detail})>[
      for (final s in m.servers)
        if (s is NodeSource && !_members.contains(s.name))
          (value: s.name, label: s.name, detail: _memberHint(m, s.name)),
      for (final g in m.groups)
        if (g.name != _original && !_members.contains(g.name))
          (
            value: g.name,
            label: g.name,
            detail: appLocalizations.routingGroups,
          ),
    ];
    final picked = await _pickFromList(
      context,
      title: appLocalizations.routingAddServer,
      options: options,
    );
    if (picked != null && mounted) setState(() => _members.add(picked));
  }

  Future<void> _addSubSource() async {
    final m = _model;
    if (m == null) return;
    final options = <({String value, String label, String detail})>[
      for (final s in m.servers)
        if (s is SubscriptionSource && !_use.contains(s.name))
          (value: s.name, label: s.name, detail: s.url ?? ''),
    ];
    final picked = await _pickFromList(
      context,
      title: appLocalizations.routingGroupSourceSubscription,
      options: options,
    );
    if (picked != null && mounted) setState(() => _use.add(picked));
  }

  @override
  Widget build(BuildContext context) {
    final m = _model;
    return CommonScaffold(
      title: appLocalizations.routingEditGroup,
      floatingActionButton: CommonFloatingActionButton(
        icon: const Icon(Icons.save),
        label: appLocalizations.save,
        onPressed: m == null ? null : _save,
      ),
      body: m == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.only(bottom: 88.mAp),
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.mAp, 16.mAp, 16.mAp, 8.mAp),
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: appLocalizations.name,
                    ),
                  ),
                ),
                ListHeader(title: appLocalizations.routingGroupBehavior),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.mAp),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final b in GroupBehavior.values)
                        ChoiceChip(
                          label: Text(_behaviorLabel(b)),
                          selected: _behavior == b,
                          onSelected: (_) => setState(() => _behavior = b),
                        ),
                    ],
                  ),
                ),
                ListHeader(title: appLocalizations.routingGroupSource),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.mAp),
                  child: SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(appLocalizations.routingGroupSourceServers),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(
                          appLocalizations.routingGroupSourceSubscription,
                        ),
                      ),
                    ],
                    selected: {_fromSub},
                    onSelectionChanged: (s) =>
                        setState(() => _fromSub = s.first),
                  ),
                ),
                if (!_fromSub) ...[
                  for (final mem in _members)
                    ListItem(
                      leading: const Icon(Icons.dns_outlined),
                      title: Text(mem),
                      subtitle: Text(_memberHint(m, mem)),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _members.remove(mem)),
                      ),
                    ),
                  ListItem(
                    leading: Icon(
                      Icons.add,
                      color: context.colorScheme.primary,
                    ),
                    title: Text(appLocalizations.routingAddServer),
                    onTap: _addMember,
                  ),
                ] else ...[
                  for (final sub in _use)
                    ListItem(
                      leading: const Icon(Icons.cloud_outlined),
                      title: Text(sub),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _use.remove(sub)),
                      ),
                    ),
                  ListItem(
                    leading: Icon(
                      Icons.add,
                      color: context.colorScheme.primary,
                    ),
                    title: Text(
                      appLocalizations.routingGroupSourceSubscription,
                    ),
                    onTap: _addSubSource,
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.mAp, 8.mAp, 16.mAp, 8.mAp),
                    child: TextField(
                      controller: _filterController,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: appLocalizations.routingGroupFilter,
                        hintText: appLocalizations.routingGroupFilterHint,
                      ),
                    ),
                  ),
                ],
                if (_behavior != GroupBehavior.manual) ...[
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.mAp, 8.mAp, 16.mAp, 8.mAp),
                    child: TextField(
                      controller: _intervalController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: appLocalizations.routingGroupInterval,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.mAp, 8.mAp, 16.mAp, 8.mAp),
                    child: TextField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: appLocalizations.routingGroupTestUrl,
                        hintText: 'http://www.gstatic.com/generate_204',
                      ),
                    ),
                  ),
                  if (_behavior == GroupBehavior.autoFastest)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        16.mAp,
                        8.mAp,
                        16.mAp,
                        8.mAp,
                      ),
                      child: TextField(
                        controller: _toleranceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: appLocalizations.routingGroupTolerance,
                        ),
                      ),
                    ),
                  ListItem.switchItem(
                    title: Text(appLocalizations.routingGroupLazy),
                    delegate: SwitchDelegate<bool>(
                      value: _lazy ?? true,
                      onChanged: (v) => setState(() => _lazy = v),
                    ),
                  ),
                ],
                ListItem.switchItem(
                  title: Text(appLocalizations.routingGroupHidden),
                  delegate: SwitchDelegate<bool>(
                    value: _hidden,
                    onChanged: (v) => setState(() => _hidden = v),
                  ),
                ),
              ],
            ),
    );
  }
}

// ===========================================================================
// Shared helpers
// ===========================================================================

String _locale(BuildContext context) {
  final l = Localizations.localeOf(context);
  return l.countryCode != null && l.countryCode!.isNotEmpty
      ? '${l.languageCode}_${l.countryCode}'
      : l.languageCode;
}
