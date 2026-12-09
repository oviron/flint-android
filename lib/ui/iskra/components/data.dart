import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';
import 'surfaces.dart';

/// One tile of [StatTiles].
@immutable
class StatTile {
  final String value;

  /// Small unit after the value («MB»).
  final String? unit;
  final String label;
  final IskraIcons? icon;

  /// Draws the value in the accent colour.
  final bool accent;

  const StatTile({
    required this.value,
    this.unit,
    required this.label,
    this.icon,
    this.accent = false,
  });
}

/// A two-column grid of figures (`.tiles`).
class StatTiles extends StatelessWidget {
  final List<StatTile> tiles;

  const StatTiles({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Expanded(child: _Tile(tiles[i])),
              Expanded(
                child: i + 1 < tiles.length
                    ? _Tile(tiles[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(spacing: 12, children: rows);
  }
}

class _Tile extends StatelessWidget {
  final StatTile tile;

  const _Tile(this.tile);

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Semantics(
      container: true,
      label: '${tile.label}: ${tile.value} ${tile.unit ?? ''}'.trim(),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: IskraRadius.all(IskraRadius.l),
          border: Border.all(color: t.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: tile.value),
                    if (tile.unit != null)
                      TextSpan(
                        text: ' ${tile.unit}',
                        style: IskraType.body.copyWith(color: t.text2),
                      ),
                  ],
                ),
                maxLines: 1,
                style: IskraType.titleL.copyWith(
                  color: tile.accent ? t.accentText : t.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              spacing: 6,
              children: [
                if (tile.icon != null)
                  IskraIcon(tile.icon!, size: 16, color: t.text2),
                Expanded(
                  child: Text(
                    tile.label,
                    style: IskraType.caption.copyWith(color: t.text2),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One pair of a [KeyValueList]; [child] replaces the text value (a route
/// pill, for example).
@immutable
class KeyValue {
  final String label;
  final String? value;
  final Widget? child;
  final bool mono;

  const KeyValue(this.label, this.value, {this.mono = false}) : child = null;

  const KeyValue.widget(this.label, Widget this.child)
    : value = null,
      mono = false;
}

/// Facts as label → value lines in a card (`.kv`).
class KeyValueList extends StatelessWidget {
  final List<KeyValue> items;

  const KeyValueList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return IskraCardList(
      children: [
        for (final item in items)
          Semantics(
            container: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 12,
                  children: [
                    Text(
                      item.label,
                      style: IskraType.bodyS.copyWith(color: t.text2),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child:
                            item.child ??
                            SelectableText(
                              item.value ?? '—',
                              textAlign: TextAlign.right,
                              style: item.mono
                                  ? IskraType.mono.copyWith(color: t.text)
                                  : IskraType.body
                                        .weight(FontWeight.w500)
                                        .copyWith(color: t.text),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Monospace, selectable code (`.code`) with line numbers; [yaml] colours
/// keys, strings, numbers, booleans and comments. [copyButton] adds a
/// button that copies the whole text.
class CodeBlock extends StatelessWidget {
  final String code;
  final bool lineNumbers;
  final bool yaml;
  final bool copyButton;

  const CodeBlock(
    this.code, {
    super.key,
    this.lineNumbers = true,
    this.yaml = false,
    this.copyButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final lines = code.split('\n');
    final style = IskraType.monoS.copyWith(color: t.text);
    final numberWidth = lineNumbers ? 12.0 + 8.0 * '${lines.length}'.length : 0;
    final text = SelectableText.rich(
      TextSpan(
        children: [
          for (var i = 0; i < lines.length; i++) ...[
            ...(yaml ? _yamlSpans(lines[i], t) : [TextSpan(text: lines[i])]),
            if (i < lines.length - 1) const TextSpan(text: '\n'),
          ],
        ],
      ),
      style: style,
    );
    final numbers = lineNumbers
        ? ExcludeSemantics(
            child: SizedBox(
              width: numberWidth.toDouble(),
              child: Text(
                [for (var i = 1; i <= lines.length; i++) '$i'].join('\n'),
                textAlign: TextAlign.right,
                style: style.copyWith(color: t.text3),
              ),
            ),
          )
        : null;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: IskraRadius.all(IskraRadius.s),
        border: Border.all(color: t.line),
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              lineNumbers ? 0 : 12,
              12,
              copyButton ? 48 : 12,
              12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                ?numbers,
                Expanded(child: text),
              ],
            ),
          ),
          if (copyButton)
            Positioned(
              top: 0,
              right: 0,
              child: IskraIconButton(
                icon: IskraIcons.copy,
                tooltip: AppLocalizations.of(context).copy,
                variant: IskraIconButtonVariant.muted,
                onPressed: () => Clipboard.setData(ClipboardData(text: code)),
              ),
            ),
        ],
      ),
    );
  }

  static final _yamlKey = RegExp(r'^(\s*-?\s*)([^\s:#][^:#]*?)(:)(\s|$)');

  static List<TextSpan> _yamlSpans(String line, IskraTokens t) {
    final hash = line.indexOf(' #');
    final trimmed = line.trimLeft();
    if (trimmed.startsWith('#')) {
      return [
        TextSpan(
          text: line,
          style: TextStyle(color: t.text3, fontStyle: FontStyle.italic),
        ),
      ];
    }
    final body = hash >= 0 ? line.substring(0, hash) : line;
    final comment = hash >= 0 ? line.substring(hash) : null;
    final spans = <TextSpan>[];
    var rest = body;
    final m = _yamlKey.firstMatch(body);
    if (m != null) {
      spans
        ..add(TextSpan(text: m.group(1)))
        ..add(
          TextSpan(
            text: m.group(2),
            style: TextStyle(color: t.tokKey),
          ),
        )
        ..add(
          TextSpan(
            text: m.group(3),
            style: TextStyle(color: t.tokPunct),
          ),
        );
      rest = body.substring(m.group(1)!.length + m.group(2)!.length + 1);
    }
    spans.add(_valueSpan(rest, t));
    if (comment != null) {
      spans.add(
        TextSpan(
          text: comment,
          style: TextStyle(color: t.text3, fontStyle: FontStyle.italic),
        ),
      );
    }
    return spans;
  }

  static TextSpan _valueSpan(String value, IskraTokens t) {
    final v = value.trim();
    if (v.isEmpty) return TextSpan(text: value);
    final Color? color;
    if (RegExp(r'''^(["']).*\1$''').hasMatch(v)) {
      color = t.tokStr;
    } else if (RegExp(r'^-?\d+(\.\d+)?$').hasMatch(v)) {
      color = t.tokNum;
    } else if (const {'true', 'false', 'null', '~'}.contains(v)) {
      color = t.tokBool;
    } else if (RegExp(r'^[\[\]{},-]+$').hasMatch(v)) {
      color = t.tokPunct;
    } else {
      color = t.tokStr;
    }
    return TextSpan(
      text: value,
      style: TextStyle(color: color),
    );
  }
}

/// The result of one check in a [CheckListCard].
enum CheckState { ok, fail, warn, pending }

/// One line of a [CheckListCard].
@immutable
class CheckItem {
  final String title;
  final String? value;
  final CheckState state;

  /// Opens details; adds a chevron.
  final VoidCallback? onTap;

  /// Drawn instead of the spinner of a [CheckState.pending] line, for a
  /// check that waits (`.check-item--wait`) rather than runs.
  final IskraIcons? icon;

  const CheckItem({
    required this.title,
    this.value,
    required this.state,
    this.onTap,
    this.icon,
  });
}

/// A card of checks (`.checks`): a header with an action, then one line
/// per check with ok / fail / warn / pending.
class CheckListCard extends StatelessWidget {
  final String title;
  final String? subtitle;

  /// Usually an [IskraButton.secondary] «Проверить».
  final Widget? action;
  final List<CheckItem> items;

  const CheckListCard({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return IskraCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            // Side by side while both fit; with large text on a narrow
            // screen the action goes under, so the title keeps its words.
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: IskraType.titleS.copyWith(color: t.text),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: IskraType.caption.copyWith(color: t.text2),
                        ),
                    ],
                  ),
                  ?action,
                ],
              ),
            ),
          ),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, color: t.line),
            _CheckRow(items[i]),
          ],
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  final CheckItem item;

  const _CheckRow(this.item);

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final (fg, bg) = switch (item.state) {
      CheckState.ok => (t.ok, t.okSoft),
      CheckState.fail => (t.danger, t.dangerSoft),
      CheckState.warn => (t.warn, t.warnSoft),
      CheckState.pending => (t.text2, t.raised),
    };
    final mark = switch (item.state) {
      CheckState.ok => IskraIcon(
        IskraIcons.check,
        size: 16,
        strokeWidth: 2.6,
        color: fg,
      ),
      CheckState.fail => IskraIcon(
        IskraIcons.close,
        size: 16,
        strokeWidth: 2.6,
        color: fg,
      ),
      CheckState.warn => IskraIcon(
        IskraIcons.warning,
        size: 16,
        strokeWidth: 2.6,
        color: fg,
      ),
      CheckState.pending when item.icon != null => IskraIcon(
        item.icon!,
        size: 16,
        strokeWidth: 2.6,
        color: fg,
      ),
      CheckState.pending => const SizedBox.square(
        dimension: 16,
        child: IskraSpinner(small: true),
      ),
    };
    return Semantics(
      container: true,
      button: item.onTap != null,
      child: InkWell(
        onTap: item.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: IskraSize.row),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                  child: mark,
                ),
                Expanded(
                  child: Text(
                    item.title,
                    style: IskraType.body
                        .weight(FontWeight.w500)
                        .copyWith(color: t.text),
                  ),
                ),
                if (item.value != null)
                  Text(
                    item.value!,
                    textAlign: TextAlign.right,
                    style: IskraType.bodyS
                        .weight(FontWeight.w500)
                        .copyWith(
                          color: item.state == CheckState.fail
                              ? t.danger
                              : t.text2,
                          fontFamilyFallback: const [IskraFonts.emoji],
                        ),
                  ),
                if (item.onTap != null)
                  IskraIcon(IskraIcons.chevronRight, size: 20, color: t.text3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
