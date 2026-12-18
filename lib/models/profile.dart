import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flint/common/common.dart';
import 'package:flint/common/quickstart_repair.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ingest/pipeline.dart';
import 'package:flint/profile_routing/reapply.dart';
import 'package:flint/profile_routing/target_validation.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/quickstart_config_service.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yaml/yaml.dart';

import 'clash_config.dart';
import 'config.dart';

part 'generated/profile.freezed.dart';
part 'generated/profile.g.dart';

/// Says which links of a list or subscription were refused and why, when
/// the rest of it was imported.
void notifyRefusedLinks(List<String> refused) {
  final message = refusalMessage(
    refused,
    appLocalizations,
    nothingImported: false,
  );
  if (message != null) uiHost.showNotifier(message);
}

@freezed
abstract class SubscriptionInfo with _$SubscriptionInfo {
  const factory SubscriptionInfo({
    @Default(0) int upload,
    @Default(0) int download,
    @Default(0) int total,
    @Default(0) int expire,
  }) = _SubscriptionInfo;

  const SubscriptionInfo._();

  factory SubscriptionInfo.fromJson(Map<String, Object?> json) =>
      _$SubscriptionInfoFromJson(json);

  factory SubscriptionInfo.formHString(String? info) {
    if (info == null) return const SubscriptionInfo();
    final map = <String, int?>{};
    for (final part in info.split(';')) {
      final kv = part.trim().split('=');
      if (kv.length < 2) continue; // a bare token or the trailing ';'
      map[kv[0].trim()] = int.tryParse(kv[1].trim());
    }
    return SubscriptionInfo(
      upload: map['upload'] ?? 0,
      download: map['download'] ?? 0,
      total: map['total'] ?? 0,
      expire: map['expire'] ?? 0,
    );
  }

  int get used => upload + download;

  int get remaining => total > used ? total - used : 0;
}

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required int id,
    @Default('') String label,
    String? currentGroupName,
    @Default('') String url,
    // When the subscription or file was last fetched: "Updated" and the
    // auto-update schedule.
    DateTime? lastUpdateDate,
    // When the person last edited it in the app; with [lastUpdateDate] it
    // tells a profile the core runs from one it has to apply again.
    DateTime? editedAt,
    required Duration autoUpdateDuration,
    SubscriptionInfo? subscriptionInfo,
    @Default(true) bool autoUpdate,
    @Default({}) Map<String, String> selectedMap,
    @Default(OverwriteType.standard) OverwriteType overwriteType,
    int? scriptId,
    int? order,
    AppFilterStash? appFilterStash,
  }) = _Profile;

  factory Profile.fromJson(Map<String, Object?> json) =>
      _$ProfileFromJson(json);

  factory Profile.normal({String? label, String url = ''}) {
    final id = snowflake.id;
    return Profile(
      label: label ?? '',
      url: url,
      id: id,
      autoUpdateDuration: defaultUpdateDuration,
    );
  }
}

final class ProfileRuleLink {
  final int? profileId;
  final int ruleId;
  final RuleScene? scene;
  final String? order;

  const ProfileRuleLink({
    this.profileId,
    required this.ruleId,
    this.scene,
    this.order,
  });

  @override
  bool operator ==(Object other) =>
      other is ProfileRuleLink &&
      other.profileId == profileId &&
      other.ruleId == ruleId &&
      other.scene == scene &&
      other.order == order;

  @override
  int get hashCode => Object.hash(profileId, ruleId, scene, order);
}

extension ProfileRuleLinkExt on ProfileRuleLink {
  String get key {
    final splits = <String?>[
      profileId?.toString(),
      ruleId.toString(),
      scene?.name,
    ];
    return splits.where((item) => item != null).join('_');
  }
}

@freezed
abstract class StandardOverwrite with _$StandardOverwrite {
  const factory StandardOverwrite({
    @Default([]) List<Rule> addedRules,
    @Default([]) List<int> disabledRuleIds,
  }) = _StandardOverwrite;

  factory StandardOverwrite.fromJson(Map<String, Object?> json) =>
      _$StandardOverwriteFromJson(json);
}

@freezed
abstract class ScriptOverwrite with _$ScriptOverwrite {
  const factory ScriptOverwrite({int? scriptId}) = _ScriptOverwrite;

  factory ScriptOverwrite.fromJson(Map<String, Object?> json) =>
      _$ScriptOverwriteFromJson(json);
}

extension ProfilesExt on List<Profile> {
  Profile? getProfile(int? profileId) {
    final index = indexWhere((profile) => profile.id == profileId);
    return index == -1 ? null : this[index];
  }

  String _getLabel(String label, int id) {
    final realLabel = label.takeFirstValid([id.toString()]);
    final hasDup =
        indexWhere(
          (element) => element.label == realLabel && element.id != id,
        ) !=
        -1;
    if (hasDup) {
      return _getLabel(utils.getOverwriteLabel(realLabel), id);
    } else {
      return label;
    }
  }

  ({List<Profile> profiles, Profile added}) copyAndAddProfile(Profile profile) {
    final List<Profile> profilesTemp = List.from(this);
    final index = profilesTemp.indexWhere(
      (element) => element.id == profile.id,
    );
    final updateProfile = profile.copyWith(
      label: _getLabel(profile.label, profile.id),
    );
    if (index == -1) {
      profilesTemp.add(updateProfile);
    } else {
      profilesTemp[index] = updateProfile;
    }
    return (profiles: profilesTemp, added: updateProfile);
  }
}

String profileUpdatingKey(int profileId) => 'profile_$profileId';

extension ProfileExtension on Profile {
  /// When the profile's file last changed, fetched or edited, in ms; what
  /// a re-apply and the readers of the file are keyed on.
  int? get revision {
    final times = [
      ?lastUpdateDate?.millisecondsSinceEpoch,
      ?editedAt?.millisecondsSinceEpoch,
    ];
    return times.isEmpty ? null : times.reduce((a, b) => a > b ? a : b);
  }

  ProfileType get type =>
      url.isEmpty == true ? ProfileType.file : ProfileType.url;

  bool get realAutoUpdate => url.isEmpty == true ? false : autoUpdate;

  String get realLabel => label.takeFirstValid([id.toString()]);

  String get fileName => '$id.yaml';

  String get updatingKey => profileUpdatingKey(id);

  /// [lane], [validate]: as for [update].
  Future<Profile?> checkAndUpdateAndCopy({
    required SerialQueue lane,
    required Future<String> Function(String path) validate,
  }) async {
    final mFile = await _getFile(false);
    final isExists = await mFile.exists();
    if (isExists || url.isEmpty) {
      return null;
    }
    return update(lane: lane, validate: validate);
  }

  Future<File> _getFile([bool autoCreate = true]) async {
    final path = await appPath.getProfilePath(id.toString());
    final file = File(path);
    final isExists = await file.exists();
    if (!isExists && autoCreate) {
      return await file.create(recursive: true);
    }
    return file;
  }

  Future<File> get file async {
    return _getFile();
  }

  /// [lane]: the lane of profile writes ([profileQueueProvider]);
  /// [validate]: the core's check of a config file, '' when it takes it;
  /// [labelFallback]: the name when neither the label nor the provider
  /// gives one, as on the first download.
  Future<Profile> update({
    required SerialQueue lane,
    required Future<String> Function(String path) validate,
    String? labelFallback,
  }) async {
    // One ingestion path: resolve any wrapper, dual-fetch (honest + Happ, the
    // richer wins), and normalize. Convert to a self-contained config, or pass a
    // clash doc through so the native validateConfig surfaces an honest error.
    final ingested = await ingest(url);
    final meta = ingested.meta;
    final synthesized = await artifactToConfigBytes(ingested.normalized);
    if (synthesized == null && isEmptyProxiesClashYaml(ingested.body)) {
      throw appLocalizations.quickStartNoServers;
    }
    final converted =
        synthesized ?? Uint8List.fromList(utf8.encode(ingested.body));
    notifyRefusedLinks(ingested.normalized.refused);
    final bytes = await _reapplyAppRouting(
      converted,
      synthesized: synthesized != null,
    );
    _notifyDanglingTargets(bytes);
    final updated = await copyWith(
      label: subscriptionLabel(
        label,
        profileTitle: meta.title,
        disposition: meta.disposition,
      ).takeFirstValid([labelFallback, id.toString()]),
      subscriptionInfo: SubscriptionInfo.formHString(meta.userinfo),
      autoUpdateDuration: meta.updateHours != null && meta.updateHours! > 0
          ? Duration(hours: meta.updateHours!)
          : autoUpdateDuration,
    ).saveFile(bytes, lane: lane, validate: validate);
    await (await originalFile).safeWriteAsBytes(converted);
    if (isClashConfigWithoutRouting(bytes)) {
      uiHost.showNotifier(appLocalizations.profileNoRoutingWarning);
    }
    return updated;
  }

  Future<File> get releasedAppsFile async =>
      File(await appPath.getReleasedAppsPath(id.toString()));

  Future<Set<String>> readReleasedApps() async =>
      decodeReleasedApps(await releasedAppsFile);

  // The subscription as last downloaded, to tell the edits made since.
  Future<File> get originalFile async =>
      File(await appPath.getOriginalPath(id.toString()));

  // A subscription refresh can rename/remove a proxy-group a routing rule
  // points at; warn (keep the rule, no auto-rewrite) so the user can re-target.
  void _notifyDanglingTargets(Uint8List bytes) {
    try {
      final content = utf8.decode(bytes);
      final dangling = danglingTargets(
        ProfileRulesDocument(content).rules,
        configTargets(content),
      );
      if (dangling.isNotEmpty) {
        uiHost.showNotifier(
          appLocalizations.appRoutingDanglingTargets(dangling.length),
        );
      }
    } catch (e) {
      commonPrint.log('dangling-target check failed: ${errorText(e)}');
    }
  }

  // Carry the user's per-app routing across a subscription refresh
  // (prefer-user); the raw download would otherwise drop it. Best-effort:
  // any failure falls back to the untouched download.
  // [synthesized]: the download was links quick start converted, not a
  // Clash document.
  Future<Uint8List> _reapplyAppRouting(
    Uint8List freshBytes, {
    required bool synthesized,
  }) async {
    try {
      final mFile = await _getFile(false);
      if (!await mFile.exists()) return freshBytes;
      final original = await originalFile;
      final hasOriginal = await original.exists();
      final result = reapplyAppRouting(
        previous: profileBeforeUpdate(
          this,
          await mFile.readAsString(),
          synthesized: synthesized,
          hasOriginal: hasOriginal,
        ),
        fresh: utf8.decode(freshBytes),
        original: hasOriginal ? await original.readAsString() : null,
        released: await readReleasedApps(),
      );
      if (!result.changed) return freshBytes;
      if (result.rerouted > 0) {
        uiHost.showNotifier(
          appLocalizations.edAAppsRerouted(result.rerouted, result.exit),
        );
      } else if (result.overlaid + result.conflicts > 0) {
        uiHost.showNotifier(
          appLocalizations.appRoutingRulesReapplied(
            result.overlaid,
            result.conflicts,
          ),
        );
      }
      return Uint8List.fromList(utf8.encode(result.content));
    } catch (e) {
      commonPrint.log('reapply app-routing failed: ${errorText(e)}');
      return freshBytes;
    }
  }

  /// [lane]: the lane of profile writes ([profileQueueProvider]);
  /// [validate]: the core's check of a config file, '' when it takes it.
  Future<Profile> saveFile(
    Uint8List bytes, {
    required SerialQueue lane,
    required Future<String> Function(String path) validate,
  }) async {
    final path = await appPath.tempFilePath;
    final tempFile = File(path);
    await tempFile.safeWriteAsBytes(bytes);
    try {
      final message = await validate(path).withTimeout(
        timeout: profileValidationTimeoutDuration,
        tag: 'validateConfig',
      );
      if (message.isNotEmpty) {
        throw message;
      }
      final mFile = await file;
      // Inside an apply or an edit that updates the subscription it runs in
      // that turn.
      await lane.run(() => tempFile.copy(mFile.path));
      _logImportWarnings(bytes);
      return copyWith(lastUpdateDate: DateTime.now());
    } finally {
      await tempFile.safeDelete();
    }
  }

  static void _logImportWarnings(Uint8List bytes) {
    try {
      final doc = loadYaml(utf8.decode(bytes, allowMalformed: true));
      if (doc is Map && doc['proxies'] is List) {
        final proxies = (doc['proxies'] as List)
            .whereType<Map<dynamic, dynamic>>();
        for (final warning in collectWeakCipherWarnings(proxies)) {
          commonPrint.log(warning, logLevel: LogLevel.warning);
        }
      }
    } catch (e) {
      // Only a warning: the import goes on, and says itself what is wrong
      // with a file that cannot be read. The log gets the kind of error
      // alone, since a YAML error quotes the file, keys and all.
      commonPrint.log('cipher warning scan skipped: ${e.runtimeType}');
    }
  }
}
