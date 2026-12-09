import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/screens/home/home_view.dart';
import 'package:flint/ui/screens/servers/servers_view.dart';
import 'package:flint/ui/screens/settings/settings_view.dart';
import 'package:material_ui/material_ui.dart';

/// The tabs of the bottom bar, in order: Home, Servers, Settings. Every other
/// page is pushed over them through `IskraRoutes`.
const homeTabs = [PageLabel.dashboard, PageLabel.proxies, PageLabel.tools];

/// What each tab shows. Home is built again when it comes back into view;
/// Servers and Settings keep their state.
List<NavigationItem> tabItems() => [
  NavigationItem(
    keep: false,
    icon: const Icon(Icons.space_dashboard),
    label: PageLabel.dashboard,
    builder: (_) => const HomeView(key: GlobalObjectKey(PageLabel.dashboard)),
  ),
  NavigationItem(
    icon: const Icon(Icons.article),
    label: PageLabel.proxies,
    builder: (_) => const ServersView(key: GlobalObjectKey(PageLabel.proxies)),
  ),
  NavigationItem(
    icon: const Icon(Icons.construction),
    label: PageLabel.tools,
    builder: (_) => const SettingsView(key: GlobalObjectKey(PageLabel.tools)),
  ),
];
