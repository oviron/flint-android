import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';
import 'surfaces.dart';

/// The apply bar (`.apply-bar`): «Есть изменения · Применить» floating over
/// the bottom of an editor, with an optional discard.
class ApplyBar extends StatelessWidget {
  /// Defaults to «Есть изменения».
  final String? title;
  final String? subtitle;
  final VoidCallback? onApply;
  final VoidCallback? onDiscard;

  /// Defaults to «Применить».
  final String? applyLabel;
  final bool busy;

  const ApplyBar({
    super.key,
    this.title,
    this.subtitle,
    required this.onApply,
    this.onDiscard,
    this.applyLabel,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final safe = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 16 + safe),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
          decoration: BoxDecoration(
            color: t.raised,
            borderRadius: IskraRadius.all(IskraRadius.pill),
            border: Border.all(color: t.lineStrong),
            boxShadow: t.e2,
          ),
          child: Row(
            spacing: 4,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title ?? l10n.pendingChanges,
                      style: IskraType.body
                          .weight(FontWeight.w600)
                          .copyWith(color: t.text),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: IskraType.caption.copyWith(color: t.text2),
                      ),
                  ],
                ),
              ),
              if (onDiscard != null)
                IskraButton.text(
                  label: l10n.actionCancel,
                  onPressed: busy ? null : onDiscard,
                ),
              IskraButton.primary(
                label: applyLabel ?? l10n.actionApply,
                onPressed: onApply,
                busy: busy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An empty state (`.empty`): art plate, title, text and up to two actions.
class EmptyState extends StatelessWidget {
  /// Null hides the art plate (compact empty states inside a page).
  final IskraIcons? icon;
  final String title;
  final String? text;
  final List<Widget> actions;

  const EmptyState({
    super.key,
    this.icon,
    required this.title,
    this.text,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              width: 112,
              height: 112,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(36),
                border: Border.all(color: t.line),
              ),
              child: IskraIcon(
                icon!,
                size: 44,
                strokeWidth: 1.8,
                color: t.accentText,
              ),
            ),
            const SizedBox(height: 24),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: IskraType.title.copyWith(color: t.text),
          ),
          if (text != null) ...[
            const SizedBox(height: 8),
            Text(
              text!,
              textAlign: TextAlign.center,
              style: IskraType.bodyS.copyWith(color: t.text2),
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 24),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ],
      ),
    );
  }
}

/// The shape of a [Skeleton].
enum SkeletonShape {
  /// 12 px text line.
  line,

  /// 16 px title line.
  title,

  /// 40 px icon plate.
  plate,

  /// Any box, radius 12.
  box,
}

/// A shimmering placeholder (`.skel`) while data loads.
class Skeleton extends StatefulWidget {
  final SkeletonShape shape;
  final double? width;
  final double? height;

  const Skeleton({
    super.key,
    this.shape = SkeletonShape.line,
    this.width,
    this.height,
  });

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (IskraMotion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final (w, h, r) = switch (widget.shape) {
      SkeletonShape.line => (widget.width, 12.0, 6.0),
      SkeletonShape.title => (widget.width, 16.0, 8.0),
      SkeletonShape.plate => (40.0, 40.0, IskraRadius.s),
      SkeletonShape.box => (widget.width, widget.height ?? 40, IskraRadius.s),
    };
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final shift = _c.value * 2;
          return Container(
            width: w,
            height: widget.height ?? h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(r),
              gradient: LinearGradient(
                begin: Alignment(-1 + shift, 0),
                end: Alignment(1 + shift, 0),
                colors: [t.raised, t.shimmer, t.raised],
                stops: const [0, 0.4, 0.8],
                tileMode: TileMode.mirror,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// How long a toast with an action («Отменить», «Показать») stays: long
/// enough to read it and reach the button.
const kActionToastDuration = Duration(seconds: 8);

/// The time a toast stays on screen: with a screen reader in use, one with
/// an action stays until it is dismissed, so it can be reached at all.
Duration toastDuration(
  BuildContext context,
  Duration duration, {
  required bool hasAction,
}) => hasAction && MediaQuery.accessibleNavigationOf(context)
    ? const Duration(days: 1)
    : duration;

SnackBar _toast(
  BuildContext context, {
  required String message,
  IskraIcons? icon,
  IskraTone tone = IskraTone.ok,
  String? actionLabel,
  VoidCallback? onAction,
  required Duration duration,
}) {
  final t = context.iskra;
  return SnackBar(
    duration: toastDuration(context, duration, hasAction: actionLabel != null),
    backgroundColor: t.overlay,
    behavior: SnackBarBehavior.floating,
    padding: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: IskraRadius.all(IskraRadius.m)),
    content: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
        child: Row(
          spacing: 12,
          children: [
            if (icon != null) IskraIcon(icon, size: 20, color: tone.fg(t)),
            Expanded(
              child: Text(
                message,
                style: IskraType.bodyS
                    .weight(FontWeight.w500)
                    .copyWith(color: t.text),
              ),
            ),
            if (actionLabel != null)
              Builder(
                builder: (ctx) => TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(
                      ctx,
                    ).hideCurrentSnackBar(reason: SnackBarClosedReason.action);
                    onAction?.call();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: t.accentText,
                    minimumSize: const Size(48, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    textStyle: IskraType.bodyS.weight(FontWeight.w600),
                  ),
                  child: Text(actionLabel),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Follows the app's navigator for a sheet or a dialog in front of the
/// pages. A toast is drawn in the page's scaffold, under such a window,
/// where it would play out unseen; while one is open, toasts wait for it.
class ToastCover extends NavigatorObserver {
  Route<dynamic>? _top;

  /// The sheet or dialog in front of the pages, if one is open.
  PopupRoute<dynamic>? get popup => switch (_top) {
    final PopupRoute<dynamic> route => route,
    _ => null,
  };

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _top = route;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route == _top) _top = previousRoute;
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route == _top) _top = previousRoute;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute == _top) _top = newRoute;
  }
}

/// The [ToastCover] of the app's navigator.
final toastCover = ToastCover();

// Runs [show] once no sheet or dialog covers the pages: right away, or
// when the last one has slid away.
void _whenUncovered(VoidCallback show) {
  final popup = toastCover.popup;
  if (popup == null) return show();
  popup.completed.whenComplete(() => _whenUncovered(show));
}

/// Shows a short toast (`.toast`) at the bottom.
void showIskraToast(
  BuildContext context,
  String message, {
  IskraIcons? icon = IskraIcons.checkCircle,
  IskraTone tone = IskraTone.ok,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final toast = _toast(
    context,
    message: message,
    icon: icon,
    tone: tone,
    duration: const Duration(seconds: 3),
  );
  _whenUncovered(() {
    if (!messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(toast);
  });
}

/// How long a notice without a button stays: long enough to read it.
Duration noticeDuration(String message) =>
    Duration(milliseconds: (1500 + 60 * message.length).clamp(3000, 8000));

// The notices of a messenger that wait or are on screen, by their text.
final _pendingNotices = Expando<Set<String>>();

/// Shows a notice from the app's own work (a refusal, a failed update)
/// after the toast on screen, without an icon; [actionLabel] adds a button.
/// Like every toast it sits at the bottom, where the scaffold keeps it clear
/// of the dock and the navigation bar, never over the controls at the top.
/// A notice that already waits or shows is not queued a second time.
void queueIskraToast(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final pending = _pendingNotices[messenger] ??= <String>{};
  if (!pending.add(message)) return;
  final toast = _toast(
    context,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
    duration: actionLabel == null
        ? noticeDuration(message)
        : kActionToastDuration,
  );
  _whenUncovered(() {
    if (!messenger.mounted) return;
    messenger
        .showSnackBar(toast)
        .closed
        .whenComplete(() => pending.remove(message));
  });
}

/// Shows a toast with one action, e.g. «Нельзя удалить: … · Показать».
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showIskraActionToast(
  BuildContext context,
  String message, {
  required String actionLabel,
  required VoidCallback onAction,
  IskraIcons? icon = IskraIcons.warning,
  IskraTone tone = IskraTone.warn,
  Duration duration = kActionToastDuration,
}) {
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  return messenger.showSnackBar(
    _toast(
      context,
      message: message,
      icon: icon,
      tone: tone,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    ),
  );
}

/// Tells that a quick action was applied and offers «Отменить»; [onUndo]
/// runs when the person taps it before the toast hides.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
  IskraIcons? icon = IskraIcons.checkCircle,
  Duration duration = kActionToastDuration,
}) {
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  return messenger.showSnackBar(
    _toast(
      context,
      message: message,
      icon: icon,
      actionLabel: AppLocalizations.of(context).actionUndo,
      onAction: onUndo,
      duration: duration,
    ),
  );
}
