part of '../controller.dart';

extension CoreControllerExt on AppController {
  /// False when the core could not be set up (the bundled geo databases
  /// could not be copied): nothing is applied or started then, and Home says
  /// why.
  Future<bool> _initCore() async {
    final isInit = await coreController.isInit;
    final version = _ref.read(versionProvider);
    if (isInit) {
      await updateGroups();
      return true;
    }
    try {
      await coreController.init(version);
      return true;
    } catch (e) {
      _ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
      _ref.read(coreFailureProvider.notifier).report(errorText(e));
      return false;
    }
  }

  Future<void> _connectCore() async {
    _ref.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
    final result = await Future.wait([
      coreController.preload(),
      Future.delayed(const Duration(milliseconds: 300)),
    ]);
    final String message = result[0];
    if (message.isNotEmpty) {
      _ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
      _ref.read(coreFailureProvider.notifier).report(coreFailureText(message));
      return;
    }
    _ref.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    _ref.read(coreFailureProvider.notifier).clear();
  }

  Future<Result<bool>> _requestAdmin(bool enableTun) async {
    _ref.read(realTunEnableProvider.notifier).value = enableTun;
    return Result.success(enableTun);
  }

  // Runs in the status queue, so a dashboard restart and a resume start cannot
  // both connect the core: CoreLib.preload completes its completer only once.
  /// Restarts the core; the tunnel comes back up when [start] says so, or,
  /// with no word, when it went down with the core's process
  /// ([GlobalState.tunnelLostToCrash]).
  Future<void> restartCore([bool? start]) => _startup.after(
    () => globalState.statusQueue.run(
      () => _restartCore(
        restartStartsTunnel(
          asked: start,
          lostToCrash: globalState.tunnelLostToCrash,
        ),
      ),
    ),
  );

  Future<void> _restartCore(bool start) async {
    _ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    await coreController.shutdown(true);
    clearDelay();
    await _connectCore();
    // Nothing to set up or start without it; Home says why.
    if (_ref.read(coreStatusProvider) != CoreStatus.connected) return;
    if (!await _initCore()) return;
    if (start || _ref.read(isStartProvider)) {
      await updateStatus(true, isInit: true);
    } else {
      await applyProfile(force: true);
    }
  }

  Future<bool> tryStartCore([bool start = false]) async {
    if (!_startup.isOpen) {
      return false;
    }
    return globalState.statusQueue.run(() async {
      if (coreController.isCompleted) {
        return false;
      }
      await _restartCore(start);
      return true;
    });
  }

  void handleCoreDisconnected() {
    _ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
  }
}
