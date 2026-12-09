import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/providers/location_permission.dart';
import 'package:flint/providers/network_rules.dart';
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/providers/network_state.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'net_rule_draft.dart';
import 'net_rule_sheet.dart';
import 'net_rules_permission.dart';
import 'widgets.dart';

/// Back to the defaults of «Правила по сети»; the rules themselves stay.
void resetNetRules(WidgetRef ref) {
  ref
      .read(networkRulesSettingsProvider.notifier)
      .update((_) => const NetworkRulesProps());
}

/// Network rules: a master switch, what happens now, the rules in the order
/// they are checked, and what to do when none matches.
class NetRulesView extends ConsumerStatefulWidget {
  const NetRulesView({super.key});

  @override
  ConsumerState<NetRulesView> createState() => _NetRulesViewState();
}

class _NetRulesViewState extends ConsumerState<NetRulesView> {
  @override
  void initState() {
    super.initState();
    // A grant made or revoked in system settings shows on entry.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(locationPermissionProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(networkRulesSettingsProvider);
    final rules = orderNetworkRules(
      ref.watch(networkRulesStreamProvider).value ?? const [],
    );
    final now = ref.watch(networkRulesNowProvider);
    final notifier = ref.read(networkRulesSettingsProvider.notifier);
    final repo = ref.read(networkRulesRepoProvider.notifier);
    Widget padded(Widget sliver) => SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: IskraSpace.pageX),
      sliver: sliver,
    );
    void move(int i, int delta) {
      final ids = moveAmongEqual(rules, i, delta);
      if (ids != null) repo.reorder(ids);
    }

    return IskraScaffold(
      appBar: IskraAppBar(
        title: l.networkRulesTitle,
        actions: [
          IskraResetMenuButton(
            onReset: () => resetNetRules(ref),
            confirmText: l.setNetRulesResetText,
          ),
        ],
      ),
      // The rules are built as they scroll in: an imported list can be long.
      body: CustomScrollView(
        slivers: [
          padded(
            SliverList.list(
              children: [
                const SizedBox(height: 4),
                IskraCardList(
                  children: [
                    IskraRow(
                      title: l.networkRulesTitle,
                      trailing: IskraTrailing.switcher(
                        value: settings.enabled,
                        onChanged: notifier.setEnabled,
                      ),
                    ),
                  ],
                ),
                if (settings.enabled) ...[
                  const SizedBox(height: IskraSpace.s3),
                  _NowCard(now: now, rules: rules),
                ],
                SectionHeader(
                  l.setRules,
                  aside: IskraButton.text(
                    label: l.setAdd,
                    icon: IskraIcons.plus,
                    accent: true,
                    onPressed: () => showNetRuleSheet(context),
                  ),
                ),
                if (rules.isEmpty)
                  IskraCard(
                    child: EmptyState(
                      title: l.setNetRulesEmpty,
                      text: l.setNetRulesEmptyText,
                    ),
                  ),
              ],
            ),
          ),
          padded(
            SliverList.builder(
              itemCount: rules.length,
              itemBuilder: (_, i) {
                final tie = equalNeighbourOf(rules, i);
                return Padding(
                  key: ValueKey(rules[i].id),
                  padding: const EdgeInsets.only(bottom: IskraSpace.s3),
                  child: Opacity(
                    opacity: settings.enabled ? 1 : 0.5,
                    child: NetRuleCard(
                      rule: rules[i],
                      number: i + 1,
                      matched: settings.enabled && now.rule?.id == rules[i].id,
                      tieHint: tie == null
                          ? null
                          : tie < i
                          ? l.setNetTieAfter(tie + 1)
                          : l.setNetTieBefore(tie + 1),
                      onEarlier: !canMoveAmongEqual(rules, i, -1)
                          ? null
                          : () => move(i, -1),
                      onLater: !canMoveAmongEqual(rules, i, 1)
                          ? null
                          : () => move(i, 1),
                      onTap: () => showNetRuleSheet(
                        context,
                        initial: rules[i],
                        number: i + 1,
                      ),
                      onToggle: (v) =>
                          repo.update(rules[i].copyWith(enabled: v)),
                    ),
                  ),
                );
              },
            ),
          ),
          padded(
            SliverList.list(
              children: [
                SetHint(
                  l.setNetOrderHint,
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
                ),
                SectionHeader(l.setNetDefaultSection),
                IskraSegmented<DefaultNetworkAction>(
                  segments: [
                    IskraSegment(
                      value: DefaultNetworkAction.turnOn,
                      label: l.setNetTurnOn,
                    ),
                    IskraSegment(
                      value: DefaultNetworkAction.turnOff,
                      label: l.setNetTurnOff,
                    ),
                    IskraSegment(
                      value: DefaultNetworkAction.leaveAsIs,
                      label: l.setNetLeave,
                    ),
                  ],
                  value: settings.defaultAction,
                  onChanged: settings.enabled
                      ? notifier.setDefaultAction
                      : null,
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// «Wi-Fi AZATOTH HOME», «Мобильная сеть».
String networkLabel(AppLocalizations l, NetworkSnapshot snapshot) =>
    switch (snapshot.type) {
      NetworkType.wifi =>
        snapshot.ssid == null || snapshot.ssid!.isEmpty
            ? l.setNetWifi
            : l.setNetWifiNamed(snapshot.ssid!),
      NetworkType.cellular => l.networkRulesConditionAnyCellular,
      NetworkType.ethernet => l.networkRulesConditionAnyEthernet,
      NetworkType.none => l.setNetNone,
    };

String decisionPhrase(AppLocalizations l, NetworkDecision decision) =>
    switch (decision) {
      NetworkDecision.start => l.setNetActionOn,
      NetworkDecision.stop => l.setNetActionOff,
      NetworkDecision.leaveAsIs => l.setNetActionLeave,
    };

class _NowCard extends ConsumerWidget {
  final NetworkRulesNow now;
  final List<NetworkRule> rules;

  const _NowCard({required this.now, required this.rules});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final permission = ref.watch(locationPermissionProvider);
    final wifiRules = rules.any(
      (r) =>
          r.enabled &&
          r.conditions.any((c) {
            // Only a Wi-Fi name needs location access.
            final inner = c is Not ? c.inner : c;
            return inner is WifiNamed;
          }),
    );
    final blocked =
        permission == LocationPermissionState.denied ||
        permission == LocationPermissionState.permanentlyDenied ||
        permission == LocationPermissionState.serviceDisabled;
    final serviceOff = permission == LocationPermissionState.serviceDisabled;
    // Shown over the status, so «Вернуть автоматику» stays in reach.
    final warning = now.needsLocationPermission || (blocked && wifiRules)
        ? IskraCard(
            borderColor: t.warnLine,
            padding: const EdgeInsets.all(IskraSpace.card),
            child: Row(
              spacing: IskraSpace.s3,
              children: [
                const IskraIconPlate(
                  icon: IskraIcons.wifi,
                  tone: IskraTone.warn,
                ),
                Expanded(
                  child: Text(
                    serviceOff ? l.setNetLocationOff : l.setNetLocationNeeded,
                    style: IskraType.bodyS.copyWith(color: t.text),
                  ),
                ),
                IskraButton.text(
                  label: l.permissionAllow,
                  accent: true,
                  onPressed: () => ensureLocationForSsid(context, ref),
                ),
              ],
            ),
          )
        : null;
    final rule = now.rule;
    final detail = rule == null
        ? l.setNetNowDefault(decisionPhrase(l, now.decision))
        : l.setNetNowRule(now.ruleNumber ?? 0, decisionPhrase(l, now.decision));
    final status = IskraCard(
      padding: const EdgeInsets.all(IskraSpace.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: IskraSpace.s3,
            children: [
              IskraIconPlate(
                icon: now.snapshot.type == NetworkType.cellular
                    ? IskraIcons.cellular
                    : IskraIcons.wifi,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.setNetNow(networkLabel(l, now.snapshot)),
                      style: IskraType.bodyL.copyWith(color: t.text),
                    ),
                    Text(
                      detail,
                      style: IskraType.caption.copyWith(color: t.text2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (now.manualOverride != null) ...[
            const SizedBox(height: IskraSpace.s3),
            _ManualPlate(manual: now.manualOverride!),
          ],
        ],
      ),
    );
    final nowCard = Semantics(container: true, child: status);
    if (warning == null) return nowCard;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: IskraSpace.s3,
      children: [
        Semantics(container: true, child: warning),
        nowCard,
      ],
    );
  }
}

class _ManualPlate extends ConsumerWidget {
  final NetworkManualOverride manual;

  const _ManualPlate({required this.manual});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
      decoration: BoxDecoration(
        color: t.warm,
        borderRadius: IskraRadius.all(IskraRadius.m),
        border: Border.all(color: t.accentLine),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.setNetManualTitle,
                  style: IskraType.body
                      .weight(FontWeight.w600)
                      .copyWith(color: t.text),
                ),
                Text(switch (manual) {
                  NetworkManualOverride.vpnOn => l.setNetManualVpnOn,
                  NetworkManualOverride.vpnOff => l.setNetManualVpnOff,
                  NetworkManualOverride.profile => l.setNetManualProfile,
                }, style: IskraType.caption.copyWith(color: t.text2)),
              ],
            ),
          ),
          IskraButton.text(
            label: l.setNetResume,
            accent: true,
            onPressed: () => ref
                .read(lastNetworkRuleStatusProvider.notifier)
                .resumeAutomation(),
          ),
        ],
      ),
    );
  }
}

/// One rule as a card: «Если: A или B → VPN выкл», with its switch.
class NetRuleCard extends ConsumerWidget {
  final NetworkRule rule;
  final int number;
  final bool matched;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  /// Says which rule of the same specificity is checked first.
  final String? tieHint;

  /// Moves the rule before or after one of the same specificity.
  final VoidCallback? onEarlier;
  final VoidCallback? onLater;

  const NetRuleCard({
    super.key,
    required this.rule,
    required this.number,
    required this.matched,
    required this.onTap,
    required this.onToggle,
    this.tieHint,
    this.onEarlier,
    this.onLater,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final profiles = ref.watch(profilesProvider);
    final join = rule.matchMode == NetworkMatchMode.any
        ? l.setNetJoinOr
        : l.setNetJoinAnd;
    final faint = IskraType.caption.copyWith(color: t.text3);
    final name = rule.name;
    final action = rule.action;
    final profileId = action.profileId;
    return Opacity(
      opacity: rule.enabled ? 1 : 0.6,
      child: Semantics(
        container: true,
        button: true,
        label: l.setNetRuleEdit(number),
        child: IskraCard(
          onTap: onTap,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: name == null || name.isEmpty
                                ? l.setNetRuleN(number)
                                : '${l.setNetRuleN(number)} · $name',
                          ),
                          if (matched)
                            TextSpan(
                              text: ' · ${l.setNetRuleMatched}',
                              style: TextStyle(color: t.accentText),
                            ),
                        ],
                      ),
                      style: IskraType.label.copyWith(color: t.text2),
                    ),
                  ),
                  if (onEarlier != null)
                    IskraIconButton(
                      icon: IskraIcons.chevronUp,
                      tooltip: l.setNetMoveEarlier,
                      variant: IskraIconButtonVariant.muted,
                      onPressed: onEarlier,
                    ),
                  if (onLater != null)
                    IskraIconButton(
                      icon: IskraIcons.chevronDown,
                      tooltip: l.setNetMoveLater,
                      variant: IskraIconButtonVariant.muted,
                      onPressed: onLater,
                    ),
                  // A 48 dp target around the 32 dp switch.
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onToggle(!rule.enabled),
                    child: SizedBox(
                      height: IskraSize.touch,
                      child: Center(
                        child: IskraSwitch(
                          value: rule.enabled,
                          onChanged: onToggle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (rule.conditions.isEmpty)
                    IskraBadge(
                      l.setNetRuleInvalid,
                      icon: IskraIcons.warning,
                      tone: IskraTone.danger,
                    ),
                  for (var i = 0; i < rule.conditions.length; i++) ...[
                    if (i > 0) Text(join, style: faint),
                    IskraBadge(
                      conditionLabel(l, rule.conditions[i], profiles),
                      icon: conditionIcon(rule.conditions[i]),
                    ),
                  ],
                  Text('→', style: faint),
                  switch (action.vpn) {
                    NetworkVpnMode.turnOn => IskraBadge(
                      l.setNetVpnOn,
                      icon: IskraIcons.shieldCheck,
                      tone: IskraTone.ok,
                    ),
                    NetworkVpnMode.turnOff => IskraBadge(
                      l.setNetVpnOff,
                      outlined: true,
                    ),
                    NetworkVpnMode.leave => IskraBadge(l.setNetVpnLeave),
                  },
                  if (profileId != null)
                    IskraBadge(
                      profileName(profiles, profileId),
                      icon: IskraIcons.layers,
                      tone: IskraTone.accent,
                      outlined: true,
                    ),
                ],
              ),
              if (tieHint != null) ...[
                const SizedBox(height: IskraSpace.s2),
                Text(
                  tieHint!,
                  style: IskraType.caption.copyWith(color: t.warn),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
