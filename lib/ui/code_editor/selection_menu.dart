import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:re_editor/re_editor.dart';

typedef _Action = ({String label, VoidCallback run});

/// Copy, paste, cut and select all over a selection in the code; a read-only
/// editor has no paste or cut.
class CodeSelectionMenu implements SelectionToolbarController {
  final bool readOnly;
  OverlayEntry? _entry;
  bool _firstBuild = true;

  CodeSelectionMenu({required this.readOnly});

  void _remove() {
    _entry?.remove();
    _entry = null;
    _firstBuild = true;
  }

  @override
  void hide(BuildContext context) => _remove();

  @override
  void show({
    required BuildContext context,
    required CodeLineEditingController controller,
    required TextSelectionToolbarAnchors anchors,
    Rect? renderRect,
    required LayerLink layerLink,
    required ValueNotifier<bool> visibility,
  }) {
    _remove();
    final l10n = AppLocalizations.of(context);
    _entry = OverlayEntry(
      builder: (_) => CodeEditorTapRegion(
        child: ValueListenableBuilder(
          valueListenable: controller,
          builder: (_, _, _) {
            final selected = controller.selectedText.isNotEmpty;
            final actions = <_Action>[
              if (selected) (label: l10n.copy, run: controller.copy),
              if (!readOnly) (label: l10n.paste, run: controller.paste),
              if (selected && !readOnly) (label: l10n.cut, run: controller.cut),
              if (selected && !controller.isAllSelected)
                (label: l10n.selectAll, run: controller.selectAll),
            ];
            // It stays while a selection is made, and goes with it.
            if (_firstBuild) {
              _firstBuild = false;
            } else if (!selected) {
              _remove();
            }
            if (actions.isEmpty) {
              _remove();
              return const SizedBox();
            }
            return TextSelectionToolbar(
              anchorAbove: anchors.primaryAnchor,
              anchorBelow: anchors.secondaryAnchor ?? Offset.zero,
              children: [
                for (final (i, action) in actions.indexed)
                  TextSelectionToolbarTextButton(
                    padding: TextSelectionToolbarTextButton.getPadding(
                      i,
                      actions.length,
                    ),
                    alignment: AlignmentDirectional.centerStart,
                    onPressed: () {
                      action.run();
                      _remove();
                    },
                    child: Text(action.label),
                  ),
              ],
            );
          },
        ),
      ),
    );
    Overlay.of(context).insert(_entry!);
  }
}
