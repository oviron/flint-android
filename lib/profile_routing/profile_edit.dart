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
/// only what the change touched ([patchProfile]): rules, tunnel apps and
/// everything else stay byte for byte. Null when [change] gives null.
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
  return patchProfile(
    yaml,
    before: model.sectionsToYaml(yaml),
    after: next.sectionsToYaml(base),
    renamed: renamed,
    renamedLists: renamedLists,
  );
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
