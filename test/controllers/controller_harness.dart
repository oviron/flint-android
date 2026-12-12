import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/core/port_gate.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/config_transactions.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart';

import '../helpers/socket_port_probe.dart';

// Drives the real controller code through a provider graph whose platform is
// fake: the core, the service and the coordinator of accepted configs answer
// as told and write down what they were asked, in one list, in order.

/// What the platform was asked, in order.
final calls = <String>[];

const profileYaml = '''
mixed-port: 7890
proxies:
  - {name: node, type: ss, server: 192.0.2.1, port: 8388, cipher: aes-128-gcm, password: made-up}
proxy-groups:
  - {name: PROXY, type: select, proxies: [node]}
rules:
  - MATCH,PROXY
''';

const first = Profile(id: 1, label: 'First', autoUpdateDuration: Duration.zero);
const second = Profile(
  id: 2,
  label: 'Second',
  autoUpdateDuration: Duration.zero,
);

class FakeCore extends Fake implements CoreController {
  bool connected = true;

  @override
  bool get isCompleted => connected;

  @override
  Future<void> get pendingTrafficReset async {}

  /// Holds the core's connection until it completes, for a launch caught
  /// midway.
  Completer<void>? holdPreload;

  /// What the next connection says: '' when it connects.
  String preloadAnswer = '';

  @override
  Future<String> preload(SharedState state) async {
    calls.add('core.preload');
    await holdPreload?.future;
    connected = preloadAnswer.isEmpty;
    return preloadAnswer;
  }

  @override
  Future<bool> get isInit async => true;

  @override
  Future<bool> init(int version) async => true;

  @override
  Future<void> shutdown(bool isUser) async {
    calls.add('core.shutdown');
    connected = false;
    listening = false;
  }

  @override
  Future<void> destroy() async => calls.add('core.destroy');

  @override
  Future<Map<String, dynamic>> getConfigWithData(String data) async =>
      decodeYamlMap(data);

  @override
  Future<List<Group>> getProxiesGroups({
    required ProxiesSortType sortType,
    required DelayMap delayMap,
    required Map<String, String> selectedMap,
    required String defaultTestUrl,
  }) async => const [
    Group(
      type: GroupType.Selector,
      name: 'PROXY',
      all: [Proxy(name: 'node', type: 'Shadowsocks')],
    ),
  ];

  @override
  Future<List<ExternalProvider>> getExternalProviders() async => const [];

  /// Whether the listeners open their port when started.
  bool listenersStart = true;

  /// Whether the listeners are open now.
  bool listening = false;

  /// Holds the listeners' start until it completes.
  Completer<void>? holdListeners;

  /// The answers of the next listener starts, in turn, before
  /// [listenersStart].
  final listenerAnswers = <bool>[];

  @override
  Future<({bool started, bool taken})> startListener({
    required PortUse port,
  }) async {
    calls.add('core.startListener');
    final hold = holdListeners;
    holdListeners = null;
    await hold?.future;
    final started = listenerAnswers.isNotEmpty
        ? listenerAnswers.removeAt(0)
        : listenersStart;
    if (started) listening = true;
    return (started: started, taken: false);
  }

  /// What the next listeners' stop throws, as a core that stopped
  /// answering would.
  Object? stopListenerThrows;

  /// Holds the next listeners' stop until it completes.
  Completer<void>? holdStopListener;

  @override
  Future<bool> stopListener() async {
    calls.add('core.stopListener');
    final hold = holdStopListener;
    holdStopListener = null;
    await hold?.future;
    listening = false;
    if (stopListenerThrows case final error?) {
      stopListenerThrows = null;
      throw error;
    }
    return true;
  }

  @override
  Future<void> resetTraffic() async => calls.add('core.resetTraffic');

  @override
  void closeAllConnections() => calls.add('core.closeAllConnections');

  @override
  void forwardHostLog({
    required LogLevel level,
    required String tag,
    required String payload,
  }) {}
}

class FakeService extends Fake implements Service {
  DateTime? runTime;
  var _own = 0;

  @override
  int ownRequest() => --_own;

  @override
  void awaitStart(int? request) {}

  /// What the next start throws, as a binder that went away would.
  Object? startThrows;

  /// Whether each start was an atomic VPN rebuild.
  final startRebuilds = <bool>[];

  @override
  Future<bool> start(int request, {bool rebuild = false}) async {
    calls.add('service.start');
    startRebuilds.add(rebuild);
    if (startThrows case final error?) {
      startThrows = null;
      throw error;
    }
    if (nativeStarting) nativeTakeovers++;
    nativeStarting = false;
    runTime = DateTime.now();
    return true;
  }

  /// A start the service began itself (a restore, the tile's without the
  /// app), waiting for Android's consent: Dart sees only its phase. A stop
  /// cancels it, as the service's start ticket is.
  bool nativeStarting = false;

  /// The stops that cancelled such a start.
  var nativeCancels = 0;

  /// The app's starts that took over such a start.
  var nativeTakeovers = 0;

  /// Android's consent given: true when the service's own start comes up.
  bool consent() {
    if (!nativeStarting) return false;
    nativeStarting = false;
    runTime = DateTime.now();
    return true;
  }

  /// Whether each stop sent kept the service's recovery armed (a rebuild's).
  final stops = <bool>[];

  /// The number each stop was sent with.
  final stopRequests = <int>[];

  /// Holds a final stop (not a rebuild's) until it completes, as Android
  /// takes its time to answer.
  Completer<void>? holdFinalStop;

  @override
  Future<bool> stop(int request, {bool rebuild = false}) async {
    calls.add('service.stop');
    stops.add(rebuild);
    stopRequests.add(request);
    if (nativeStarting) nativeCancels++;
    nativeStarting = false;
    if (!rebuild) await holdFinalStop?.future;
    runTime = null;
    return true;
  }

  @override
  Future<String> syncState(SharedState state) async => '';

  @override
  Future<DateTime?> getRunTime() async => runTime;
}

/// The coordinator: takes every config but the profiles in [refuse], and
/// remembers the profile of the last one it took.
class FakeTransactions implements ConfigTransactions {
  final refuse = <int, String>{};
  int? acceptedProfileId;

  /// The accepted config, as the coordinator holds it now.
  AcceptedConfig? acceptedNow;

  /// Holds an apply in the core until it completes.
  Completer<void>? holdApply;

  /// Whether the coordinator finds the port of the next apply another
  /// program's; null when it tried none.
  bool? portTaken = false;

  /// The hot updates sent.
  final updates = <UpdateParams>[];
  var _generation = 0;

  @override
  Future<({ConfigOutcome outcome, int? previousProfileId, bool? taken})> apply({
    required String yaml,
    required AcceptedSnapshot snapshot,
    required SetupParams setup,
  }) async {
    final id = snapshot.profileId;
    calls.add('apply $id');
    if (holdApply case final hold?) {
      await hold.future;
      calls.add('apply $id answered');
    }
    final previous = acceptedProfileId;
    if (refuse[id] case final reason?) {
      return (
        outcome: ConfigRefused(reason),
        previousProfileId: previous,
        taken: portTaken,
      );
    }
    acceptedProfileId = id;
    return (
      outcome: ConfigAccepted(++_generation),
      previousProfileId: previous,
      taken: portTaken,
    );
  }

  @override
  Future<ConfigOutcome> update({
    required int base,
    required UpdateParams params,
    String? yaml,
    AcceptedSnapshot? snapshot,
    Set<int>? portsIfRan,
  }) async {
    updates.add(params);
    return ConfigAccepted(++_generation);
  }

  @override
  Future<AcceptedConfig> accepted() async =>
      acceptedNow ??
      AcceptedConfig(
        generation: _generation,
        yaml: null,
        snapshot: null,
        unknownOp: null,
      );

  @override
  Future<ConfigOutcome> writeAccepted(
    AcceptedSnapshot snapshot, {
    int? base,
    bool onlyIfAbsent = false,
  }) async => ConfigAccepted(_generation);

  @override
  Future<void> pruneNetworkRulesBundles(Set<String> keep) async {}
}

/// The dialogs over the app, with the notices it was asked to show kept.
class RecordingUi extends UiHost {
  final notices = <String>[];

  @override
  void showNotifier(String text, {MessageActionState? actionState}) {
    if (text.isNotEmpty) notices.add(text);
    super.showNotifier(text, actionState: actionState);
  }
}

/// The claims the app wrote itself, in order.
final claimRecords = <Set<int>>[];

// Every port is the core's own: nothing is probed on this machine.
class _OwnedPorts implements CorePortStore {
  @override
  Future<Set<int>> owned() async => {7890};

  @override
  Future<void> record(Set<int> ports) async => claimRecords.add(ports);
}

/// One test's graph and its fakes.
class Harness {
  final ProviderContainer container;
  final FakeCore core;
  final FakeService service;
  final FakeTransactions transactions;
  final RecordingUi ui;

  Harness._(
    this.container,
    this.core,
    this.service,
    this.transactions,
    this.ui,
  );

  AppController get controller => container.read(appControllerProvider);

  RunController get run => container.read(runControllerProvider);

  ProfileApplier get applier => container.read(profileApplierProvider);

  T read<T>(ProviderListenable<T> provider) => container.read(provider);
}

late Directory _home;

/// Points the app's files at a scratch directory and writes the profiles'
/// files there; once per test file, as the app keeps the first directory.
void setUpHome() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await AppLocalizations.load(const Locale('en'));
    appBuild = AppBuild(
      packageInfo: PackageInfo(
        appName: 'Flint',
        packageName: 'flint.test',
        version: '0.0.0',
        buildNumber: '0',
      ),
    );
    _home = await Directory.systemTemp.createTemp('flint_controller');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => _home.path,
        );
    final profiles = Directory(join(_home.path, profilesDirectoryName));
    await profiles.create();
    for (final profile in [first, second]) {
      await File(
        join(profiles.path, '${profile.id}.yaml'),
      ).writeAsString(profileYaml);
    }
    corePort = _OwnedPorts();
    portProbe = const SocketPortProbe();
  });
  tearDownAll(() => _home.delete(recursive: true));
  setUp(() {
    calls.clear();
    claimRecords.clear();
  });
}

Harness harness({
  AppSettingProps settings = const AppSettingProps(
    disclaimerAccepted: true,
    crashReports: false,
    usageStats: false,
  ),
  int? currentProfileId = 1,
  bool isInit = false,
  VpnProps vpn = defaultVpnProps,
  ClashConfig patch = defaultClashConfig,
  List<Override> overrides = const [],
}) {
  final core = FakeCore();
  final service = FakeService();
  final transactions = FakeTransactions();
  final ui = RecordingUi();
  final container = ProviderContainer(
    overrides: [
      ...buildAppStateOverrides(
        AppState(
          isInit: isInit,
          brightness: Brightness.dark,
          version: 34,
          requests: FixedList(10),
          logs: FixedList(10),
          traffics: FixedList(10),
          totalTraffic: const Traffic(),
          systemUiOverlayStyle: const SystemUiOverlayStyle(),
        ),
      ),
      ...buildConfigOverrides(
        Config(
          currentProfileId: currentProfileId,
          appSettingProps: settings,
          vpnProps: vpn,
          patchClashConfig: patch,
          themeProps: const ThemeProps(),
        ),
      ),
      profilesProvider.overrideWithBuild((_, _) => const [first, second]),
      scriptsProvider.overrideWithBuild((_, _) => Stream.value(const [])),
      for (final profile in [first, second])
        addedRuleStreamProvider(
          profile.id,
        ).overrideWith((_) => Stream.value(const [])),
      coreControllerProvider.overrideWithValue(core),
      servicePluginProvider.overrideWithValue(service),
      configTransactionsProvider.overrideWithValue(transactions),
      uiHostProvider.overrideWithValue(ui),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  return Harness._(container, core, service, transactions, ui);
}
