import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/pages/editor.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/services/rule_place.dart';
import 'package:flint/ui/screens/diag/diag_logic.dart';
import 'package:flint/ui/screens/diag/diagnostics_view.dart';
import 'package:flint/ui/screens/editor/a/apps_page.dart';
import 'package:flint/ui/screens/editor/a/editor_page.dart';
import 'package:flint/ui/screens/editor/a/rules_page.dart';
import 'package:flint/ui/screens/home/add_sheet.dart';
import 'package:flint/ui/screens/home/profiles_sheet.dart';
import 'package:flint/ui/screens/settings/core_version.dart';
import 'package:flint/ui/screens/settings/logging.dart';
import 'package:flint/ui/screens/settings/net_rules.dart';
import 'package:flint/ui/screens/settings/scripts.dart';
import 'package:flint/ui/screens/settings/work_mode.dart';
import 'package:flint/views/profiles/edit.dart';
import 'package:flint/views/profiles/overwrite.dart';
import 'package:flint/views/profiles/routing_constructor.dart';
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

  /// The Settings tab.
  static void openSettings(BuildContext context) {
    final container = ProviderScope.containerOf(context, listen: false);
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    container.read(currentPageLabelProvider.notifier).value = PageLabel.tools;
  }

  /// Settings › Правила по сети.
  static Future<void> openNetworkRules(BuildContext context) =>
      BaseNavigator.push<void>(context, const NetRulesView());

  /// Settings › Режим работы.
  static Future<void> openWorkMode(BuildContext context) =>
      BaseNavigator.push<void>(context, const WorkModeView());

  /// Settings › Ядро › Версия ядра.
  static Future<void> openCoreVersion(BuildContext context) =>
      BaseNavigator.push<void>(context, const CoreVersionView());

  /// Settings › Логирование.
  static Future<void> openLogging(BuildContext context) =>
      BaseNavigator.push<void>(context, const LoggingView());

  /// Settings › Скрипты.
  static Future<void> openScripts(BuildContext context) =>
      BaseNavigator.push<void>(context, const ScriptsSettingsView());

  /// The profile editor: subscription, apps, rules, nodes, groups, more.
  static Future<void> openProfileEditor(BuildContext context, int profileId) =>
      BaseNavigator.push(context, ProfileEditorPage(profileId: profileId));

  /// Which apps enter the tunnel and where each one goes. [app], a package
  /// name, is the app to bring into view.
  static Future<void> openAppsRouting(
    BuildContext context,
    int profileId, {
    String? app,
  }) => BaseNavigator.push(
    context,
    AppsRoutingPage(profileId: profileId, query: app ?? ''),
  );

  /// The rules of a profile, with its scenarios and lists. [rule] (counted
  /// from 1 in the file's `rules:`) or [scenario] names what to bring into
  /// view; a rule that is an app's route opens the apps instead.
  static Future<void> openRulesEditor(
    BuildContext context,
    int profileId, {
    int? rule,
    String? scenario,
  }) async {
    RulePlace? place;
    if (rule != null) {
      place = await ProviderScope.containerOf(
        context,
        listen: false,
      ).read(profileEditorIoProvider).rulePlace(profileId, rule);
      if (!context.mounted) return;
    }
    await BaseNavigator.push(context, switch (place) {
      AppPlace(:final packageName) => AppsRoutingPage(
        profileId: profileId,
        query: packageName,
      ),
      _ => RulesPage(
        profileId: profileId,
        initial: scenario == null ? RulesSegment.rules : RulesSegment.scenarios,
        focus: place,
        focusScenario: scenario,
      ),
    });
  }

  /// Owned by group 4.
  static Future<void> openNodes(BuildContext context, int profileId) =>
      BaseNavigator.push(context, RoutingProxiesView(profileId: profileId));

  /// Owned by group 4.
  static Future<void> openGroups(BuildContext context, int profileId) =>
      BaseNavigator.push(context, RoutingGroupsView(profileId: profileId));

  /// Owned by group 4.
  static Future<void> openEditorMore(BuildContext context, int profileId) =>
      BaseNavigator.push(context, ProfileMoreView(profileId: profileId));

  /// Owned by group 4.
  static Future<void> openOverride(BuildContext context, int profileId) =>
      BaseNavigator.push(context, OverwriteView(profileId: profileId));

  /// A new list when [listId] is null, otherwise that list. Owned by group 4.
  static Future<void> openListForm(
    BuildContext context,
    int profileId, {
    String? listId,
  }) => showRoutingListForm(context, profileId, listId: listId);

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
