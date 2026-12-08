import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/a/app_route_sheet.dart';
import 'package:flint/ui/screens/editor/a/common.dart';
import 'package:flint/ui/screens/editor/a/labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

enum _AppsMenu { system, reset }

// Which apps enter the tunnel (Все / Выбранные / Кроме) and where each app
// goes. A route applies at once and can be undone from the toast.
class AppsRoutingPage extends ConsumerStatefulWidget {
  final int profileId;

  const AppsRoutingPage({super.key, required this.profileId});

  @override
  ConsumerState<AppsRoutingPage> createState() => _AppsRoutingPageState();
}

class _AppsRoutingPageState extends ConsumerState<AppsRoutingPage>
    with WidgetsBindingObserver {
  String _query = '';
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
    final error = await _routing.switchTunnelMode(mode);
    if (error != null && mounted) showRoutingError(context, error);
  }

  Future<void> _route(RoutingModel m, Package p) async {
    final l10n = AppLocalizations.of(context);
    final before = m.appRoute(p.packageName);
    final dest = await showAppRouteSheet(
      context,
      model: m,
      app: p,
      labels: appLabels(ref, listen: false),
    );
    if (dest == null || dest == before || !mounted) return;
    await applyWithUndo(
      context,
      _routing,
      change: (m) => m.withAppRoute(p.packageName, dest),
      undo: (m) => m.withAppRoute(p.packageName, before),
      message: l10n.edAAppRouted(p.label, routeLabel(l10n, dest)),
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
      _routing,
      change: (m) => m.withoutAppRoutes(),
      undo: (m) => m.copyWith(apps: routes),
      message: l10n.edAResetApps,
    );
  }

  Future<void> _normalize() async {
    final error = await _routing.apply((m) => m.withBothListsNormalized());
    if (error != null && mounted) showRoutingError(context, error);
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
                enabled: routing.value?.apps.isNotEmpty ?? false,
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
    final q = _query.trim().toLowerCase();
    bool matches(Package p) =>
        q.isEmpty ||
        p.label.toLowerCase().contains(q) ||
        p.packageName.toLowerCase().contains(q);
    final changed = [
      for (final p in apps)
        if (m.appAssignment(p.packageName) != null && matches(p)) p,
    ];
    final rest = [
      for (final p in apps)
        if (m.appAssignment(p.packageName) == null &&
            (_showSystem || !p.system) &&
            matches(p))
          p,
    ];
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
            EventAction(label: l10n.edAAllow, onPressed: openAppSettings),
          ],
        ),
      IskraSearchField(
        hint: l10n.edASearchApps,
        onChanged: (v) => setState(() => _query = v),
      ),
    ];
    // One flat lazy list: hundreds of apps stay cheap to scroll.
    final rows = <Widget Function()>[
      for (final w in head)
        () => Padding(
          padding: const EdgeInsets.fromLTRB(
            IskraSpace.pageX,
            0,
            IskraSpace.pageX,
            IskraSpace.s4,
          ),
          child: w,
        ),
      if (changed.isNotEmpty) ...[
        () => _section(l10n.edAChanged, changed.length),
        for (var i = 0; i < changed.length; i++)
          () => _appRow(m, changed[i], i == 0, i == changed.length - 1),
      ],
      () => _section(l10n.edAAllApps, null),
      if (rest.isEmpty && installed.hasValue)
        () => EmptyState(title: l10n.edANoApps),
      if (!installed.hasValue)
        () => const Padding(
          padding: EdgeInsets.all(IskraSpace.s6),
          child: Center(child: IskraSpinner()),
        ),
      for (var i = 0; i < rest.length; i++)
        () => _appRow(m, rest[i], i == 0, i == rest.length - 1),
    ];
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: IskraSpace.s8),
      itemCount: rows.length,
      itemBuilder: (_, i) => rows[i](),
    );
  }

  Widget _section(String title, int? count) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: IskraSpace.pageX),
    child: SectionHeader(
      title,
      aside: count == null
          ? null
          : Text(
              '$count',
              style: IskraType.caption.copyWith(color: context.iskra.text2),
            ),
    ),
  );

  Widget _appRow(RoutingModel m, Package p, bool first, bool last) {
    final dest = m.appRoute(p.packageName);
    final locked = m.degenerateBoth;
    return CardSlice(
      first: first,
      last: last,
      child: IskraRow(
        title: p.label,
        wrapTitle: false,
        leading: AppIcon(package: p),
        enabled: !locked,
        onTap: locked ? null : () => _route(m, p),
        trailing: IskraTrailing.widget(
          routePill(dest, onTap: locked ? null : () => _route(m, p)),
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
