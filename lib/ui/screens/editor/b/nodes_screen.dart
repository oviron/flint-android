import 'package:flint/common/common.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ingest/registry.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/pages/scan.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/node_draft.dart';
import 'package:flint/services/quickstart_config_service.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/editor/b/common.dart';
import 'package:flint/ui/screens/editor/b/node_add_sheet.dart';
import 'package:flint/ui/screens/editor/b/node_form_screen.dart';
import 'package:flint/ui/screens/editor/b/profile_edit_repo.dart';
import 'package:flint/ui/screens/editor/b/yaml_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _NodeAction { edit, yaml, delete }

/// «Узлы»: the profile's own servers, with Дублировать and ⋮ on each row,
/// and the subscriptions that bring the rest.
class NodesScreen extends ConsumerStatefulWidget {
  final int profileId;

  const NodesScreen({super.key, required this.profileId});

  @override
  ConsumerState<NodesScreen> createState() => _NodesScreenState();
}

class _NodesScreenState extends ConsumerState<NodesScreen> {
  RoutingModel? _model;
  bool _searching = false;
  String _query = '';

  ProfileEditRepo get _repo => ref.read(profileEditRepoProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final model = await _repo.readModel(widget.profileId);
    if (mounted) setState(() => _model = model);
  }

  /// Writes [next]; on success shows [done] with «Отменить», which writes
  /// the model back as it was.
  Future<bool> _write(RoutingModel next, {String? done}) async {
    final before = _model;
    final error = await _repo.writeModel(widget.profileId, next);
    if (!mounted) return false;
    if (error != null) {
      showCoreRefusal(context, error);
      return false;
    }
    setState(() => _model = next);
    if (done != null && before != null) {
      showUndoSnackBar(context, message: done, onUndo: () => _write(before));
    }
    return true;
  }

  Future<void> _duplicate(NodeSource node) async {
    final m = _model;
    if (m == null) return;
    final result = duplicateNode(m, node.name);
    if (result == null) return;
    await _write(
      result.model,
      done: AppLocalizations.of(context).edBDuplicated(result.name),
    );
  }

  Future<void> _delete(ServerSource server) async {
    final m = _model;
    if (m == null) return;
    final l10n = AppLocalizations.of(context);
    final yaml = await _repo.readYaml(widget.profileId);
    if (!mounted) return;
    final use = blockingUse(m, yaml, server.name);
    if (use != null) {
      showIskraActionToast(
        context,
        blockedMessage(l10n, use, group: false, name: server.name),
        actionLabel: l10n.edBShow,
        onAction: () => use is ChainUse
            ? _openForm(use.node)
            : IskraRoutes.openRulesEditor(context, widget.profileId),
      );
      return;
    }
    await _write(
      m.removeServer(server.name),
      done: l10n.edBDeleted(server.name),
    );
  }

  Future<void> _openForm(String? name) async {
    await BaseNavigator.push(
      context,
      NodeFormScreen(profileId: widget.profileId, nodeName: name),
    );
    await _load();
  }

  Future<void> _openYaml(NodeSource node) async {
    await BaseNavigator.push(
      context,
      NodeYamlScreen(
        profileId: widget.profileId,
        nodeName: node.name,
        proxy: node.proxy,
      ),
    );
    await _load();
  }

  Future<void> _onAction(NodeSource node, _NodeAction action) async {
    switch (action) {
      case _NodeAction.edit:
        await _openForm(node.name);
      case _NodeAction.yaml:
        await _openYaml(node);
      case _NodeAction.delete:
        await _delete(node);
    }
  }

  Future<void> _add() async {
    final label = profileLabel(ref, widget.profileId);
    final choice = await showNodeAddSheet(
      context,
      profileLabel: label,
      onLink: _import,
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case NodeAddChoice.qr:
        final code = await BaseNavigator.push<String>(
          context,
          const ScanPage(),
        );
        if (code == null || !mounted) return;
        final error = await _import(code);
        if (error != null && mounted) {
          showIskraToast(
            context,
            error,
            icon: IskraIcons.error,
            tone: IskraTone.danger,
          );
        }
      case NodeAddChoice.manual:
        await _openForm(null);
      case NodeAddChoice.added:
        break;
    }
  }

  /// Runs [raw] through the ingest pipeline and adds what it brings: nodes
  /// for inline links and lists, a provider with an auto group for a
  /// subscription URL. Returns an error to show, or null.
  Future<String?> _import(String raw) async {
    final l10n = AppLocalizations.of(context);
    final m = _model;
    if (m == null) return l10n.routingImportFailed;
    final input = resolveInput(raw.trim());
    if (isSubscriptionUrl(input)) return _importSubscription(m, input);
    final Normalized normalized;
    try {
      normalized = (await _repo.ingest(input)).normalized;
    } catch (_) {
      return l10n.routingImportFailed;
    }
    if (normalized.proxies.isEmpty) return l10n.routingImportFailed;
    final ok = await _write(addNodes(m, normalized.proxies));
    if (!ok || !mounted) return null;
    showIskraToast(
      context,
      normalized.skipped > 0
          ? l10n.routingSkippedNodes
          : l10n.edBNodesAdded(normalized.proxies.length),
      icon: normalized.skipped > 0
          ? IskraIcons.warning
          : IskraIcons.checkCircle,
      tone: normalized.skipped > 0 ? IskraTone.warn : IskraTone.ok,
    );
    return null;
  }

  // Fetches once through the pipeline to name the subscription and pick its
  // materialize marker; a failed fetch still adds it, named by host.
  Future<String?> _importSubscription(RoutingModel m, String url) async {
    final l10n = AppLocalizations.of(context);
    String? title;
    String? disposition;
    Map<String, dynamic>? marker;
    try {
      final ingested = await _repo.ingest(url);
      title = ingested.meta.title;
      disposition = utils.getFileNameForDisposition(ingested.meta.disposition);
      marker = subscriptionMarker(ingested.normalized);
    } catch (_) {}
    final added = addSubscription(
      m,
      name: deriveSubscriptionName(
        profileTitle: title,
        dispositionFilename: disposition,
        url: url,
      ),
      url: url,
      marker: marker,
    );
    final ok = await _write(added.model);
    if (ok && mounted) showIskraToast(context, l10n.routingSubscriptionAdded);
    return null;
  }

  Future<void> _editSubscription(SubscriptionSource sub) async {
    final l10n = AppLocalizations.of(context);
    final url = await showTextSheet(
      context,
      title: sub.name,
      label: l10n.routingSubscriptionUrl,
      initial: sub.url ?? '',
      mono: true,
      keyboardType: TextInputType.url,
    );
    final m = _model;
    if (url == null || url.trim().isEmpty || m == null || !mounted) return;
    final resolved = resolveInput(url.trim());
    Map<String, dynamic>? marker;
    try {
      marker = subscriptionMarker((await _repo.ingest(resolved)).normalized);
    } catch (_) {}
    await _write(m.updateSubscription(sub.name, url: resolved, xray: marker));
  }

  bool _matches(String text) =>
      _query.isEmpty || text.toLowerCase().contains(_query.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = _model;
    final nodes = [...?m?.servers.whereType<NodeSource>()];
    final subs = [...?m?.servers.whereType<SubscriptionSource>()];
    return IskraScaffold(
      appBar: IskraAppBar(
        title: l10n.edBNodesTitle,
        subtitle:
            '${profileLabel(ref, widget.profileId)} · '
            '${l10n.edBNodeCount(nodes.length)}',
        actions: [
          IskraIconButton(
            icon: _searching ? IskraIcons.close : IskraIcons.search,
            tooltip: _searching ? l10n.actionClose : l10n.search,
            onPressed: () => setState(() {
              _searching = !_searching;
              _query = '';
            }),
          ),
        ],
      ),
      fab: m == null
          ? null
          : IskraFab(
              label: l10n.edBAddNode,
              icon: IskraIcons.plus,
              onPressed: _add,
            ),
      body: m == null ? const EditorLoading() : _body(l10n, nodes, subs),
    );
  }

  Widget _body(
    AppLocalizations l10n,
    List<NodeSource> nodes,
    List<SubscriptionSource> subs,
  ) {
    final shownNodes = [
      for (final n in nodes)
        if (_matches('${n.name} ${nodeSummary(n.proxy)}')) n,
    ];
    final shownSubs = [
      for (final s in subs)
        if (_matches('${s.name} ${s.url ?? ''}')) s,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        IskraSpace.s1,
        IskraSpace.pageX,
        96,
      ),
      children: [
        if (_searching) ...[
          IskraSearchField(
            hint: l10n.edBNodesSearchHint,
            autofocus: true,
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: IskraSpace.s3),
        ],
        if (nodes.isEmpty && subs.isEmpty)
          EmptyState(
            icon: IskraIcons.server,
            title: l10n.edBNodesEmpty,
            text: l10n.edBNodesEmptyText,
            actions: [
              IskraButton.primary(label: l10n.edBAddNode, onPressed: _add),
            ],
          )
        else if (shownNodes.isEmpty && shownSubs.isEmpty)
          EmptyState(title: l10n.edBNothingFound),
        if (shownNodes.isNotEmpty)
          IskraCardList(
            children: [for (final n in shownNodes) _nodeRow(l10n, n)],
          ),
        if (shownSubs.isNotEmpty) ...[
          SectionHeader(l10n.edBSubscriptionsSection),
          IskraCardList(
            children: [
              for (final s in shownSubs)
                IskraRow(
                  title: s.name,
                  subtitle: Uri.tryParse(s.url ?? '')?.host ?? s.url,
                  wrapTitle: false,
                  onTap: () => _editSubscription(s),
                  trailing: IskraTrailing.widget(
                    IskraMenuButton<_NodeAction>(
                      tooltip: l10n.edBMoreFor(s.name),
                      items: [
                        IskraMenuItem(
                          value: _NodeAction.edit,
                          label: l10n.edBEdit,
                          icon: IskraIcons.edit,
                        ),
                        IskraMenuItem(
                          value: _NodeAction.delete,
                          label: l10n.edBDelete,
                          icon: IskraIcons.trash,
                          danger: true,
                        ),
                      ],
                      onSelected: (a) => a == _NodeAction.delete
                          ? _delete(s)
                          : _editSubscription(s),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _nodeRow(AppLocalizations l10n, NodeSource n) {
    return IskraRow(
      title: n.name,
      subtitle: nodeSummary(n.proxy),
      wrapTitle: false,
      onTap: () => _openForm(n.name),
      trailing: IskraTrailing.widget(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IskraIconButton(
              icon: IskraIcons.copy,
              tooltip: l10n.edBDuplicateNode(n.name),
              variant: IskraIconButtonVariant.muted,
              onPressed: () => _duplicate(n),
            ),
            IskraMenuButton<_NodeAction>(
              tooltip: l10n.edBMoreFor(n.name),
              items: [
                IskraMenuItem(
                  value: _NodeAction.edit,
                  label: l10n.edBEdit,
                  icon: IskraIcons.edit,
                ),
                IskraMenuItem(
                  value: _NodeAction.yaml,
                  label: l10n.edBYaml,
                  icon: IskraIcons.code,
                ),
                IskraMenuItem(
                  value: _NodeAction.delete,
                  label: l10n.edBDelete,
                  icon: IskraIcons.trash,
                  danger: true,
                ),
              ],
              onSelected: (a) => _onAction(n, a),
            ),
          ],
        ),
      ),
    );
  }
}
