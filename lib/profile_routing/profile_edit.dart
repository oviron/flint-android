import 'package:flint/profile_routing/profile_patch.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_model.dart';

/// Why a change was not written, from the profile as it is at write time
/// (a name taken meanwhile, the last node): thrown by an edit's change.
class EditRefused implements Exception {
  final String message;

  const EditRefused(this.message);
}

/// What an edit of the profile file did: [error] when nothing was written,
/// otherwise the file [before] and [after] it.
class ProfileEdit {
  final String? error;

  /// The core refused [error]; otherwise the change itself did.
  final bool byCore;
  final String before;
  final String after;

  const ProfileEdit({
    this.error,
    this.byCore = false,
    required this.before,
    required this.after,
  });

  bool get written => error == null && before != after;
}

/// Edits one profile file as one step: reads it, passes it to a change and
/// writes what comes back.
abstract interface class ProfileFileEditor {
  /// Reads the file, passes it to [change] and writes what comes back
  /// (null or the same text: nothing to write). [change] may throw
  /// [EditRefused].
  Future<ProfileEdit> edit(int profileId, String? Function(String yaml) change);
}

/// [yaml] with [change] made to its routing model, written as a patch of
/// only what the change touched: the servers, groups and lists that changed
/// ([patchProfile]), then the rules, scenarios and tunnel apps
/// ([patchRouting]). Everything else stays byte for byte. Every edit of a
/// profile is written this way. Null when [change] gives null.
///
/// [renamed] names the nodes or groups the change renamed and
/// [renamedLists] the lists, so the rule lines that name them follow; a
/// renamed list keeps its provider settings (headers, path, interval) under
/// the new key.
String? patchModel(
  String yaml,
  RoutingModel? Function(RoutingModel model) change, {
  Map<String, String> renamed = const {},
  Map<String, String> renamedLists = const {},
}) {
  final model = RoutingModel.fromYaml(yaml);
  final next = change(model);
  if (next == null) return null;
  var base = yaml;
  if (renamedLists.isNotEmpty) {
    final doc = ProfileRulesDocument(yaml);
    base = doc.withRuleProviders({
      for (final e in doc.ruleProviders.entries)
        renamedLists[e.key] ?? e.key: e.value,
    });
  }
  final named = patchProfile(
    yaml,
    before: model.sectionsToYaml(yaml),
    after: next.sectionsToYaml(base),
    renamed: renamed,
    renamedLists: renamedLists,
  );
  // The rule lines follow a rename by themselves, and the model's rules
  // still name what was renamed.
  if (renamed.isNotEmpty || renamedLists.isNotEmpty) return named;
  return patchRouting(named, was: model, now: next);
}

/// [ProfileFileEditor.edit] over the routing model of the profile, written
/// as [patchModel]. [check] sees the file first and may throw
/// [EditRefused].
Future<ProfileEdit> editModel(
  ProfileFileEditor editor,
  int profileId,
  RoutingModel? Function(RoutingModel model) change, {
  void Function(String yaml)? check,
  Map<String, String> renamed = const {},
  Map<String, String> renamedLists = const {},
}) => editor.edit(profileId, (yaml) {
  check?.call(yaml);
  return patchModel(yaml, change, renamed: renamed, renamedLists: renamedLists);
});
