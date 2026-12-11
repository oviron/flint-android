import 'package:flint/common/error_text.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/routing_undo.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flint/ui/screens/editor/common/edit_feedback.dart';

// Pieces the routing pages share.

// Draws [routing] once it has loaded; a spinner before, the reason after a
// failure.
Widget routingBody(
  BuildContext context,
  AsyncValue<RoutingModel> routing,
  Widget Function(RoutingModel model) builder,
) => switch (routing) {
  AsyncValue(:final value?) => builder(value),
  AsyncError(:final error) => EmptyState(
    icon: IskraIcons.error,
    title: AppLocalizations.of(context).edALoadFailed(errorText(error)),
  ),
  _ => const Center(child: IskraSpinner()),
};

// Where the result of a quick action on a profile shows: the app's navigator.
// The row that started it may be gone by the time the core answers, and the
// page by the time someone taps Undo.
class UndoHost {
  final BuildContext _context;
  final ProviderContainer _container;
  final int _profileId;

  const UndoHost._(this._context, this._container, this._profileId);

  ProfileRouting get routing =>
      _container.read(profileRoutingProvider(_profileId).notifier);

  void showError(String error) {
    if (_context.mounted) showEditError(_context, _profileId, error);
  }

  // Tells what was done and offers to take it back with [undo].
  void offer(
    String message,
    Future<ProfileEdit> Function(ProfileRouting) undo,
  ) {
    if (!_context.mounted) return;
    offerUndo(
      _context,
      _profileId,
      message: message,
      undo: () => undo(routing),
    );
  }
}

UndoHost undoHost(BuildContext context, int profileId) => UndoHost._(
  Navigator.of(context).context,
  ProviderScope.containerOf(context, listen: false),
  profileId,
);

// Applies a quick action to a profile and offers to undo it. Undo puts the
// file back as it was; if it changed since, [undo] is applied to it.
Future<void> applyWithUndo(
  BuildContext context,
  int profileId, {
  required RoutingChange change,
  required RoutingChange undo,
  required String message,
}) async {
  final host = undoHost(context, profileId);
  final done = await host.routing.edit(change);
  if (done.error case final error?) return host.showError(error);
  host.offer(message, (routing) => routing.undo(undo, done));
}

// A row of a long lazy list drawn as part of one card: the first and last
// rows round its corners, the rest are joined by a line.
class CardSlice extends StatelessWidget {
  final bool first;
  final bool last;
  final Widget child;

  const CardSlice({
    super.key,
    required this.first,
    required this.last,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    const r = Radius.circular(IskraRadius.l);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: IskraSpace.pageX),
      child: Container(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.vertical(
            top: first ? r : Radius.zero,
            bottom: last ? r : Radius.zero,
          ),
          border: Border(
            left: BorderSide(color: t.line),
            right: BorderSide(color: t.line),
            top: first ? BorderSide(color: t.line) : BorderSide.none,
            bottom: BorderSide(color: t.line),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}

// Tints [child] while it is what someone came to the page to see.
class Spotlight extends StatelessWidget {
  final bool on;
  final Widget child;

  const Spotlight({super.key, required this.on, required this.child});

  static const duration = Duration(seconds: 2);

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: IskraMotion.reduced(context) ? Duration.zero : IskraMotion.std,
    color: context.iskra.accentSoft.withValues(
      alpha: on ? context.iskra.accentSoft.a : 0,
    ),
    child: child,
  );
}

// The hint line under a segmented control.
class EditorHint extends StatelessWidget {
  final String text;

  const EditorHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Text(
      text,
      style: IskraType.bodyS.copyWith(color: context.iskra.text2),
    ),
  );
}

// The installed apps by package, for naming apps in routes and scenarios.
// [listen] is false outside build, in a tap handler.
Map<String, String> appLabels(WidgetRef ref, {bool listen = true}) {
  final installed = listen
      ? ref.watch(installedAppsProvider)
      : ref.read(installedAppsProvider);
  return {
    for (final p in installed.value?.apps ?? const <Package>[])
      p.packageName: p.label,
  };
}

// The app's own icon once the phone hands it over; its first letter on a
// plate until then, or when there is none.
class AppIcon extends StatelessWidget {
  final Package package;

  const AppIcon({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    final letter = package.label.isEmpty
        ? '?'
        : package.label.characters.first.toUpperCase();
    final plate = IskraIconPlate(glyph: letter);
    final icons = app;
    if (icons == null) return plate;
    return FutureBuilder<ImageProvider?>(
      future: icons.getPackageIcon(package.packageName),
      builder: (_, snap) => switch (snap.data) {
        final image? => SizedBox.square(
          dimension: 40,
          child: Image(image: image, gaplessPlayback: true),
        ),
        null => plate,
      },
    );
  }
}
