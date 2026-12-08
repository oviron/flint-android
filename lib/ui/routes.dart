import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/settings/net_rules.dart';
import 'package:flint/views/connection/connections.dart';
import 'package:flint/views/logs.dart';
import 'package:flint/views/profiles/edit.dart';
import 'package:flint/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The tabs of Diagnostics.
enum DiagnosticsSegment { connections, history, dns, logs }

/// Destinations that cross from one part of the app into another. Each
/// screen opens the others through here, so the screen behind a destination
/// can change without touching its callers.
abstract final class IskraRoutes {
  /// The Settings tab.
  static void openSettings(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    appController.toPage(PageLabel.tools);
  }

  /// Settings › Правила по сети.
  static Future<void> openNetworkRules(BuildContext context) {
    return BaseNavigator.push<void>(context, const NetRulesView());
  }

  /// Owned by group diag. [segment] picks the tab Diagnostics opens on.
  static Future<void> openDiagnostics(
    BuildContext context, {
    DiagnosticsSegment segment = DiagnosticsSegment.connections,
  }) {
    return BaseNavigator.push<void>(
      context,
      segment == DiagnosticsSegment.logs
          ? const LogsView()
          : const ConnectionsView(),
    );
  }

  /// Owned by group servers.
  static void openServers(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    appController.toPage(PageLabel.proxies);
  }

  /// Owned by group editorA.
  static Future<void> openProfileEditor(BuildContext context, int profileId) {
    final profile = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(profileProvider(profileId));
    if (profile == null) return Future.value();
    return showExtend<void>(
      context,
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        body: EditProfileView(profile: profile, context: context),
        title: '${appLocalizations.edit} ${appLocalizations.profile}',
      ),
    );
  }

  /// Owned by group editorA.
  static Future<void> openAppsRouting(BuildContext context, int profileId) {
    return openProfileEditor(context, profileId);
  }

  /// Owned by group editorA.
  static Future<void> openRulesEditor(BuildContext context, int profileId) {
    return openProfileEditor(context, profileId);
  }
}
