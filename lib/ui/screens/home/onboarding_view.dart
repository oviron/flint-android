import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'add_sheet.dart';
import 'home_view.dart';
import 'onboarding_controller.dart';

/// Home without a profile: add one, then watch the first connection get
/// checked step by step.
class OnboardingView extends ConsumerWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    if (!state.active) return OnboardingInput(text: state.text);
    if (state.error == null) return _Checking(state: state);
    return _Failed(state: state);
  }
}

class OnboardingInput extends ConsumerStatefulWidget {
  /// The text to edit again after «Изменить».
  final String text;

  const OnboardingInput({super.key, this.text = ''});

  @override
  ConsumerState<OnboardingInput> createState() => _OnboardingInputState();
}

class _OnboardingInputState extends ConsumerState<OnboardingInput> {
  late final _controller = TextEditingController(text: widget.text);
  String? _clipboard;

  // Read again when the person comes back: a link copied in another app
  // meanwhile shows up.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _readClipboard);
    _readClipboard();
  }

  void _readClipboard() => unawaited(
    readImportableClipboard().then((text) {
      if (mounted) setState(() => _clipboard = text);
    }),
  );

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _submit(String text) =>
      unawaited(ref.read(onboardingProvider.notifier).submit(text));

  Future<void> _scan() async {
    final text = await scanCode(context);
    if (text != null) _submit(text);
  }

  // A file goes through the same steps as a link, named after the file.
  Future<void> _file() async {
    final file = await appController.safeRun(picker.pickFile);
    if (file == null) return;
    unawaited(
      ref.read(onboardingProvider.notifier).submitFile(file.bytes, file.name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final clipboard = _clipboard;
    final hasProfiles = ref.watch(profilesProvider.select((p) => p.isNotEmpty));
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        IskraSpace.s4,
        IskraSpace.pageX,
        IskraSpace.s6,
      ),
      children: [
        // The core can fail before any profile exists; restart from here.
        if (ref.watch(coreFailureProvider) != null) ...[
          const CoreFailedCard(),
          const SizedBox(height: IskraSpace.s6),
        ],
        Semantics(
          header: true,
          child: Text(
            l10n.homeOnboardTitle,
            style: IskraType.titleL.copyWith(color: t.text),
          ),
        ),
        const SizedBox(height: IskraSpace.s2),
        Text(
          l10n.homeOnboardText,
          style: IskraType.body.copyWith(color: t.text2),
        ),
        if (clipboard != null) ...[
          const SizedBox(height: IskraSpace.s6),
          IskraCard(
            style: IskraCardStyle.warm,
            padding: const EdgeInsets.all(IskraSpace.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  spacing: IskraSpace.s3_5,
                  children: [
                    const IskraIconPlate(
                      icon: IskraIcons.clipboard,
                      accent: true,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.homeClipboardHasLink,
                            style: IskraType.bodyL
                                .weight(FontWeight.w500)
                                .copyWith(color: t.text),
                          ),
                          Text(
                            clipboardPreview(l10n, clipboard),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IskraType.monoS.copyWith(color: t.text2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: IskraSpace.s4),
                IskraButton.primary(
                  label: l10n.homePasteAndConnect,
                  expand: true,
                  onPressed: () => _submit(clipboard),
                ),
              ],
            ),
          ),
        ],
        // «Или другим способом» only where there is a first way above.
        if (clipboard != null)
          SectionHeader(l10n.homeOtherWays)
        else
          const SizedBox(height: IskraSpace.s6),
        IskraTextField(
          label: l10n.homeLinkField,
          hint: l10n.homeLinkFieldHint,
          controller: _controller,
          mono: true,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          onSubmitted: _submit,
          trailing: IskraIconButton(
            icon: IskraIcons.arrowRight,
            variant: IskraIconButtonVariant.muted,
            tooltip: l10n.homeAddByLink,
            onPressed: () => _submit(_controller.text),
          ),
        ),
        const SizedBox(height: IskraSpace.s3),
        Row(
          spacing: IskraSpace.s2,
          children: [
            Expanded(
              child: IskraButton.secondary(
                label: l10n.homeQr,
                icon: IskraIcons.qr,
                expand: true,
                onPressed: () => unawaited(_scan()),
              ),
            ),
            Expanded(
              child: IskraButton.secondary(
                label: l10n.homeFile,
                icon: IskraIcons.file,
                expand: true,
                onPressed: () => unawaited(_file()),
              ),
            ),
          ],
        ),
        if (hasProfiles) ...[
          const SizedBox(height: IskraSpace.s3),
          Center(
            child: IskraButton.text(
              label: l10n.actionCancel,
              onPressed: () =>
                  unawaited(ref.read(onboardingProvider.notifier).cancel()),
            ),
          ),
        ],
      ],
    );
  }
}

class _Checking extends ConsumerWidget {
  final OnboardingState state;

  const _Checking({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void cancel() => unawaited(ref.read(onboardingProvider.notifier).cancel());
    final name = state.serverName;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        IskraSpace.s8,
        IskraSpace.pageX,
        IskraSpace.s6,
      ),
      children: [
        Center(
          child: PowerButton(
            state: PowerState.connecting,
            semanticLabel: l10n.homeCancelConnect,
            onPressed: cancel,
          ),
        ),
        const SizedBox(height: IskraSpace.s3),
        StatusBlock(
          word: l10n.homeCheckingFirst,
          dot: IskraTone.accent,
          dotPulse: true,
          hint: name == null ? null : l10n.homeFirstConnect(name),
        ),
        const SizedBox(height: IskraSpace.s6),
        OnboardingSteps(state: state),
        const SizedBox(height: IskraSpace.s2),
        Center(
          child: IskraButton.text(
            label: l10n.homeCancelCheck,
            onPressed: cancel,
          ),
        ),
      ],
    );
  }
}

class _Failed extends ConsumerWidget {
  final OnboardingState state;

  const _Failed({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final flow = ref.read(onboardingProvider.notifier);
    final hasProfiles = ref.watch(profilesProvider.select((p) => p.isNotEmpty));
    final name = state.serverName ?? '';
    final (title, text) = switch (state.error!) {
      OnboardingError.link => (l10n.homeErrLinkTitle, state.reason),
      OnboardingError.network => (l10n.homeErrNetworkTitle, state.reason),
      OnboardingError.permission => (
        l10n.homeErrPermTitle,
        l10n.homeErrPermText,
      ),
      OnboardingError.check => (
        l10n.homeErrCheckTitle,
        state.portOnly
            ? l10n.homeErrCheckTextPort(name)
            : l10n.homeErrCheckText(name),
      ),
      OnboardingError.noReply => (
        l10n.homeErrNoReplyTitle,
        l10n.homeErrNoReplyText,
      ),
      OnboardingError.stopped => (
        l10n.homeErrStoppedTitle,
        l10n.homeErrStoppedText,
      ),
      OnboardingError.tunnel => (
        l10n.homeTunnelBroken,
        l10n.homeErrTunnelText(name),
      ),
      OnboardingError.around => (
        l10n.homeAnsweredAround,
        l10n.homeErrAroundText,
      ),
      OnboardingError.port => (
        l10n.homePortTaken(int.tryParse(state.reason ?? '') ?? 0),
        l10n.homePortTakenText,
      ),
    };
    final later = IskraButton.text(
      label: l10n.homeLater,
      expand: true,
      onPressed: () => unawaited(flow.cancel()),
    );
    final actions = switch (state.error!) {
      OnboardingError.link || OnboardingError.network => [
        IskraButton.primary(
          label: l10n.homeEdit,
          icon: IskraIcons.edit,
          large: true,
          expand: true,
          onPressed: flow.edit,
        ),
        if (hasProfiles)
          IskraButton.text(
            label: l10n.actionCancel,
            expand: true,
            onPressed: () => unawaited(flow.cancel()),
          ),
      ],
      OnboardingError.port => [
        IskraButton.primary(
          label: l10n.homeChangePort,
          large: true,
          expand: true,
          onPressed: () => IskraRoutes.openWorkMode(context),
        ),
        IskraButton.secondary(
          label: l10n.homeRetry,
          icon: IskraIcons.refresh,
          large: true,
          expand: true,
          onPressed: () => unawaited(flow.retry()),
        ),
        later,
      ],
      OnboardingError.permission => [
        IskraButton.primary(
          label: l10n.homeAllow,
          icon: IskraIcons.shield,
          large: true,
          expand: true,
          onPressed: () => unawaited(flow.retry()),
        ),
        later,
      ],
      OnboardingError.noReply || OnboardingError.stopped => [
        IskraButton.primary(
          label: l10n.homeRetry,
          icon: IskraIcons.refresh,
          large: true,
          expand: true,
          onPressed: () => unawaited(flow.retry()),
        ),
        later,
      ],
      OnboardingError.check ||
      OnboardingError.tunnel ||
      OnboardingError.around => [
        IskraButton.primary(
          label: l10n.homeRetry,
          icon: IskraIcons.refresh,
          large: true,
          expand: true,
          onPressed: () => unawaited(flow.retry()),
        ),
        IskraButton.secondary(
          label: l10n.homeDiagnostics,
          icon: IskraIcons.activity,
          large: true,
          expand: true,
          onPressed: () => IskraRoutes.openDiagnostics(context),
        ),
        later,
      ],
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        IskraSpace.s4,
        IskraSpace.pageX,
        IskraSpace.s6,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: IskraSpace.s3_5,
          children: [
            const IskraIconPlate(
              icon: IskraIcons.warning,
              tone: IskraTone.warn,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: IskraType.title.copyWith(color: t.text),
                    ),
                  ),
                  if (text != null) ...[
                    const SizedBox(height: IskraSpace.s1_5),
                    Text(text, style: IskraType.bodyS.copyWith(color: t.text2)),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: IskraSpace.s6),
        OnboardingSteps(state: state),
        const SizedBox(height: IskraSpace.s6),
        Column(spacing: IskraSpace.s2, children: actions),
      ],
    );
  }
}

/// The four steps of the first connection, each ok, failed, running or
/// still waiting.
class OnboardingSteps extends StatelessWidget {
  final OnboardingState state;

  const OnboardingSteps({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    String? value(OnboardingStep step) {
      final s = state.step(step);
      return switch ((step, s)) {
        (OnboardingStep.link, OnboardingStepState.ok) =>
          state.noServers ? l10n.homeStepNoServers : state.linkValue,
        (OnboardingStep.link, OnboardingStepState.failed) =>
          switch (state.error) {
            OnboardingError.noReply => l10n.homeStepNotApplied,
            OnboardingError.network => l10n.homeStepLinkNetwork,
            _ => l10n.homeStepLinkFailed,
          },
        (OnboardingStep.permission, OnboardingStepState.ok) =>
          state.portOnly ? l10n.homeStepNotNeeded : l10n.homeStepGranted,
        (OnboardingStep.permission, OnboardingStepState.failed) =>
          l10n.homeStepNotGranted,
        (OnboardingStep.tunnel, OnboardingStepState.ok) =>
          state.portOnly ? l10n.homeStepPortOnly : l10n.homeStepTunnelUp,
        // As the card above says it.
        (OnboardingStep.internet, OnboardingStepState.failed) =>
          switch (state.error) {
            OnboardingError.around => l10n.homeStepAround,
            OnboardingError.tunnel => l10n.homeStepTunnelBroken,
            _ => l10n.homeStepNoAnswer,
          },
        _ => null,
      };
    }

    final titles = {
      // «Ссылка распознана» reads wrong beside a cross.
      OnboardingStep.link:
          state.step(OnboardingStep.link) != OnboardingStepState.failed
          ? l10n.homeStepLink
          : switch (state.error) {
              OnboardingError.noReply => l10n.homeStepProfileTitle,
              OnboardingError.network => l10n.homeStepSubscriptionTitle,
              _ => l10n.homeStepLinkTitle,
            },
      OnboardingStep.permission: l10n.homeStepPermission,
      OnboardingStep.tunnel: l10n.homeStepTunnel,
      OnboardingStep.internet: state.portOnly
          ? l10n.homeStepInternetProxy
          : l10n.homeStepInternet,
    };
    return IskraCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final step in OnboardingStep.values) ...[
            if (step != OnboardingStep.link) Divider(height: 1, color: t.line),
            _StepRow(
              title: titles[step]!,
              value: value(step),
              state: state.step(step),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String title;
  final String? value;
  final OnboardingStepState state;

  // The least a value gets.
  static const _valueWidth = 72.0;

  const _StepRow({required this.title, this.value, required this.state});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final (fg, bg) = switch (state) {
      OnboardingStepState.ok => (t.ok, t.okSoft),
      OnboardingStepState.failed => (t.danger, t.dangerSoft),
      OnboardingStepState.running => (t.text2, t.raised),
      OnboardingStepState.waiting => (t.text3, t.raised),
    };
    final mark = switch (state) {
      OnboardingStepState.ok => IskraIcon(
        IskraIcons.check,
        size: 16,
        strokeWidth: 2.6,
        color: fg,
      ),
      OnboardingStepState.failed => IskraIcon(
        IskraIcons.close,
        size: 16,
        strokeWidth: 2.6,
        color: fg,
      ),
      OnboardingStepState.running => const IskraSpinner(small: true),
      OnboardingStepState.waiting => null,
    };
    final l10n = AppLocalizations.of(context);
    final said = switch (state) {
      OnboardingStepState.waiting => l10n.homeStepWaiting,
      OnboardingStepState.running => l10n.homeStepRunning,
      OnboardingStepState.ok => l10n.homeStepDone,
      OnboardingStepState.failed => l10n.homeStepFailed,
    };
    // TalkBack hears the step's state, which the screen shows as a mark.
    return Semantics(
      container: true,
      label: [title, said, ?value].join(', '),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: IskraSize.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: IskraSpace.s4,
            vertical: IskraSpace.s2_5,
          ),
          child: Row(
            spacing: IskraSpace.s3,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: mark,
              ),
              Expanded(
                // The title takes the width it needs and the value what is
                // left; only large text makes the title wrap.
                child: LayoutBuilder(
                  builder: (context, box) => Row(
                    spacing: IskraSpace.s3,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: value == null
                              ? box.maxWidth
                              : box.maxWidth - IskraSpace.s3 - _valueWidth,
                        ),
                        child: Text(
                          title,
                          style: IskraType.body
                              .weight(FontWeight.w500)
                              .copyWith(
                                color: state == OnboardingStepState.waiting
                                    ? t.text2
                                    : t.text,
                              ),
                        ),
                      ),
                      if (value != null)
                        Expanded(
                          child: Text(
                            value!,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IskraType.bodyS
                                .weight(FontWeight.w500)
                                .copyWith(
                                  color: state == OnboardingStepState.failed
                                      ? t.danger
                                      : t.text2,
                                ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
