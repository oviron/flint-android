import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/pages/editor.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/state.dart';
import 'package:flint/views/profiles/overwrite.dart';
import 'package:flint/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// «Дополнительно» of the profile editor until its own screen lands: the
// profile override and the profile's YAML.
class ProfileMoreView extends ConsumerWidget {
  final int profileId;

  const ProfileMoreView({super.key, required this.profileId});

  Future<void> _editYaml(BuildContext context, Profile profile) async {
    final file = File(await appPath.getProfilePath(profile.id.toString()));
    if (!await file.exists()) return;
    final raw = await file.readAsString();
    if (!context.mounted) return;
    final title = profile.realLabel;
    final data = await BaseNavigator.push<String>(
      context,
      EditorPage(
        title: title,
        content: raw,
        onSave: (context, _, content) => _validateAndPop(context, content),
        onPop: (context, _, content) async {
          if (content == raw) return true;
          final res = await globalState.showMessage(
            title: title,
            message: TextSpan(text: appLocalizations.hasCacheChange),
          );
          if (res == true && context.mounted) {
            unawaited(_validateAndPop(context, content));
            return false;
          }
          return true;
        },
      ),
    );
    if (data == null) return;
    var next = profile;
    if (profile.type == ProfileType.url && profile.autoUpdate) {
      final res = await globalState.showMessage(
        title: appLocalizations.tip,
        message: TextSpan(text: appLocalizations.profileHasUpdate),
      );
      if (res == true) next = profile.copyWith(autoUpdate: false);
    }
    await appController.saveProfileFile(
      next,
      Uint8List.fromList(utf8.encode(data)),
    );
    appController.autoApplyProfile();
  }

  Future<void> _validateAndPop(BuildContext context, String data) async {
    final message = await appController.safeRun<String>(
      () => coreController.validateConfigWithData(data),
      silence: false,
    );
    if (message?.isNotEmpty == true) {
      unawaited(
        globalState.showMessage(
          title: appLocalizations.tip,
          message: TextSpan(text: message),
        ),
      );
      return;
    }
    if (context.mounted) Navigator.of(context).pop(data);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(
      profilesProvider.select((p) => p.getProfile(profileId)),
    );
    return CommonScaffold(
      title: appLocalizations.edAMore,
      body: profile == null
          ? const SizedBox()
          : ListView(
              children: [
                ListItem(
                  leading: const Icon(Icons.layers_outlined),
                  title: Text(appLocalizations.edAOverride),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => BaseNavigator.push(
                    context,
                    OverwriteView(profileId: profileId),
                  ),
                ),
                ListItem(
                  leading: const Icon(Icons.code),
                  title: const Text('YAML'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _editYaml(context, profile),
                ),
              ],
            ),
    );
  }
}
