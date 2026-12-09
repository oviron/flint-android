part of '../controller.dart';

extension ProfilesControllerExt on AppController {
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
        unawaited(updateStatus(false));
      }
    }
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
      } catch (e) {
        commonPrint.log(errorText(e), logLevel: LogLevel.warning);
      }
    }
    // A local (file) profile embedding xray providers has no URL to re-pull, so
    // the loop above skips it; re-applying re-runs the provider prefetch.
    final currentId = _ref.read(currentProfileIdProvider);
    if (currentId != null && await _profileHasXrayProviders(currentId)) {
      applyProfileDebounce(silence: true);
    }
  }

  Future<bool> _profileHasXrayProviders(int id) async =>
      (await _proxyProviders(id)).any((p) => p.raw['xray'] != null);

  Future<Iterable<ProviderSpec>> _proxyProviders(int id) async {
    try {
      final raw = await File(
        await appPath.getProfilePath(id.toString()),
      ).readAsString();
      return ProfileRulesDocument(raw).proxyProviders.values;
    } catch (_) {
      return const [];
    }
  }

  void putProfile(Profile profile) {
    _ref.read(profilesProvider.notifier).put(profile);
    if (_ref.read(currentProfileIdProvider) != null) return;
    _ref.read(currentProfileIdProvider.notifier).value = profile.id;
  }

  Future<void> saveProfileFile(Profile profile, Uint8List bytes) async {
    putProfile(await profile.saveFile(bytes));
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
          .run(() => updateProfileChecked(profile.id)),
    );
    final String? refusal;
    try {
      refusal = showLoading
          ? await whileUpdating(profile.id, update)
          : await update();
    } catch (e) {
      _logUpdateFailure(profile, errorText(e));
      rethrow;
    }
    if (refusal != null) {
      _logUpdateFailure(profile, refusal);
      throw refusal;
    }
  }

  // To Diagnostics → Logs.
  void _logUpdateFailure(Profile profile, String why) => commonPrint.log(
    updateFailureText(profile.url, profile.label, why),
    logLevel: LogLevel.warning,
  );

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
    } catch (_) {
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
    if (globalState.navigatorKey.currentState?.canPop() ?? false) {
      globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    toPage(PageLabel.dashboard);
    final profile = await loadingRun(tag: LoadingTag.profiles, () async {
      return await Profile.normal(
        url: url,
        label: _getLabelFromURL(url),
      ).update();
    }, title: appLocalizations.addProfile);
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
    if (globalState.navigatorKey.currentState?.canPop() ?? false) {
      globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    toPage(PageLabel.dashboard);
    final profile = await loadingRun(tag: LoadingTag.profiles, () async {
      final bytes = await _quickStartBytes(text);
      if (bytes == null) {
        throw appLocalizations.quickStartNoServers;
      }
      return await Profile.normal(
        label: _quickStartLabel(text),
      ).saveFile(bytes);
    }, title: appLocalizations.addProfile);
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
        return await Profile.normal(
          url: text,
          label: _getLabelFromURL(text),
        ).update();
      }
      final bytes = await _quickStartBytes(text);
      if (bytes == null) {
        throw ProfileImportError(appLocalizations.quickStartNoServers);
      }
      return await Profile.normal(
        label: _quickStartLabel(text),
      ).saveFile(bytes);
    } on ProfileImportError {
      rethrow;
    } on NetworkFailure catch (e) {
      throw ProfileImportError(e.message, network: true);
    } catch (e) {
      throw ProfileImportError(errorText(e));
    }
  }

  /// Saves a picked file as a profile; the core checks it. Throws
  /// [ProfileImportError] with the core's reason.
  Future<Profile> importProfileFile(Uint8List bytes, String name) async {
    try {
      return await Profile.normal(label: name).saveFile(bytes);
    } catch (e) {
      throw ProfileImportError(errorText(e));
    }
  }

  /// Saves an empty profile for someone who builds the nodes and rules
  /// themselves.
  Future<Profile?> addEmptyProfile(String label) async {
    final profile = await loadingRun(tag: LoadingTag.profiles, () async {
      return await Profile.normal(
        label: label,
      ).saveFile(Uint8List.fromList(utf8.encode('proxies: []\n')));
    }, title: appLocalizations.addProfile);
    if (profile != null) putProfile(profile);
    return profile;
  }

  // A freshly pasted key connects as soon as the core has taken it; Home
  // then checks the tunnel and says whether a page loads through it.
  Future<void> _connectQuickStart(Profile profile) async {
    _ref.read(currentProfileIdProvider.notifier).value = profile.id;
    if (!await applyProfile(force: true)) return;
    // Home checks the tunnel itself once it is up.
    await updateStatus(true);
  }

  Future<Uint8List?> _quickStartBytes(String text) async {
    if (isClashDocument(text)) {
      return Uint8List.fromList(utf8.encode(text));
    }
    return artifactToConfigBytes(text);
  }

  String _quickStartLabel(String text) {
    final name = (parseShareLink(text)?['name'] as String?)?.trim();
    if (name != null && name.isNotEmpty) return name;
    return appLocalizations.quickStartImported;
  }

  void setProfileAndAutoApply(Profile profile) {
    _ref.read(profilesProvider.notifier).put(profile);
    if (profile.id == _ref.read(currentProfileIdProvider)) {
      applyProfileDebounce();
    }
  }

  Future<void> addProfileFormFile() async {
    final platformFile = await safeRun(picker.pickerFile);
    final bytes = platformFile?.bytes;
    if (bytes == null) {
      return;
    }
    if (globalState.navigatorKey.currentContext?.mounted != true) return;
    globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    toPage(PageLabel.dashboard);
    final profile = await loadingRun(tag: LoadingTag.profiles, () async {
      return await Profile.normal(label: platformFile?.name).saveFile(bytes);
    }, title: appLocalizations.addProfile);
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

/// A failed update of the subscription at [url] for the log: by its host
/// alone, as the rest of the address is as good as a password.
String updateFailureText(String url, String label, String why) {
  final host = Uri.tryParse(url)?.host ?? '';
  return 'subscription ${host.isEmpty ? label : host} not updated: '
      '${redactLinks(why)}';
}
