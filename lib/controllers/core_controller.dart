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
    final message = await coreController.preload(this.sharedState);
    if (message.isNotEmpty) {
      _ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
      _ref.read(coreFailureProvider.notifier).report(coreFailureText(message));
      return;
    }
    _ref.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    _ref.read(coreFailureProvider.notifier).clear();
  }

  // Runs in the status queue, so a dashboard restart and a resume start cannot
  // both connect the core: CoreLib.preload completes its completer only once.
  /// Restarts the core; the tunnel comes back up when [start] says so, or,
  /// with no word, when it went down with the core's process
  /// ([TunnelRun.lostToCrash]).
  Future<void> restartCore([bool? start]) => _startup.after(
    () => _ref
        .read(statusQueueProvider)
        .run(
          () => _restartCore(
            restartStartsTunnel(
              asked: start,
              lostToCrash: _ref.read(tunnelRunProvider).lostToCrash,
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

  /// What a recycle of the core's process has this controller do.
  CoreRecycle get coreRecycle =>
      (stop: () => updateStatus(false), restartCore: restartCore);

  Future<bool> tryStartCore([bool start = false]) async {
    if (!_startup.isOpen) {
      return false;
    }
    return _ref.read(statusQueueProvider).run(() async {
      if (coreController.isCompleted) {
        return false;
      }
      await _restartCore(start);
      return true;
    });
  }
}
