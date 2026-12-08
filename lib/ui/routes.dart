import 'package:flint/common/common.dart';
import 'package:flint/ui/screens/editor/a/apps_page.dart';
import 'package:flint/ui/screens/editor/a/editor_page.dart';
import 'package:flint/ui/screens/editor/a/rules_page.dart';
import 'package:flint/views/profiles/edit.dart';
import 'package:flint/views/profiles/overwrite.dart';
import 'package:flint/views/profiles/routing_constructor.dart';
import 'package:flutter/widgets.dart';

/// Destinations one screen opens in another group's part of the app.
abstract final class IskraRoutes {
  /// The profile editor: subscription, apps, rules, nodes, groups, more.
  static Future<void> openProfileEditor(BuildContext context, int profileId) =>
      BaseNavigator.push(context, ProfileEditorPage(profileId: profileId));

  /// Which apps enter the tunnel and where each one goes.
  static Future<void> openAppsRouting(BuildContext context, int profileId) =>
      BaseNavigator.push(context, AppsRoutingPage(profileId: profileId));

  /// The rules of a profile, with its scenarios and lists.
  static Future<void> openRulesEditor(BuildContext context, int profileId) =>
      BaseNavigator.push(context, RulesPage(profileId: profileId));

  /// Owned by group editorB.
  static Future<void> openNodes(BuildContext context, int profileId) =>
      BaseNavigator.push(context, RoutingProxiesView(profileId: profileId));

  /// Owned by group editorB.
  static Future<void> openGroups(BuildContext context, int profileId) =>
      BaseNavigator.push(context, RoutingGroupsView(profileId: profileId));

  /// Owned by group editorB.
  static Future<void> openEditorMore(BuildContext context, int profileId) =>
      BaseNavigator.push(context, ProfileMoreView(profileId: profileId));

  /// Owned by group editorB.
  static Future<void> openOverride(BuildContext context, int profileId) =>
      BaseNavigator.push(context, OverwriteView(profileId: profileId));

  /// A new list when [listId] is null, otherwise that list. Owned by group
  /// editorB.
  static Future<void> openListForm(
    BuildContext context,
    int profileId, {
    String? listId,
  }) => showRoutingListForm(context, profileId, listId: listId);
}
