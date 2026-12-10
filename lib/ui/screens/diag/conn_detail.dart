import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/override_targets.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/yaml_refusal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'diag_logic.dart';
import 'diag_rows.dart';
import 'diag_source.dart';

/// One connection: where it went and why, a rule for its address, the app's
/// route and, while it is open, closing it.
class DiagConnectionView extends ConsumerStatefulWidget {
  final TrackerInfo info;

  /// Still open: it can be closed.
  final bool active;

  const DiagConnectionView({
    super.key,
    required this.info,
    required this.active,
  });

  @override
  ConsumerState<DiagConnectionView> createState() => _DiagConnectionViewState();
}

class _DiagConnectionViewState extends ConsumerState<DiagConnectionView> {
  Destination? _added;
  bool _busy = false;

  TrackerInfo get _info => widget.info;

  String _started(AppLocalizations l10n) {
    final start = _info.start.toLocal();
    final now = DateTime.now();
    final time = start.showTime.trim();
    final today =
        start.year == now.year &&
        start.month == now.month &&
        start.day == now.day;
    return today
        ? l10n.diagStartedToday(time)
        : l10n.diagStartedOn(start.showFull);
  }

  String _appUnknownReason(AppLocalizations l10n) {
    final mode = ref.read(patchClashConfigProvider).findProcessMode;
    return switch (mode) {
      FindProcessMode.off => l10n.diagAppUnknownOff,
      FindProcessMode.strict => l10n.diagAppUnknownStrict,
      FindProcessMode.always => l10n.diagAppUnknownAlways,
    };
  }

  Future<void> _addRule(AddressRule rule, Destination dest) async {
    final profileId = ref.read(currentProfileIdProvider);
    final profile = ref.read(currentProfileProvider);
    if (profileId == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    // The undo lives on the app's messenger and may outlast this page, so it
    // keeps the source and the root navigator instead of this page's ref.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final host = Navigator.of(context, rootNavigator: true).context;
    final source = ref.read(diagSourceProvider);
    final meta = _info.metadata;
    // A subscription update replaces the file, so a subscription keeps the
    // rule in its Override, which updates leave alone. A profile run through
    // a script has no Override in its config: its rule goes to the file,
    // where the script sees it.
    final viaOverride = usesOverride(profile);
    setState(() => _busy = true);
    Future<String?> Function()? undo;
    RuleVerdict? verdict;
    // What went wrong, as the person reads it; null when the rule holds.
    String? notice;
    String? refused;
    try {
      final routes = await source.profileRoutes(profileId);
      if (dest is! ToBypass &&
          routes.servers.contains(rule.input.toLowerCase())) {
        notice = l10n.diagServerAddress;
      } else {
        final line = addressRoutingRule(rule, dest, routes.exitGroup);
        // «Через VPN» in the Override is stored as `@VPN` and goes to the
        // exit group of each config built, so it follows a subscription that
        // renames its groups.
        final stored = viaOverride && dest is ToVpn
            ? line.copyWith(target: overrideVpnTarget)
            : line;
        // The rules as the core will read them, Override or script
        // included: the new one must come first for this connection.
        String? check(List<String> coreRules, String? exitGroup) {
          final built = stored.target == overrideVpnTarget
              ? stored.copyWith(target: exitGroup ?? overrideVpnTarget)
              : stored;
          final v = verdict = judgeRule(
            coreRules,
            built,
            host: meta.host,
            ip: meta.destinationIP,
            port: meta.destinationPort,
            process: meta.process,
            inbound: meta.type,
            sourceIP: meta.sourceIP,
            sourcePort: meta.sourcePort,
          );
          return v.shadow ?? (v.missing ? '' : null);
        }

        final String? error;
        if (viaOverride) {
          final replaces = overrideFor(
            await source.ownOverrideRules(profileId),
            line,
          );
          final put = Rule.value(stored.serialize());
          error = await source.putOverrideRule(
            profileId,
            put,
            replaces: replaces,
            check: check,
          );
          final added = replaces == null ? put : put.copyWith(id: replaces.id);
          undo = () =>
              source.takeBackOverrideRule(profileId, added, replaced: replaces);
        } else {
          AddressPlacement? placed;
          error = await source.editRules(
            profileId,
            (rules) => (placed = placeAddressRule(rules, line)).rules,
            check: check,
          );
          final at = placed;
          if (at != null) {
            undo = () => source.editRules(
              profileId,
              (rules) => unplaceAddressRule(rules, line, at.replaced, at.index),
            );
          }
        }
        refused = error;
        final v = verdict;
        notice = switch ((v, error)) {
          (RuleVerdict(:final String shadow), _) => l10n.diagRuleShadowed(
            shadow,
          ),
          (RuleVerdict(missing: true), _) => l10n.diagRuleMissing,
          (_, final String e) when e == l10n.diagApplyFailed => e,
          (_, final String e) => l10n.diagRuleFailed(e),
          _ => null,
        };
      }
    } catch (e) {
      refused = errorText(e);
      notice = l10n.diagRuleFailed(refused);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    final failure = notice;
    if (failure == null && mounted) setState(() => _added = dest);
    if (!host.mounted) return;
    if (failure != null) {
      if (showYamlRefusal(host, profileId, refused)) return;
      showIskraToast(
        host,
        failure,
        icon: IskraIcons.error,
        tone: IskraTone.danger,
      );
      return;
    }
    final caution = verdict?.maybe;
    final temporary = lastsUntilUpdate(profile);
    final takeBack = undo;
    showUndoSnackBar(
      host,
      message: caution != null
          ? l10n.diagRuleMaybe(caution)
          : temporary
          ? l10n.diagRuleAddedUntilUpdate(rule.value)
          : l10n.diagRuleAdded(rule.value),
      onUndo: () => unawaited(
        _undo(host, l10n, profileId, takeBack).then((undone) {
          if (!undone || !mounted) return;
          setState(() => _added = null);
        }),
      ),
    );
  }

  static Future<bool> _undo(
    BuildContext host,
    AppLocalizations l10n,
    int profileId,
    Future<String?> Function()? takeBack,
  ) async {
    if (takeBack == null) return false;
    String? error;
    try {
      error = await takeBack();
    } catch (e) {
      error = errorText(e);
    }
    if (error != null &&
        host.mounted &&
        !showYamlRefusal(host, profileId, error)) {
      showIskraToast(
        host,
        l10n.diagUndoFailed(error),
        icon: IskraIcons.error,
        tone: IskraTone.danger,
      );
    }
    return error == null;
  }

  void _close() {
    final l10n = AppLocalizations.of(context);
    ref.read(diagSourceProvider).closeConnection(_info.id);
    showIskraToast(context, l10n.diagConnectionClosed);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final profile = ref.watch(currentProfileProvider);
    // Outside «По правилам» the core ignores the profile's rules, so a rule
    // for this address would claim an effect it does not have.
    final mode = ref.watch(patchClashConfigProvider.select((c) => c.mode));
    final modeNote = isCoreOwn(_info)
        ? l10n.diagCoreOwnConnection
        : switch (mode) {
            Mode.rule => null,
            Mode.global => l10n.diagModeGlobal,
            Mode.direct => l10n.diagModeDirect,
          };
    final kind = routeKindOf(_info);
    final process = _info.metadata.process;
    final rule = addressRuleFor(_info);
    final dnsMode = _info.metadata.dnsMode;
    return DiagFlag(
      ip: _info.metadata.destinationIP,
      builder: (flag) => IskraScaffold(
        appBar: IskraAppBar(
          title: connectionAddress(_info),
          subtitle: [
            ?flag,
            [
              if (_info.metadata.network.isNotEmpty) _info.metadata.network,
              _started(l10n),
            ].join(' · '),
          ].join(' '),
        ),
        bottom: widget.active
            ? IskraDock(
                children: [
                  IskraButton.danger(
                    label: l10n.diagCloseConnection,
                    icon: IskraIcons.close,
                    soft: true,
                    large: true,
                    onPressed: _close,
                  ),
                ],
              )
            : null,
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            IskraSpace.pageX,
            IskraSpace.s1,
            IskraSpace.pageX,
            IskraSpace.s6,
          ),
          children: [
            KeyValueList(
              items: [
                KeyValue.widget(
                  l10n.diagRoute,
                  kind == null ? const Text('—') : RoutePill(kind: kind),
                ),
                KeyValue(l10n.diagRule, ruleText(_info)),
                KeyValue(
                  l10n.diagChain,
                  _info.chains.isEmpty ? null : chainText(_info),
                ),
                process.isEmpty
                    ? KeyValue.widget(
                        l10n.diagApp,
                        Text(
                          l10n.diagAppUnknown,
                          style: IskraType.body.copyWith(color: t.text3),
                        ),
                      )
                    : KeyValue(l10n.diagApp, _info.progressText),
                KeyValue(
                  l10n.diagTraffic,
                  '↑ ${bytesText(_info.upload)} · '
                  '↓ ${bytesText(_info.download)}',
                ),
                if (dnsMode != null)
                  KeyValue(l10n.diagDnsMode, switch (dnsMode) {
                    DnsMode.fakeIp => 'fake-ip',
                    DnsMode.redirHost => 'redir-host',
                    _ => dnsMode.name,
                  }),
              ],
            ),
            if (rule != null) ...[
              SectionHeader(l10n.diagThisAddress),
              Semantics(
                label: l10n.diagRuleFor(rule.value),
                child: Wrap(
                  spacing: IskraSpace.s2,
                  runSpacing: IskraSpace.s2,
                  children: [
                    for (final (dest, label) in [
                      (toVpn, l10n.routeViaVpn),
                      (toBypass, l10n.routeDirect),
                      (toBlock, l10n.routeBlock),
                    ])
                      IskraChip.choice(
                        label: label,
                        selected: _added == dest,
                        onTap:
                            profile == null ||
                                modeNote != null ||
                                _busy ||
                                _added == dest
                            ? null
                            : () => _addRule(rule, dest),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  IskraSpace.s1,
                  IskraSpace.s3,
                  IskraSpace.s1,
                  0,
                ),
                child: Text(
                  profile == null
                      ? l10n.diagNoProfile
                      : modeNote ??
                            (usesOverride(profile)
                                ? l10n.diagAddRuleHintOverride(
                                    rule.value,
                                    profile.realLabel,
                                  )
                                : lastsUntilUpdate(profile)
                                ? l10n.diagAddRuleHintUntilUpdate(
                                    rule.value,
                                    profile.realLabel,
                                  )
                                : l10n.diagAddRuleHint(
                                    rule.value,
                                    profile.realLabel,
                                  )),
                  style: IskraType.caption.copyWith(color: t.text2),
                ),
              ),
            ],
            // The core's own connection has no app to route.
            if (!isCoreOwn(_info)) ...[
              const SizedBox(height: IskraSpace.s4),
              IskraCardList(
                children: [
                  IskraRow(
                    title: l10n.diagAppRoute,
                    icon: IskraIcons.apps,
                    subtitle: process.isEmpty
                        ? _appUnknownReason(l10n)
                        : profile == null
                        ? l10n.diagNoProfile
                        : process,
                    enabled: process.isNotEmpty && profile != null,
                    // A chevron only where the row opens something.
                    trailing: process.isEmpty || profile == null
                        ? null
                        : const IskraTrailing.chevron(),
                    onTap: profile == null
                        ? null
                        : () => ref
                              .read(diagSourceProvider)
                              .openAppRoute(context, profile.id, process),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
