import 'dart:async';

import 'package:flint/providers/plugins.dart';
import 'package:flint/controllers/backup_controller.dart';
import 'package:flint/common/common.dart';
import 'package:flint/dev/iskra_gallery.dart';
import 'package:flint/controller.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/common.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets.dart';

void _setDeveloperMode(WidgetRef ref, bool value) => ref
    .read(appSettingProvider.notifier)
    .update((s) => s.copyWith(developerMode: value));

/// Tools for testing the app, shown once developer mode is on.
class DeveloperView extends ConsumerWidget {
  const DeveloperView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final enabled = ref.watch(
      appSettingProvider.select((s) => s.developerMode),
    );
    return SettingsPage(
      title: l.setDeveloper,
      onReset: () => _setDeveloperMode(ref, false),
      resetText: l.setDeveloperResetText,
      children: [
        IskraCardList(
          children: [
            IskraRow(
              title: l.developerMode,
              trailing: IskraTrailing.switcher(
                value: enabled,
                onChanged: (v) => _setDeveloperMode(ref, v),
              ),
            ),
          ],
        ),
        SectionHeader(l.setSectionDevTools),
        IskraCardList(
          children: [
            IskraRow(
              title: l.messageTest,
              onTap: () => showIskraToast(context, l.messageTestTip),
            ),
            IskraRow(
              title: l.logsTest,
              onTap: () {
                for (var i = 0; i < 1000; i++) {
                  ref
                      .read(appControllerProvider)
                      .addLog(
                        Log.app(
                          '[$i]${utils.generateRandomString(maxLength: 200, minLength: 20)}',
                        ),
                      );
                }
              },
            ),
            if (globalState.isPre)
              IskraRow(
                title: l.crashTest,
                danger: true,
                onTap: () async {
                  final ok = await showIskraDialog(
                    context: context,
                    icon: IskraIcons.bug,
                    title: l.crashTest,
                    text: l.confirmForceCrashCore,
                    confirmLabel: l.crashTest,
                    danger: true,
                  );
                  if (ok) unawaited(ref.read(coreControllerProvider).crash());
                },
              ),
            IskraRow(
              title: l.pruneCache,
              onTap: ref.read(backupControllerProvider).shakingStore,
            ),
            // A tool for building screens: debug builds only.
            if (kDebugMode)
              IskraRow(
                title: 'Iskra gallery',
                trailing: const IskraTrailing.chevron(),
                onTap: () =>
                    BaseNavigator.push<void>(context, const IskraGalleryPage()),
              ),
          ],
        ),
      ],
    );
  }
}
