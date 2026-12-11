import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/tunnel_phase.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/app.g.dart';

@Riverpod(keepAlive: true)
class Logs extends _$Logs with AutoDisposeNotifierMixin {
  @override
  FixedList<Log> build() {
    return FixedList(0);
  }

  void addLog(Log value) {
    final logLevel = ref.read(patchClashConfigProvider).logLevel;
    if (!logLevel.allows(value.logLevel)) return;
    this.value = state.copyWith()..add(value);
  }
}

@Riverpod(keepAlive: true)
class Requests extends _$Requests with AutoDisposeNotifierMixin {
  @override
  FixedList<TrackerInfo> build() {
    return FixedList(0);
  }

  void addRequest(TrackerInfo value) {
    this.value = state.copyWith()..add(value);
  }

  void clear() {
    value = state.copyWith()..clear();
  }
}

@Riverpod(keepAlive: true)
class Providers extends _$Providers with AutoDisposeNotifierMixin {
  @override
  List<ExternalProvider> build() {
    return [];
  }

  void setProvider(ExternalProvider? provider) {
    if (provider == null) return;
    final index = value.indexWhere(
      (item) => item.name == provider.name && item.type == provider.type,
    );
    if (index == -1) return;
    final newState = List<ExternalProvider>.from(value)..[index] = provider;
    value = newState;
  }
}

/// The profile the core ran when [providersProvider] was read: the cards
/// belong to it, whatever profile is selected or applied since.
@Riverpod(keepAlive: true)
class ProvidersProfileId extends _$ProvidersProfileId
    with AutoDisposeNotifierMixin {
  @override
  int? build() {
    return null;
  }
}

@Riverpod(keepAlive: true)
class Packages extends _$Packages with AutoDisposeNotifierMixin {
  @override
  List<Package> build() {
    return [];
  }
}

@Riverpod(keepAlive: true)
class SystemBrightness extends _$SystemBrightness
    with AutoDisposeNotifierMixin {
  @override
  Brightness build() {
    return Brightness.dark;
  }
}

@Riverpod(keepAlive: true)
class Traffics extends _$Traffics with AutoDisposeNotifierMixin {
  @override
  FixedList<Traffic> build() {
    return FixedList(0);
  }

  void addTraffic(Traffic value) {
    this.value = state.copyWith()..add(value);
  }

  void clear() {
    value = state.copyWith()..clear();
  }
}

@Riverpod(keepAlive: true)
class TotalTraffic extends _$TotalTraffic with AutoDisposeNotifierMixin {
  @override
  Traffic build() {
    return const Traffic();
  }
}

@Riverpod(keepAlive: true)
class LocalIp extends _$LocalIp with AutoDisposeNotifierMixin {
  @override
  String? build() {
    return null;
  }
}

@Riverpod(keepAlive: true)
class Init extends _$Init with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return false;
  }
}

@Riverpod(keepAlive: true)
class CurrentPageLabel extends _$CurrentPageLabel
    with AutoDisposeNotifierMixin {
  @override
  PageLabel build() {
    return PageLabel.dashboard;
  }
}

@Riverpod(keepAlive: true)
class CheckIpNum extends _$CheckIpNum with AutoDisposeNotifierMixin {
  @override
  int build() {
    return 0;
  }

  int add() => state++;
}

@Riverpod(keepAlive: true)
class BackBlock extends _$BackBlock with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return false;
  }

  /// Lifts the block, unless the app went away first.
  void release() {
    if (ref.mounted) value = false;
  }
}

@Riverpod(keepAlive: true)
class Version extends _$Version with AutoDisposeNotifierMixin {
  @override
  int build() {
    return 0;
  }
}

@Riverpod(keepAlive: true)
class Groups extends _$Groups with AutoDisposeNotifierMixin {
  @override
  List<Group> build() {
    return [];
  }
}

/// The profile the core last answered with its groups for. Until it is the
/// current one, the groups shown may be a snapshot or none yet, and an empty
/// list does not say the profile has no servers.
@Riverpod(keepAlive: true)
class GroupsReadFor extends _$GroupsReadFor with AutoDisposeNotifierMixin {
  @override
  int? build() => null;
}

/// Delay tests in flight. The groups poll waits for them: a re-sort by delay
/// would move a spinning tile, and a new pick would land before its delays.
class DelayTests extends Notifier<int> {
  @override
  int build() => 0;

  /// Runs [test] counted as in flight.
  Future<T> during<T>(Future<T> Function() test) async {
    state++;
    try {
      return await test();
    } finally {
      if (ref.mounted) state--;
    }
  }
}

final delayTestsProvider = NotifierProvider<DelayTests, int>(DelayTests.new);

@Riverpod(keepAlive: true)
class DelayDataSource extends _$DelayDataSource with AutoDisposeNotifierMixin {
  @override
  DelayMap build() {
    return {};
  }

  void setDelay(Delay delay) => setDelays([delay]);

  // One assignment for a whole batch, so a group test lands as one rebuild.
  void setDelays(Iterable<Delay> delays) {
    DelayMap? next;
    for (final delay in delays) {
      if ((next ?? state)[delay.url]?[delay.name] == delay.value) continue;
      next ??= Map.of(state);
      next[delay.url] = {...?next[delay.url], delay.name: delay.value};
    }
    if (next != null) value = next;
  }
}

@Riverpod(keepAlive: true)
class SystemUiOverlayStyleState extends _$SystemUiOverlayStyleState
    with AutoDisposeNotifierMixin {
  @override
  SystemUiOverlayStyle build() {
    return const SystemUiOverlayStyle();
  }
}

@Riverpod(name: 'coreStatusProvider', keepAlive: true)
class _CoreStatus extends _$CoreStatus with AutoDisposeNotifierMixin {
  @override
  CoreStatus build() {
    return CoreStatus.disconnected;
  }
}

@Riverpod(keepAlive: true)
class Loading extends _$Loading with AutoDisposeNotifierMixin {
  /// How long a load shows at least: one that ends sooner would flash the
  /// spinner for a frame, which reads as a glitch.
  static const minShown = Duration(seconds: 1);

  Timer? _minimum;
  bool _stopped = false;

  @override
  bool build(LoadingTag tag) {
    ref.onDispose(() => _minimum?.cancel());
    return false;
  }

  void start() {
    _minimum?.cancel();
    _stopped = false;
    _minimum = Timer(minShown, () {
      _minimum = null;
      if (_stopped) value = false;
    });
    value = true;
  }

  Future<void> stop() async {
    if (_minimum?.isActive ?? false) {
      _stopped = true;
      return;
    }
    value = false;
  }
}

/// Where the app is in its lifecycle, as Flutter tells it; null before it
/// has said. A provider, so what depends on it is tested without a binding.
class AppLifecycle extends Notifier<AppLifecycleState?> {
  @override
  AppLifecycleState? build() {
    final listener = AppLifecycleListener(onStateChange: (s) => state = s);
    ref.onDispose(listener.dispose);
    return WidgetsBinding.instance.lifecycleState;
  }
}

final appLifecycleProvider = NotifierProvider<AppLifecycle, AppLifecycleState?>(
  AppLifecycle.new,
);

@riverpod
class IsUpdating extends _$IsUpdating with AutoDisposeNotifierMixin {
  @override
  bool build(String name) {
    return false;
  }
}

@Riverpod(keepAlive: true)
class NetworkDetection extends _$NetworkDetection
    with AutoDisposeNotifierMixin {
  bool? _preIsStart;
  CancelToken? _cancelToken;
  int _generation = 0;
  Timer? _brokenRecheck;
  bool _inFront = true;
  final _check = Debouncer('checking the IP', delay: commonDuration);

  /// How often a tunnel that passes nothing is checked again, so the state
  /// clears by itself once traffic goes through. Only while the app is in
  /// front: in the background nobody reads the answer, and coming back
  /// checks anyway.
  static const brokenRecheckEvery = Duration(seconds: 12);

  @override
  NetworkDetectionState build() {
    // The tunnel went up or down: the last answer no longer says where
    // traffic goes, and a check still in flight answers for the old state.
    ref.listen(isStartProvider, (prev, next) {
      if (prev != next) _drop();
    });
    // A check that ran while Android's dialog was open or a restore was
    // under way went the direct way: check again once that wait is over.
    ref.listen(tunnelPhaseProvider, (prev, next) {
      if (prev != next && next == TunnelPhase.none) recheck();
    });
    // While the tunnel passes nothing, look again now and then, keeping
    // what is shown until the answer differs.
    listenSelf((_, next) => _followBroken(next));
    final lifecycle = ref.read(appLifecycleProvider);
    _inFront = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    ref.listen(appLifecycleProvider, (_, next) {
      _inFront = next == AppLifecycleState.resumed;
      _followBroken(state);
    });
    ref.onDispose(() {
      _check.cancel();
      _brokenRecheck?.cancel();
    });
    return const NetworkDetectionState(isLoading: true, ipInfo: null);
  }

  void _followBroken(NetworkDetectionState now) {
    if (!_inFront || now.isLoading || now.route != CheckRoute.tunnelBroken) {
      _brokenRecheck?.cancel();
      _brokenRecheck = null;
      return;
    }
    _brokenRecheck ??= Timer(brokenRecheckEvery, () {
      _brokenRecheck = null;
      unawaited(_checkIp(quiet: true));
    });
  }

  /// Whether a tunnel that passes nothing is due to be checked again.
  @visibleForTesting
  bool get recheckDue => _brokenRecheck?.isActive ?? false;

  void _drop() {
    _generation++;
    _cancelToken?.cancel();
    state = const NetworkDetectionState(isLoading: true, ipInfo: null);
  }

  /// Drops the last answer and checks again: the tunnel's state changed in
  /// a way the app did not see as a start or stop.
  void recheck() {
    _drop();
    startCheck();
  }

  void startCheck() {
    _check(_checkIp);
  }

  /// A [quiet] check keeps the last answer on screen until its own comes.
  Future<void> _checkIp({bool quiet = false}) async {
    final isInit = ref.read(initProvider);
    if (!isInit) return;
    final isStart = ref.read(isStartProvider);
    if (!isStart && _preIsStart == false && state.ipInfo != null) return;

    // Monotonic generation counter instead of a millisecond timestamp: two
    // calls within the same ms get distinct generations, so the stale-callback
    // guard below remains reliable.
    final gen = ++_generation;
    _cancelToken?.cancel();
    _cancelToken = CancelToken();
    commonPrint.log('checkIp start');
    if (!quiet) state = state.copyWith(isLoading: true, ipInfo: null);
    _preIsStart = isStart;
    final ranUnder = ref.read(runStateProvider).startTime;
    final (result: res, :route) = await request.checkRoute(
      cancelToken: _cancelToken,
    );
    if (gen != _generation) return; // a newer _checkIp() has started
    state = checkedIp(res, route: route, ranUnder: ranUnder);
    // The same answer again changes no state, so nothing else would.
    _followBroken(state);
    // A tunnel up that passes nothing: set it up again, once a connection.
    // The tunnel that comes up is checked again (applyRunState).
    if (route == CheckRoute.tunnelBroken &&
        ref.read(tunnelRecreateProvider.notifier).ask()) {
      commonPrint.log('tunnel passes no traffic: setting it up again');
    }
  }
}

/// [route]: how its answer came ([routeOfCheck]).
NetworkDetectionState checkedIp(
  Result<IpInfo?> res, {
  CheckRoute route = CheckRoute.none,
  DateTime? ranUnder,
}) => NetworkDetectionState(
  // A probe that could not go through the tunnel yet has no answer: the
  // apply that blocked it checks again when it is done.
  isLoading: res.isError && res.message == checkIpBusy,
  ipInfo: res.isError ? null : res.data,
  route: route,
  ranUnder: ranUnder,
);

/// Whether a finished check got an answer through what runs: the exit is
/// up. A tunnel that passes nothing is no answer.
bool exitAnswered(NetworkDetectionState state) =>
    !state.isLoading &&
    state.ipInfo != null &&
    state.route != CheckRoute.tunnelBroken;

List<Override> buildAppStateOverrides(AppState appState) {
  return [
    initProvider.overrideWithBuild((_, _) => appState.isInit),
    backBlockProvider.overrideWithBuild((_, _) => appState.backBlock),
    currentPageLabelProvider.overrideWithBuild((_, _) => appState.pageLabel),
    packagesProvider.overrideWithBuild((_, _) => appState.packages),
    delayDataSourceProvider.overrideWithBuild((_, _) => appState.delayMap),
    groupsProvider.overrideWithBuild((_, _) => appState.groups),
    checkIpNumProvider.overrideWithBuild((_, _) => appState.checkIpNum),
    systemBrightnessProvider.overrideWithBuild((_, _) => appState.brightness),
    providersProvider.overrideWithBuild((_, _) => appState.providers),
    localIpProvider.overrideWithBuild((_, _) => appState.localIp),
    requestsProvider.overrideWithBuild((_, _) => appState.requests),
    versionProvider.overrideWithBuild((_, _) => appState.version),
    logsProvider.overrideWithBuild((_, _) => appState.logs),
    trafficsProvider.overrideWithBuild((_, _) => appState.traffics),
    totalTrafficProvider.overrideWithBuild((_, _) => appState.totalTraffic),
    systemUiOverlayStyleStateProvider.overrideWithBuild(
      (_, _) => appState.systemUiOverlayStyle,
    ),
    coreStatusProvider.overrideWithBuild((_, _) => appState.coreStatus),
  ];
}
