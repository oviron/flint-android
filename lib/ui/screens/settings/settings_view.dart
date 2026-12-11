import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/providers/network_state.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/telemetry/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'about.dart';
import 'advanced.dart';
import 'appearance.dart';
import 'backup.dart';
import 'providers.dart';
import 'telemetry.dart';
import 'tile.dart';
import 'widgets.dart';
import 'work_mode.dart';

/// The Настройки tab: the active profile, then settings grouped by task,
/// with everything about the core in «Расширенные».
class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final exempt = ref.watch(batteryExemptionProvider);
    return IskraScaffold(
      appBar: IskraAppBar(title: l.setTitle, root: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          IskraSpace.pageX,
          IskraSpace.s1,
          IskraSpace.pageX,
          IskraSpace.s8,
        ),
        children: [
          const _ProfileCard(),
          SectionHeader(l.setSectionConnection),
          if (exempt == false) ...[
            ReasonLine(
              icon: IskraIcons.warning,
              tone: IskraTone.warn,
              title: l.setBatteryTitle,
              text: l.setBatteryText,
              onTap: () =>
                  ref.read(batteryExemptionProvider.notifier).request(),
            ),
            const SizedBox(height: IskraSpace.s3),
          ],
          const _ConnectionCard(),
          SectionHeader(l.setSectionView),
          IskraCardList(
            children: [
              IskraRow(
                icon: IskraIcons.palette,
                title: l.setAppearance,
                subtitle: appearanceSummary(context, ref),
                trailing: const IskraTrailing.chevron(),
                onTap: () => pushSettingsPage(context, const AppearanceView()),
              ),
            ],
          ),
          SectionHeader(l.setSectionData),
          IskraCardList(
            children: [
              IskraRow(
                icon: IskraIcons.backup,
                title: l.setBackup,
                subtitle: _backupSummary(l, ref.watch(davSettingProvider)),
                trailing: const IskraTrailing.chevron(),
                onTap: () => pushSettingsPage(context, const BackupView()),
              ),
            ],
          ),
          SectionHeader(l.setSectionHelp),
          IskraCardList(
            children: [
              IskraRow(
                icon: IskraIcons.activity,
                title: l.setDiagnostics,
                trailing: const IskraTrailing.chevron(),
                onTap: () => IskraRoutes.openDiagnostics(context),
              ),
              if (ref.watch(telemetryAvailableProvider).value == true)
                IskraRow(
                  icon: IskraIcons.bug,
                  title: l.setTelemetry,
                  trailing: IskraTrailing.value(
                    telemetrySummary(l, ref.watch(appSettingProvider)),
                  ),
                  onTap: () => pushSettingsPage(context, const TelemetryView()),
                ),
              IskraRow(
                icon: IskraIcons.info,
                title: l.setAbout,
                trailing: IskraTrailing.value(ref.watch(appVersionProvider)),
                onTap: () => pushSettingsPage(context, const AboutView()),
              ),
            ],
          ),
          const SizedBox(height: IskraSpace.s3),
          IskraCardList(
            children: [
              IskraRow(
                icon: IskraIcons.chip,
                title: l.setAdvanced,
                subtitle: l.setAdvancedDesc,
                trailing: const IskraTrailing.chevron(),
                onTap: () => pushSettingsPage(context, const AdvancedView()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _backupSummary(AppLocalizations l, DAVProps? dav) {
    if (dav == null) return l.setBackupNotBound;
    final host = Uri.tryParse(dav.uri)?.host;
    return l.setBackupBound(host == null || host.isEmpty ? dav.uri : host);
  }
}

/// «Тёмная · из обоев · Русский».
String appearanceSummary(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context);
  final theme = ref.watch(themeSettingProvider);
  final locale = ref.watch(appSettingProvider.select((s) => s.locale));
  return [
    themeModeLabel(l, theme.themeMode),
    if (theme.primaryColor == null) l.setAccentWallpaperShort,
    locale == null ? l.setLanguageSystem : localeDisplayName(locale),
  ].join(' · ');
}

String themeModeLabel(AppLocalizations l, ThemeMode mode) => switch (mode) {
  ThemeMode.system => l.setThemeSystem,
  ThemeMode.light => l.setThemeLight,
  ThemeMode.dark => l.setThemeDark,
};

class _ProfileCard extends ConsumerWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(currentProfileProvider);
    if (profile == null) {
      return IskraCardList(
        children: [
          IskraRow(
            icon: IskraIcons.layers,
            iconStyle: IskraRowIcon.accent,
            title: l.setProfileNone,
            subtitle: l.setProfileAdd,
            trailing: const IskraTrailing.chevron(),
            onTap: () => IskraRoutes.openProfiles(context),
          ),
        ],
      );
    }
    final updated = profile.lastUpdateDate;
    final acl = ref.watch(effectiveAccessControlProvider).value;
    final rules = ref.watch(profileRuleCountProvider(profile.id)).value;
    return IskraCardList(
      children: [
        IskraRow(
          icon: IskraIcons.layers,
          iconStyle: IskraRowIcon.accent,
          title: profile.realLabel,
          subtitle: updated == null
              ? null
              : l.setProfileUpdated(updated.lastUpdateTimeDesc),
          trailing: const IskraTrailing.chevron(),
          onTap: () => IskraRoutes.openProfileEditor(context, profile.id),
        ),
        IskraRow(
          icon: IskraIcons.apps,
          title: l.setApps,
          subtitle: acl == null ? null : appsSummary(l, acl),
          trailing: const IskraTrailing.chevron(),
          onTap: () => IskraRoutes.openAppsRouting(context, profile.id),
        ),
        IskraRow(
          icon: IskraIcons.rules,
          title: l.setRules,
          trailing: rules == null
              ? const IskraTrailing.chevron()
              : IskraTrailing.value(l.setRulesCount(rules)),
          onTap: () => IskraRoutes.openRulesEditor(context, profile.id),
        ),
      ],
    );
  }
}

/// «Выбранные · 9 изменено»: which apps go through the VPN.
String appsSummary(AppLocalizations l, AccessControlProps acl) {
  if (!acl.enable) return l.setAppsAll;
  final selected = acl.mode == AccessControlMode.acceptSelected;
  final count = selected ? acl.acceptList.length : acl.rejectList.length;
  return l.setAppsSummary(
    selected ? l.setAppsSelected : l.setAppsExcept,
    count,
  );
}

class _ConnectionCard extends ConsumerWidget {
  const _ConnectionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final vpn = ref.watch(vpnSettingProvider.select((s) => s.enable));
    final autoRun = ref.watch(appSettingProvider.select((s) => s.autoRun));
    final autoStart = ref.watch(autoStartProvider);
    return IskraCardList(
      children: [
        IskraRow(
          icon: IskraIcons.shield,
          title: l.setWorkMode,
          trailing: IskraTrailing.value(
            vpn ? l.setWorkModeVpnShort : l.setWorkModePortShort,
          ),
          onTap: () => pushSettingsPage(context, const WorkModeView()),
        ),
        IskraRow(
          icon: IskraIcons.wifi,
          title: l.networkRulesTitle,
          subtitle: netRulesSummary(l, ref.watch(networkRulesNowProvider)),
          trailing: const IskraTrailing.chevron(),
          onTap: () => IskraRoutes.openNetworkRules(context),
        ),
        IskraRow(
          icon: IskraIcons.power,
          title: l.setAutoRun,
          trailing: IskraTrailing.switcher(
            value: autoRun,
            onChanged: (v) => ref
                .read(appSettingProvider.notifier)
                .update((s) => s.copyWith(autoRun: v)),
          ),
        ),
        if (autoStart != null)
          IskraRow(
            icon: IskraIcons.clock,
            title: l.setAutoStart,
            // The same receiver also starts on an update of Flint.
            subtitle: l.setAutoStartDesc,
            trailing: IskraTrailing.switcher(
              value: autoStart,
              onChanged: (v) => ref.read(autoStartProvider.notifier).set(v),
            ),
          ),
        IskraRow(
          icon: IskraIcons.bolt,
          title: l.setTile,
          trailing: const IskraTrailing.chevron(),
          onTap: () => pushSettingsPage(context, const TileView()),
        ),
      ],
    );
  }
}

/// «Вкл · сейчас: VPN выключен».
String netRulesSummary(AppLocalizations l, NetworkRulesNow now) {
  if (!now.enabled) return l.setOff;
  if (now.isManual) return l.setNetRulesManualSummary;
  if (now.answer == NetworkRulesAnswer.waiting) {
    return l.setNetRulesOnSummary(l.setNetRulesChecking);
  }
  if (now.answer == NetworkRulesAnswer.unavailable) {
    return l.setNetRulesOnSummary(l.setNetRulesNoAnswer);
  }
  return l.setNetRulesOnSummary(switch (now.decision) {
    NetworkDecision.start => l.setNetRulesWantOn,
    NetworkDecision.stop => l.setNetRulesWantOff,
    NetworkDecision.leaveAsIs => l.setNetRulesWantLeave,
  });
}
