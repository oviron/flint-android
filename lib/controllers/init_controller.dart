part of '../controller.dart';

extension InitControllerExt on AppController {
  Future<void> _init() async {
    // Chained, not replaced: crash reports (Sentry) may have hooked these
    // already, or hook them later around ours; either way each error is
    // logged once and reported once.
    final previousFlutterError = FlutterError.onError;
    FlutterError.onError = (details) {
      commonPrint.log(
        'exception: ${errorText(details.exception)} stack: ${details.stack}',
        logLevel: LogLevel.warning,
      );
      // The default handler only prints the whole text to the system log.
      if (previousFlutterError != null &&
          !identical(previousFlutterError, FlutterError.presentError)) {
        previousFlutterError(details);
      }
    };
    // Left unhandled, the engine writes the whole text to the system log.
    final previousOnError = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      commonPrint.log(
        'exception: ${errorText(error)} stack: $stack',
        logLevel: LogLevel.warning,
      );
      previousOnError?.call(error, stack);
      return true;
    };
    unawaited(autoUpdateProfiles());
    await _handleFailedPreference();
    await _handlerDisclaimer();
    await _askTelemetryConsent();
    await _connectCore();
    if (await _initCore()) await _initStatus();
    _ref.read(initProvider.notifier).value = true;
    // Once the launch has applied the profile and brought the tunnel up as
    // the settings say, so the check goes the way the app's requests go.
    unawaited(_ref.read(appUpdateProvider.notifier).maybeAutoCheck());
  }

  Future<void> _handleFailedPreference() async {
    if (await preferences.isInit) {
      return;
    }
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.cacheCorrupt),
    );
    if (res == true) {
      final file = File(await appPath.sharedPreferencesPath);
      await file.safeDelete();
    }
    await handleExit();
  }

  Future<bool> showDisclaimer() async {
    return await globalState.showCommonDialog<bool>(
          dismissible: false,
          child: Builder(
            builder: (context) => IskraDialog(
              title: appLocalizations.disclaimer,
              text: appLocalizations.disclaimerDesc,
              actions: [
                IskraButton.text(
                  label: appLocalizations.exit,
                  onPressed: () => Navigator.of(context).pop<bool>(false),
                ),
                IskraButton.primary(
                  label: appLocalizations.agree,
                  onPressed: () => Navigator.of(context).pop<bool>(true),
                ),
              ],
            ),
          ),
        ) ??
        false;
  }

  Future<void> _handlerDisclaimer() async {
    if (_ref.read(
      appSettingProvider.select((state) => state.disclaimerAccepted),
    )) {
      return;
    }
    final isDisclaimerAccepted = await showDisclaimer();
    if (!isDisclaimerAccepted) {
      await handleExit();
    }
    _ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(disclaimerAccepted: true));
    return;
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
    // The resync runs even when the one-shot flag is spent: the flag decides
    // whether to auto-start, never whether to look at what the service is
    // actually doing.
    await syncRunState();
    if (!_launchStatusPending) {
      commonPrint.log('init status cancel');
      return;
    }
    commonPrint.log('init status');
    final status = _ref.read(isStartProvider)
        ? true
        : _ref.read(appSettingProvider).autoRun;
    if (status == true) {
      await updateStatus(true, isInit: true);
    } else {
      await applyProfile(force: true);
    }
  }
}
