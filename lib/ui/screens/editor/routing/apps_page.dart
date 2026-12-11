import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/routing/app_route_sheet.dart';
import 'package:flint/ui/screens/editor/routing/routing_pieces.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flint/common/leave_app.dart';
import 'package:flint/ui/screens/editor/common/edit_feedback.dart';

enum _AppsMenu { system, reset }

// Which apps enter the tunnel (All / Selected / All except) and where each app
// goes. A route applies at once and can be undone from the toast.
class AppsRoutingPage extends ConsumerStatefulWidget {
  final int profileId;

  // What the search starts with.
  final String query;

  const AppsRoutingPage({super.key, required this.profileId, this.query = ''});

  @override
  ConsumerState<AppsRoutingPage> createState() => _AppsRoutingPageState();
}

class _AppsRoutingPageState extends ConsumerState<AppsRoutingPage>
    with WidgetsBindingObserver {
  late final _search = TextEditingController(text: widget.query);
  bool _showSystem = false;

  ProfileRouting get _routing =>
      ref.read(profileRoutingProvider(widget.profileId).notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _search.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the system settings the «hidden apps» card sends to.
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(installedAppsProvider);
    }
  }

  Future<void> _switchMode(RoutingModel m, TunnelMode mode) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showIskraDialog(
      context: context,
      title: l10n.routingModeSwitchTitle,
      text: switch (mode) {
        TunnelMode.all => l10n.routingSwitchBodyAll,
        TunnelMode.whitelist => l10n.routingSwitchBodyOnlySelected,
        TunnelMode.blacklist => l10n.routingSwitchBodyAllExcept,
      },
      confirmLabel: l10n.edASwitch,
    );
    if (!ok) return;
    if (!mounted) return;
    final undo = undoHost(context, widget.profileId);
    final (:done, :error) = await _routing.switchTunnelMode(mode);
    if (error != null) return undo.showError(error);
    undo.offer(
      l10n.edAModeSwitched(tunnelModeLabel(l10n, mode)),
      (routing) => routing.undoTunnelMode(done!),
    );
  }

  Future<void> _route(RoutingModel m, Package p) async {
    final l10n = AppLocalizations.of(context);
    final own = m.appAssignment(p.packageName);
    final picked = await showAppRouteSheet(
      context,
      model: m,
      app: p,
      labels: appLabels(ref, listen: false),
    );
    if (picked == null || !mounted) return;
    final dest = picked.dest;
    if (dest == shownAppRoute(m, own?.dest)) return;
    await applyWithUndo(
      context,
      widget.profileId,
      change: (m) => dest == null
          ? m.withoutAppRoute(p.packageName)
          : m.withAppRoute(p.packageName, dest),
      undo: (m) =>
          m.withoutAppRoute(p.packageName).withAppRoutesRestored([?own]),
      message: l10n.edAAppRouted(p.label, appRouteLabel(l10n, m, dest)),
    );
  }

  Future<void> _reset(RoutingModel m) async {
    final l10n = AppLocalizations.of(context);
    if (m.apps.isEmpty) return;
    final ok = await showIskraDialog(
      context: context,
      title: l10n.edAResetApps,
      text: l10n.edAResetAppsConfirm,
      icon: IskraIcons.reset,
      confirmLabel: l10n.edAResetApps,
      danger: true,
    );
    if (!ok || !mounted) return;
    final routes = m.apps;
    await applyWithUndo(
      context,
      widget.profileId,
      change: (m) => m.withoutAppRoutes(),
      undo: (m) => m.withAppRoutesRestored(routes),
      message: l10n.edAResetApps,
    );
  }

  Future<void> _normalize() async {
    final error = await _routing.apply((m) => m.withBothListsNormalized());
    if (error != null && mounted) {
      showEditError(context, widget.profileId, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final routing = ref.watch(profileRoutingProvider(widget.profileId));
    return IskraScaffold(
      appBar: IskraAppBar(
        title: l10n.edAApps,
        subtitle: profileLabel(ref, widget.profileId),
        actions: [
          IskraMenuButton<_AppsMenu>(
            tooltip: l10n.edAAppsMenu,
            items: [
              IskraMenuItem(
                value: _AppsMenu.system,
                label: l10n.edAShowSystem,
                selected: _showSystem,
              ),
              IskraMenuItem(
                value: _AppsMenu.reset,
                label: l10n.edAResetApps,
                icon: IskraIcons.reset,
                enabled:
                    (routing.value?.apps.isNotEmpty ?? false) &&
                    !routing.value!.degenerateBoth,
              ),
            ],
            onSelected: (v) => switch (v) {
              _AppsMenu.system => setState(() => _showSystem = !_showSystem),
              _AppsMenu.reset => _reset(routing.value!),
            },
          ),
        ],
      ),
      body: routingBody(context, routing, (m) => _body(l10n, m)),
    );
  }

  Widget _body(AppLocalizations l10n, RoutingModel m) {
    final installed = ref.watch(installedAppsProvider);
    final apps = installed.value?.apps ?? const <Package>[];
    final q = _search.text.trim().toLowerCase();
    bool matches(Package p) =>
        q.isEmpty ||
        p.label.toLowerCase().contains(q) ||
        p.packageName.toLowerCase().contains(q);
    final routes = {for (final a in m.apps) a.packageName: a.dest};
    final changed = <Package>[];
    final rest = <Package>[];
    for (final p in apps) {
      if (!matches(p)) continue;
      if (routes.containsKey(p.packageName)) {
        changed.add(p);
      } else if (_showSystem || !p.system) {
        rest.add(p);
      }
    }
    final locked = m.degenerateBoth;
    final head = <Widget>[
      if (locked)
        EventCard(
          kind: EventKind.warning,
          title: l10n.edABothTitle,
          text: l10n.edABothText,
          actions: [EventAction(label: l10n.edAFix, onPressed: _normalize)],
        ),
      IgnorePointer(
        ignoring: locked,
        child: IskraSegmented<TunnelMode>(
          segments: [
            IskraSegment(value: TunnelMode.all, label: l10n.edAModeAll),
            IskraSegment(
              value: TunnelMode.whitelist,
              label: l10n.edAModeSelected,
            ),
            IskraSegment(
              value: TunnelMode.blacklist,
              label: l10n.edAModeExcept,
            ),
          ],
          value: m.tunnelMode,
          onChanged: (mode) => _switchMode(m, mode),
        ),
      ),
      EditorHint(switch (m.tunnelMode) {
        TunnelMode.all => l10n.edAModeAllHint,
        TunnelMode.whitelist => l10n.edAModeSelectedHint,
        TunnelMode.blacklist => l10n.edAModeExceptHint,
      }),
      if (installed.value?.restricted ?? false)
        EventCard(
          kind: EventKind.info,
          title: l10n.edAAppsHiddenTitle,
          text: l10n.edAAppsHiddenText,
          actions: [
            EventAction(label: l10n.edAAllow, onPressed: openFlintSettings),
          ],
        ),
      IskraSearchField(
        hint: l10n.edASearchApps,
        controller: _search,
        onChanged: (_) => setState(() {}),
      ),
    ];
    Widget row(List<Package> section, int i) => _appRow(
      m,
      section[i],
      shownAppRoute(m, routes[section[i].packageName]),
      first: i == 0,
      last: i == section.length - 1,
    );
    // One flat lazy list: hundreds of apps stay cheap to scroll.
    final rows = <Widget Function()>[
      if (changed.isNotEmpty) ...[
        () => _section(l10n.edAChanged, changed.length),
        for (var i = 0; i < changed.length; i++) () => row(changed, i),
      ],
      () => _section(l10n.edAAllApps, null),
      if (rest.isEmpty && installed.hasValue)
        () => EmptyState(title: l10n.edANoApps),
      if (!installed.hasValue)
        () => const Padding(
          padding: EdgeInsets.all(IskraSpace.s6),
          child: Center(child: IskraSpinner()),
        ),
      for (var i = 0; i < rest.length; i++) () => row(rest, i),
    ];
    return CustomScrollView(
      slivers: [
        // Never scrolled out of the tree, so the search keeps its focus.
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            IskraSpace.pageX,
            4,
            IskraSpace.pageX,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: IskraSpace.s4,
              children: head,
            ),
          ),
        ),
        SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (_, i) => rows[i](),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: IskraSpace.s8)),
      ],
    );
  }

  Widget _section(String title, int? count) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: IskraSpace.pageX),
    child: SectionHeader(
      title,
      aside: count == null
          ? null
          // The header shifts its aside by a button's own padding.
          : Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                '$count',
                style: IskraType.caption.copyWith(color: context.iskra.text2),
              ),
            ),
    ),
  );

  Widget _appRow(
    RoutingModel m,
    Package p,
    Destination? dest, {
    required bool first,
    required bool last,
  }) {
    final locked = m.degenerateBoth;
    return CardSlice(
      first: first,
      last: last,
      child: IskraRow(
        // Some apps have no name but their package.
        title: p.label.contains(' ') ? p.label : breakAtDots(p.label),
        trailingBelow: true,
        leading: AppIcon(package: p),
        enabled: !locked,
        onTap: locked ? null : () => _route(m, p),
        trailing: IskraTrailing.widget(
          RoutePill(
            // Up to the rules looks like a scenario: rules of its own.
            kind: dest == null ? RouteKind.scenario : routeKindOf(dest),
            label: dest is ToVpn && dest is! ToGroup
                ? null
                : appRouteLabel(AppLocalizations.of(context), m, dest),
            onTap: locked ? null : () => _route(m, p),
          ),
        ),
      ),
    );
  }
}

// The app's own icon once the phone hands it over; its first letter on a
// plate until then, or when there is none.
class AppIcon extends StatelessWidget {
  final Package package;

  const AppIcon({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    final letter = package.label.isEmpty
        ? '?'
        : package.label.characters.first.toUpperCase();
    final plate = IskraIconPlate(glyph: letter);
    final icons = app;
    if (icons == null) return plate;
    return FutureBuilder<ImageProvider?>(
      future: icons.getPackageIcon(package.packageName),
      builder: (_, snap) => switch (snap.data) {
        final image? => SizedBox.square(
          dimension: 40,
          child: Image(image: image, gaplessPlayback: true),
        ),
        null => plate,
      },
    );
  }
}
