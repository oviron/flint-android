import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/yaml_refusal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// What the editor's pages share, the routing and the profile ones alike.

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

/// Asks for one line of text, or more with [maxLines], in a sheet with one
/// button, [confirmLabel] or «Готово»; returns the text as typed, or null
/// when the sheet was closed.
Future<String?> showTextSheet(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
  String? hint,
  String? helper,
  String? confirmLabel,
  bool mono = false,
  bool secret = false,
  int? maxLines = 1,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
}) {
  return showIskraSheet<String>(
    context: context,
    title: title,
    builder: (_) => _TextSheetBody(
      label: label,
      initial: initial,
      hint: hint,
      helper: helper,
      confirmLabel: confirmLabel,
      mono: mono,
      secret: secret,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
    ),
  );
}

class _TextSheetBody extends StatefulWidget {
  final String label;
  final String initial;
  final String? hint;
  final String? helper;
  final String? confirmLabel;
  final bool mono;

  /// Hidden until the eye is tapped.
  final bool secret;
  final int? maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _TextSheetBody({
    required this.label,
    required this.initial,
    this.hint,
    this.helper,
    this.confirmLabel,
    required this.mono,
    required this.secret,
    required this.maxLines,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  State<_TextSheetBody> createState() => _TextSheetBodyState();
}

class _TextSheetBodyState extends State<_TextSheetBody> {
  late final _controller = TextEditingController(text: widget.initial);
  bool _shown = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: IskraSpace.s4,
      children: [
        IskraTextField(
          label: widget.label,
          controller: _controller,
          hint: widget.hint,
          helper: widget.helper,
          mono: widget.mono,
          obscure: widget.secret && !_shown,
          trailing: widget.secret
              ? IskraIconButton(
                  icon: _shown ? IskraIcons.eyeOff : IskraIcons.eye,
                  tooltip: _shown
                      ? l10n.edBHideField(widget.label)
                      : l10n.edBShowField(widget.label),
                  variant: IskraIconButtonVariant.muted,
                  onPressed: () => setState(() => _shown = !_shown),
                )
              : null,
          maxLines: widget.maxLines,
          autofocus: true,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          textInputAction: widget.maxLines == 1 ? TextInputAction.done : null,
          onSubmitted: widget.maxLines == 1 ? (_) => _done() : null,
        ),
        IskraButton.primary(
          label: widget.confirmLabel ?? l10n.actionDone,
          expand: true,
          onPressed: _done,
        ),
      ],
    );
  }
}
