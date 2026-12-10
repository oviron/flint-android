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
