import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/editor/profile/profile_edit_repo.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// «Дополнительно» of the profile editor: the rare things in one page.
class EditorMoreScreen extends ConsumerWidget {
  final int profileId;

  const EditorMoreScreen({super.key, required this.profileId});

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final saved = await ref
        .read(profileEditRepoProvider)
        .exportProfile(profileId);
    if (saved && context.mounted) showIskraToast(context, l10n.edBExported);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final profiles = ref.read(profilesProvider);
    final profile = profiles.getProfile(profileId);
    if (profile == null) return;
    final active = ref.read(currentProfileIdProvider) == profileId;
    final others = profiles.where((p) => p.id != profileId);
    final text = !active
        ? l10n.edBDeleteProfileText
        : others.isEmpty
        ? l10n.edBDeleteLastProfileText
        : l10n.edBDeleteActiveProfileText(others.first.realLabel);
    final ok = await showIskraDialog(
      context: context,
      title: l10n.edBDeleteProfileTitle(profile.realLabel),
      text: text,
      icon: IskraIcons.trash,
      confirmLabel: l10n.edBDelete,
      cancelLabel: l10n.actionCancel,
      danger: true,
    );
    if (!ok || !context.mounted) return;
    await ref.read(profileEditRepoProvider).deleteProfile(profileId);
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider(profileId));
    final label = profile?.realLabel ?? '';
    final mode = switch (profile?.overwriteType ?? OverwriteType.standard) {
      OverwriteType.standard => l10n.edBModeStandard,
      OverwriteType.script => l10n.edBModeScript,
    };
    return IskraScaffold(
      appBar: IskraAppBar(title: l10n.edBMoreTitle, subtitle: label),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          IskraSpace.pageX,
          IskraSpace.s1,
          IskraSpace.pageX,
          IskraSpace.s8,
        ),
        children: [
          IskraCardList(
            children: [
              IskraRow(
                icon: IskraIcons.layers,
                title: l10n.edBOverride,
                subtitle: l10n.edBOverrideSubtitle(mode),
                trailing: const IskraTrailing.chevron(),
                onTap: () => IskraRoutes.openOverride(context, profileId),
              ),
              IskraRow(
                icon: IskraIcons.code,
                title: l10n.edBYaml,
                subtitle: l10n.edBYamlSubtitle,
                trailing: const IskraTrailing.chevron(),
                onTap: () => IskraRoutes.openProfileYaml(context, profileId),
              ),
              IskraRow(
                icon: IskraIcons.upload,
                title: l10n.edBExport,
                subtitle: l10n.edBExportSubtitle(label),
                onTap: () => _export(context, ref),
              ),
            ],
          ),
          const SizedBox(height: IskraSpace.s6),
          IskraCardList(
            children: [
              IskraRow(
                icon: IskraIcons.trash,
                danger: true,
                title: l10n.edBDeleteProfile,
                subtitle: l10n.edBDeleteProfileSubtitle,
                onTap: () => _delete(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
