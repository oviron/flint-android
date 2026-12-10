import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets.dart';

/// The Quick Settings tile: adding it, and what a tap on it does.
class TileView extends ConsumerWidget {
  const TileView({super.key});

  Future<void> _add(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final plugin = app;
    final code = plugin == null
        ? -1
        : await overFlint(() => plugin.requestAddTile('Flint'));
    if (!context.mounted) return;
    // 1 = added, 2 = already there; below zero is our own «no system prompt
    // here», which leaves the shade editor as the only way.
    showIskraToast(
      context,
      switch (code) {
        1 || 2 => l.quickTileAdded,
        < 0 => l.quickTileManual,
        _ => l.quickTileNotAdded,
      },
      icon: code == 1 || code == 2 ? IskraIcons.checkCircle : IskraIcons.info,
      tone: code == 1 || code == 2 ? IskraTone.ok : IskraTone.info,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final collapse = ref.watch(
      appSettingProvider.select((s) => s.quickTileCollapsePanel),
    );
    return SettingsPage(
      title: l.setTile,
      onReset: () => ref
          .read(appSettingProvider.notifier)
          .update((s) => s.copyWith(quickTileCollapsePanel: true)),
      resetText: l.setTileResetText,
      children: [
        IskraCardList(
          children: [
            IskraRow(
              icon: IskraIcons.plus,
              title: l.quickTileTitle,
              subtitle: l.quickTileDesc,
              onTap: () => _add(context),
            ),
            IskraRow(
              title: l.quickTileCollapsePanel,
              subtitle: l.quickTileCollapsePanelDesc,
              trailing: IskraTrailing.switcher(
                value: collapse,
                onChanged: (v) => ref
                    .read(appSettingProvider.notifier)
                    .update((s) => s.copyWith(quickTileCollapsePanel: v)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
