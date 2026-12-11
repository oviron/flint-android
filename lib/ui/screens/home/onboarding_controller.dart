// First run: the pasted link becomes a profile, the tunnel comes up and a
// page loads through it. Each step is shown, and a failure names its step.

import 'dart:async';
import 'dart:typed_data';

import 'package:flint/controllers/profiles_controller.dart';
import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/common/common.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/providers/profile_refusal.dart';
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

  /// The subscription did not download → «Изменить» or try again later.
  network,

  /// Android did not let the VPN start → «Разрешить».
  permission,

  /// The tunnel is up but no page loads → «Повторить», «Диагностика».
  check,

  /// The core reaches out, the phone's traffic does not pass through the
  /// tunnel → «Повторить», «Диагностика».
  tunnel,

  /// The page loaded, by another way than the tunnel → «Повторить»,
  /// «Диагностика».
  around,

  /// «Только порт» could not take its port, another program holds it →
  /// «Сменить порт».
  port,

  /// The core did not answer while applying; the profile is kept →
  /// «Повторить».
  noReply,

  /// The VPN was turned off while its connection was checked → «Повторить»
  /// connects again.
  stopped,
}

class OnboardingState {
  /// The check screen is showing; false shows the input screen.
  final bool active;

  /// The submitted text, kept for «Изменить».
  final String text;

  /// «Изменить» reopened the input, also when profiles already exist.
  final bool editing;

  /// The file the text came from, to name the profile after it.
  final String? label;
  final Map<OnboardingStep, OnboardingStepState> steps;

  /// «vless · qde-xhttp».
  final String? linkValue;

  /// The server's name for the lines that mention it.
  final String? serverName;
  final OnboardingError? error;

  /// Why the link did not import.
  final String? reason;

  /// The profile was applied but has no server: traffic follows its rules
  /// directly.
  final bool noServers;

  /// The start brought up only the proxy port («Только порт»): no VPN and
  /// no Android permission to claim.
  final bool portOnly;

  const OnboardingState({
    this.active = false,
    this.text = '',
    this.editing = false,
    this.label,
    this.portOnly = false,
    this.noServers = false,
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
    bool? portOnly,
    bool? noServers,
  }) => OnboardingState(
    active: active,
    text: text,
    label: label,
    portOnly: portOnly ?? this.portOnly,
    noServers: noServers ?? this.noServers,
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

  /// A file goes to the core as it is: the text recognisers are for links.
  Future<Profile> importFile(Uint8List bytes, String name);

  /// Makes [profile] the current one (or applies it again) and waits for
  /// the core. A refused profile is removed; one the core did not answer for
  /// is kept.
  Future<Activation> activate(Profile profile);

  TunnelControl get tunnel;

  /// The port «Только порт» found taken, if it did.
  int? get portTaken;

  /// Probes through the tunnel; true when a page loaded.
  Future<QuickStartVerifyStatus> verify();

  /// Asks Android, once, to let Flint run in the background: after the
  /// consent to the VPN and a check through it, so it covers neither.
  void askBatteryExemption();
}

final onboardingPortProvider = Provider<OnboardingPort>(_AppOnboardingPort.new);

class _AppOnboardingPort implements OnboardingPort {
  final Ref _ref;

  _AppOnboardingPort(this._ref);

  // A subscription with providers to fetch can take a while.
  static const _applyWait = Duration(minutes: 2);

  @override
  Future<Profile> importText(String text) =>
      _ref.read(profilesControllerProvider).importProfileText(text);

  @override
  Future<Profile> importFile(Uint8List bytes, String name) =>
      _ref.read(profilesControllerProvider).importProfileFile(bytes, name);

  @override
  Future<Activation> activate(Profile profile) async {
    // Selecting the profile applies it (fullSetup); wait for that apply
    // instead of running a second one. Already selected (a retry), it is
    // applied again directly.
    final applied =
        Completer<({String? failure, bool unanswered, bool noServers})>();
    final sub = _ref.listen(profileApplyResultProvider, (_, next) {
      if (next != null && next.profileId == profile.id) {
        if (!applied.isCompleted) {
          applied.complete((
            failure: next.failure,
            unanswered: next.unanswered,
            noServers: next.noServers,
          ));
        }
      }
    });
    try {
      if (_ref.read(currentProfileIdProvider) == profile.id) {
        unawaited(_ref.read(profileApplierProvider).applyProfile(force: true));
      } else {
        _ref.read(profilesControllerProvider).putProfile(profile);
        _ref.read(currentProfileIdProvider.notifier).value = profile.id;
      }
      return await settleImported(
        applied: applied.future,
        wait: _applyWait,
        discard: () =>
            _ref.read(profilesControllerProvider).deleteProfile(profile.id),
        timeoutReason: appLocalizations.homeApplyTimeout,
      );
    } finally {
      sub.close();
    }
  }

  @override
  TunnelControl get tunnel => _ref.read(tunnelControlProvider);

  @override
  int? get portTaken => _ref.read(portTakenProvider);

  @override
  Future<QuickStartVerifyStatus> verify() =>
      _ref.read(quickStartVerificationProvider.notifier).run();

  @override
  void askBatteryExemption() {
    final plugin = app;
    if (plugin != null) unawaited(overFlint(plugin.requestBatteryExemption));
  }
}

/// How an imported profile's apply ended: [failure] null when the core
/// took it; [kept] when it failed without the profile being at fault.
class Activation {
  final String? failure;
  final bool kept;

  /// Applied, but without a server: not a failure.
  final bool noServers;

  const Activation(this.failure, {this.kept = false, this.noServers = false});
}

/// Waits for the core's verdict on an imported profile. Only a refusal
/// removes it. A wait that runs out, or a core that did not reply, keeps
/// the saved and validated profile, to be applied again.
Future<Activation> settleImported({
  required Future<({String? failure, bool unanswered, bool noServers})> applied,
  required Duration wait,
  required Future<void> Function() discard,
  required String timeoutReason,
}) async {
  final result = await applied.timeout(
    wait,
    onTimeout: () =>
        (failure: timeoutReason, unanswered: true, noServers: false),
  );
  final failure = result.failure;
  if (failure == null) {
    return Activation(null, noServers: result.noServers);
  }
  if (result.unanswered) return Activation(failure, kept: true);
  await discard();
  return Activation(failure);
}

/// «vless · qde-xhttp» for a share link, «https · host» for a subscription
/// (with its own scheme).
({String value, String name}) describeImported(String text, Profile profile) {
  final t = text.trim();
  if (isSubscriptionUrl(t)) {
    final uri = Uri.tryParse(t);
    return (
      value: '${uri?.scheme ?? 'https'} · ${uri?.host ?? ''}',
      name: profile.realLabel,
    );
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
  bool _ownsStart = false;

  // The imported profile, to apply again after the core did not answer.
  Profile? _kept;

  @override
  OnboardingState build() => const OnboardingState();

  OnboardingPort get _port => ref.read(onboardingPortProvider);

  /// Imports [text] (a link or pasted profile) and checks the first
  /// connection step by step.
  Future<void> submit(String text) {
    final t = text.trim();
    if (t.isEmpty) return Future.value();
    return _start(
      text: t,
      import: () => _port.importText(t),
      describe: (profile) => describeImported(t, profile),
    );
  }

  /// The same steps for a file, named after it.
  Future<void> submitFile(Uint8List bytes, String name) => _start(
    label: name,
    import: () => _port.importFile(bytes, name),
    describe: (profile) => (value: name, name: profile.realLabel),
  );

  Future<void> _start({
    String text = '',
    String? label,
    required Future<Profile> Function() import,
    required ({String value, String name}) Function(Profile) describe,
  }) async {
    if (state.busy) return;
    final run = ++_run;
    // A tunnel an earlier attempt started is no longer this one's to stop.
    _ownsStart = false;
    state = OnboardingState(
      active: true,
      text: text,
      label: label,
      steps: const {OnboardingStep.link: OnboardingStepState.running},
    );
    final Profile profile;
    try {
      profile = await import();
    } on ProfileImportError catch (e) {
      if (run != _run) return;
      state = state.copyWith(
        steps: {OnboardingStep.link: OnboardingStepState.failed},
        error: e.network ? OnboardingError.network : OnboardingError.link,
        reason: e.reason,
      );
      return;
    }
    if (run != _run) return;
    final described = describe(profile);
    state = state.copyWith(
      steps: {OnboardingStep.link: OnboardingStepState.running},
      linkValue: described.value,
      serverName: described.name,
    );
    // The step stays running until the core has taken the profile: a
    // config it refuses is the link's failure, not the tunnel's.
    _kept = profile;
    await _apply(run, profile);
  }

  Future<void> _apply(int run, Profile profile) async {
    final activation = await _port.activate(profile);
    if (run != _run) return;
    final failure = activation.failure;
    if (failure != null) {
      state = state.copyWith(
        steps: {OnboardingStep.link: OnboardingStepState.failed},
        error: activation.kept ? OnboardingError.noReply : OnboardingError.link,
        reason: failure,
      );
      return;
    }
    state = state.copyWith(
      steps: {OnboardingStep.link: OnboardingStepState.ok},
      noServers: activation.noServers,
    );
    await _connect(run);
  }

  Future<void> _connect(int run) async {
    // Only a tunnel this attempt starts is this attempt's to stop.
    _ownsStart = !_port.tunnel.isStart;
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
      final taken = _port.portTaken;
      state = state.copyWith(
        steps: {OnboardingStep.permission: OnboardingStepState.failed},
        error: taken != null && !_port.tunnel.vpnEnabled
            ? OnboardingError.port
            : OnboardingError.permission,
        reason: taken?.toString(),
      );
      return;
    }
    state = state.copyWith(portOnly: !_port.tunnel.vpnEnabled);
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
    final verdict = await _port.verify();
    if (run != _run) return;
    if (verdict == QuickStartVerifyStatus.stopped) {
      // Not the server's fault: the tunnel it was checked through is gone.
      state = state.copyWith(
        steps: {
          OnboardingStep.tunnel: OnboardingStepState.failed,
          OnboardingStep.internet: OnboardingStepState.waiting,
        },
        error: OnboardingError.stopped,
      );
      return;
    }
    if (verdict != QuickStartVerifyStatus.verified) {
      state = state.copyWith(
        steps: {OnboardingStep.internet: OnboardingStepState.failed},
        error: switch (verdict) {
          QuickStartVerifyStatus.tunnelBroken => OnboardingError.tunnel,
          QuickStartVerifyStatus.around => OnboardingError.around,
          _ => OnboardingError.check,
        },
      );
      return;
    }
    // Done: Home takes over and shows «Подключено»; the tunnel is now
    // simply the running one.
    _ownsStart = false;
    _port.askBatteryExemption();
    state = const OnboardingState();
  }

  /// «Разрешить» and «Повторить»: the tunnel again, or only the check when
  /// the tunnel is still up.
  Future<void> retry() async {
    if (!state.active || state.busy) return;
    final run = ++_run;
    final kept = _kept;
    if (state.error == OnboardingError.noReply && kept != null) {
      state = state.copyWith(
        steps: {OnboardingStep.link: OnboardingStepState.running},
      );
      await _apply(run, kept);
    } else if (const {
          OnboardingError.check,
          OnboardingError.tunnel,
          OnboardingError.around,
        }.contains(state.error) &&
        _port.tunnel.isStart) {
      await _verify(run);
    } else {
      await _connect(run);
    }
  }

  /// «Изменить»: back to the input with the text kept.
  void edit() {
    _run++;
    state = OnboardingState(text: state.text, editing: true);
  }

  /// «Отменить» and «Позже»: stops a start this attempt made; a VPN that
  /// was already running stays, and a saved profile stays.
  Future<void> cancel() async {
    final stop = state.busy && _ownsStart;
    _run++;
    _ownsStart = false;
    state = const OnboardingState();
    if (stop) await _port.tunnel.stop();
  }
}

final onboardingProvider = NotifierProvider<Onboarding, OnboardingState>(
  Onboarding.new,
);
