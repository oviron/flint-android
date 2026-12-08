import 'package:flint/common/common.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/editor/b/editor_more_screen.dart';
import 'package:flint/ui/screens/editor/b/groups_screen.dart';
import 'package:flint/ui/screens/editor/b/list_form_screen.dart';
import 'package:flint/ui/screens/editor/b/nodes_screen.dart';
import 'package:flint/ui/screens/editor/b/override_screen.dart';
import 'package:flint/ui/screens/editor/b/yaml_screen.dart';
import 'package:flint/views/config/scripts.dart';
import 'package:flint/views/profiles/edit.dart';
import 'package:flint/widgets/widgets.dart';
import 'package:flint/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Every cross-screen destination of the redesign, one method each, so a
/// screen opens another group's page without importing it.
abstract final class IskraRoutes {
  /// The profile's nodes («Узлы»).
  static Future<void> openNodes(BuildContext context, int profileId) =>
      BaseNavigator.push(context, NodesScreen(profileId: profileId));

  /// The profile's groups.
  static Future<void> openGroups(BuildContext context, int profileId) =>
      BaseNavigator.push(context, GroupsScreen(profileId: profileId));

  /// «Дополнительно» of the profile editor: override, YAML, export, delete.
  static Future<void> openEditorMore(BuildContext context, int profileId) =>
      BaseNavigator.push(context, EditorMoreScreen(profileId: profileId));

  /// The form of list [listId], or of a new list when it is null.
  static Future<void> openListForm(
    BuildContext context,
    int profileId, {
    String? listId,
  }) => BaseNavigator.push(
    context,
    ListFormScreen(profileId: profileId, listId: listId),
  );

  /// The profile file as YAML, to view and edit.
  static Future<void> openProfileYaml(BuildContext context, int profileId) =>
      BaseNavigator.push(context, ProfileYamlScreen(profileId: profileId));

  /// The profile's override (standard rules or a script).
  static Future<void> openOverride(BuildContext context, int profileId) =>
      BaseNavigator.push(context, OverrideScreen(profileId: profileId));

  /// Owned by group editorA. [rule] (counted from 1 in the file's `rules:`)
  /// or [scenario] names what to bring into view.
  static Future<void> openRulesEditor(
    BuildContext context,
    int profileId, {
    int? rule,
    String? scenario,
  }) {
    final profile = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(profileProvider(profileId));
    if (profile == null) return Future.value();
    return showExtend(
      context,
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        body: EditProfileView(profile: profile, context: context),
        title: profile.realLabel,
      ),
    );
  }

  /// Owned by group settings.
  static Future<void> openScripts(BuildContext context) =>
      BaseNavigator.push(context, const ScriptsView());
}
