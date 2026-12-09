import 'package:flint/common/common.dart';
import 'package:flint/state.dart';
import 'package:flint/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:re_editor/re_editor.dart';

const double _kDefaultFindPanelHeight = 52;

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

class FindPanel extends StatelessWidget implements PreferredSizeWidget {
  final CodeFindController controller;
  final bool readOnly;
  static const double height = _kDefaultFindPanelHeight * 2 + 8;

  const FindPanel({
    super.key,
    required this.controller,
    required this.readOnly,
  });

  @override
  Size get preferredSize =>
      Size(double.infinity, controller.value == null ? 0 : height);

  @override
  Widget build(BuildContext context) {
    if (controller.value == null) {
      return const SizedBox(width: 0, height: 0);
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 8),
      color: context.colorScheme.surface,
      alignment: Alignment.centerLeft,
      height: height,
      child: _buildFindInputView(context),
    );
  }

  Widget _buildFindInputView(BuildContext context) {
    final CodeFindValue value = controller.value!;
    final String result;
    if (value.result == null) {
      result = appLocalizations.none;
    } else {
      result = '${value.result!.index + 1}/${value.result!.matches.length}';
    }
    final bar = CommonMinIconButtonTheme(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(result, style: context.textTheme.bodyMedium),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 2,
              children: [
                _buildIconButton(
                  onPressed: value.result == null
                      ? null
                      : () {
                          controller.previousMatch();
                        },
                  icon: Icons.arrow_upward,
                ),
                _buildIconButton(
                  onPressed: value.result == null
                      ? null
                      : () {
                          controller.nextMatch();
                        },
                  icon: Icons.arrow_downward,
                ),
                const SizedBox(width: 2),
                IconButton.filledTonal(
                  onPressed: controller.close,
                  icon: const Icon(Icons.close, size: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        bar,
        const SizedBox(height: 4),
        _buildFindInput(context, value),
      ],
    );
  }

  Widget _buildFindInput(BuildContext context, CodeFindValue value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 8,
      children: [
        Flexible(
          child: _buildTextField(
            context: context,
            onSubmitted: () {
              if (value.result == null) {
                return;
              }
              controller.nextMatch();
              controller.findInputFocusNode.requestFocus();
            },
            controller: controller.findInputController,
            focusNode: controller.findInputFocusNode,
          ),
        ),
        _buildCheckText(
          context: context,
          text: 'Aa',
          isSelected: value.option.caseSensitive,
          onPressed: () {
            controller.toggleCaseSensitive();
          },
        ),
        _buildCheckText(
          context: context,
          text: '.*',
          isSelected: value.option.regex,
          onPressed: () {
            controller.toggleRegex();
          },
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required FocusNode focusNode,
    required VoidCallback onSubmitted,
  }) {
    return SizedBox(
      height: globalState.measure.bodyMediumHeight + 8 * 2,
      child: TextField(
        maxLines: 1,
        focusNode: focusNode,
        style: context.textTheme.bodyMedium,
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 12),
        ),
        onSubmitted: (_) {
          onSubmitted();
        },
        controller: controller,
      ),
    );
  }

  Widget _buildCheckText({
    required BuildContext context,
    required String text,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 28,
      height: 28,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: isSelected
            ? IconButton.filledTonal(
                onPressed: onPressed,
                padding: const EdgeInsets.all(2),
                icon: Text(text, style: context.textTheme.bodySmall),
              )
            : IconButton(
                onPressed: onPressed,
                padding: const EdgeInsets.all(2),
                icon: Text(text, style: context.textTheme.bodySmall),
              ),
      ),
    );
  }

  Widget _buildIconButton({required IconData icon, VoidCallback? onPressed}) {
    return IconButton(onPressed: onPressed, icon: Icon(icon, size: 16));
  }
}
