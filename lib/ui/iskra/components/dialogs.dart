import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';

/// Shows a confirm dialog (`.dialog`) and returns true on confirm.
/// [danger] colours the icon and the confirm button red.
Future<bool> showIskraDialog({
  required BuildContext context,
  required String title,
  String? text,
  IskraIcons? icon,
  required String confirmLabel,
  String? cancelLabel,
  bool danger = false,
  Widget? content,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => IskraDialog(
      title: title,
      text: text,
      icon: icon,
      danger: danger,
      content: content,
      actions: [
        Builder(
          builder: (ctx) => IskraButton.text(
            label: cancelLabel ?? AppLocalizations.of(ctx).actionCancel,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
        ),
        Builder(
          builder: (ctx) => danger
              ? IskraButton.danger(
                  label: confirmLabel,
                  onPressed: () => Navigator.of(ctx).pop(true),
                )
              : IskraButton.primary(
                  label: confirmLabel,
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// What to do with an unsaved form, from [showSaveChangesDialog].
enum SaveChoice { save, discard }

/// Asks "Save changes?" when someone leaves a form with edits.
/// Returns null when they stay on the form.
Future<SaveChoice?> showSaveChangesDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDialog<SaveChoice>(
    context: context,
    builder: (ctx) => IskraDialog(
      title: l10n.saveChangesTitle,
      actions: [
        IskraButton.text(
          label: l10n.actionDiscard,
          onPressed: () => Navigator.of(ctx).pop(SaveChoice.discard),
        ),
        IskraButton.primary(
          label: l10n.actionSave,
          onPressed: () => Navigator.of(ctx).pop(SaveChoice.save),
        ),
      ],
    ),
  );
}

/// The dialog frame: icon plate, title, text or content, actions at the end.
class IskraDialog extends StatelessWidget {
  final String title;
  final String? text;
  final IskraIcons? icon;
  final bool danger;
  final Widget? content;
  final List<Widget> actions;

  const IskraDialog({
    super.key,
    required this.title,
    this.text,
    this.icon,
    this.danger = false,
    this.content,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Dialog(
      // As wide as the screen lets it, up to 560 (Material's widest
      // dialog), so the actions can sit at the end of a full row. On a short
      // screen (a phone on its side) what is above them scrolls, and they
      // stay in sight.
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (icon != null) ...[
                        Container(
                          width: IskraSize.touch,
                          height: IskraSize.touch,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: danger ? t.dangerSoft : t.accentSoft,
                            borderRadius: IskraRadius.all(IskraRadius.m),
                          ),
                          child: IskraIcon(
                            icon!,
                            color: danger ? t.danger : t.accentText,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: IskraType.title.copyWith(color: t.text),
                        ),
                      ),
                      if (text != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          text!,
                          style: IskraType.bodyS.copyWith(color: t.text2),
                        ),
                      ],
                      if (content != null) ...[
                        const SizedBox(height: 12),
                        content!,
                      ],
                    ],
                  ),
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 20),
                Transform.translate(
                  offset: const Offset(8, 0),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
                    children: actions,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
