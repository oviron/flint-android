import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/home/home_view.dart';
import 'package:flint/ui/screens/servers/servers_view.dart';
import 'package:flint/ui/screens/settings/settings_view.dart';
import 'package:material_ui/material_ui.dart';

/// One tab of the bottom bar.
@immutable
class ShellTab {
  final PageLabel page;
  final IskraIcons icon;

  /// The bar names a tab by what it holds, in the current language.
  final String Function(AppLocalizations l10n) title;
  final WidgetBuilder builder;

  /// Whether the tab keeps its state while another one is shown.
  final bool keep;

  const ShellTab({
    required this.page,
    required this.icon,
    required this.title,
    required this.builder,
    this.keep = true,
  });
}

/// The tabs of the bottom bar, in order: Home, Servers, Settings. Every other
/// page is pushed over them through `IskraRoutes`. Home is built again when it
/// comes back into view; Servers and Settings keep their state.
const shellTabs = <ShellTab>[
  ShellTab(
    page: PageLabel.dashboard,
    icon: IskraIcons.power,
    title: _homeTitle,
    builder: _home,
    keep: false,
  ),
  ShellTab(
    page: PageLabel.proxies,
    icon: IskraIcons.server,
    title: _serversTitle,
    builder: _servers,
  ),
  ShellTab(
    page: PageLabel.tools,
    icon: IskraIcons.settings,
    title: _settingsTitle,
    builder: _settings,
  ),
];

String _homeTitle(AppLocalizations l10n) => l10n.tabHome;
String _serversTitle(AppLocalizations l10n) => l10n.tabServers;
String _settingsTitle(AppLocalizations l10n) => l10n.tabSettings;

Widget _home(BuildContext _) =>
    const HomeView(key: GlobalObjectKey(PageLabel.dashboard));
Widget _servers(BuildContext _) =>
    const ServersView(key: GlobalObjectKey(PageLabel.proxies));
Widget _settings(BuildContext _) =>
    const SettingsView(key: GlobalObjectKey(PageLabel.tools));
