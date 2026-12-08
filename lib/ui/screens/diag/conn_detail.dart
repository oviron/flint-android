import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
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
  TypedRule? _addedLine;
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
    final previous = _addedLine;
    setState(() => _busy = true);
    TypedRule? line;
    String? error;
    try {
      line = addressRoutingRule(rule, dest, await source.exitGroup(profileId));
      final added = line;
      error = await source.editRules(
        profileId,
        (rules) => withRuleAfterSafety(
          previous == null ? rules : withoutRule(rules, previous),
          added,
        ),
      );
    } catch (e) {
      error = '$e';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (error == null && mounted) {
      setState(() {
        _added = dest;
        _addedLine = line;
      });
    }
    if (!host.mounted) return;
    if (error != null) {
      showIskraToast(
        host,
        l10n.diagRuleFailed(error),
        icon: IskraIcons.error,
        tone: IskraTone.danger,
      );
      return;
    }
    final added = line!;
    showUndoSnackBar(
      host,
      message: l10n.diagRuleAdded(rule.value),
      onUndo: () => unawaited(
        _undo(source, host, l10n, profileId, added).then((undone) {
          if (!undone || !mounted || _addedLine != added) return;
          setState(() {
            _added = null;
            _addedLine = null;
          });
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
  ) async {
    String? error;
    try {
      error = await source.editRules(
        profileId,
        (rules) => withoutRule(rules, line),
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
                        onTap: profile == null || _busy || _added == dest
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
                      : l10n.diagAddRuleHint(rule.value, profile.realLabel),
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
                      : () => IskraRoutes.openAppsRouting(context, profile.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
