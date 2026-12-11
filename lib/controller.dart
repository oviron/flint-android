import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:flint/providers/own_route.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flint/common/common.dart';
import 'package:flint/controllers/config_builder.dart';
import 'package:flint/controllers/profiles_controller.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/database/database.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/manager/network_rules_bridge.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:flint/telemetry/consent.dart';
import 'package:flint/telemetry/telemetry.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/update/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' show join;

/// The app's own controller: the launch, leaving the app, its settings and
/// its log. What the app does with the tunnel, profiles and servers is in
/// the controllers beside it (lib/controllers), each built from the graph.
final appControllerProvider = Provider<AppController>(AppController.new);

class AppController {
  final Ref _ref;

  AppController(this._ref) {
    _ref.onDispose(_save.cancel);
  }

  final _save = Debouncer('saving the settings');

  CoreController get _core => _ref.read(coreControllerProvider);

  UiHost get _ui => _ref.read(uiHostProvider);

  Gate get _startup => _ref.read(startupGateProvider);

  RunController get _run => _ref.read(runControllerProvider);

  ProfilesController get _profiles => _ref.read(profilesControllerProvider);

  /// Runs the launch: the questions a first start asks, the core, and the
  /// tunnel as the settings say. It opens the startup gate when it settles,
  /// pass or fail, so what was asked of the tunnel meanwhile runs after it;
  /// a launch that exits leaves the gate shut, so none of it runs.
  Future<void> launch() async {
    commonPrint.attach(_sinkLog);
    request.attach(_RunOf(_ref));
    _ref.onDispose(() {
      commonPrint.attach(null);
      request.attach(null);
    });
    var exited = false;
    try {
      exited = !await _init();
    } finally {
      if (!exited) _startup.open();
    }
  }

  /// False when the app leaves instead: settings it cannot read, or the
  /// disclaimer declined. Nothing connects or starts then.
  Future<bool> _init() async {
    _hookErrors();
    if (!await _settingsReadable()) return false;
    if (!await _disclaimerAccepted()) return false;
    _profiles.scheduleAutoUpdates();
    await _askTelemetryConsent();
    await _run.connectCore();
    if (await _run.initCore()) await _initStatus();
    _ref.read(initProvider.notifier).value = true;
    // Once the launch has applied the profile and brought the tunnel up as
    // the settings say, so the check goes the way the app's requests go.
    unawaited(_ref.read(appUpdateProvider.notifier).maybeAutoCheck());
    return true;
  }

  // Chained, not replaced: crash reports (Sentry) may have hooked these
  // already, or hook them later around ours; either way each error is
  // logged once and reported once. They go with this graph, unless another
  // hook went in around them since.
  void _hookErrors() {
    final previousFlutterError = FlutterError.onError;
    void onFlutterError(FlutterErrorDetails details) {
      commonPrint.log(
        'exception: ${errorText(details.exception)} stack: ${details.stack}',
        logLevel: LogLevel.warning,
      );
      // The default handler only prints the whole text to the system log.
      if (previousFlutterError != null &&
          !identical(previousFlutterError, FlutterError.presentError)) {
        previousFlutterError(details);
      }
    }

    // Left unhandled, the engine writes the whole text to the system log.
    final previousOnError = PlatformDispatcher.instance.onError;
    bool onError(Object error, StackTrace stack) {
      commonPrint.log(
        'exception: ${errorText(error)} stack: $stack',
        logLevel: LogLevel.warning,
      );
      previousOnError?.call(error, stack);
      return true;
    }

    FlutterError.onError = onFlutterError;
    PlatformDispatcher.instance.onError = onError;
    _ref.onDispose(() {
      if (identical(FlutterError.onError, onFlutterError)) {
        FlutterError.onError = previousFlutterError;
      }
      if (identical(PlatformDispatcher.instance.onError, onError)) {
        PlatformDispatcher.instance.onError = previousOnError;
      }
    });
  }

  // Settings that cannot be read end the launch whatever the answer: clearing
  // them takes the next launch. Exiting does not stop this code by itself.
  Future<bool> _settingsReadable() async {
    if (await preferences.isInit) {
      return true;
    }
    final res = await _ui.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.cacheCorrupt),
    );
    if (res == true) {
      final file = File(await appPath.sharedPreferencesPath);
      await file.safeDelete();
    }
    await handleExit();
    return false;
  }

  // Declined, the app leaves and the next launch asks again.
  Future<bool> _disclaimerAccepted() async {
    if (_ref.read(
      appSettingProvider.select((state) => state.disclaimerAccepted),
    )) {
      return true;
    }
    if (!await _ui.showDisclaimer()) {
      await handleExit();
      return false;
    }
    _ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(disclaimerAccepted: true));
    return true;
  }

  // Asked once, after the disclaimer: nothing is sent before an answer.
  Future<void> _askTelemetryConsent() async {
    final app = _ref.read(appSettingProvider);
    if (app.crashReports != null || !await telemetry.available()) return;
    final answer = await showTelemetryConsent();
    _ref
        .read(appSettingProvider.notifier)
        .update(
          (s) => s.copyWith(
            crashReports: answer != TelemetryChoice.none,
            usageStats: answer == TelemetryChoice.all,
          ),
        );
  }

  Future<void> _initStatus() async {
    // What the service is doing first: a tunnel the tile started runs on.
    // A start or stop asked for meanwhile waits for this one.
    await _run.syncRunState();
    commonPrint.log('init status');
    final running = _ref.read(isStartProvider);
    final decisions = _ref.read(engineDecisionsProvider);
    final rules = _ref.read(networkRulesSettingsProvider).enabled;
    if (rules && !running && _ref.read(appSettingProvider).autoRun) {
      // The auto-start decides on the rules' current status, which the
      // bridge reads as the app opens; not on none.
      await decisions.whenKnown(within: const Duration(seconds: 3));
    }
    await _run.launchRun(
      on: running || _ref.read(appSettingProvider).autoRun,
      // While the network rules are on, the current decision owns on and
      // off: the auto-start does not bring the VPN up where it keeps it off.
      stands: running
          ? null
          : () =>
                !_ref.read(networkRulesSettingsProvider).enabled ||
                decisions.allowsOwnStart(),
    );
  }

  Future<List<Package>> getPackages() async {
    // A list read without the vendor permission is partial; it must not stick once granted.
    if (await app?.isInstalledAppsPermissionMissing() ?? false) {
      return await app?.getPackages() ?? [];
    }
    if (_ref.read(packagesProvider).isEmpty) {
      _ref.read(packagesProvider.notifier).value =
          await app?.getPackages() ?? [];
    }
    return _ref.read(packagesProvider);
  }

  // Nothing below can hang: destroy() only closes the event stream, whose
  // listener it cancels first.
  Future<void> handleExit([bool needSave = false]) async {
    try {
      if (needSave) {
        await preferences.saveConfig(_ref.read(configProvider));
      }
      await _core.destroy();
      commonPrint.log('exit');
    } finally {
      await system.exit();
    }
  }

  /// Lets go of the core's channel when the app's root goes, which happens
  /// only as the app ends: it leaves by itself then.
  Future<void> close() async {
    await _core.destroy();
    commonPrint.log('closed');
  }

  // Whether a VPN was among the device's networks at the last change.
  bool _hadVpn = false;

  /// The device's networks changed. Another network: the address and the
  /// IP check look again. The VPN coming or going brings a run state of its
  /// own, which checks.
  void connectivityChanged(List<ConnectivityResult> results) {
    commonPrint.log('connectivityChanged $results');
    unawaited(updateLocalIp());
    final hasVpn = results.contains(ConnectivityResult.vpn);
    if (_hadVpn == hasVpn) _run.addCheckIp();
    _hadVpn = hasVpn;
  }

  /// Hears the network under the VPN until this graph goes: on another one a
  /// tunnel that passes nothing may be set up again once more, and as the
  /// VPN's list of kinds may stay the same, the check looks again too.
  void watchUnderlyingNetwork() {
    final stop = app?.listenUnderlyingNetwork((id) {
      if (_ref.read(tunnelRecreateProvider.notifier).underlying(id)) {
        _run.addCheckIp();
      }
    });
    if (stop != null) _ref.onDispose(stop);
  }

  Future<void> handleBackOrExit() async {
    if (_ref.read(backBlockProvider)) {
      return;
    }
    if (_ref.read(appSettingProvider).minimizeOnExit) {
      await system.back();
    } else {
      await handleExit();
    }
  }

  void updateBrightness() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ref.read(systemBrightnessProvider.notifier).value =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
    });
  }

  void initLink() {
    linkManager.initAppLinksListen((url) async {
      final accent = _ui.navigatorKey.currentContext?.colorScheme.primary;
      final res = await _ui.showMessage(
        title: '${appLocalizations.add}${appLocalizations.profile}',
        message: TextSpan(
          children: [
            TextSpan(text: appLocalizations.doYouWantToPass),
            TextSpan(
              text: ' $url ',
              style: TextStyle(
                color: accent,
                decoration: TextDecoration.underline,
                decorationColor: accent,
              ),
            ),
            TextSpan(
              text: '${appLocalizations.create}${appLocalizations.profile}',
            ),
          ],
        ),
      );

      if (res != true) {
        return;
      }
      unawaited(_profiles.addProfileFormURL(url));
    });
  }

  Future<void> updateLocalIp() async {
    _ref.read(localIpProvider.notifier).value = null;
    final ip = await utils.getLocalIpAddress();
    // The graph may have gone while the address was read.
    if (!_ref.mounted) return;
    _ref.read(localIpProvider.notifier).value = ip;
  }

  void savePreferencesDebounce() {
    _save(() async {
      // Read once a restore holding the settings has published its own.
      await preferences.whenConfigFree();
      await preferences.saveConfig(_ref.read(configProvider));
    });
  }

  Future<void> handleClear() async {
    // The answer about reports lives natively too, and is read at the next
    // start before the app: without it, cleared settings would still send.
    try {
      await telemetry.revoke();
    } catch (e) {
      commonPrint.log(
        'telemetry consent kept: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
    }
    await preferences.clearPreferences();
    commonPrint.log('clear preferences');
    await database.close();
    await File(await appPath.databasePath).safeDelete(recursive: true);
    final homeDir = Directory(await appPath.profilesPath);
    await for (final file in homeDir.list(recursive: true)) {
      await _core.deleteFile(file.path);
    }
    await preferences.clearPreferences();
    unawaited(handleExit(false));
  }

  void addLog(Log log) {
    _ref.read(logsProvider).add(log);
  }

  // The app's log lines: the ones a person can act on to the Logs screen
  // (the app's own debugging stays in logcat), and all of them to the core's
  // debug file while the core is connected.
  void _sinkLog(String text, LogLevel level) {
    if (showsInAppLogs(level)) {
      addLog(Log.app(text).copyWith(logLevel: level));
    }
    if (!_core.isCompleted) return;
    _core.forwardHostLog(level: level, tag: 'dart', payload: '[APP] $text');
  }

  // Saves [logs], the lines on screen, one per line: time, level, text.
  Future<bool> exportLogs(List<Log> logs) async {
    final tempFilePath = await appPath.tempFilePath;
    await File(tempFilePath).safeWriteAsString(
      logs
          .map((l) => '${l.dateTime} [${l.logLevel.name}] ${l.payload}')
          .join('\n'),
    );
    return picker.saveFileWithPath(utils.logFile, tempFilePath);
  }

  // Saves the core's debug.log, which exists only while logging to a file is
  // on. Null when there is no file to save; false when the picker was
  // dismissed.
  Future<bool?> exportDebugLog() async {
    final dir = await app?.getLogDirectory();
    if (dir == null || dir.isEmpty) return null;
    final log = File(join(dir, 'debug.log'));
    if (!await log.exists() || await log.length() == 0) return null;
    final tempFilePath = await appPath.tempFilePath;
    await log.copy(tempFilePath);
    return picker.saveFileWithPath('debug.log', tempFilePath);
  }

  // What a problem report carries as its log: the end of the core's
  // debug.log when logging to a file is on, else the lines the app holds.
  // Cleaned of addresses and keys by the report itself.
  Future<String?> reportLog({int maxBytes = 150 * 1024}) async {
    final dir = await app?.getLogDirectory();
    if (dir != null && dir.isNotEmpty) {
      final file = File(join(dir, 'debug.log'));
      if (await file.exists()) {
        final length = await file.length();
        if (length > 0) {
          final raf = await file.open();
          try {
            final start = length > maxBytes ? length - maxBytes : 0;
            await raf.setPosition(start);
            final bytes = await raf.read(length - start);
            return utf8.decode(bytes, allowMalformed: true);
          } finally {
            await raf.close();
          }
        }
      }
    }
    final lines = _ref
        .read(logsProvider)
        .list
        .map((l) => '${l.dateTime} [${l.logLevel.name}] ${l.payload}')
        .join('\n');
    if (lines.isEmpty) return null;
    return lines.length > maxBytes
        ? lines.substring(lines.length - maxBytes)
        : lines;
  }

  // Switches to a tab of the bottom bar; every other screen is pushed by
  // `IskraRoutes`.
  void toPage(PageLabel pageLabel) {
    _ref.read(currentPageLabelProvider.notifier).value = pageLabel;
  }

  // Group/node/provider counts for a profile card stat line, from one read.
  Future<({int groups, int nodes, int providers})> readProfileStats(
    int profileId,
  ) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    if (!await file.exists()) return (groups: 0, nodes: 0, providers: 0);
    final doc = ProfileRulesDocument(await file.readAsString());
    return (
      groups: doc.proxyGroups.length,
      nodes: doc.proxyNames.length,
      providers: doc.proxyProviders.length + doc.ruleProviders.length,
    );
  }

  /// See [TunnelRun.healthBaseline].
  HealthStats? get healthBaseline =>
      _ref.read(tunnelRunProvider).healthBaseline;
}

// The run as the app's own requests read it.
class _RunOf implements RunView {
  final Ref _ref;

  const _RunOf(this._ref);

  @override
  String get userAgent => _ref.read(userAgentProvider);

  @override
  bool get isStart => _ref.read(isStartProvider);

  @override
  Mode get mode => _ref.read(patchClashConfigProvider).mode;

  @override
  bool get applyingConfig => _ref.read(appliedCoreProvider).applying;

  @override
  bool get tunnel => _ref.read(ownRouteProvider).tunnel;
}
