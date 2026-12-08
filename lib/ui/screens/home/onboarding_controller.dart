// First run: the pasted link becomes a profile, the tunnel comes up and a
// page loads through it. Each step is shown, and a failure names its step.

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/quickstart_verification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tunnel_control.dart';

enum OnboardingStep { link, permission, tunnel, internet }

enum OnboardingStepState { waiting, running, ok, failed }

/// Which of the three failures stopped onboarding.
enum OnboardingError {
  /// Nothing in the text imports → «Изменить».
  link,

  /// Android did not let the VPN start → «Разрешить».
  permission,

  /// The tunnel is up but no page loads → «Повторить», «Диагностика».
  check,
}

class OnboardingState {
  /// The check screen is showing; false shows the input screen.
  final bool active;

  /// The submitted text, kept for «Изменить».
  final String text;
  final Map<OnboardingStep, OnboardingStepState> steps;

  /// «vless · qde-xhttp».
  final String? linkValue;

  /// The server's name for the lines that mention it.
  final String? serverName;
  final OnboardingError? error;

  /// Why the link did not import.
  final String? reason;

  const OnboardingState({
    this.active = false,
    this.text = '',
    this.steps = const {},
    this.linkValue,
    this.serverName,
    this.error,
    this.reason,
  });

  OnboardingStepState step(OnboardingStep s) =>
      steps[s] ?? OnboardingStepState.waiting;

  bool get busy =>
      active &&
      error == null &&
      steps.values.any((s) => s == OnboardingStepState.running);

  OnboardingState copyWith({
    Map<OnboardingStep, OnboardingStepState>? steps,
    String? linkValue,
    String? serverName,
    OnboardingError? error,
    String? reason,
  }) => OnboardingState(
    active: active,
    text: text,
    steps: {...this.steps, ...?steps},
    linkValue: linkValue ?? this.linkValue,
    serverName: serverName ?? this.serverName,
    error: error,
    reason: reason,
  );
}

/// What onboarding needs from the app; tests pass a fake.
abstract class OnboardingPort {
  Future<Profile> importText(String text);

  /// Makes [profile] the current one and applies it.
  Future<void> activate(Profile profile);

  TunnelControl get tunnel;

  /// Probes through the tunnel; true when a page loaded.
  Future<bool> verify();
}

final onboardingPortProvider = Provider<OnboardingPort>(_AppOnboardingPort.new);

class _AppOnboardingPort implements OnboardingPort {
  final Ref _ref;

  _AppOnboardingPort(this._ref);

  @override
  Future<Profile> importText(String text) =>
      appController.importProfileText(text);

  @override
  Future<void> activate(Profile profile) async {
    appController.putProfile(profile);
    _ref.read(currentProfileIdProvider.notifier).value = profile.id;
    await appController.applyProfile(force: true);
  }

  @override
  TunnelControl get tunnel => _ref.read(tunnelControlProvider);

  @override
  Future<bool> verify() async {
    final check = _ref.read(quickStartVerificationProvider.notifier);
    await check.run();
    return _ref.read(quickStartVerificationProvider) ==
        QuickStartVerifyStatus.verified;
  }
}

/// «vless · qde-xhttp» for a share link, «https · host» for a subscription.
({String value, String name}) describeImported(String text, Profile profile) {
  final t = text.trim();
  if (isSubscriptionUrl(t)) {
    final host = Uri.tryParse(t)?.host ?? '';
    return (value: 'https · $host', name: profile.realLabel);
  }
  final link = parseShareLink(t);
  final type = link?['type'] as String?;
  final name = (link?['name'] as String?)?.trim();
  if (type != null && name != null && name.isNotEmpty) {
    return (value: '$type · $name', name: name);
  }
  return (value: profile.realLabel, name: profile.realLabel);
}

class Onboarding extends Notifier<OnboardingState> {
  // Each run gets a number; a step that finishes after a newer run started
  // (or a cancel) is dropped instead of overwriting it.
  int _run = 0;

  @override
  OnboardingState build() => const OnboardingState();

  OnboardingPort get _port => ref.read(onboardingPortProvider);

  Future<void> submit(String text) async {
    final t = text.trim();
    if (t.isEmpty || state.busy) return;
    final run = ++_run;
    state = OnboardingState(
      active: true,
      text: t,
      steps: const {OnboardingStep.link: OnboardingStepState.running},
    );
    final Profile profile;
    try {
      profile = await _port.importText(t);
    } on ProfileImportError catch (e) {
      if (run != _run) return;
      state = state.copyWith(
        steps: {OnboardingStep.link: OnboardingStepState.failed},
        error: OnboardingError.link,
        reason: e.reason,
      );
      return;
    }
    if (run != _run) return;
    final described = describeImported(t, profile);
    state = state.copyWith(
      steps: {OnboardingStep.link: OnboardingStepState.ok},
      linkValue: described.value,
      serverName: described.name,
    );
    await _port.activate(profile);
    if (run != _run) return;
    await _connect(run);
  }

  Future<void> _connect(int run) async {
    state = state.copyWith(
      steps: {
        OnboardingStep.permission: OnboardingStepState.running,
        OnboardingStep.tunnel: OnboardingStepState.waiting,
        OnboardingStep.internet: OnboardingStepState.waiting,
      },
    );
    final up = await _port.tunnel.start();
    if (run != _run) return;
    if (!up) {
      state = state.copyWith(
        steps: {OnboardingStep.permission: OnboardingStepState.failed},
        error: OnboardingError.permission,
      );
      return;
    }
    await _verify(run);
  }

  Future<void> _verify(int run) async {
    state = state.copyWith(
      steps: {
        OnboardingStep.permission: OnboardingStepState.ok,
        OnboardingStep.tunnel: OnboardingStepState.ok,
        OnboardingStep.internet: OnboardingStepState.running,
      },
    );
    final ok = await _port.verify();
    if (run != _run) return;
    if (!ok) {
      state = state.copyWith(
        steps: {OnboardingStep.internet: OnboardingStepState.failed},
        error: OnboardingError.check,
      );
      return;
    }
    // Done: Home takes over and shows «Подключено».
    state = const OnboardingState();
  }

  /// «Разрешить» and «Повторить»: the tunnel again, or only the check when
  /// the tunnel is still up.
  Future<void> retry() async {
    if (!state.active || state.busy) return;
    final run = ++_run;
    if (state.error == OnboardingError.check && _port.tunnel.isStart) {
      await _verify(run);
    } else {
      await _connect(run);
    }
  }

  /// «Изменить»: back to the input with the text kept.
  void edit() {
    _run++;
    state = OnboardingState(text: state.text);
  }

  /// «Отменить» and «Позже»: stops the start; a saved profile stays.
  Future<void> cancel() async {
    final wasBusy = state.busy;
    _run++;
    state = const OnboardingState();
    if (wasBusy) await _port.tunnel.stop();
  }
}

final onboardingProvider = NotifierProvider<Onboarding, OnboardingState>(
  Onboarding.new,
);
