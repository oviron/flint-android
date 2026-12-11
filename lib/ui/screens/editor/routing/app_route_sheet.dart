import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/routing/apps_page.dart';
import 'package:flint/ui/screens/editor/routing/routing_pieces.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:material_ui/material_ui.dart';

// A picked route; null leaves the app to the rules.
typedef AppRoutePick = ({Destination? dest});

// The route an app has or, where only the selected apps use the VPN, the way
// the others go; null when it is up to the rules.
Destination? shownAppRoute(RoutingModel model, Destination? route) =>
    route ?? (model.tunnelMode == TunnelMode.whitelist ? toBypass : null);

// Where an app's traffic goes. Picking a route closes the sheet with it; the
// page applies it at once and offers to undo.
Future<AppRoutePick?> showAppRouteSheet(
  BuildContext context, {
  required RoutingModel model,
  required Package app,
  required Map<String, String> labels,
}) {
  final l10n = AppLocalizations.of(context);
  final route = shownAppRoute(
    model,
    model.appAssignment(app.packageName)?.dest,
  );
  return showIskraSheet<AppRoutePick>(
    context: context,
    title: app.label,
    crumb: l10n.edARouteSheetCrumb,
    leading: AppIcon(package: app),
    builder: (sheetContext) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (model.tunnelMode != TunnelMode.whitelist)
          IskraRow(
            title: l10n.edARouteByRules,
            subtitle: l10n.edARouteByRulesHint,
            leading: IskraRadio(selected: route == null),
            selected: route == null,
            onTap: () => Navigator.of(sheetContext).pop((dest: null)),
          ),
        DestinationOptions(
          options: [
            toVpn,
            // A group the profile itself sends the app to.
            if (route is ToGroup) route,
            toBypass,
            for (final s in model.scenarios) ToScenario(s.name),
            toBlock,
          ],
          selected: route,
          label: (d) => appRouteLabel(l10n, model, d),
          subtitle: (d) => routeHint(l10n, model, d, labels),
          onSelected: (d) => Navigator.of(sheetContext).pop((dest: d)),
        ),
        const SizedBox(height: IskraSpace.s3),
        EditorHint(l10n.edAAppliesAtOnce),
      ],
    ),
  );
}

// One line on what a route does: for a scenario, how many rules it has and
// which apps use it.
String routeHint(
  AppLocalizations l10n,
  RoutingModel model,
  Destination d,
  Map<String, String> labels,
) => switch (d) {
  ToGroup() => l10n.edARouteGroupHint,
  ToVpn() => l10n.edARouteVpnHint,
  ToBypass() =>
    model.tunnelMode == TunnelMode.all
        ? l10n.edARouteDirectlyHint(l10n.edAModeExcept)
        : l10n.edARouteDirectHint,
  ToBlock() => l10n.edARouteBlockHint,
  ToScenario(:final name) => () {
    final rules = l10n.edAScenarioRulesHint(model.rulesIn(name).length);
    final users = [for (final p in model.appsUsing(name)) appTitle(labels, p)];
    return users.isEmpty
        ? rules
        : '$rules, ${l10n.edAScenarioGoes(namesSummary(l10n, users))}';
  }(),
};

// Routes as radio rows; tapping one picks it.
class DestinationOptions extends StatelessWidget {
  final List<Destination> options;
  final Destination? selected;
  final String Function(Destination)? label;
  final String? Function(Destination)? subtitle;
  final ValueChanged<Destination> onSelected;

  const DestinationOptions({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.label,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final d in options)
          IskraRow(
            title: label?.call(d) ?? routeLabel(l10n, d),
            subtitle: subtitle?.call(d),
            leading: IskraRadio(selected: d == selected),
            selected: d == selected,
            onTap: () => onSelected(d),
          ),
      ],
    );
  }
}
