import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/pages/editor.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/diag/diag_logic.dart';
import 'package:flint/ui/screens/diag/diagnostics_view.dart';
import 'package:flint/ui/screens/home/add_sheet.dart';
import 'package:flint/ui/screens/home/profiles_sheet.dart';
import 'package:flint/views/config/network.dart';
import 'package:flint/views/profiles/edit.dart';
import 'package:flint/views/setting/library_version.dart';
import 'package:flint/views/setting/logging.dart';
import 'package:flint/views/setting/network_rules.dart';
import 'package:flint/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The destinations one screen opens in another group's part of the app.
abstract final class IskraRoutes {
  /// The profiles sheet over Home.
  static Future<void> openProfiles(BuildContext context) =>
      showProfilesSheet(context);

  /// The sheet that adds a profile: clipboard, QR, file, link or empty.
  static Future<void> openAddProfile(BuildContext context) =>
      showAddProfileSheet(context);

  /// The Servers tab, with whatever sheet or page was over it closed.
  static void openServers(BuildContext context) {
    final container = ProviderScope.containerOf(context, listen: false);
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    container.read(currentPageLabelProvider.notifier).value = PageLabel.proxies;
  }

  /// Diagnostics: the check, connections, history, DNS and logs.
  static Future<void> openDiagnostics(
    BuildContext context, {
    DiagSegment segment = DiagSegment.connections,
  }) => BaseNavigator.push<void>(
    context,
    DiagnosticsView(initialSegment: segment),
  );

  /// Owned by group 5.
  static Future<void> openNetworkRules(BuildContext context) =>
      BaseNavigator.push<void>(context, const NetworkRulesView());

  /// Owned by group 5.
  static Future<void> openWorkMode(BuildContext context) =>
      BaseNavigator.push<void>(
        context,
        BaseScaffold(
          title: appLocalizations.vpnSettings,
          body: const NetworkListView(),
        ),
      );

  /// Owned by group 5.
  static Future<void> openCoreVersion(BuildContext context) =>
      BaseNavigator.push<void>(context, const LibraryVersionView());

  /// Owned by group 5.
  static Future<void> openLogging(BuildContext context) =>
      BaseNavigator.push<void>(context, const LoggingView());

  /// Owned by group 3.
  static Future<void> openProfileEditor(BuildContext context, int profileId) {
    final profile = _profile(context, profileId);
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

  /// Owned by group 3. [app], a package name, is the app to bring into view.
  static Future<void> openAppsRouting(
    BuildContext context,
    int profileId, {
    String? app,
  }) {
    final profile = _profile(context, profileId);
    if (profile == null) return Future.value();
    return showExtend<void>(
      context,
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: profile.realLabel,
        body: EditProfileView(profile: profile, context: context),
      ),
    );
  }

  /// Owned by group 4.
  static Future<void> openProfileYaml(
    BuildContext context,
    int profileId,
  ) async {
    final profile = _profile(context, profileId);
    if (profile == null) return;
    final config = await appController.getProfileWithId(profile.id);
    final content = await encodeYamlTask(config);
    if (!context.mounted) return;
    unawaited(
      BaseNavigator.push<String>(
        context,
        EditorPage(title: profile.realLabel, content: content),
      ),
    );
  }

  static Profile? _profile(BuildContext context, int profileId) =>
      ProviderScope.containerOf(
        context,
        listen: false,
      ).read(profilesProvider).getProfile(profileId);
}
