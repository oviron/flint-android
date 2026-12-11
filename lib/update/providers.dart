import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flint/providers/own_route.dart';
import 'package:flint/common/common.dart';
import 'package:flint/providers/applied_core.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/state.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/update_client.dart';
import 'package:flint/update/update_plugin.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final appUpdateProvider = NotifierProvider<AppUpdateNotifier, UpdateState>(
  AppUpdateNotifier.new,
);

class AppUpdateNotifier extends Notifier<UpdateState> {
  DateTime? _lastAttemptAt;
  CancelToken? _downloadCancelToken;
  Future<void>? _hydration;
  bool _preparingInstall = false;
  // The release this device cannot install, not offered again.
  UpdateRefusal? _refused;

  // Fixed by the installed package: canary never sees stable and back.
  late final UpdateChannel? _channel = system.isAndroid
      ? updateChannelFor(appBuild.packageInfo.packageName)
      : null;

  @override
  UpdateState build() {
    final enabled = _channel != null;
    ref.onDispose(() {
      _downloadCancelToken?.cancel();
      _downloadCancelToken = null;
    });
    if (enabled) {
      _hydration = _hydrateCache();
      unawaited(_hydration);
    }
    return UpdateState(enabled: enabled);
  }

  // The app's requests go through the tunnel, which the core carries.
  bool _throughTunnel() =>
      ref.read(ownRouteProvider).tunnel &&
      !ref.read(appliedCoreProvider).applying;

  String get _currentVersion => appBuild.packageInfo.version;

  bool _isNewer(String candidate) {
    final channel = _channel;
    return channel != null &&
        isNewerOnChannel(channel, candidate, _currentVersion);
  }

  Future<void> _hydrateCache() async {
    try {
      final raw = await preferences.getAppUpdateCache();
      if (!ref.mounted) return;
      final lastCheckedMs = raw?['lastCheckedAt'];
      final lastCheckedAt = lastCheckedMs is int
          ? DateTime.fromMillisecondsSinceEpoch(lastCheckedMs)
          : null;
      final rawLatest = raw?['latest'];
      final cachedLatest = rawLatest is Map
          ? AppRelease.tryFromJson(rawLatest.cast<String, dynamic>())
          : null;
      final rawDismissed = raw?['dismissedVersion'];
      final dismissed = rawDismissed is String ? rawDismissed : null;

      final isStillNewer =
          cachedLatest != null && _isNewer(cachedLatest.version);
      final (:offer, :refused) = offerAfterCheck(
        isStillNewer ? cachedLatest : null,
        UpdateRefusal.tryFromJson(raw?['refused']),
      );
      _refused = refused;
      state = state.copyWith(
        lastCheckedAt: lastCheckedAt,
        latest: offer,
        clearLatest: offer == null,
        dismissedVersion: isStillNewer ? dismissed : null,
        clearDismissed: !isStillNewer,
      );
      if (cachedLatest != null && !isStillNewer) {
        await _persistCache();
      }
      unawaited(
        _cleanupCacheDir(
          keepAsset: isStillNewer ? cachedLatest.assetName : null,
        ),
      );
    } catch (e) {
      commonPrint.log('app update cache hydration failed: $e');
    }
  }

  Future<void> _persistCache() => _persistCacheState(state);

  Future<void> _persistCacheState(UpdateState snapshot) async {
    try {
      final ok = await preferences.setAppUpdateCache({
        if (snapshot.lastCheckedAt != null)
          'lastCheckedAt': snapshot.lastCheckedAt!.millisecondsSinceEpoch,
        if (snapshot.latest != null) 'latest': snapshot.latest!.toJson(),
        if (snapshot.dismissedVersion != null)
          'dismissedVersion': snapshot.dismissedVersion,
        if (_refused != null) 'refused': _refused!.toJson(),
      });
      if (!ok) {
        commonPrint.log('app update cache write returned false');
      }
    } catch (e) {
      commonPrint.log('app update cache write failed: $e');
    }
  }

  Future<void> _cleanupCacheDir({String? keepAsset}) async {
    try {
      final cache = await getTemporaryDirectory();
      final updatesDir = Directory(p.join(cache.path, 'updates'));
      if (!updatesDir.existsSync()) return;
      for (final entity in updatesDir.listSync()) {
        if (entity is! File) continue;
        final name = p.basename(entity.path);
        if (keepAsset != null && name == keepAsset) continue;
        await entity.delete();
      }
    } catch (e) {
      // Left for the next cleanup; the cache is the system's to clear too.
      commonPrint.log('update cache cleanup: ${errorText(e)}');
    }
  }

  Future<void> maybeAutoCheck() async {
    await _hydration;
    if (!ref.mounted || !state.enabled || state.isBusy || _preparingInstall) {
      return;
    }
    final autoCheck = ref.read(
      appSettingProvider.select((s) => s.autoCheckUpdate),
    );
    final now = DateTime.now();
    if (!shouldAutoCheckUpdate(
      enabled: state.enabled,
      autoCheck: autoCheck,
      lastCheckedAt: state.lastCheckedAt,
      lastAttemptAt: _lastAttemptAt,
      now: now,
      interval: _channel?.checkInterval ?? autoUpdateCheckInterval,
    )) {
      return;
    }
    await checkForUpdates(manual: false);
  }

  Future<AppRelease?> checkForUpdates({bool manual = true}) async {
    await _hydration;
    if (!ref.mounted || !state.enabled || state.isBusy || _preparingInstall) {
      return state.latest;
    }
    _lastAttemptAt = DateTime.now();
    state = state.copyWith(stage: UpdateStage.checking, clearError: true);
    try {
      final plugin = updatePlugin;
      final abis = await plugin?.supportedAbis() ?? const <String>[];
      final client = UpdateClient(
        userAgent: '$appName/$_currentVersion',
        throughTunnel: _throughTunnel,
      );
      final release = await client.fetchLatest(
        supportedAbis: abis,
        channel: _channel ?? UpdateChannel.stable,
      );
      if (!ref.mounted) return null;

      final (offer: nextLatest, :refused) = offerAfterCheck(
        release != null && _isNewer(release.version) ? release : null,
        _refused,
      );
      _refused = refused;
      final newer = nextLatest != null;
      final clearDismiss =
          newer && nextLatest.version != state.dismissedVersion;
      final nextState = state.copyWith(
        stage: UpdateStage.idle,
        latest: nextLatest,
        clearLatest: !newer,
        clearDismissed: !newer || clearDismiss,
        lastCheckedAt: DateTime.now(),
        // Asked for by hand: why the release there is not offered.
        error: manual && refused != null ? _refusalText(refused) : null,
        clearError: !(manual && refused != null),
      );
      await _persistCacheState(nextState);
      await _cleanupCacheDir(keepAsset: nextLatest?.assetName);
      if (!ref.mounted) return null;
      state = nextState;
      return state.latest;
    } catch (e) {
      commonPrint.log('app update check failed: $e');
      if (!ref.mounted) return null;
      final isGone =
          e is DioException &&
          (e.response?.statusCode == HttpStatus.notFound ||
              e.response?.statusCode == HttpStatus.gone);
      final errorText = manual
          ? appUpdateErrorText(e, fallback: appLocalizations.updateCheckFailed)
          : null;
      final nextState = state.copyWith(
        stage: UpdateStage.idle,
        clearLatest: isGone,
        clearDismissed: isGone,
        lastCheckedAt: isGone ? DateTime.now() : null,
        error: isGone ? null : errorText,
        clearError: isGone || !manual,
      );
      if (isGone) {
        await _persistCacheState(nextState);
      }
      await _cleanupCacheDir(keepAsset: nextState.latest?.assetName);
      if (!ref.mounted) return null;
      state = nextState;
      return null;
    } finally {
      if (ref.mounted && state.stage == UpdateStage.checking) {
        state = state.copyWith(stage: UpdateStage.idle);
      }
    }
  }

  /// Coordinates permission confirmation, download, verification, and handoff
  /// to Android's PackageInstaller as a single guarded operation.
  Future<void> startInstall({
    required Future<bool> Function() confirmInstallPermission,
  }) async {
    final release = state.latest;
    final plugin = updatePlugin;
    if (!state.enabled ||
        release == null ||
        plugin == null ||
        state.isBusy ||
        _preparingInstall) {
      return;
    }

    _preparingInstall = true;
    try {
      if (!await plugin.canRequestPackageInstalls()) {
        if (!ref.mounted) return;
        final allow = await confirmInstallPermission();
        if (!allow || !ref.mounted) return;
        final granted = await overFlint(plugin.requestInstallPermission);
        if (!granted || !ref.mounted) return;
      }
    } finally {
      _preparingInstall = false;
    }

    await _downloadAndInstall(release, plugin);
  }

  Future<void> _downloadAndInstall(
    AppRelease release,
    UpdatePlugin plugin,
  ) async {
    if (!ref.mounted || state.isBusy) return;

    final cancelToken = CancelToken();
    _downloadCancelToken = cancelToken;
    state = state.copyWith(
      stage: UpdateStage.downloading,
      downloadReceived: 0,
      downloadTotal: release.size,
      clearError: true,
    );

    try {
      final cache = await getTemporaryDirectory();
      final apkPath = p.join(cache.path, 'updates', release.assetName);
      final client = UpdateClient(
        userAgent: '$appName/$_currentVersion',
        throughTunnel: _throughTunnel,
      );
      final file = await client.downloadApk(
        release,
        apkPath,
        cancelToken: cancelToken,
        onProgress: (received, total) {
          if (!ref.mounted || state.stage != UpdateStage.downloading) return;
          state = state.copyWith(
            downloadReceived: received,
            downloadTotal: total,
          );
        },
      );
      if (!ref.mounted) return;
      if (cancelToken.isCancelled) {
        state = state.copyWith(stage: UpdateStage.idle, clearError: true);
        return;
      }

      state = state.copyWith(stage: UpdateStage.installing);
      final outcome = await overFlint(
        () => plugin.installApk(
          path: file.path,
          expectedVersion: release.version,
        ),
      );
      if (!ref.mounted) return;
      state = state.copyWith(stage: UpdateStage.idle, clearError: true);
      if (outcome == ApkInstallResult.installed) {
        unawaited(_cleanupCacheDir());
      }
    } on DioException catch (e) {
      if (!ref.mounted) return;
      if (e.type == DioExceptionType.cancel || cancelToken.isCancelled) {
        state = state.copyWith(stage: UpdateStage.idle, clearError: true);
        return;
      }
      final statusCode = e.response?.statusCode;
      if (statusCode == HttpStatus.notFound || statusCode == HttpStatus.gone) {
        final nextState = state.copyWith(
          stage: UpdateStage.idle,
          clearLatest: true,
          clearDismissed: true,
          error:
              describeNetworkError(e) ?? appLocalizations.updateInstallFailed,
        );
        await _persistCacheState(nextState);
        await _cleanupCacheDir();
        if (!ref.mounted) return;
        state = nextState;
        return;
      }
      state = state.copyWith(
        stage: UpdateStage.idle,
        error: describeNetworkError(e) ?? appLocalizations.updateInstallFailed,
      );
    } on PlatformException catch (e) {
      if (!ref.mounted) return;
      commonPrint.log('app update install failed: ${e.code} ${e.message}');
      final refusal = UpdateRefusal.fromInstallError(
        release.version,
        e.code,
        e.details,
      );
      if (refusal != null) {
        // This device cannot run it: said once, and not offered again.
        _refused = refusal;
        final nextState = state.copyWith(
          stage: UpdateStage.idle,
          clearLatest: true,
          clearDismissed: true,
          error: _refusalText(refusal),
        );
        await _persistCacheState(nextState);
        await _cleanupCacheDir();
        if (!ref.mounted) return;
        state = nextState;
        return;
      }
      // The installer's own message is English and technical: logged above.
      // What it means is said from its code.
      final refused = UpdatePlugin.mapInstallError(e);
      state = state.copyWith(
        stage: UpdateStage.idle,
        error: refused == null
            ? appLocalizations.updateInstallFailed
            : appUpdateErrorText(
                refused,
                fallback: appLocalizations.updateInstallFailed,
              ),
      );
    } catch (e) {
      if (!ref.mounted) return;
      commonPrint.log('app update failed: $e');
      state = state.copyWith(
        stage: UpdateStage.idle,
        error: appUpdateErrorText(
          e,
          fallback: appLocalizations.updateInstallFailed,
        ),
      );
    } finally {
      if (identical(_downloadCancelToken, cancelToken)) {
        _downloadCancelToken = null;
      }
      if (ref.mounted && state.stage != UpdateStage.idle) {
        state = state.copyWith(stage: UpdateStage.idle);
      }
    }
  }

  String _refusalText(UpdateRefusal refusal) =>
      appLocalizations.updateNeedsNewerAndroid(
        androidVersionName(refusal.minSdk),
        androidVersionName(refusal.deviceSdk),
      );

  void cancelDownload() {
    _downloadCancelToken?.cancel();
  }

  Future<void> dismissBanner() async {
    final version = state.latest?.version;
    if (version == null) return;
    state = state.copyWith(dismissedVersion: version);
    await _persistCache();
  }
}

/// What the person reads when a check or an install fails. The text of the
/// exception is English and technical and goes to the logs only.
String appUpdateErrorText(Object error, {required String fallback}) {
  if (error is UpdateException) {
    return switch (error.failure) {
      UpdateFailure.untrusted => appLocalizations.updateErrUntrusted,
      UpdateFailure.tooLarge => appLocalizations.updateErrTooLarge,
      UpdateFailure.damaged => appLocalizations.updateErrDamaged,
      UpdateFailure.storage => appLocalizations.updateErrStorage,
      UpdateFailure.invalid => fallback,
      UpdateFailure.verificationOffline =>
        appLocalizations.updateErrVerificationOffline,
      UpdateFailure.verificationBlocked =>
        appLocalizations.updateErrVerificationBlocked,
      UpdateFailure.notThisApp => appLocalizations.updateErrNotThisApp,
      UpdateFailure.permission => appLocalizations.updateErrPermission,
      UpdateFailure.busy => appLocalizations.updateErrBusy,
      UpdateFailure.installBlocked => appLocalizations.updateErrInstallBlocked,
      UpdateFailure.incompatible => appLocalizations.updateErrIncompatible,
      UpdateFailure.conflict => appLocalizations.updateErrConflict,
    };
  }
  return switch (error) {
    DioException() ||
    SocketException() ||
    HttpException() ||
    TlsException() ||
    TimeoutException() => describeNetworkError(error) ?? fallback,
    _ => fallback,
  };
}
