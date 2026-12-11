/// How an edit of a profile travels, from a screen to the file and back.
///
/// 1. A screen of the editor (rules, apps, scenarios, nodes, groups,
///    lists, the YAML) or Diagnostics makes a change: a function of the
///    routing model ([RoutingModel], read by `routing_model_read.dart`),
///    or of the file's text for an edit that must leave the rest as
///    written.
/// 2. The profile edit repo (`ProfileEditRepo` in
///    `lib/providers/profile_editor.dart`) reads the file and makes the
///    change in one turn of the app's profile lane, so it is made to the
///    profile as it is then. The routing pages go through `ProfileRouting`,
///    which shows the change at once; the profile pages through
///    [editModel] and `writeUndoable`.
/// 3. A model change is written as a patch ([patchModel]): the servers,
///    groups and lists it changed (`patchProfile` in `profile_patch.dart`),
///    then the rule lines, scenarios and tunnel apps it changed
///    ([patchRouting]), each placed by its tier (`routing_model_tiers.dart`).
///    Everything else stays byte for byte.
/// 4. The new text is written once the core accepts it
///    (`ProfileWriteController.writeProfileText`, then `saveProfileText`
///    and `writeProfileFile` in `lib/services/profile_write.dart`): the
///    config built from it is checked, the running core has its say, and
///    a refusal puts the file and the servers back.
/// 5. The repo answers with a [ProfileEdit]: the file on both sides, or why
///    nothing was written. Its undo (`undoneFile` in `routing_undo.dart`)
///    gives the file back byte for byte while nothing changed it since.
///
/// The Override rules (`override_order.dart`) are stored in the database,
/// not the file, and go through the same repo's `changeOverride`.
library;

import 'package:flint/profile_routing/routing_model.dart';

/// Why a change was not written, from the profile as it is at write time
/// (a name taken meanwhile, the last node): thrown by an edit's change.
class EditRefused implements Exception {
  final String message;

  const EditRefused(this.message);
}

/// What an edit of the profile file did: [error] when nothing was written,
/// otherwise the file [before] and [after] it. An undo answers the same way.
class ProfileEdit {
  final String? error;

  /// The core refused [error]; otherwise the change itself did.
  final bool byCore;
  final String before;
  final String after;

  /// An undo found the file changed since and had no change to make again
  /// on it, so it took nothing back.
  final bool stale;

  const ProfileEdit({
    this.error,
    this.byCore = false,
    required this.before,
    required this.after,
    this.stale = false,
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
