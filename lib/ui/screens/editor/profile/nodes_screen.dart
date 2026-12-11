import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ingest/init.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/ui/screens/scan/scan_screen.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/node_draft.dart';
import 'package:flint/services/quickstart_config_service.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/profile/profile_edits.dart';
import 'package:flint/ui/screens/editor/profile/node_add_sheet.dart';
import 'package:flint/ui/screens/editor/profile/node_form_screen.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/ui/screens/editor/profile/yaml_screen.dart';
import 'package:flint/ui/yaml_refusal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flint/ui/screens/editor/common/edit_feedback.dart';
import 'package:flint/ui/screens/editor/common/text_sheet.dart';

enum _NodeAction { edit, yaml, delete }

/// «Nodes»: the profile's own servers, with Duplicate and ⋮ on each row,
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

  /// Applies [change] to the profile as it is now. False with the reason it
  /// was not written, or without one when that was told already.
  Future<({bool done, String? error})> _edit(
    RoutingModel? Function(RoutingModel model) change,
  ) async {
    final l10n = AppLocalizations.of(context);
    final result = await editModel(_repo, widget.profileId, change);
    if (result.written) _reload();
    if (mounted && showYamlRefusal(context, widget.profileId, result.error)) {
      return (done: false, error: null);
    }
    final error = editRefusalText(l10n, result);
    return (done: error == null, error: error);
  }

  void _reload() {
    if (mounted) _load();
  }

  Future<void> _duplicate(NodeSource node) async {
    final l10n = AppLocalizations.of(context);
    String? copyName;
    // A patch of the node list alone: app routes, groups and the rest of
    // the file stay exactly as they are.
    final done = await writeUndoableYaml(
      context,
      _repo,
      widget.profileId,
      change: (yaml) {
        final result = duplicateNodeYaml(yaml, node.name);
        copyName = result?.name;
        return result?.yaml;
      },
      message: () => l10n.edBDuplicated(copyName ?? node.name),
      onUndone: _reload,
    );
    if (done) _reload();
  }

  Future<void> _delete(ServerSource server) async {
    final deleted = await deleteFromProfile(
      context,
      _repo,
      widget.profileId,
      name: server.name,
      group: false,
      onUndone: _reload,
    );
    if (deleted) _reload();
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
        stored: node.proxy,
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
          const ScanScreen(),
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
    final input = appIngestRegistry.resolve(raw.trim());
    if (isSubscriptionUrl(input)) return _importSubscription(input);
    final Normalized normalized;
    try {
      normalized = (await _repo.ingest(input)).normalized;
    } catch (e) {
      // The toast says only that it failed; Logs keep why, links hidden.
      commonPrint.log(
        'node import failed: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
      return l10n.routingImportFailed;
    }
    final nothing = normalized.proxies.isEmpty;
    final refused = refusalMessage(
      normalized.refused,
      l10n,
      nothingImported: nothing,
    );
    if (nothing) return refused ?? l10n.routingImportFailed;
    final (:done, :error) = await _edit((m) => addNodes(m, normalized.proxies));
    if (!done) return error;
    if (!mounted) return null;
    showIskraToast(
      context,
      refused ??
          (normalized.skipped > 0
              ? l10n.routingSkippedNodes
              : l10n.edBNodesAdded(normalized.proxies.length)),
      icon: normalized.skipped > 0
          ? IskraIcons.warning
          : IskraIcons.checkCircle,
      tone: normalized.skipped > 0 ? IskraTone.warn : IskraTone.ok,
    );
    return null;
  }

  // Fetches once through the pipeline to name the subscription and pick its
  // materialize marker; a failed fetch still adds it, named by host, and
  // says it did not download.
  Future<String?> _importSubscription(String url) async {
    final l10n = AppLocalizations.of(context);
    String? title;
    String? disposition;
    Map<String, dynamic>? marker;
    var refused = const <String>[];
    String? failed;
    try {
      final ingested = await _repo.ingest(url);
      title = ingested.meta.title;
      disposition = utils.getFileNameForDisposition(ingested.meta.disposition);
      marker = subscriptionMarker(ingested.normalized);
      refused = ingested.normalized.refused;
    } catch (e) {
      failed = _fetchFailed(e);
    }
    final name = deriveSubscriptionName(
      profileTitle: title,
      dispositionFilename: disposition,
      url: url,
    );
    final (:done, :error) = await _edit(
      (m) => addSubscription(m, name: name, url: url, marker: marker).model,
    );
    if (!done) return error;
    if (mounted) _showAdded(l10n.routingSubscriptionAdded, refused, failed);
    return null;
  }

  // Logs a fetch of a subscription that failed; the reason, for the toast.
  String _fetchFailed(Object e) {
    final reason = errorText(e);
    commonPrint.log(
      'subscription fetch failed: $reason',
      logLevel: LogLevel.warning,
    );
    return reason;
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
    if (url == null || url.trim().isEmpty || !mounted) return;
    final resolved = appIngestRegistry.resolve(url.trim());
    Map<String, dynamic>? marker;
    var refused = const <String>[];
    String? failed;
    try {
      final normalized = (await _repo.ingest(resolved)).normalized;
      marker = subscriptionMarker(normalized);
      refused = normalized.refused;
    } catch (e) {
      failed = _fetchFailed(e);
    }
    final (:error, :done) = await _edit(
      (m) => m.updateSubscription(sub.name, url: resolved, xray: marker),
    );
    if (done && error == null && mounted) _showAdded(null, refused, failed);
    if (error != null && mounted) {
      showIskraToast(
        context,
        error,
        icon: IskraIcons.warning,
        tone: IskraTone.warn,
      );
    }
  }

  // Says a subscription was saved ([saved], when there is something to say)
  // or, over that, that it did not download ([failed]) or which of its lines
  // were refused and why.
  void _showAdded(String? saved, List<String> refused, String? failed) {
    final l10n = AppLocalizations.of(context);
    final message = failed != null
        ? l10n.edBSubscriptionNotFetched(failed)
        : refusalMessage(refused, l10n, nothingImported: false);
    if (message != null) {
      showIskraToast(
        context,
        message,
        icon: IskraIcons.warning,
        tone: IskraTone.warn,
      );
    } else if (saved != null) {
      showIskraToast(context, saved);
    }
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
