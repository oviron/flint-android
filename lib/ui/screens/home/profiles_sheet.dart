import 'dart:async';

import 'package:flint/controllers/profiles_controller.dart';
import 'package:flint/providers/profile_update_errors.dart';
import 'package:flint/common/common.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/clock.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'add_sheet.dart';
import 'profile_actions.dart';

/// Groups and nodes of a profile, read again whenever its file changes.
final profileStatsProvider = FutureProvider.autoDispose
    .family<({int groups, int nodes, int providers}), (int, int?)>(
      (ref, key) => ref.read(appControllerProvider).readProfileStats(key.$1),
    );

/// The profiles sheet: switch, update all, reorder and the row menu.
Future<void> showProfilesSheet(BuildContext context) {
  return showIskraSheet<void>(
    context: context,
    title: AppLocalizations.of(context).homeProfiles,
    dismiss: IskraSheetDismiss.none,
    actions: const [_UpdateAllButton()],
    builder: (_) => const ProfilesSheetBody(),
  );
}

class _UpdateAllButton extends ConsumerStatefulWidget {
  const _UpdateAllButton();

  @override
  ConsumerState<_UpdateAllButton> createState() => _UpdateAllButtonState();
}

class _UpdateAllButtonState extends ConsumerState<_UpdateAllButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    await updateProfiles(
      ref.read(profileUpdateErrorsProvider.notifier),
      ref.read(profilesProvider),
      update: ref.read(profilesControllerProvider).updateProfileShown,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final any = ref.watch(
      profilesProvider.select(
        (p) => p.any((profile) => profile.type == ProfileType.url),
      ),
    );
    if (_busy) {
      return const SizedBox.square(
        dimension: IskraSize.touch,
        child: Center(child: IskraSpinner()),
      );
    }
    return IskraIconButton(
      icon: IskraIcons.refresh,
      tooltip: l10n.homeUpdateAll,
      onPressed: any ? _run : null,
    );
  }
}

class ProfilesSheetBody extends ConsumerStatefulWidget {
  const ProfilesSheetBody({super.key});

  @override
  ConsumerState<ProfilesSheetBody> createState() => _ProfilesSheetBodyState();
}

class _ProfilesSheetBodyState extends ConsumerState<ProfilesSheetBody> {
  // Holds the dragged order until the store echoes it back.
  List<Profile>? _order;

  void _reorder(List<Profile> profiles, int from, int to) {
    final next = [...profiles];
    final moved = next.removeAt(from);
    next.insert(to, moved);
    setState(() => _order = next);
    ref.read(profilesControllerProvider).reorder(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final stored = ref.watch(profilesProvider);
    final order = _order;
    final byId = {for (final p in stored) p.id: p};
    final profiles =
        order != null &&
            order.length == byId.length &&
            order.every((p) => byId.containsKey(p.id))
        ? [for (final p in order) byId[p.id]!]
        : stored;
    final currentId = ref.watch(currentProfileIdProvider);
    final refusal = ref.watch(profileRefusalProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (refusal != null) ...[
          ReasonLine(
            icon: IskraIcons.error,
            tone: IskraTone.danger,
            text: l10n.homeProfileRefused(refusal.reason, refusal.kept),
          ),
          const SizedBox(height: IskraSpace.s3),
        ],
        if (profiles.isNotEmpty)
          IskraCard(
            child: ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: profiles.length,
              onReorderItem: (from, to) => _reorder(profiles, from, to),
              proxyDecorator: (child, _, _) => Material(
                color: t.raised,
                elevation: 4,
                borderRadius: IskraRadius.all(IskraRadius.m),
                child: child,
              ),
              itemBuilder: (_, i) => Column(
                key: ValueKey(profiles[i].id),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                  ProfileTile(
                    index: i,
                    profile: profiles[i],
                    active: profiles[i].id == currentId,
                    onMoveUp: i == 0
                        ? null
                        : () => _reorder(profiles, i, i - 1),
                    onMoveDown: i == profiles.length - 1
                        ? null
                        : () => _reorder(profiles, i, i + 1),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: IskraSpace.s3),
        IskraButton(
          label: l10n.homeAddProfile,
          icon: IskraIcons.plus,
          variant: IskraButtonVariant.dashed,
          expand: true,
          onPressed: () => unawaited(showAddProfileSheet(context)),
        ),
      ],
    );
  }
}

enum _ProfileAction { edit, update, copyLink, yaml, export, delete }

/// One profile in the sheet: drag handle, name and details, ✓ when active,
/// and its menu.
class ProfileTile extends ConsumerWidget {
  final int index;
  final Profile profile;
  final bool active;

  /// The same moves as the drag, for TalkBack.
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  const ProfileTile({
    super.key,
    required this.index,
    required this.profile,
    required this.active,
    this.onMoveUp,
    this.onMoveDown,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final stats = ref
        .watch(profileStatsProvider((profile.id, profile.revision)))
        .value;
    final error = ref.watch(
      profileUpdateErrorsProvider.select((e) => e[profile.id]),
    );
    final updating = ref.watch(isUpdatingProvider(profile.updatingKey));
    final applying = active && ref.watch(loadingProvider(LoadingTag.proxies));
    final details = [
      if (applying) l10n.homeApplyingTitle,
      ...profileDetails(
        l10n,
        profile,
        stats: stats,
        now: ref.watch(clockProvider),
      ),
    ];
    final subStyle = IskraType.caption.copyWith(color: t.text2);
    return Semantics(
      selected: active,
      button: true,
      child: InkWell(
        onTap: active
            ? null
            : () {
                ref.read(profileRefusalProvider.notifier).clear();
                ref.read(currentProfileIdProvider.notifier).value = profile.id;
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: IskraSize.row),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              IskraSpace.s2,
              IskraSpace.s1_5,
              IskraSpace.s1,
              IskraSpace.s1_5,
            ),
            child: Row(
              spacing: IskraSpace.s2,
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Semantics(
                    customSemanticsActions: {
                      CustomSemanticsAction(label: l10n.homeMoveUp): ?onMoveUp,
                      CustomSemanticsAction(label: l10n.homeMoveDown):
                          ?onMoveDown,
                    },
                    child: SizedBox.square(
                      dimension: IskraSize.touch,
                      child: Center(
                        child: IskraIcon(
                          IskraIcons.drag,
                          color: t.text3,
                          semanticLabel: l10n.homeDrag,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        profile.realLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: IskraType.bodyL
                            .weight(active ? FontWeight.w600 : FontWeight.w500)
                            .copyWith(color: active ? t.accentText : t.text),
                      ),
                      if (details.isNotEmpty)
                        Text(details.join('\n'), style: subStyle),
                      if (error != null)
                        Text(
                          l10n.homeUpdateFailed(error),
                          style: subStyle.copyWith(color: t.danger),
                        ),
                    ],
                  ),
                ),
                if (active)
                  IskraIcon(
                    IskraIcons.check,
                    color: t.accentText,
                    semanticLabel: l10n.homeActive,
                  ),
                if (updating)
                  const SizedBox.square(
                    dimension: IskraSize.touch,
                    child: Center(child: IskraSpinner(small: true)),
                  )
                else
                  IskraMenuButton<_ProfileAction>(
                    tooltip: l10n.homeProfileActions(profile.realLabel),
                    items: _menu(l10n),
                    onSelected: (action) => _run(context, ref, action),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<IskraMenuItem<_ProfileAction>> _menu(AppLocalizations l10n) {
    final url = profile.type == ProfileType.url;
    return [
      IskraMenuItem(
        value: _ProfileAction.edit,
        label: l10n.homeEdit,
        icon: IskraIcons.edit,
      ),
      IskraMenuItem(
        value: _ProfileAction.update,
        label: l10n.homeUpdate,
        icon: IskraIcons.refresh,
        enabled: url,
      ),
      IskraMenuItem(
        value: _ProfileAction.copyLink,
        label: l10n.homeCopyLink,
        icon: IskraIcons.copy,
        enabled: url,
      ),
      IskraMenuItem(
        value: _ProfileAction.yaml,
        label: l10n.homeYaml,
        icon: IskraIcons.code,
      ),
      IskraMenuItem(
        value: _ProfileAction.export,
        label: l10n.homeExport,
        icon: IskraIcons.upload,
      ),
      const IskraMenuItem.separator(),
      IskraMenuItem(
        value: _ProfileAction.delete,
        label: l10n.homeDelete,
        icon: IskraIcons.trash,
        danger: true,
      ),
    ];
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    _ProfileAction action,
  ) async {
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case _ProfileAction.edit:
        await IskraRoutes.openProfileEditor(context, profile.id);
      case _ProfileAction.update:
        await updateProfiles(ref.read(profileUpdateErrorsProvider.notifier), [
          profile,
        ], update: ref.read(profilesControllerProvider).updateProfileShown);
      case _ProfileAction.copyLink:
        await Clipboard.setData(ClipboardData(text: profile.url));
        if (context.mounted) showIskraToast(context, l10n.homeLinkCopied);
      case _ProfileAction.yaml:
        await IskraRoutes.openProfileYaml(context, profile.id);
      case _ProfileAction.export:
        final saved = await uiHost.safeRun<bool>(() async {
          final file = await profile.file;
          return picker.saveFileFrom(profile.realLabel, file.path);
        });
        if (saved == true && context.mounted) {
          showIskraToast(context, l10n.homeExported);
        }
      case _ProfileAction.delete:
        await confirmDeleteProfile(context, ref, profile);
    }
  }
}

/// Asks before deleting; for the active profile it says which one takes
/// over.
Future<void> confirmDeleteProfile(
  BuildContext context,
  WidgetRef ref,
  Profile profile,
) async {
  final l10n = AppLocalizations.of(context);
  final active = ref.read(currentProfileIdProvider) == profile.id;
  final next = ref
      .read(profilesProvider)
      .where((p) => p.id != profile.id)
      .firstOrNull;
  final ok = await showIskraDialog(
    context: context,
    icon: IskraIcons.trash,
    title: l10n.homeDeleteTitle(profile.realLabel),
    text: !active
        ? l10n.homeDeleteText
        : next == null
        ? l10n.homeDeleteLastText
        : l10n.homeDeleteActiveText(next.realLabel),
    confirmLabel: l10n.homeDelete,
    danger: true,
  );
  if (ok) await ref.read(profilesControllerProvider).deleteProfile(profile.id);
}
