import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/material.dart';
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
    if (profileId == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    // The undo lives on the app's messenger and may outlast this page, so it
    // keeps the source and the root navigator instead of this page's ref.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final host = Navigator.of(context, rootNavigator: true).context;
    final source = ref.read(diagSourceProvider);
    final meta = _info.metadata;
    setState(() => _busy = true);
    TypedRule? line;
    AddressPlacement? placement;
    String? shadow;
    String? maybe;
    // What went wrong, as the person reads it; null when the rule holds.
    String? notice;
    try {
      final routes = await source.profileRoutes(profileId);
      if (dest is! ToBypass &&
          routes.servers.contains(rule.input.toLowerCase())) {
        notice = l10n.diagServerAddress;
      } else {
        final added = line = addressRoutingRule(rule, dest, routes.exitGroup);
        final error = await source.editRules(
          profileId,
          (rules) => (placement = placeAddressRule(rules, added)).rules,
          // The rules as the core will read them, Override or script
          // included: the new one must come first for this connection.
          check: (coreRules) {
            final verdict = judgeRule(
              coreRules,
              added,
              host: meta.host,
              ip: meta.destinationIP,
              port: meta.destinationPort,
              process: meta.process,
            );
            maybe = verdict.maybe;
            return shadow = verdict.shadow;
          },
        );
        notice = switch ((shadow, error)) {
          (final String rule, _) => l10n.diagRuleShadowed(rule),
          (_, final String e) when e == l10n.diagApplyFailed => e,
          (_, final String e) => l10n.diagRuleFailed(e),
          _ => null,
        };
      }
    } catch (e) {
      notice = l10n.diagRuleFailed('$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    final failure = notice;
    if (failure == null && mounted) setState(() => _added = dest);
    if (!host.mounted) return;
    if (failure != null) {
      showIskraToast(
        host,
        failure,
        icon: IskraIcons.error,
        tone: IskraTone.danger,
      );
      return;
    }
    final added = line!;
    final placed = placement!;
    final caution = maybe;
    showUndoSnackBar(
      host,
      message: caution == null
          ? l10n.diagRuleAdded(rule.value)
          : l10n.diagRuleMaybe(caution),
      onUndo: () => unawaited(
        _undo(source, host, l10n, profileId, added, placed).then((undone) {
          if (!undone || !mounted) return;
          setState(() => _added = null);
        }),
      ),
    );
  }

  static Future<bool> _undo(
    DiagSource source,
    BuildContext host,
    AppLocalizations l10n,
    int profileId,
    TypedRule line,
    AddressPlacement placed,
  ) async {
    String? error;
    try {
      error = await source.editRules(
        profileId,
        (rules) =>
            unplaceAddressRule(rules, line, placed.replaced, placed.index),
      );
    } catch (e) {
      error = '$e';
    }
    if (error != null && host.mounted) {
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
    final modeNote = switch (mode) {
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
            4,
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
                  spacing: 8,
                  runSpacing: 8,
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
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
                child: Text(
                  profile == null
                      ? l10n.diagNoProfile
                      : modeNote ??
                            l10n.diagAddRuleHint(rule.value, profile.realLabel),
                  style: IskraType.caption.copyWith(color: t.text2),
                ),
              ),
            ],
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
                  trailing: const IskraTrailing.chevron(),
                  onTap: profile == null
                      ? null
                      : () => ref
                            .read(diagSourceProvider)
                            .openAppRoute(context, profile.id, process),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
