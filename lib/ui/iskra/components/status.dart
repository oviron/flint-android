import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'surfaces.dart';

// A line of [IskraType.title], the status word.
const double _wordLine = 26;

/// The status under the power button: a word with a dot, the timer, a
/// check line and an optional footer (the IP and traffic line).
class StatusBlock extends StatelessWidget {
  /// «Отключено», «Подключаемся…», «Подключено».
  final String word;

  /// Dot before the word; null hides it.
  final IskraTone? dot;
  final bool dotPulse;

  /// «00:00:14».
  final String? timer;

  /// The check line («Проверено через VPN · 142 мс») or a hint.
  final String? hint;
  final IskraIcons? hintIcon;
  final IskraTone hintTone;

  /// Usually a [StatusTraffic].
  final Widget? footer;

  const StatusBlock({
    super.key,
    required this.word,
    this.dot,
    this.dotPulse = false,
    this.timer,
    this.hint,
    this.hintIcon,
    this.hintTone = IskraTone.ok,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              // Beside the first line of a word that wraps, not halfway
              // down it.
              if (dot != null)
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(_wordLine),
                  child: Center(
                    child: IskraDot(tone: dot!, large: true, pulse: dotPulse),
                  ),
                ),
              // A long word («Ждём разрешения Android») wraps instead of
              // overflowing, its box as wide as its longest line, so the
              // dot stays by the text.
              Flexible(
                child: Text(
                  word,
                  textAlign: TextAlign.center,
                  textWidthBasis: TextWidthBasis.longestLine,
                  style: IskraType.title.copyWith(color: t.text),
                ),
              ),
            ],
          ),
          if (timer != null)
            Text(
              timer!,
              style: IskraType.display.copyWith(
                fontSize: 28,
                height: 34 / 28,
                color: t.text,
                fontWeight: FontWeight.w500,
                fontVariations: const [FontVariation('wght', 500)],
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          if (hint != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                if (hintIcon != null)
                  IskraIcon(hintIcon!, size: 16, color: hintTone.fg(t)),
                Flexible(
                  child: Text(
                    hint!,
                    textAlign: TextAlign.center,
                    style: IskraType.caption.copyWith(color: t.text2),
                  ),
                ),
              ],
            ),
          ?footer,
        ],
      ),
    );
  }
}

/// The line «🇳🇱 45.142.164.71 · ↓ 12 KB ↑ 3 KB ›» under the status; opens
/// diagnostics.
class StatusTraffic extends StatelessWidget {
  final String? flag;

  /// Shown bold: the external IP.
  final String primary;

  /// Shown after a dot: the traffic.
  final String? secondary;
  final VoidCallback? onTap;

  const StatusTraffic({
    super.key,
    this.flag,
    required this.primary,
    this.secondary,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final style = IskraType.bodyS
        .weight(FontWeight.w500)
        .copyWith(color: t.text2);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: IskraSize.touch),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (flag != null) ...[
                          TextSpan(
                            text: flag,
                            style: const TextStyle(
                              fontFamily: IskraFonts.emoji,
                            ),
                          ),
                          const TextSpan(text: ' '),
                        ],
                        TextSpan(
                          text: primary,
                          style: IskraType.bodyS
                              .weight(FontWeight.w600)
                              .copyWith(color: t.text),
                        ),
                        if (secondary != null) TextSpan(text: ' · $secondary'),
                      ],
                    ),
                    style: style,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onTap != null)
                  IskraIcon(IskraIcons.chevronRight, size: 16, color: t.text3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
