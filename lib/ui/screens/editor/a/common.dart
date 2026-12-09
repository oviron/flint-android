import 'dart:async';

import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/services/routing_undo.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Pieces the editor screens share.

// The profile's name for app bar subtitles, or nothing once it is gone.
String profileLabel(WidgetRef ref, int profileId) =>
    ref.watch(
      profilesProvider.select((p) => p.getProfile(profileId)?.realLabel),
    ) ??
    '';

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
    title: AppLocalizations.of(context).edALoadFailed('$error'),
  ),
  _ => const Center(child: IskraSpinner()),
};

// Where the result of a quick action on a profile shows: the app's navigator.
// The row that started it may be gone by the time the core answers, and the
// page by the time someone taps «Отменить».
class UndoHost {
  final BuildContext _context;
  final ProviderContainer _container;
  final int _profileId;

  const UndoHost._(this._context, this._container, this._profileId);

  ProfileRouting get routing =>
      _container.read(profileRoutingProvider(_profileId).notifier);

  void showError(String error) {
    if (_context.mounted) showRoutingError(_context, _profileId, error);
  }

  // Tells what was done and offers to take it back with [undo].
  void offer(String message, Future<String?> Function(ProfileRouting) undo) {
    if (!_context.mounted) return;
    showUndoSnackBar(
      _context,
      message: message,
      onUndo: () async {
        final error = await undo(routing);
        if (error != null) showError(error);
      },
    );
  }
}

UndoHost undoHost(BuildContext context, int profileId) => UndoHost._(
  Navigator.of(context).context,
  ProviderScope.containerOf(context, listen: false),
  profileId,
);

// Applies a quick action to a profile and offers to undo it. «Отменить» puts
// the file back as it was; if it changed since, [undo] is applied to it.
Future<void> applyWithUndo(
  BuildContext context,
  int profileId, {
  required RoutingChange change,
  required RoutingChange undo,
  required String message,
}) async {
  final host = undoHost(context, profileId);
  final (:error, :written) = await host.routing.edit(change);
  if (error != null) return host.showError(error);
  host.offer(message, (routing) => routing.undo(undo, written));
}

// Why a change of the profile was not kept. What only its YAML can change
// comes with a way there.
void showRoutingError(BuildContext context, int profileId, String error) {
  final l10n = AppLocalizations.of(context);
  if (error == ScenarioAnchorsException.code) {
    // The page may be gone by the time of the tap.
    final app = Navigator.of(context).context;
    showIskraActionToast(
      context,
      l10n.edAScenarioAnchors,
      actionLabel: l10n.edAOpenYaml,
      onAction: () {
        if (app.mounted) unawaited(openScenarioYaml(app, profileId));
      },
    );
    return;
  }
  showIskraToast(
    context,
    l10n.edASaveFailed(error),
    icon: IskraIcons.error,
    tone: IskraTone.danger,
  );
}

// The profile's YAML at its scenarios; the editor shows what changed there.
Future<void> openScenarioYaml(BuildContext context, int profileId) async {
  final container = ProviderScope.containerOf(context, listen: false);
  await IskraRoutes.openProfileYaml(context, profileId, section: 'sub-rules');
  await container.read(profileRoutingProvider(profileId).notifier).reload();
}

// Asks for one line of text, or a number with [digits]; null when cancelled or left empty.
Future<String?> showTextInputDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String confirmLabel,
  String initial = '',
  bool digits = false,
}) async {
  final result = await showDialog<String>(
    context: context,
    barrierColor: context.iskra.scrim,
    builder: (_) => _TextInputDialog(
      title: title,
      label: label,
      confirmLabel: confirmLabel,
      initial: initial,
      digits: digits,
    ),
  );
  final text = result?.trim() ?? '';
  return text.isEmpty ? null : text;
}

class _TextInputDialog extends StatefulWidget {
  final String title;
  final String label;
  final String confirmLabel;
  final String initial;
  final bool digits;

  const _TextInputDialog({
    required this.title,
    required this.label,
    required this.confirmLabel,
    required this.initial,
    required this.digits,
  });

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IskraDialog(
      title: widget.title,
      content: IskraTextField(
        label: widget.label,
        controller: _controller,
        autofocus: true,
        keyboardType: widget.digits ? TextInputType.number : null,
        inputFormatters: widget.digits
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        textInputAction: TextInputAction.done,
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        IskraButton.text(
          label: l10n.actionCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        IskraButton.primary(
          label: widget.confirmLabel,
          onPressed: () => Navigator.of(context).pop(_controller.text),
        ),
      ],
    );
  }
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
