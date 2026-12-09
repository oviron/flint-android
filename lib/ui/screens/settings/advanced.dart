import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/tun_stack.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'behavior.dart';
import 'core.dart';
import 'core_version.dart';
import 'developer.dart';
import 'dns.dart';
import 'geodata.dart';
import 'global_rules.dart';
import 'logging.dart';
import 'scripts.dart';
import 'sniffer.dart';
import 'tunnel.dart';
import 'widgets.dart';

/// Everything not needed every day: network and core, rules for all
/// profiles, how the app behaves, and wiping it.
class AdvancedView extends ConsumerWidget {
  const AdvancedView({super.key});

  void _resetAll(WidgetRef ref) {
    resetTunnel(ref);
    resetDns(ref);
    resetSniffer(ref);
    resetCore(ref);
    resetGeodata(ref);
    resetBehavior(ref);
    resetLogging(ref);
  }

  Future<void> _clearData(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final ok = await showIskraDialog(
      context: context,
      icon: IskraIcons.trash,
      title: l.setClearDataConfirm,
      text: l.setClearDataText,
      confirmLabel: l.actionReset,
      danger: true,
    );
    if (ok) await appController.handleClear();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final patch = ref.watch(patchClashConfigProvider);
    final overrideDns = ref.watch(overrideDnsProvider);
    final interval = ref.watch(
      appSettingProvider.select((s) => s.geoUpdateInterval),
    );
    final rules = ref.watch(globalRulesProvider).value ?? const [];
    final scripts = ref.watch(scriptsProvider).value ?? const [];
    final developer = ref.watch(
      appSettingProvider.select((s) => s.developerMode),
    );
    Widget row(IskraIcons icon, String title, String? subtitle, Widget page) =>
        IskraRow(
          icon: icon,
          title: title,
          subtitle: subtitle,
          trailing: const IskraTrailing.chevron(),
          onTap: () => pushSettingsPage(context, page),
        );
    return SettingsPage(
      title: l.setAdvanced,
      onReset: () => _resetAll(ref),
      resetText: l.setAdvancedResetText,
      children: [
        SectionHeader(l.setSectionNetCore, first: true),
        IskraCardList(
          children: [
            row(
              IskraIcons.route,
              l.setTunnel,
              l.setTunnelSummary(
                ref.watch(effectiveTunStackProvider).name,
                patch.tun.mtu,
              ),
              const TunnelView(),
            ),
            row(
              IskraIcons.dns,
              l.setDns,
              overrideDns
                  ? l.setDnsOwn(patch.dns.enhancedMode.name)
                  : l.setDnsProfile,
              const DnsView(),
            ),
            row(
              IskraIcons.search,
              l.setSniffer,
              patch.sniffer.config.enable ? l.setOn : l.setOff,
              const SnifferView(),
            ),
            row(
              IskraIcons.chip,
              l.setCore,
              coreVersionSummary(context, ref),
              const CoreView(),
            ),
            row(IskraIcons.globe, l.setGeodata, switch (interval) {
              GeoUpdateInterval.off => l.setGeoSummaryOff,
              GeoUpdateInterval.daily => l.setGeoSummaryDaily,
              GeoUpdateInterval.every3Days => l.setGeoSummaryEvery3Days,
              GeoUpdateInterval.weekly => l.setGeoSummaryWeekly,
            }, const GeodataView()),
          ],
        ),
        SectionHeader(l.setRules),
        IskraCardList(
          children: [
            row(
              IskraIcons.rules,
              l.setGlobalRules,
              rules.isEmpty ? l.setRulesNone : l.setRulesCount(rules.length),
              const GlobalRulesView(),
            ),
            row(
              IskraIcons.code,
              l.setScripts,
              scripts.isEmpty
                  ? l.setScriptsNone
                  : l.setScriptsCount(scripts.length),
              const ScriptsSettingsView(),
            ),
          ],
        ),
        SectionHeader(l.setSectionApp),
        IskraCardList(
          children: [
            row(
              IskraIcons.settings,
              l.setBehavior,
              l.setBehaviorDesc,
              const BehaviorView(),
            ),
            row(
              IskraIcons.terminal,
              l.setLogging,
              l.setLoggingSummary(logLevelLabel(l, patch.logLevel)),
              const LoggingView(),
            ),
            if (developer)
              row(IskraIcons.bug, l.setDeveloper, null, const DeveloperView()),
          ],
        ),
        const SizedBox(height: IskraSpace.s4),
        IskraCardList(
          children: [
            IskraRow(
              icon: IskraIcons.trash,
              title: l.setClearData,
              danger: true,
              onTap: () => _clearData(context),
            ),
          ],
        ),
      ],
    );
  }
}
