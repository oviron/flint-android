// Where one Iskra screen opens another. Each group implements its own
// destinations; until it lands, a destination opens the old page.

import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/pages/editor.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/ui/screens/home/add_sheet.dart';
import 'package:flint/ui/screens/home/profiles_sheet.dart';
import 'package:flint/views/config/network.dart';
import 'package:flint/views/dashboard/widgets/ip_quality_sheet.dart';
import 'package:flint/views/profiles/edit.dart';
import 'package:flint/views/setting/library_version.dart';
import 'package:flint/views/setting/network_rules.dart';
import 'package:flint/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract final class IskraRoutes {
  /// Owned by group 1.
  static Future<void> openProfiles(BuildContext context) =>
      showProfilesSheet(context);

  /// Owned by group 1.
  static Future<void> openAddProfile(BuildContext context) =>
      showAddProfileSheet(context);

  /// Owned by group 6.
  static void openDiagnostics(BuildContext context) =>
      appController.toPage(PageLabel.connections);

  /// The external IP and its quality. Owned by group 6: its Diagnostics
  /// check card replaces this destination.
  static Future<void> openIpCheck(BuildContext context, String ip) =>
      showIpQualitySheet(context, ip: ip);

  /// Owned by group 2.
  static void openServers(BuildContext context) =>
      appController.toPage(PageLabel.proxies);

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
