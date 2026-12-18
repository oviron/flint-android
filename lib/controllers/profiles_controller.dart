import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flint/common/common.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/controllers/config_builder.dart';
import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/controllers/profile_write_controller.dart';
import 'package:flint/controllers/run_controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/services/quickstart_config_service.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profilesControllerProvider = Provider<ProfilesController>(
  ProfilesController.new,
);

/// Adds, imports, updates, orders and deletes profiles.
class ProfilesController {
  final Ref _ref;

  ProfilesController(this._ref) {
    _ref.onDispose(() => _autoUpdates?.cancel());
  }

  /// How often the subscriptions due are looked for while the app runs.
  static const autoUpdateEvery = Duration(minutes: 20);

  Timer? _autoUpdates;

  CoreController get _core => _ref.read(coreControllerProvider);

  SerialQueue get _profileQueue => _ref.read(profileQueueProvider);

  UiHost get _ui => _ref.read(uiHostProvider);

  Loading? _loading(LoadingTag? tag) =>
      tag == null ? null : _ref.read(loadingProvider(tag).notifier);

  Gate get _startup => _ref.read(startupGateProvider);

  RunController get _run => _ref.read(runControllerProvider);

  ProfileApplier get _applier => _ref.read(profileApplierProvider);

  ConfigBuilder get _builder => _ref.read(configBuilderProvider);

  ProfileWriteController get _writes =>
      _ref.read(profileWriteControllerProvider);

  Future<void> deleteProfile(int id) async {
    _ref.read(profilesProvider.notifier).del(id);
    unawaited(clearEffect(id));
    final currentProfileId = _ref.read(currentProfileIdProvider);
    if (currentProfileId == id) {
      final profiles = _ref.read(profilesProvider);
      if (profiles.isNotEmpty) {
        final updateId = profiles.first.id;
        _ref.read(currentProfileIdProvider.notifier).value = updateId;
      } else {
        _ref.read(currentProfileIdProvider.notifier).value = null;
        unawaited(_run.want(false));
      }
    }
  }

  /// Updates the subscriptions due now, then looks again every
  /// [autoUpdateEvery], each time once the last round is done.
  void scheduleAutoUpdates() {
    _autoUpdates?.cancel();
    Future<void> round() async {
      await autoUpdateProfiles();
      _autoUpdates = Timer(autoUpdateEvery, () => unawaited(round()));
    }

    unawaited(round());
  }

  Future<void> autoUpdateProfiles() async {
    for (final profile in _ref.read(profilesProvider)) {
      if (!profile.autoUpdate) continue;
      final isNotNeedUpdate = profile.lastUpdateDate
          ?.add(profile.autoUpdateDuration)
          .isBeforeNow;
      if (isNotNeedUpdate == false || profile.type == ProfileType.file) {
        continue;
      }
      try {
        await updateProfile(profile);
      } on String {
        // A refusal: the update has told the log why, without what it said.
      } catch (e) {
        commonPrint.log(
          'auto update of profile ${profile.id}: ${errorText(e)}',
          logLevel: LogLevel.warning,
        );
      }
    }
    // A local (file) profile embedding xray providers has no URL to re-pull, so
    // the loop above skips it; re-applying re-runs the provider prefetch.
    final currentId = _ref.read(currentProfileIdProvider);
    if (currentId != null && await _profileHasXrayProviders(currentId)) {
      _applier.applyProfileDebounce(silence: true);
    }
  }

  Future<bool> _profileHasXrayProviders(int id) async =>
      (await _builder.proxyProviders(id)).any((p) => p.raw['xray'] != null);

  void putProfile(Profile profile) {
    _ref.read(profilesProvider.notifier).put(profile);
    if (_ref.read(currentProfileIdProvider) != null) return;
    _ref.read(currentProfileIdProvider.notifier).value = profile.id;
  }

  Future<void> updateProfiles() async {
    for (final profile in _ref.read(profilesProvider)) {
      if (profile.type == ProfileType.file) {
        continue;
      }
      await updateProfile(profile);
    }
  }

  // Throws why the update was not kept: the download failed, or the core does
  // not take it, in which case the profile goes on as it was.
  Future<void> updateProfile(
    Profile profile, {
    bool showLoading = false,
  }) async {
    // After startup: the core has to be there to say what it thinks of it.
    Future<String?> update() => _startup.after(
      () => _ref
          .read(profileQueueProvider)
          .run(() => _writes.updateProfileChecked(profile.id)),
    );
    final refusal = showLoading
        ? await whileUpdating(profile.id, update)
        : await update();
    if (refusal != null) throw refusal;
  }

  /// [updateProfile], shown as updating on its row.
  Future<void> updateProfileShown(Profile profile) =>
      updateProfile(profile, showLoading: true);

  // Shows the profile as updating while [task] runs.
  Future<T> whileUpdating<T>(int profileId, Future<T> Function() task) async {
    final updating = isUpdatingProvider(profileUpdatingKey(profileId));
    _ref.read(updating.notifier).value = true;
    try {
      return await task();
    } finally {
      _ref.read(updating.notifier).value = false;
    }
  }

  String _getLabelFromURL(String url, {int maxLength = 50}) {
    String label;
    try {
      final uri = Uri.parse(url);

      if (uri.queryParameters.containsKey('url')) {
        return _getLabelFromURL(
          uri.queryParameters['url']!,
          maxLength: maxLength,
        );
      }

      final isShortLink =
          (uri.host.split('.').length <= 2 && uri.pathSegments.length <= 2) ||
          url.length < 30;

      if (uri.host.contains('githubusercontent.com') &&
          uri.pathSegments.length > 1) {
        final owner = uri.pathSegments[0];
        final file = uri.pathSegments.last;
        label = '$owner-${file.split('.').first}';
      } else if (isShortLink) {
        label = '${uri.host}-${uri.pathSegments.join('-')}';
      } else if (uri.pathSegments.isNotEmpty) {
        final fileName = uri.pathSegments.last;
        label = '${uri.host}-${fileName.split('.').first}';
      } else {
        label = uri.host;
      }
    } catch (e) {
      commonPrint.log('profile label from the link: ${errorText(e)}');
      label = url
          .replaceAll(RegExp(r'https?://'), '')
          .replaceAll(RegExp(r'[/\?&=]'), '-')
          .replaceAll(RegExp(r'[^0-9a-zA-Z\-_]'), '')
          .replaceAll(RegExp(r'-+'), '-');
    }

    if (label.length > maxLength) {
      label = label.substring(0, maxLength);
    }

    return label;
  }

  Future<void> addProfileFormURL(String url) async {
    if (_ui.navigatorKey.currentState?.canPop() ?? false) {
      _ui.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    _ref.read(currentPageLabelProvider.notifier).value = PageLabel.dashboard;
    final profile = await _ui.loadingRun(
      loading: _loading(LoadingTag.profiles),
      () async {
        return await Profile.normal(url: url).update(
          lane: _profileQueue,
          validate: _core.validateConfig,
          labelFallback: _getLabelFromURL(url),
        );
      },
      title: appLocalizations.addProfile,
    );
    if (profile != null) {
      putProfile(profile);
    }
  }

  // Funnel for any pasted/scanned artifact. A subscription URL keeps the
  // http/quota path; share link / base64 list / clash YAML are converted in-app
  // to a self-contained local profile.
  Future<void> addProfileFromText(String raw) async {
    final text = raw.trim();
    if (isSubscriptionUrl(text)) {
      return addProfileFormURL(text);
    }
    if (_ui.navigatorKey.currentState?.canPop() ?? false) {
      _ui.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    _ref.read(currentPageLabelProvider.notifier).value = PageLabel.dashboard;
    final profile = await _ui.loadingRun(
      loading: _loading(LoadingTag.profiles),
      () async {
        final (:bytes, :refused) = await _quickStartBytes(text);
        if (bytes == null) {
          throw _noServersReason(refused);
        }
        final saved = await Profile.normal(
          label: _quickStartLabel(text),
        ).saveFile(bytes, lane: _profileQueue, validate: _core.validateConfig);
        if (isClashConfigWithoutRouting(bytes)) {
          uiHost.showNotifier(appLocalizations.profileNoRoutingWarning);
        }
        return saved;
      },
      title: appLocalizations.addProfile,
    );
    if (profile != null) {
      putProfile(profile);
      await _connectQuickStart(profile);
    }
  }

  /// Turns pasted or scanned [raw] text into a saved profile, without moving
  /// the screen or connecting. Throws [ProfileImportError] when it does not
  /// import, so onboarding can say which step failed.
  Future<Profile> importProfileText(String raw) async {
    final text = raw.trim();
    try {
      if (isSubscriptionUrl(text)) {
        return await Profile.normal(url: text).update(
          lane: _profileQueue,
          validate: _core.validateConfig,
          labelFallback: _getLabelFromURL(text),
        );
      }
      final (:bytes, :refused) = await _quickStartBytes(text);
      if (bytes == null) {
        throw ProfileImportError(_noServersReason(refused));
      }
      final saved = await Profile.normal(
        label: _quickStartLabel(text),
      ).saveFile(bytes, lane: _profileQueue, validate: _core.validateConfig);
      if (isClashConfigWithoutRouting(bytes)) {
        uiHost.showNotifier(appLocalizations.profileNoRoutingWarning);
      }
      return saved;
    } on ProfileImportError {
      rethrow;
    } on NetworkFailure catch (e) {
      throw ProfileImportError(e.message, network: true);
    } catch (e) {
      throw ProfileImportError(errorText(e));
    }
  }

  /// Saves a picked file as a profile; node-only formats are synthesized, and
  /// full Clash configs pass through to the core. Throws [ProfileImportError].
  Future<Profile> importProfileFile(Uint8List bytes, String name) async {
    try {
      final prepared = await _prepareFileBytes(bytes);
      final saved = await Profile.normal(
        label: name,
      ).saveFile(prepared, lane: _profileQueue, validate: _core.validateConfig);
      if (isClashConfigWithoutRouting(prepared)) {
        uiHost.showNotifier(appLocalizations.profileNoRoutingWarning);
      }
      return saved;
    } catch (e) {
      throw ProfileImportError(errorText(e));
    }
  }

  /// Saves an empty profile for someone who builds the nodes and rules
  /// themselves.
  Future<Profile?> addEmptyProfile(String label) async {
    final profile = await _ui.loadingRun(
      loading: _loading(LoadingTag.profiles),
      () async {
        return await Profile.normal(label: label).saveFile(
          Uint8List.fromList(utf8.encode('proxies: []\n')),
          lane: _profileQueue,
          validate: _core.validateConfig,
        );
      },
      title: appLocalizations.addProfile,
    );
    if (profile != null) putProfile(profile);
    return profile;
  }

  // A freshly pasted key connects as soon as the core has taken it; Home
  // then checks the tunnel and says whether a page loads through it.
  Future<void> _connectQuickStart(Profile profile) async {
    _ref.read(currentProfileIdProvider.notifier).value = profile.id;
    if (!await _applier.applyProfile(force: true)) return;
    // Home checks the tunnel itself once it is up.
    await _run.want(true);
  }

  // The config pasted [text] gives, read once; no bytes when it gives no
  // server, with the links it refused and why.
  Future<({Uint8List? bytes, List<String> refused})> _quickStartBytes(
    String text,
  ) async {
    if (isClashDocument(text)) {
      return (
        bytes: Uint8List.fromList(utf8.encode(text)),
        refused: <String>[],
      );
    }
    final normalized = normalize(text);
    final bytes = await artifactToConfigBytes(normalized);
    if (bytes != null) notifyRefusedLinks(normalized.refused);
    return (bytes: bytes, refused: normalized.refused);
  }

  // Why pasted text gave no server: the refusals of its links, when they
  // were refused, rather than that there was nothing to import.
  String _noServersReason(List<String> refused) {
    return refusalMessage(refused, appLocalizations, nothingImported: true) ??
        appLocalizations.quickStartNoServers;
  }

  String _quickStartLabel(String text) {
    final name = (parseShareLink(text)?['name'] as String?)?.trim();
    if (name != null && name.isNotEmpty) return name;
    return appLocalizations.quickStartImported;
  }

  Future<Uint8List> _prepareFileBytes(Uint8List rawBytes) async {
    final String text;
    try {
      text = utf8.decode(rawBytes);
    } on FormatException {
      return rawBytes;
    }
    if (isEmptyProxiesClashYaml(text)) {
      throw appLocalizations.quickStartNoServers;
    }
    if (!isClashDocument(text)) {
      final normalized = normalize(text);
      final synthesized = await artifactToConfigBytes(normalized);
      if (synthesized != null) {
        notifyRefusedLinks(normalized.refused);
        return synthesized;
      }
    }
    return rawBytes;
  }

  Future<void> addProfileFormFile() async {
    final file = await _ui.safeRun(picker.pickFile);
    if (file == null) {
      return;
    }
    if (_ui.navigatorKey.currentContext?.mounted != true) return;
    _ui.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _ref.read(currentPageLabelProvider.notifier).value = PageLabel.dashboard;
    final profile = await _ui.loadingRun(
      loading: _loading(LoadingTag.profiles),
      () async {
        final prepared = await _prepareFileBytes(file.bytes);
        final saved = await Profile.normal(label: file.name).saveFile(
          prepared,
          lane: _profileQueue,
          validate: _core.validateConfig,
        );
        if (isClashConfigWithoutRouting(prepared)) {
          uiHost.showNotifier(appLocalizations.profileNoRoutingWarning);
        }
        return saved;
      },
      title: appLocalizations.addProfile,
    );
    if (profile != null) {
      putProfile(profile);
    }
  }

  void reorder(List<Profile> profiles) {
    _ref.read(profilesProvider.notifier).reorder(profiles);
  }

  Future<void> clearEffect(int profileId) async {
    try {
      await releaseProviderCache(
        await appPath.getProvidersRootPath(),
        profileId,
        _ref.read(profilesProvider).map((profile) => profile.id),
      );
    } catch (e) {
      commonPrint.log('releaseProviderCache: ${errorText(e)}');
    }
    final profilePath = await appPath.getProfilePath(profileId.toString());
    final profileFile = File(profilePath);
    final isExists = await profileFile.exists();
    if (isExists) {
      await profileFile.safeDelete(recursive: true);
    }
    for (final path in [
      await appPath.getOriginalPath(profileId.toString()),
      await appPath.getReleasedAppsPath(profileId.toString()),
    ]) {
      await File(path).safeDelete();
    }
  }
}

/// Why pasted or scanned text did not become a profile.
class ProfileImportError implements Exception {
  final String reason;

  /// The subscription did not download: a network failure, not the link.
  final bool network;

  const ProfileImportError(this.reason, {this.network = false});

  @override
  String toString() => reason;
}
