import 'package:flint/l10n/l10n.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/editor/routing/routing_pieces.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:flint/ui/screens/editor/routing/rule_list.dart';
import 'package:flint/ui/screens/editor/routing/rule_new_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flint/ui/screens/editor/common/edit_feedback.dart';
import 'package:flint/ui/screens/editor/common/text_sheet.dart';

enum _ScenarioMenu { rename, delete }

// One scenario: who uses it and its rules, in the same rows as «Rules».
// Order, routes and deletion apply at once with «Undo».
class ScenarioPage extends ConsumerStatefulWidget {
  final int profileId;
  final String name;

  const ScenarioPage({super.key, required this.profileId, required this.name});

  @override
  ConsumerState<ScenarioPage> createState() => _ScenarioPageState();
}

class _ScenarioPageState extends ConsumerState<ScenarioPage> {
  late String _name = widget.name;

  ProfileRouting get _routing =>
      ref.read(profileRoutingProvider(widget.profileId).notifier);

  Future<void> _rename() async {
    final l10n = AppLocalizations.of(context);
    final typed = (await showTextSheet(
      context,
      title: l10n.edARename,
      label: l10n.edAScenarioName,
      confirmLabel: l10n.actionSave,
      initial: _name,
    ))?.trim();
    if (typed == null || typed.isEmpty || typed == _name || !mounted) return;
    final from = _name;
    var renamed = from;
    final applied = _routing.apply((m) {
      final r = m.withScenarioRenamed(from, typed);
      renamed = r.name;
      return r.model;
    });
    // The screen already shows the new name.
    setState(() => _name = renamed);
    final error = await applied;
    if (!mounted) return;
    setState(() => _name = error == null ? renamed : from);
    if (error != null) showEditError(context, widget.profileId, error);
  }

  Future<void> _delete(RoutingModel m) async {
    final l10n = AppLocalizations.of(context);
    final apps = m.appsUsing(_name);
    final rules = m.rulesUsing(_name);
    if (apps.isNotEmpty || rules > 0) {
      final labels = appLabels(ref, listen: false);
      final who = [
        for (final p in apps) appTitle(labels, p),
        if (rules > 0) l10n.edARulesCount(rules),
      ];
      showIskraToast(
        context,
        l10n.edAScenarioInUse(namesSummary(l10n, who, max: 3)),
        icon: IskraIcons.warning,
        tone: IskraTone.warn,
      );
      return;
    }
    final ok = await showIskraDialog(
      context: context,
      title: l10n.edADeleteScenario,
      text: l10n.edADeleteScenarioText(_name),
      icon: IskraIcons.trash,
      confirmLabel: l10n.delete,
      danger: true,
    );
    if (!ok || !mounted) return;
    final error = await _routing.apply((m) => m.withoutScenario(_name));
    if (!mounted) return;
    if (error != null) {
      return showEditError(context, widget.profileId, error);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final routing = ref.watch(profileRoutingProvider(widget.profileId));
    final m = routing.value;
    return IskraScaffold(
      appBar: IskraAppBar(
        title: _name,
        subtitle: m == null
            ? null
            : l10n.edAScenarioSubtitle(m.rulesIn(_name).length),
        actions: [
          if (m != null)
            IskraMenuButton<_ScenarioMenu>(
              tooltip: l10n.edAScenarioMenu,
              items: [
                IskraMenuItem(
                  value: _ScenarioMenu.rename,
                  label: l10n.edARename,
                  icon: IskraIcons.edit,
                ),
                IskraMenuItem(
                  value: _ScenarioMenu.delete,
                  label: l10n.edADeleteScenario,
                  icon: IskraIcons.trash,
                  danger: true,
                ),
              ],
              onSelected: (v) => switch (v) {
                _ScenarioMenu.rename => _rename(),
                _ScenarioMenu.delete => _delete(m),
              },
            ),
        ],
      ),
      fab: m == null
          ? null
          : IskraFab(
              label: l10n.edANewRule,
              icon: IskraIcons.plus,
              onPressed: () => showNewRuleSheet(
                context,
                profileId: widget.profileId,
                scenario: _name,
              ),
            ),
      bottom: m == null
          ? null
          : FallbackDock(
              profileId: widget.profileId,
              model: m,
              scenario: _name,
            ),
      body: routingBody(
        context,
        routing,
        (m) => RuleList(
          profileId: widget.profileId,
          scenario: _name,
          model: m,
          header: _header(l10n, m),
        ),
      ),
    );
  }

  Widget _header(AppLocalizations l10n, RoutingModel m) {
    final labels = appLabels(ref);
    final users = [for (final p in m.appsUsing(_name)) appTitle(labels, p)];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        4,
        IskraSpace.pageX,
        IskraSpace.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: IskraSpace.s4,
        children: [
          IskraCardList(
            children: [
              IskraRow(
                icon: IskraIcons.apps,
                title: users.isEmpty
                    ? l10n.edANobodyUses
                    : l10n.edAUsedByTitle(users.join(', ')),
                subtitle: l10n.edAChangeInApps,
                trailing: const IskraTrailing.chevron(),
                onTap: () =>
                    IskraRoutes.openAppsRouting(context, widget.profileId),
              ),
            ],
          ),
          EditorHint(l10n.edARulesHint),
        ],
      ),
    );
  }
}
