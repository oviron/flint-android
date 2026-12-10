import 'dart:async';

import 'package:flint/common/navigator.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/override_targets.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/profile_problem.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/editor/profile/node_form_screen.dart';
import 'package:flint/ui/screens/editor/profile/profile_edit_repo.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/yaml_refusal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The profile's name for subtitles («Mobile.yaml»).
String profileLabel(WidgetRef ref, int profileId) =>
    ref.watch(profileProvider(profileId))?.realLabel ?? '';

/// Tells that the core refused a change; the draft stays where it was.
void showCoreRefusal(BuildContext context, String error) {
  showIskraToast(
    context,
    AppLocalizations.of(context).edBCoreRefused(error),
    icon: IskraIcons.error,
    tone: IskraTone.danger,
  );
}

/// Tells why an edit was not written: the core's refusal or the reason the
/// change itself gave.
void showEditRefusal(BuildContext context, int profileId, ProfileEdit edit) {
  final error = edit.error;
  if (error == null || showYamlRefusal(context, profileId, error)) return;
  if (edit.byCore) return showCoreRefusal(context, error);
  showIskraToast(
    context,
    error,
    icon: IskraIcons.warning,
    tone: IskraTone.warn,
  );
}

/// The reason an edit was not written, for a form to keep on screen in a
/// [SaveErrorCard].
String? editRefusalText(AppLocalizations l10n, ProfileEdit edit) {
  final error = edit.error;
  if (error == null) return null;
  return edit.byCore ? l10n.edBCoreRefused(error) : error;
}

/// «Через VPN», «Мимо VPN», «Блок» or the scenario's name.
String destinationLabel(AppLocalizations l10n, Destination d) => switch (d) {
  ToVpn() => l10n.routeViaVpn,
  ToBypass() => l10n.routeDirect,
  ToBlock() => l10n.routeBlock,
  ToScenario(:final name) => l10n.edBDestScenario(name),
};

/// Why a group or a server cannot be deleted, in words.
String blockedMessage(
  AppLocalizations l10n,
  BlockingUse use, {
  required bool group,
  required String name,
}) => switch (use) {
  RuleUse(:final shown) =>
    group
        ? l10n.edBBlockedGroupRule(shown)
        : l10n.edBBlockedServerRule(name, shown),
  ScenarioUse(:final scenario) =>
    group
        ? l10n.edBBlockedGroupScenario(scenario)
        : l10n.edBBlockedServerScenario(name, scenario),
  FallbackUse() =>
    group ? l10n.edBBlockedGroupFallback : l10n.edBBlockedServerFallback(name),
  ChainUse(:final node) =>
    group
        ? l10n.edBBlockedGroupChain(node)
        : l10n.edBBlockedServerChain(name, node),
  SectionUse(:final section) => l10n.edBBlockedSection(sectionLabel(section)),
  OtherUse() => l10n.routingDeleteInUse,
};

/// A sheet with one text field and «Готово»; returns the text or null.
Future<String?> showTextSheet(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
  String? hint,
  String? helper,
  bool mono = false,
  bool secret = false,
  int? maxLines = 1,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
}) {
  return showIskraSheet<String>(
    context: context,
    title: title,
    builder: (_) => _TextSheetBody(
      label: label,
      initial: initial,
      hint: hint,
      helper: helper,
      mono: mono,
      secret: secret,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
    ),
  );
}

class _TextSheetBody extends StatefulWidget {
  final String label;
  final String initial;
  final String? hint;
  final String? helper;
  final bool mono;

  /// Hidden until the eye is tapped.
  final bool secret;
  final int? maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _TextSheetBody({
    required this.label,
    required this.initial,
    this.hint,
    this.helper,
    required this.mono,
    required this.secret,
    required this.maxLines,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  State<_TextSheetBody> createState() => _TextSheetBodyState();
}

class _TextSheetBodyState extends State<_TextSheetBody> {
  late final _controller = TextEditingController(text: widget.initial);
  bool _shown = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: IskraSpace.s4,
      children: [
        IskraTextField(
          label: widget.label,
          controller: _controller,
          hint: widget.hint,
          helper: widget.helper,
          mono: widget.mono,
          obscure: widget.secret && !_shown,
          trailing: widget.secret
              ? IskraIconButton(
                  icon: _shown ? IskraIcons.eyeOff : IskraIcons.eye,
                  tooltip: _shown
                      ? l10n.edBHideField(widget.label)
                      : l10n.edBShowField(widget.label),
                  variant: IskraIconButtonVariant.muted,
                  onPressed: () => setState(() => _shown = !_shown),
                )
              : null,
          maxLines: widget.maxLines,
          autofocus: true,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          textInputAction: widget.maxLines == 1 ? TextInputAction.done : null,
          onSubmitted: widget.maxLines == 1 ? (_) => _done() : null,
        ),
        IskraButton.primary(
          label: l10n.actionDone,
          expand: true,
          onPressed: _done,
        ),
      ],
    );
  }
}

/// A sheet of radio rows; returns the picked value or null.
Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  T? selected,
}) {
  return showIskraSheet<T>(
    context: context,
    title: title,
    builder: (sheet) => IskraCardList(
      children: [
        for (final (value, label) in options)
          IskraRow(
            title: label,
            selected: value == selected,
            trailing: IskraTrailing.radio(value == selected),
            onTap: () => Navigator.of(sheet).pop(value),
          ),
      ],
    ),
  );
}

/// How a hidden secret is shown.
const secretMask = '••••••••';

/// The loading state of an editor page.
class EditorLoading extends StatelessWidget {
  const EditorLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(IskraSpace.pageX),
      children: const [
        Skeleton(shape: SkeletonShape.box, height: 56),
        SizedBox(height: 8),
        Skeleton(shape: SkeletonShape.box, height: 56),
        SizedBox(height: 8),
        Skeleton(shape: SkeletonShape.box, height: 56),
      ],
    );
  }
}

/// Applies [change] to the profile as it is now and offers «Отменить».
/// Undo puts the file back as it was before, but only while nothing else
/// changed it since (a subscription update, another screen): otherwise it
/// says so and keeps the newer file. [onUndone] runs after a successful
/// undo. Works after the screen is gone. True when something was written.
Future<bool> writeUndoable(
  BuildContext context,
  ProfileEditRepo repo,
  int profileId, {
  required RoutingModel? Function(RoutingModel model, String yaml) change,
  required String Function() message,
  VoidCallback? onUndone,
}) => writeUndoableYaml(
  context,
  repo,
  profileId,
  // Only what the change touched is written.
  change: (yaml) => patchModel(yaml, (model) => change(model, yaml)),
  message: message,
  onUndone: onUndone,
);

/// [writeUndoable] for a change made to the file text itself, for edits
/// that must leave the rest of the file exactly as it is.
Future<bool> writeUndoableYaml(
  BuildContext context,
  ProfileEditRepo repo,
  int profileId, {
  required String? Function(String yaml) change,
  required String Function() message,
  VoidCallback? onUndone,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await repo.edit(profileId, change);
  if (result.error != null) {
    if (context.mounted) showEditRefusal(context, profileId, result);
    return false;
  }
  if (!result.written) return false;
  if (!context.mounted) return true;
  showUndoSnackBar(
    context,
    message: message(),
    onUndo: () async {
      final undone = await repo.restore(
        profileId,
        expected: result.after,
        previous: result.before,
      );
      final failure = undone.changed
          ? l10n.edBUndoConflict
          : undone.error == null
          ? null
          : l10n.edBCoreRefused(undone.error!);
      if (failure == null) {
        onUndone?.call();
        return;
      }
      // The screen may be gone by now: the app's navigator tells instead.
      final host = context.mounted
          ? context
          : globalState.navigatorKey.currentContext;
      if (host == null || !host.mounted) return;
      showIskraToast(
        host,
        failure,
        icon: IskraIcons.warning,
        tone: IskraTone.warn,
      );
    },
  );
  return true;
}

/// Opens what keeps a node or group from being deleted: the node that dials
/// through it, or the rule or scenario in the rules editor.
void showBlockingUse(BuildContext context, int profileId, BlockingUse use) {
  if (!context.mounted) return;
  switch (use) {
    case ChainUse(:final node):
      BaseNavigator.push(
        context,
        NodeFormScreen(profileId: profileId, nodeName: node),
      );
    case RuleUse(:final number):
      IskraRoutes.openRulesEditor(context, profileId, rule: number);
    case ScenarioUse(:final scenario):
      IskraRoutes.openRulesEditor(context, profileId, scenario: scenario);
    case FallbackUse() || OtherUse():
      IskraRoutes.openRulesEditor(context, profileId);
    case SectionUse():
      IskraRoutes.openProfileYaml(context, profileId);
  }
}

/// Deletes server or group [name] with «Отменить», unless something points
/// to it (the toast says what, with «Показать») or the profile would be left
/// without nodes or groups. True when deleted.
Future<bool> deleteFromProfile(
  BuildContext context,
  ProfileEditRepo repo,
  int profileId, {
  required String name,
  required bool group,
  VoidCallback? onUndone,
}) async {
  final l10n = AppLocalizations.of(context);
  final model = await repo.readModel(profileId);
  final yaml = await repo.readYaml(profileId);
  if (!context.mounted) return false;
  final use = blockingUse(model, yaml, name);
  if (use != null) {
    showIskraActionToast(
      context,
      blockedMessage(l10n, use, group: group, name: name),
      actionLabel: l10n.edBShow,
      onAction: () => showBlockingUse(context, profileId, use),
    );
    return false;
  }
  final next = group ? model.removeGroup(name) : model.removeServer(name);
  // «Через VPN» override rules follow the exit group; deleting it would move
  // them to another group without a word.
  final viaVpn = (await repo.storedOverrideRules(profileId)).any(
    (r) => ParsedRule.parseString(r.value).ruleTarget == overrideVpnTarget,
  );
  if (!context.mounted) return false;
  if (viaVpn && next.exitGroup != model.exitGroup) {
    showIskraActionToast(
      context,
      l10n.edBBlockedVpnRules(model.exitGroup),
      actionLabel: l10n.edBShow,
      onAction: () {
        if (context.mounted) IskraRoutes.openOverride(context, profileId);
      },
    );
    return false;
  }
  if (leavesProfileEmpty(model, next)) {
    showIskraToast(
      context,
      l10n.edBBlockedLast,
      icon: IskraIcons.warning,
      tone: IskraTone.warn,
    );
    return false;
  }
  final cascade = cascadeBlockingUse(model, next, yaml, name);
  if (cascade != null) {
    showIskraActionToast(
      context,
      l10n.edBBlockedCascade(cascade.group),
      actionLabel: l10n.edBShow,
      onAction: () => showBlockingUse(context, profileId, cascade.use),
    );
    return false;
  }
  // Asked only once nothing else stands in the way.
  // A group inside other groups leaves them with it: asked, not silent.
  final holders = group ? groupsHolding(model, name) : const <String>[];
  if (holders.isNotEmpty) {
    final ok = await showIskraDialog(
      context: context,
      icon: IskraIcons.trash,
      title: l10n.edBGroupInGroups(name, holders.join(', ')),
      confirmLabel: l10n.edBDelete,
      cancelLabel: l10n.actionCancel,
      danger: true,
    );
    if (ok != true || !context.mounted) return false;
  }
  // Checked again on the profile as it is at write time.
  return writeUndoable(
    context,
    repo,
    profileId,
    change: (current, file) {
      if (blockingUse(current, file, name) != null) {
        throw EditRefused(l10n.routingDeleteInUse);
      }
      final after = group
          ? current.removeGroup(name)
          : current.removeServer(name);
      if (leavesProfileEmpty(current, after)) {
        throw EditRefused(l10n.edBBlockedLast);
      }
      if (viaVpn && after.exitGroup != current.exitGroup) {
        throw EditRefused(l10n.edBBlockedVpnRules(current.exitGroup));
      }
      final emptied = cascadeBlockingUse(current, after, file, name);
      if (emptied != null) {
        throw EditRefused(l10n.edBBlockedCascade(emptied.group));
      }
      return after;
    },
    message: () => l10n.edBDeleted(name),
    onUndone: onUndone,
  );
}

/// The save of a form that edits the profile: while it runs the form shows
/// [saving]; a refusal stays in [saveError] (for a [SaveErrorCard]), a
/// write says so and closes the form.
mixin FormSave<T extends StatefulWidget> on State<T> {
  bool saving = false;
  String? saveError;

  /// Runs [write]; true when it wrote and the form closed.
  Future<bool> saveEdit(Future<ProfileEdit> Function() write) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      saving = true;
      saveError = null;
    });
    final result = await write();
    if (!mounted) return false;
    setState(() {
      saving = false;
      saveError = editRefusalText(l10n, result);
    });
    if (result.error != null) return false;
    showIskraToast(context, l10n.edBSaved);
    Navigator.of(context).pop();
    return true;
  }
}

/// Why the last save of a form was refused, kept over the form until the
/// next save, so the reason does not leave with a toast.
class SaveErrorCard extends StatelessWidget {
  final String? error;

  /// The profile, for what can be changed in its YAML only.
  final int? profileId;

  const SaveErrorCard(this.error, {super.key, this.profileId});

  @override
  Widget build(BuildContext context) {
    final text = error;
    if (text == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final refusal = YamlSectionException.of(text);
    final id = profileId;
    return Padding(
      padding: const EdgeInsets.only(bottom: IskraSpace.s3),
      child: EventCard(
        kind: EventKind.error,
        title: l10n.edBNotSavedTitle,
        text: refusal == null ? text : yamlRefusalText(l10n, refusal),
        actions: [
          if (refusal != null && id != null)
            EventAction(
              label: l10n.edAOpenYaml,
              onPressed: () =>
                  unawaited(openYamlSection(context, id, refusal.section)),
            ),
        ],
      ),
    );
  }
}
