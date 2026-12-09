import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:re_editor/re_editor.dart';

import 'find_controller.dart';

/// Keeps the match a search stops at in view where the editor does not: while
/// the code has the focus, and when the keyboard comes up over it.
class MatchKeeper with WidgetsBindingObserver {
  final CodeFindController find;
  final CodeLineEditingController code;
  CodeFindOption? _shown;
  double _keyboard = 0;
  bool _disposed = false;

  MatchKeeper(this.find, this.code) {
    find.addListener(_onFind);
    WidgetsBinding.instance.addObserver(this);
    _keyboard = _keyboardNow;
  }

  // Before [find] is disposed of.
  void dispose() {
    _disposed = true;
    find.removeListener(_onFind);
    WidgetsBinding.instance.removeObserver(this);
  }

  double get _keyboardNow =>
      WidgetsBinding
          .instance
          .platformDispatcher
          .implicitView
          ?.viewInsets
          .bottom ??
      0;

  void _onFind() {
    final result = find.value?.result;
    if (result == null) {
      _shown = null;
    } else if (!result.dirty && result.option != _shown) {
      _shown = result.option;
      _show();
    }
  }

  @override
  void didChangeMetrics() {
    final keyboard = _keyboardNow;
    if (keyboard > _keyboard) _show();
    _keyboard = keyboard;
  }

  // Once the panel, the keyboard and the lines a fold hid are laid out.
  void _show() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        // The screen may have closed in the frame that asked.
        if (_disposed || find.value == null) return;
        final match = find.currentMatchSelection;
        if (match != null) code.makePositionCenterIfInvisible(match.start);
      })
      ..scheduleFrame();
  }
}

/// The search over the code: which match of how many, previous, next and
/// close; the text with «Aa» (case) and «.*» (regex).
class CodeFindPanel extends StatelessWidget implements PreferredSizeWidget {
  final IskraFindController controller;

  static const double height = 116;

  const CodeFindPanel({super.key, required this.controller});

  @override
  Size get preferredSize =>
      Size(double.infinity, controller.value == null ? 0 : height);

  @override
  Widget build(BuildContext context) {
    final value = controller.value;
    if (value == null) return const SizedBox.shrink();
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final result = value.result;
    // A big document waits for Enter, and its search takes a moment.
    final found = value.searching
        ? '…'
        : controller.awaitsSubmit
        ? ''
        : result == null
        ? l10n.none
        : '${result.index + 1}/${result.matches.length}'
              '${controller.capped ? '+' : ''}';
    return Container(
      height: height,
      // The line under it takes the last pixel.
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 7),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Column(
        spacing: 4,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  found,
                  style: IskraType.bodyS
                      .weight(FontWeight.w500)
                      .copyWith(color: t.text2),
                ),
              ),
              IskraIconButton(
                icon: IskraIcons.arrowUp,
                tooltip: l10n.codeFindPrevious,
                variant: IskraIconButtonVariant.muted,
                onPressed: result == null ? null : controller.previousMatch,
              ),
              IskraIconButton(
                icon: IskraIcons.arrowDown,
                tooltip: l10n.codeFindNext,
                variant: IskraIconButtonVariant.muted,
                onPressed: result == null ? null : controller.nextMatch,
              ),
              IskraIconButton(
                icon: IskraIcons.close,
                tooltip: l10n.actionClose,
                onPressed: controller.close,
              ),
            ],
          ),
          Row(
            spacing: 4,
            children: [
              Expanded(child: _field(t)),
              _Toggle(
                text: 'Aa',
                label: l10n.codeFindCase,
                on: value.option.caseSensitive,
                onTap: controller.toggleCaseSensitive,
              ),
              _Toggle(
                text: '.*',
                label: l10n.codeFindRegex,
                on: value.option.regex,
                onTap: controller.toggleRegex,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(IskraTokens t) {
    final style = IskraType.mono.copyWith(color: t.text);
    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller.findInputController,
        focusNode: controller.findInputFocusNode,
        maxLines: 1,
        style: style,
        cursorColor: t.accent,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: t.bg,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: IskraRadius.all(IskraRadius.pill),
            borderSide: BorderSide(color: t.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: IskraRadius.all(IskraRadius.pill),
            borderSide: BorderSide(color: t.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: IskraRadius.all(IskraRadius.pill),
            borderSide: BorderSide(color: t.accent, width: 2),
          ),
        ),
        // Enter searches a big document, then goes on to the next match;
        // the keyboard stays up.
        onSubmitted: (_) {
          controller.submit();
          controller.findInputFocusNode.requestFocus();
        },
      ),
    );
  }
}

/// «Aa» or «.*»: an option of the search, on or off.
class _Toggle extends StatelessWidget {
  final String text;
  final String label;
  final bool on;
  final VoidCallback onTap;

  const _Toggle({
    required this.text,
    required this.label,
    required this.on,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Semantics(
      container: true,
      button: true,
      toggled: on,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox.square(
          dimension: IskraSize.touch,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? t.accentSoft : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                text,
                style: IskraType.monoS.copyWith(
                  color: on ? t.accentText : t.text2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
