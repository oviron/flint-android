import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/ingest/pipeline.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reads and writes one profile for the editor screens. Every write is
/// checked by the core first and hot-applied on the active profile; a
/// refusal comes back as the core's message and nothing is written.
abstract interface class ProfileEditRepo {
  Future<String> readYaml(int profileId);

  Future<RoutingModel> readModel(int profileId);

  /// Writes [model] onto the profile file; null on success.
  Future<String?> writeModel(int profileId, RoutingModel model);

  /// Replaces the profile file with [yaml]; null on success.
  Future<String?> writeYaml(int profileId, String yaml);

  /// The config the core runs for this profile, overrides included.
  Future<String> compiledYaml(int profileId);

  /// The ingest pipeline: a link, a pasted list or a subscription URL.
  Future<Ingested> ingest(String input);

  /// Saves the profile file where the person picks; true when saved.
  Future<bool> exportProfile(int profileId);

  Future<void> deleteProfile(int profileId);

  /// Text of a file the person picks, or null.
  Future<String?> pickTextFile();

  /// Rebuilds the active profile's config after an override change.
  void reapply();

  /// Fetches a rule list the core has loaded again; the error or ''.
  Future<String> updateRuleProvider(ExternalProvider provider);
}

final profileEditRepoProvider = Provider<ProfileEditRepo>(
  AppProfileEditRepo.new,
);

class AppProfileEditRepo implements ProfileEditRepo {
  final Ref _ref;

  AppProfileEditRepo(this._ref);

  @override
  Future<String> readYaml(int profileId) async {
    final file = File(await appPath.getProfilePath(profileId.toString()));
    return await file.exists() ? file.readAsString() : '';
  }

  @override
  Future<RoutingModel> readModel(int profileId) =>
      appController.readRoutingModel(profileId);

  @override
  Future<String?> writeModel(int profileId, RoutingModel model) =>
      appController.writeRoutingModel(profileId, model);

  @override
  Future<String?> writeYaml(int profileId, String yaml) async {
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    if (profile == null) return '';
    try {
      await appController.saveProfileFile(
        profile,
        Uint8List.fromList(utf8.encode(yaml)),
      );
    } catch (e) {
      final message = e.toString();
      return message.isEmpty ? '?' : message;
    }
    if (profileId == _ref.read(currentProfileIdProvider)) {
      _ref.invalidate(effectiveAccessControlProvider);
      await appController.applyProfile(force: true);
    }
    return null;
  }

  @override
  Future<String> compiledYaml(int profileId) async =>
      encodeYamlTask(await appController.getProfileWithId(profileId));

  @override
  Future<Ingested> ingest(String input) => _ingestPipeline(input);

  @override
  Future<bool> exportProfile(int profileId) async {
    final profile = _ref.read(profilesProvider).getProfile(profileId);
    if (profile == null) return false;
    final file = await profile.file;
    final saved = await picker.saveFile(
      profile.realLabel,
      await file.readAsBytes(),
    );
    return saved != null;
  }

  @override
  Future<void> deleteProfile(int profileId) =>
      appController.deleteProfile(profileId);

  @override
  Future<String?> pickTextFile() async {
    final file = await picker.pickerFile();
    final bytes = file?.bytes;
    if (bytes == null) return null;
    return utf8.decode(bytes, allowMalformed: true);
  }

  @override
  void reapply() => appController.autoApplyProfile();

  @override
  Future<String> updateRuleProvider(ExternalProvider provider) =>
      appController.updateProvider(provider, showLoading: true);
}

Future<Ingested> _ingestPipeline(String input) => ingest(input);
