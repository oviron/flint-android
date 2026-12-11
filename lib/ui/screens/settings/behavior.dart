import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'widgets.dart';

/// Back to the defaults of "Behaviour".
void resetBehavior(WidgetRef ref) {
  ref
      .read(appSettingProvider.notifier)
      .update(
        (s) => s.copyWith(
          closeConnections: true,
          minimizeOnExit: true,
          hidden: false,
          liveUpdate: false,
        ),
      );
}

/// How connections and the app window behave.
class BehaviorView extends ConsumerWidget {
  const BehaviorView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(appSettingProvider);
    void update(AppSettingProps Function(AppSettingProps) apply) =>
        ref.read(appSettingProvider.notifier).update(apply);
    final live = ref.watch(liveUpdateStateProvider);
    return SettingsPage(
      title: l.setBehavior,
      onReset: () => resetBehavior(ref),
      resetText: l.setBehaviorResetText,
      children: [
        SectionHeader(l.setSectionConnections, first: true),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setCloseConnections,
              subtitle: l.setCloseConnectionsDesc,
              trailing: IskraTrailing.switcher(
                value: s.closeConnections,
                onChanged: (v) =>
                    update((s) => s.copyWith(closeConnections: v)),
              ),
            ),
          ],
        ),
        SectionHeader(l.setSectionApp),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setMinimizeOnBack,
              subtitle: l.setMinimizeOnBackDesc,
              trailing: IskraTrailing.switcher(
                value: s.minimizeOnExit,
                onChanged: (v) => update((s) => s.copyWith(minimizeOnExit: v)),
              ),
            ),
            IskraRow(
              title: l.setHideFromRecents,
              subtitle: l.setHideFromRecentsDesc,
              trailing: IskraTrailing.switcher(
                value: s.hidden,
                onChanged: (v) => update((s) => s.copyWith(hidden: v)),
              ),
            ),
            if (live.supported)
              IskraRow(
                title: l.setLiveUpdate,
                subtitle: l.setLiveUpdateDesc,
                trailing: IskraTrailing.switcher(
                  value: s.liveUpdate,
                  onChanged: (v) => update((s) => s.copyWith(liveUpdate: v)),
                ),
              ),
          ],
        ),
        if (live.supported && s.liveUpdate && !live.allowed) ...[
          const SizedBox(height: IskraSpace.s3),
          ReasonLine(
            icon: IskraIcons.info,
            tone: IskraTone.warn,
            text: '${l.setLiveUpdateOff} ',
            strong: l.setLiveUpdateOpen,
            onTap: () =>
                ref.read(liveUpdateStateProvider.notifier).openSettings(),
          ),
        ],
      ],
    );
  }
}
