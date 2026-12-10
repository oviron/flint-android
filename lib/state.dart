import 'dart:async';
import 'dart:convert';
// dart:ffi only here to type-check flutter_js's `rawResult` which is a native
// Pointer on some platforms; needed by handleEvaluate's switch below.
import 'dart:ffi' as ffi;

import 'package:animations/animations.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flint/core/port_gate.dart';
import 'package:flint/core/core.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/app.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/providers/database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_js/flutter_js.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'common/common.dart';
import 'database/database.dart';
import 'l10n/l10n.dart';
import 'models/models.dart';
import 'ui/iskra/iskra.dart';

typedef UpdateTasks = List<FutureOr<void> Function()>;

/// The channel a build was made for (`APP_ENV`); a local build is dev.
enum BuildChannel { stable, canary, dev }

class GlobalState {
  static GlobalState? _instance;
  final navigatorKey = GlobalKey<NavigatorState>();
  Timer? timer;
  final BuildChannel buildChannel = switch (const String.fromEnvironment(
    'APP_ENV',
  )) {
    'stable' => BuildChannel.stable,
    'canary' => BuildChannel.canary,
    _ => BuildChannel.dev,
  };

  /// Any build but a stable release.
  bool get isPre => buildChannel != BuildChannel.stable;
  late final PackageInfo packageInfo;
  // The default until the system's accent is read: the plugin can throw, and
  // the theme reads this either way.
  Color accentColor = const Color(defaultPrimaryColor);
  bool needInitStatus = true;
  // The primary color of the wallpaper palette, per brightness.
  ({Color light, Color dark})? wallpaperPrimary;
  DateTime? startTime;
  // Start/stop requests run in call order: a stop's awaits overlapping the next
  // start's could otherwise reach the service after it.
  final statusQueue = SerialQueue();

  // The tunnel was running when the core's process died; a restart of the
  // core brings it back. Cleared once a tunnel is up again or by a stop
  // asked for, so a refused consent or a stop by hand is never undone.
  bool tunnelLostToCrash = false;
  UpdateTasks tasks = [];
  SetupState? lastSetupState;
  VpnState? lastVpnState;
  // Baked into the tunnel at establish and written by the Android side, keyed
  // by the tunnel's start time; null while down.
  AccessControlProps? tunnelAccessControl;
  DateTime? tunnelAccessControlStart;
  // The one lane for what reads, writes or applies a profile: config applies,
  // editor saves, subscription updates and the Network Rules bake. A slower
  // apply cannot land after a newer one, an edit never puts a file back over
  // one saved meanwhile, and an apply that updates its subscription on the way
  // runs that inside its own turn.
  final profileQueue = SerialQueue();

  // Counter reading taken when the tunnel came up, so usage can be reported for
  // this session. Null after a cold start into a running tunnel — the baseline
  // is gone with the old isolate, and we say so rather than invent one.
  HealthStats? healthBaseline;

  // Set while a profile apply is rebuilding the core config: the IP check and
  // the updater's second try wait for it.
  bool bootstrappingConfig = false;

  // The port last handed to the core, by a config or an update. Whether the
  // core holds it is the claim in `corePort`.
  int? listenedPort;

  // Whether the LAN could use the port, as last handed to the core with it.
  bool? listenedLan;

  // The config the core took last in this session (config.yaml holds it for
  // a start without the app), with the hot changes it took since; null before
  // one was taken, when a start applies one first.
  Map<String, dynamic>? startConfig;

  // The profile [startConfig] belongs to.
  int? startConfigProfileId;

  // Delay tests in flight. The groups poll waits for them: a re-sort by delay
  // would move a spinning tile, and a new pick would land before its delays.
  int delayTests = 0;

  GlobalState._internal();

  factory GlobalState() {
    _instance ??= GlobalState._internal();
    return _instance!;
  }

  Future<ProviderContainer> init(int version) async {
    await _initDynamicColor();
    return await _initData(version);
  }

  Future<void> _initDynamicColor() async {
    try {
      final palette = await DynamicColorPlugin.getCorePalette();
      if (palette != null) {
        wallpaperPrimary = (
          light: palette.toColorScheme().primary,
          dark: palette.toColorScheme(brightness: Brightness.dark).primary,
        );
      }
      final accent = await DynamicColorPlugin.getAccentColor();
      if (accent != null) accentColor = accent;
    } catch (e) {
      commonPrint.log('dynamic color unavailable: $e');
    }
  }

  Future<ProviderContainer> _initData(int version) async {
    final appState = AppState(
      brightness: WidgetsBinding.instance.platformDispatcher.platformBrightness,
      version: version,
      requests: FixedList(maxLength),
      logs: FixedList(maxLength),
      traffics: FixedList(30),
      totalTraffic: const Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    final appStateOverrides = buildAppStateOverrides(appState);
    packageInfo = await PackageInfo.fromPlatform();
    runningPackageName = packageInfo.packageName;
    final configMap = await preferences.getConfigMap();
    final config = await migrateStoredConfig(configMap);
    final configOverrides = buildConfigOverrides(config);
    final overrides = <Override>[...appStateOverrides, ...configOverrides];
    final container = ProviderContainer(overrides: overrides);
    final profiles = await database.profilesDao.all().get();
    container.read(profilesProvider.notifier).setAndReorder(profiles);
    // Hydrate the proxy groups from the last persisted snapshot so the Proxies
    // screen renders immediately instead of blinking empty until the core loads.
    final currentProfileId = config.currentProfileId;
    if (currentProfileId != null) {
      final snapshot = await preferences.getGroupsSnapshot(currentProfileId);
      if (snapshot.isNotEmpty) {
        container.read(groupsProvider.notifier).value = snapshot;
      }
    }
    await AppLocalizations.load(
      utils.getLocaleForString(config.appSettingProps.locale) ??
          WidgetsBinding.instance.platformDispatcher.locale,
    );
    return container;
  }

  Future<void> startUpdateTasks([UpdateTasks? tasks]) async {
    if (timer != null && timer!.isActive == true) return;
    if (tasks != null) {
      this.tasks = tasks;
    }
    if (this.tasks.isEmpty) {
      return;
    }
    await executorUpdateTask();
    timer = Timer(const Duration(seconds: 1), () async {
      unawaited(startUpdateTasks());
    });
  }

  Future<void> executorUpdateTask() async {
    for (final task in tasks) {
      await task();
    }
    timer = null;
  }

  void stopUpdateTasks() {
    if (timer == null || timer?.isActive == false) return;
    timer?.cancel();
    timer = null;
  }

  /// Starts what runs: the core's listeners, which open its [port], then
  /// the service. False, with nothing started, when the gate refused the
  /// port.
  Future<bool> handleStart(PortUse port, [UpdateTasks? tasks]) async {
    final before = startTime;
    startTime ??= DateTime.now();
    commonPrint.log(
      'handleStart startTime: before=$before after=$startTime '
      'tasks=${tasks?.length ?? this.tasks.length}',
    );
    final (:started, taken: _) = await coreController.startListener(port: port);
    if (!started) {
      startTime = before;
      // Refused, or the core did not answer on its port: its listeners
      // stay down.
      await coreController.stopListener();
      return false;
    }
    // The first start asks for the VPN in Android's own dialog.
    final starter = service;
    if (starter != null) await overFlint(starter.start);
    unawaited(startUpdateTasks(tasks));
    return true;
  }

  Future<void> updateStartTime() async {
    final fromService = await service?.getRunTime();
    commonPrint.log(
      'updateStartTime service.getRunTime=$fromService '
      'previous=$startTime',
    );
    startTime = fromService;
  }

  Future<void> handleStop() async {
    commonPrint.log('handleStop startTime=$startTime');
    startTime = null;
    // Only the tunnel closes: the core keeps its port (listener.Cleanup),
    // which stays ours.
    await coreController.stopListener();
    // :remote closes the core's connections once the tunnel is down
    // (stopWithCore), whoever asked for the stop.
    await service?.stop();
    stopUpdateTasks();
  }

  Future<bool?> showMessage({
    required InlineSpan message,
    BuildContext? context,
    String? title,
    String? confirmText,
    String? cancelText,
    bool cancelable = true,
    bool? dismissible,
  }) async {
    return await showCommonDialog<bool>(
      context: context,
      dismissible: dismissible,
      child: Builder(
        builder: (context) => IskraDialog(
          title: title ?? appLocalizations.tip,
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: SingleChildScrollView(
              child: SelectableText.rich(
                TextSpan(
                  style: IskraType.bodyS.copyWith(color: context.iskra.text2),
                  children: [message],
                ),
              ),
            ),
          ),
          actions: [
            if (cancelable)
              IskraButton.text(
                label: cancelText ?? appLocalizations.cancel,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            IskraButton.primary(
              label: confirmText ?? appLocalizations.confirm,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }

  Future<T?> showCommonDialog<T>({
    required Widget child,
    BuildContext? context,
    bool? dismissible,
    bool filter = true,
  }) async {
    return await showModal<T>(
      useRootNavigator: false,
      context: context ?? globalState.navigatorKey.currentContext!,
      configuration: FadeScaleTransitionConfiguration(
        barrierColor: Colors.black38,
        barrierDismissible: dismissible ?? true,
      ),
      builder: (_) => child,
      filter: filter ? commonFilter : null,
    );
  }

  void showNotifier(String text, {MessageActionState? actionState}) {
    if (text.isEmpty) {
      return;
    }
    navigatorKey.currentContext?.showNotifier(text, actionState: actionState);
  }

  Future<void> openUrl(String url) async {
    final res = await showMessage(
      message: TextSpan(text: url),
      title: appLocalizations.externalLink,
      confirmText: appLocalizations.go,
    );
    if (res != true) {
      return;
    }
    unawaited(overFlint(() => launchUrl(Uri.parse(url))));
  }

  Future<Map<String, dynamic>> handleEvaluate(
    String scriptContent,
    Map<String, dynamic> config,
  ) async {
    if (config['proxy-providers'] == null) {
      config['proxy-providers'] = {};
    }
    final configJs = json.encode(config);
    final runtime = getJavascriptRuntime();
    try {
      final res = await runtime.evaluateAsync('''
        $scriptContent
        main($configJs)
      ''');
      if (res.isError) {
        throw res.stringResult;
      }
      final value = switch (res.rawResult is ffi.Pointer) {
        true => runtime.convertValue<Map<String, dynamic>>(res),
        false => Map<String, dynamic>.from(res.rawResult),
      };
      return value ?? config;
    } finally {
      runtime.dispose();
    }
  }
}

// Bypasses the Riverpod graph.
final globalState = GlobalState();
