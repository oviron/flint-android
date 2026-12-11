import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/yaml_refusal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// How every editor page, the routing and the profile ones alike, names the
// profile, tells why an edit was not kept and offers to undo one.

/// The profile's name for subtitles («Mobile.yaml»), or nothing once it is
/// gone.
String profileLabel(WidgetRef ref, int profileId) =>
    ref.watch(profileProvider(profileId))?.realLabel ?? '';

/// Tells why an edit of the profile was not kept, as every editor page
/// does: what only its YAML can change comes with a way there; a refusal of
/// the core ([byCore]) says it is one; any other reason, which the change
/// itself gave, is told as it is.
void showEditError(
  BuildContext context,
  int profileId,
  String error, {
  bool byCore = true,
}) {
  if (showYamlRefusal(context, profileId, error)) return;
  showIskraToast(
    context,
    byCore ? AppLocalizations.of(context).edBCoreRefused(error) : error,
    icon: byCore ? IskraIcons.error : IskraIcons.warning,
    tone: byCore ? IskraTone.danger : IskraTone.warn,
  );
}

/// [showEditError]'s text for an edit that was not written, for a form to
/// keep on screen.
String? editRefusalText(AppLocalizations l10n, ProfileEdit edit) {
  final error = edit.error;
  if (error == null) return null;
  return edit.byCore ? l10n.edBCoreRefused(error) : error;
}

/// Tells [message] with an Undo button that runs [undo], the one undo of
/// every edit (the profile edit repo's), and says why it took nothing back.
/// That shows on the app's navigator: the page may be gone by the time
/// someone taps Undo or the core answers. [onUndone] runs after an undo that
/// worked.
void offerUndo(
  BuildContext context,
  int profileId, {
  required String message,
  required Future<ProfileEdit> Function() undo,
  VoidCallback? onUndone,
}) {
  final host = Navigator.of(context).context;
  final l10n = AppLocalizations.of(context);
  showUndoSnackBar(
    context,
    message: message,
    onUndo: () async {
      final undone = await undo();
      if (undone.error == null && !undone.stale) return onUndone?.call();
      if (!host.mounted) return;
      showEditError(
        host,
        profileId,
        undone.error ?? l10n.edBUndoConflict,
        byCore: undone.byCore,
      );
    },
  );
}
