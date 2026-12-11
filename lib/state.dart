import 'dart:async';
import 'dart:convert';
// dart:ffi only here to type-check flutter_js's `rawResult` which is a native
// Pointer on some platforms; needed by handleEvaluate's switch below.
import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:animations/animations.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flint/common/restore_transaction.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/app.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/state.dart';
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

/// The channel a build was made for (`APP_ENV`); a local build is dev.
enum BuildChannel { stable, canary, dev }

/// What the app needs before the provider graph exists, or outside it: it
/// builds the graph at launch ([init]) and shows dialogs over whatever page is
/// open. State that changes as the app runs lives in providers, not here.
class GlobalState {
  static GlobalState? _instance;

  // Dialogs and notices come from code with no context of its own (the
  // controllers, the managers), so they need the root navigator.
  final navigatorKey = GlobalKey<NavigatorState>();

  // Fixed when the app is built, and read where there is no ref (the banner
  // over the app, the updater).
  final BuildChannel buildChannel = switch (const String.fromEnvironment(
    'APP_ENV',
  )) {
    'stable' => BuildChannel.stable,
    'canary' => BuildChannel.canary,
    _ => BuildChannel.dev,
  };

  /// Any build but a stable release.
  bool get isPre => buildChannel != BuildChannel.stable;

  // Read once at launch, before the graph, and fixed for the process; the
  // updater and the user agent read it without a ref.
  late final PackageInfo packageInfo;

  // The one lane for what reads, writes or applies a profile: config applies,
  // editor saves, subscription updates and the Network Rules bake. A slower
  // apply cannot land after a newer one, an edit never puts a file back over
  // one saved meanwhile, and an apply that updates its subscription on the way
  // runs that inside its own turn. Global, not in the graph, because model
  // code with no ref (a profile's update) takes its turn in it too.
  final profileQueue = SerialQueue();

  GlobalState._internal();

  factory GlobalState() {
    _instance ??= GlobalState._internal();
    return _instance!;
  }

  Future<ProviderContainer> init(int version) async {
    final colors = await _readSystemColors();
    return await _initData(version, colors);
  }

  Future<SystemColors> _readSystemColors() async {
    ({Color light, Color dark})? wallpaper;
    Color? accent;
    try {
      final palette = await DynamicColorPlugin.getCorePalette();
      if (palette != null) {
        wallpaper = (
          light: palette.toColorScheme().primary,
          dark: palette.toColorScheme(brightness: Brightness.dark).primary,
        );
      }
      accent = await DynamicColorPlugin.getAccentColor();
    } catch (e) {
      commonPrint.log('dynamic color unavailable: $e');
    }
    return SystemColors(
      accent: accent ?? const Color(defaultPrimaryColor),
      wallpaper: wallpaper,
    );
  }

  Future<ProviderContainer> _initData(int version, SystemColors colors) async {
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
    await _completeInterruptedRestore();
    final configMap = await preferences.getConfigMap();
    final config = await migrateStoredConfig(
      configMap,
      seedAccepted: _seedAccepted,
    );
    await _moveStoredAccessControl();
    final configOverrides = buildConfigOverrides(config);
    final overrides = <Override>[
      ...appStateOverrides,
      ...configOverrides,
      systemColorsProvider.overrideWithValue(colors),
    ];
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

  // A restore cut off after its commit began is finished before anything
  // reads the settings, the rows or the profile files. One that cannot be,
  // tried twice, stops the launch on its error (RestoreNotFinished): the app
  // never starts on half-restored data, and the next launch tries again.
  Future<void> _completeInterruptedRestore() async {
    if (await completeInterruptedRestore(await appRestoreTarget())) {
      commonPrint.log('finished an interrupted restore');
    }
  }

  // The app sets the database migration took out of the profile rows go into
  // the profile files, at every launch while any is left (one whose file is
  // missing stays). The file and its directory entry are on disk before the
  // set is cleared, so a power loss in between moves it again.
  Future<void> _moveStoredAccessControl() async {
    final stored = await database.profilesDao.storedAccessControl();
    if (stored.isEmpty) return;
    await moveStoredAccessControl(
      stored,
      readProfile: (id) async {
        final file = File(await appPath.getProfilePath('$id'));
        return await file.exists() ? file.readAsString() : null;
      },
      writeProfile: (id, yaml) async {
        final file = File(await appPath.getProfilePath('$id'));
        await file.writeAtomically(yaml);
        await app?.syncFiles([file.path, file.parent.path]);
      },
      clear: (id, {required edited}) => database.profilesDao.clearAccessControl(
        id,
        editedAt: edited ? DateTime.now() : null,
      ),
    );
  }

  // The first accepted snapshot of an upgraded install, from what older builds
  // kept in the preferences, so a start without the app always has one to
  // run; kept on disk by the Android side only when it has none yet.
  Future<void> _seedAccepted() async {
    final legacy = await preferences.legacyStartState();
    final profiles = await database.profilesDao.all().get();
    final snapshot = legacyAcceptedSnapshot(
      sharedState: legacy.sharedState,
      appliedProfileId: legacy.appliedProfileId,
      revisionOf: (id) => profiles.getProfile(id)?.revision,
    );
    if (snapshot == null) return;
    await app?.writeAccepted(snapshot, onlyIfAbsent: true);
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

  /// Runs [futureFunction] and tells what went wrong instead of throwing:
  /// a notice, or with [silence] off a dialog titled [title]. Null on a
  /// failure, unless [rethrowOnError].
  Future<T?> safeRun<T>(
    FutureOr<T> Function() futureFunction, {
    String? title,
    VoidCallback? onStart,
    VoidCallback? onEnd,
    bool silence = true,
    bool rethrowOnError = false,
  }) async {
    try {
      if (onStart != null) {
        onStart();
      }
      final res = await futureFunction();
      return res;
    } catch (e, s) {
      commonPrint.log(
        '$title ===> ${errorText(e)}, $s',
        logLevel: rethrowOnError ? LogLevel.error : LogLevel.warning,
      );
      if (silence) {
        showNotifier(errorText(e));
      } else {
        unawaited(
          showMessage(
            title: title ?? appLocalizations.tip,
            message: TextSpan(text: errorText(e)),
            // A report, not a question: one button to close it.
            confirmText: appLocalizations.actionClose,
            cancelable: false,
          ),
        );
      }
      if (rethrowOnError) rethrow;
      return null;
    } finally {
      if (onEnd != null) {
        onEnd();
      }
    }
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
