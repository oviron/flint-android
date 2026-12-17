import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';

// The box around the input is drawn by the component; the theme's filled,
// outlined field must not show through.
InputDecoration _bare(
  String? hint,
  TextStyle hintStyle, {
  bool collapsed = true,
}) => InputDecoration(
  hintText: hint,
  hintStyle: hintStyle,
  isCollapsed: collapsed,
  isDense: collapsed ? null : false,
  filled: false,
  contentPadding: EdgeInsets.zero,
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,
  disabledBorder: InputBorder.none,
  errorBorder: InputBorder.none,
  focusedErrorBorder: InputBorder.none,
);

/// The text field (`.field`): a 64 px box with the label inside, a helper
/// or error line below, and an optional trailing type chip.
class IskraTextField extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String label;
  final String? hint;

  /// Grey line under the box.
  final String? helper;

  /// Red line under the box; replaces [helper] and turns the border red.
  final String? error;

  /// A chip at the end showing a detected type ("Domain"); tap to change.
  final String? typeChip;
  final VoidCallback? onTypeChipTap;

  /// Any trailing widget, e.g. an eye button for secrets.
  final Widget? trailing;
  final bool mono;
  final bool obscure;
  final bool enabled;
  final bool autofocus;
  final int? maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const IskraTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.helper,
    this.error,
    this.typeChip,
    this.onTypeChipTap,
    this.trailing,
    this.mono = false,
    this.obscure = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<IskraTextField> createState() => _IskraTextFieldState();
}

class _IskraTextFieldState extends State<IskraTextField> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(IskraTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final hasError = widget.error != null;
    final focused = _focus.hasFocus;
    final borderColor = hasError
        ? t.danger
        : focused
        ? t.accent
        : t.line;
    final thick = hasError || focused;
    final inputStyle = (widget.mono ? IskraType.monoL : IskraType.lead)
        .copyWith(color: widget.enabled ? t.text : t.text3);
    final helper = widget.error ?? widget.helper;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: widget.enabled ? _focus.requestFocus : null,
          child: AnimatedContainer(
            duration: IskraMotion.fast,
            constraints: const BoxConstraints(minHeight: 64),
            padding: EdgeInsets.fromLTRB(
              thick ? 15 : 16,
              thick ? 9 : 10,
              thick ? 7 : 8,
              thick ? 9 : 10,
            ),
            decoration: BoxDecoration(
              color: widget.enabled ? t.surface : Colors.transparent,
              borderRadius: IskraRadius.all(IskraRadius.m),
              border: Border.all(color: borderColor, width: thick ? 2 : 1),
            ),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.label,
                          style: IskraType.label.copyWith(
                            letterSpacing: 0,
                            color: widget.enabled ? t.text2 : t.text3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        TextField(
                          controller: widget.controller,
                          focusNode: _focus,
                          enabled: widget.enabled,
                          autofocus: widget.autofocus,
                          obscureText: widget.obscure,
                          maxLines: widget.obscure ? 1 : widget.maxLines,
                          keyboardType: widget.keyboardType,
                          textInputAction: widget.textInputAction,
                          inputFormatters: widget.inputFormatters,
                          onChanged: widget.onChanged,
                          onSubmitted: widget.onSubmitted,
                          style: inputStyle,
                          cursorColor: t.accent,
                          decoration: _bare(
                            widget.hint,
                            inputStyle
                                .weight(FontWeight.w400)
                                .copyWith(color: t.text3),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // A long type shortens at a fixed width, not overflows; the
                // field keeps the rest of the row.
                if (widget.typeChip != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 168),
                    child: _TypeChip(
                      label: widget.typeChip!,
                      onTap: widget.onTypeChipTap,
                    ),
                  ),
                ?widget.trailing,
              ],
            ),
          ),
        ),
        if (helper != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                if (hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: IskraIcon(
                      IskraIcons.error,
                      size: 16,
                      color: t.danger,
                    ),
                  ),
                Expanded(
                  child: Text(
                    helper,
                    style: IskraType.caption.copyWith(
                      color: hasError ? t.danger : t.text2,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _TypeChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    // A 32 px chip with a 48 px touch area around it.
    return Semantics(
      container: true,
      button: onTap != null,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: IskraSize.touch,
            minWidth: IskraSize.touch,
          ),
          // The chip takes the same tap, so it would be read twice.
          child: ExcludeSemantics(
            child: Center(widthFactor: 1, child: _chip(t)),
          ),
        ),
      ),
    );
  }

  Widget _chip(IskraTokens t) {
    return Material(
      color: t.raised,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.fromLTRB(12, 0, 8, 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: IskraType.caption
                      .weight(FontWeight.w600)
                      .copyWith(color: t.text, height: 1.2),
                ),
              ),
              if (onTap != null)
                IskraIcon(IskraIcons.unfold, size: 16, color: t.text2),
            ],
          ),
        ),
      ),
    );
  }
}

/// The search field (`.search`): a 48 px pill with a clear button.
class IskraSearchField extends StatefulWidget {
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final FocusNode? focusNode;

  const IskraSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.focusNode,
  });

  @override
  State<IskraSearchField> createState() => _IskraSearchFieldState();
}

class _IskraSearchFieldState extends State<IskraSearchField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_rebuild);
    _focus.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(IskraSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _ownController)?.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_rebuild);
      _focus.addListener(_rebuild);
    }
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_rebuild);
    _focus.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final focused = _focus.hasFocus;
    final style = IskraType.body.copyWith(color: t.text);
    final border = focused ? 2.0 : 1.0;
    // The border is drawn over the field rather than around it, so the text
    // field, and what TalkBack can press, is the whole 48 px height; the
    // padding keeps the contents where a border around them would put them.
    return AnimatedContainer(
      duration: IskraMotion.fast,
      constraints: const BoxConstraints(minHeight: IskraSize.touch),
      padding: EdgeInsets.only(left: 16 + 1, right: border),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: IskraRadius.all(IskraRadius.pill),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: IskraRadius.all(IskraRadius.pill),
        border: Border.all(color: focused ? t.accent : t.line, width: border),
      ),
      child: Row(
        spacing: 10,
        children: [
          IskraIcon(IskraIcons.search, size: 20, color: t.text2),
          Expanded(
            // Its own node: alone on a page it would be read as all of it.
            child: Semantics(
              container: true,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                textInputAction: TextInputAction.search,
                style: style,
                cursorColor: t.accent,
                decoration: _bare(
                  widget.hint,
                  style.copyWith(color: t.text3),
                  collapsed: false,
                ),
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            Semantics(
              container: true,
              button: true,
              label: AppLocalizations.of(context).actionClear,
              onTap: _clear,
              excludeSemantics: true,
              child: InkResponse(
                onTap: _clear,
                radius: 22,
                child: SizedBox.square(
                  dimension: IskraSize.touch,
                  child: Center(
                    child: IskraIcon(
                      IskraIcons.close,
                      size: 20,
                      color: t.text2,
                    ),
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: 6),
        ],
      ),
    );
  }
}
