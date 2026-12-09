part of '../controller.dart';

extension InitControllerExt on AppController {
  Future<void> _init() async {
    FlutterError.onError = (details) {
      commonPrint.log(
        'exception: ${errorText(details.exception)} stack: ${details.stack}',
        logLevel: LogLevel.warning,
      );
    };
    // Left unhandled, the engine writes the whole text to the system log.
    PlatformDispatcher.instance.onError = (error, stack) {
      commonPrint.log(
        'exception: ${errorText(error)} stack: $stack',
        logLevel: LogLevel.warning,
      );
      return true;
    };
    // A tunnel already running took its port and login at an earlier start:
    // Flint's own, unless the profile sets one, which the next apply takes.
    if (ConfirmedLocalPort.value == null) {
      final password = await preferences.getInboundAuth();
      ConfirmedLocalPort.accepted({
        'mixed-port': config.patchClashConfig.mixedPort,
        if (password != null && password.isNotEmpty)
          'authentication': ['$inboundAuthUser:$password'],
      });
    }
    unawaited(autoUpdateProfiles());
    await _handleFailedPreference();
    await _handlerDisclaimer();
    await _connectCore();
    await seedGeositeIfMissing();
    await _initCore();
    await _initStatus();
    unawaited(autoUpdateGeo());
    _ref.read(initProvider.notifier).value = true;
    unawaited(
      Future<void>.delayed(const Duration(seconds: 5), () {
        if (!_ref.context.mounted) return;
        unawaited(_ref.read(appUpdateProvider.notifier).maybeAutoCheck());
      }),
    );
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
          child: CommonDialog(
            title: appLocalizations.disclaimer,
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(
                    globalState.navigatorKey.currentContext!,
                  ).pop<bool>(false);
                },
                child: Text(appLocalizations.exit),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(
                    globalState.navigatorKey.currentContext!,
                  ).pop<bool>(true);
                },
                child: Text(appLocalizations.agree),
              ),
            ],
            child: Text(appLocalizations.disclaimerDesc),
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

  Future<void> _initStatus() async {
    // The resync runs even when the one-shot flag is spent: the flag decides
    // whether to auto-start, never whether to look at what the service is
    // actually doing.
    if (system.isAndroid) {
      await syncRunState();
    }
    if (!globalState.needInitStatus) {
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
