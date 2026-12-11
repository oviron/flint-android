import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/provider_quota.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'servers_actions.dart';
import 'servers_logic.dart';

// A provider's icon plate and the gap after it; its actions line up with the
// name, past both.
const _plate = 40.0;
const _plateGap = IskraSpace.s3_5;

/// The proxy and rule providers of the profile in use: update one, load one
/// from a file, update all, and the traffic a subscription reports.
class ProvidersPage extends ConsumerStatefulWidget {
  const ProvidersPage({super.key});

  @override
  ConsumerState<ProvidersPage> createState() => _ProvidersPageState();
}

class _ProvidersPageState extends ConsumerState<ProvidersPage> {
  bool _updatingAll = false;

  Future<void> _updateAll(List<ExternalProvider> providers) async {
    final l10n = AppLocalizations.of(context);
    // Built in or from a file: there is nothing to fetch, so nothing updated.
    if (!providers.any(canUpdate)) {
      showIskraToast(
        context,
        l10n.srvProvidersNothing,
        icon: IskraIcons.info,
        tone: IskraTone.neutral,
      );
      return;
    }
    setState(() => _updatingAll = true);
    final messages = await ref
        .read(serversActionsProvider)
        .updateAllProviders(providers);
    if (!mounted) return;
    setState(() => _updatingAll = false);
    if (messages.isEmpty) {
      showIskraToast(context, l10n.srvProvidersDone);
      return;
    }
    final t = context.iskra;
    await showDialog<void>(
      context: context,
      builder: (context) => IskraDialog(
        icon: IskraIcons.warning,
        danger: true,
        title: l10n.srvProvidersFailed,
        // Many refusals or long ones scroll inside the dialog, so the
        // close button stays on screen.
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.4,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: IskraSpace.s2,
              children: [
                for (final m in messages)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${m.label}: ',
                          style: TextStyle(color: t.text),
                        ),
                        TextSpan(text: m.message),
                      ],
                    ),
                    style: IskraType.bodyS.copyWith(color: t.text2),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          IskraButton.text(
            label: l10n.actionClose,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final providers = ref.watch(providersProvider);
    // The cards are the core's providers, published with the profile they
    // came from; a network rule may have selected or applied another since.
    final listProfileId = ref.watch(providersProfileIdProvider);
    final profile = ref.watch(profilesProvider).getProfile(listProfileId);
    final proxies = providers.where((p) => p.type == 'Proxy').toList();
    final rules = providers.where((p) => p.type == 'Rule').toList();
    return IskraScaffold(
      appBar: IskraAppBar(
        title: l10n.srvProviders,
        subtitle: profile?.label.isNotEmpty == true ? profile!.label : null,
      ),
      bottom: providers.isEmpty
          ? null
          : IskraDock(
              children: [
                IskraButton.primary(
                  label: l10n.srvProvidersUpdateAll,
                  icon: IskraIcons.refresh,
                  large: true,
                  expand: true,
                  busy: _updatingAll,
                  onPressed: _updatingAll ? null : () => _updateAll(providers),
                ),
              ],
            ),
      body: providers.isEmpty
          ? ListView(
              children: [
                EmptyState(
                  icon: IskraIcons.layers,
                  title: l10n.srvProvidersEmpty,
                  text: l10n.srvProvidersEmptyText,
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                IskraSpace.pageX,
                0,
                IskraSpace.pageX,
                IskraSpace.s6,
              ),
              children: [
                if (proxies.isNotEmpty) ...[
                  SectionHeader(l10n.srvProvidersNodes, first: true),
                  for (final p in proxies) ...[
                    ProviderCard(provider: p, profileId: listProfileId),
                    const SizedBox(height: IskraSpace.s3),
                  ],
                ],
                if (rules.isNotEmpty) ...[
                  SectionHeader(l10n.srvProvidersRules, first: proxies.isEmpty),
                  for (final p in rules) ...[
                    ProviderCard(provider: p, profileId: listProfileId),
                    const SizedBox(height: IskraSpace.s3),
                  ],
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    IskraSpace.s1,
                    0,
                    IskraSpace.s1,
                    0,
                  ),
                  child: Text(
                    l10n.srvProvidersHint,
                    style: IskraType.caption.copyWith(color: t.text2),
                  ),
                ),
              ],
            ),
    );
  }
}

/// One provider: name, size, last update, quota and its two actions.
class ProviderCard extends ConsumerWidget {
  final ExternalProvider provider;
  final int? profileId;

  const ProviderCard({super.key, required this.provider, this.profileId});

  String _detail(AppLocalizations l10n) {
    final count = NumberFormat.decimalPattern(
      Intl.getCurrentLocale(),
    ).format(provider.count);
    final parts = <String>[
      if (provider.count > 0)
        provider.type == 'Rule'
            ? l10n.srvProviderRuleCount(provider.count, count)
            : l10n.srvProviderNodeCount(provider.count, count),
      if (provider.updateAt.microsecondsSinceEpoch > 0)
        l10n.srvProviderUpdated(provider.updateAt.lastUpdateTimeDesc),
    ];
    return parts.join(' · ');
  }

  Future<void> _update(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final message = await ref
        .read(serversActionsProvider)
        .updateProvider(provider);
    if (!context.mounted) return;
    _report(context, message, l10n.srvProviderDone(provider.name));
  }

  Future<void> _fromFile(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(serversActionsProvider);
    String message;
    try {
      final result = await actions.importProviderFile(
        provider,
        profileId: profileId,
      );
      if (result == null) return;
      message = result;
    } catch (e) {
      message = errorText(e);
    }
    if (!context.mounted) return;
    _report(context, message, l10n.srvProviderLoaded(provider.name));
  }

  void _report(BuildContext context, String message, String done) {
    if (message.isEmpty) {
      showIskraToast(context, done);
    } else {
      showIskraToast(
        context,
        '${provider.name}: $message',
        icon: IskraIcons.error,
        tone: IskraTone.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final updating = ref.watch(isUpdatingProvider(provider.updatingKey));
    // A file provider (a converted subscription) carries no subscription info
    // from the core; the quota captured when it was fetched stands in. It is
    // keyed by name and kept for node subscriptions only, so a rule list of
    // the same name does not take it.
    final quota =
        provider.subscriptionInfo ??
        (profileId == null || provider.type != 'Proxy'
            ? null
            : ref.watch(providerQuotaProvider)[providerQuotaKey(
                profileId!,
                provider.name,
              )]);
    final detail = _detail(l10n);
    return IskraCard(
      padding: const EdgeInsets.all(IskraSpace.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _plateGap,
            children: [
              IskraIconPlate(
                icon: provider.type == 'Rule'
                    ? IskraIcons.rules
                    : IskraIcons.layers,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.name,
                      style: IskraType.body
                          .weight(FontWeight.w600)
                          .copyWith(color: t.text),
                    ),
                    if (detail.isNotEmpty)
                      Text(
                        detail,
                        style: IskraType.caption.copyWith(color: t.text2),
                      ),
                    if (!canUpdate(provider))
                      Text(
                        provider.vehicleType == 'Inline'
                            ? l10n.srvProviderInline
                            : l10n.srvProviderLocal,
                        style: IskraType.caption.copyWith(color: t.text3),
                      ),
                    if (quota != null) _Quota(info: quota),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: _plate + _plateGap,
              top: IskraSpace.s3,
            ),
            child: Wrap(
              spacing: IskraSpace.s2,
              runSpacing: IskraSpace.s2,
              children: [
                if (canUpdate(provider))
                  IskraButton.secondary(
                    label: l10n.srvProviderUpdate,
                    icon: IskraIcons.refresh,
                    busy: updating,
                    onPressed: updating ? null : () => _update(context, ref),
                  ),
                if (canSideLoad(
                  provider,
                  spec: ref
                      .watch(runningRuleSetsProvider)
                      .value?[provider.name],
                ))
                  IskraButton.text(
                    label: l10n.srvProviderFromFile,
                    icon: IskraIcons.file,
                    onPressed: updating ? null : () => _fromFile(context, ref),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Used and left traffic, and when the subscription runs out, as reported.
class _Quota extends StatelessWidget {
  final SubscriptionInfo info;

  const _Quota({required this.info});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final l10n = AppLocalizations.of(context);
    final hasQuota = info.total > 0;
    if (!hasQuota && info.expire == 0) return const SizedBox.shrink();
    final style = IskraType.caption.copyWith(color: t.text2);
    final percent = hasQuota
        ? (info.used / info.total * 100).clamp(0, 100).round()
        : 0;
    final lines = <String>[
      if (hasQuota)
        '${l10n.srvProviderQuota(info.used.traffic.show, info.total.traffic.show, info.remaining.traffic.show)} · $percent %',
      // What was sent and received, and how long it lasts, as before.
      [
        '↑ ${info.upload.traffic.show}',
        '↓ ${info.download.traffic.show}',
        if (info.expire != 0)
          DateTime.fromMillisecondsSinceEpoch(info.expire * 1000).expiresInDesc
        else
          l10n.infiniteTime,
      ].join(' · '),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: IskraSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: IskraSpace.s1,
        children: [
          if (hasQuota)
            ClipRRect(
              borderRadius: IskraRadius.all(IskraRadius.pill),
              child: LinearProgressIndicator(
                value: (info.used / info.total).clamp(0.0, 1.0),
                minHeight: 4,
                color: quotaTone(t, info.used / info.total),
                backgroundColor: t.raised,
              ),
            ),
          for (final line in lines) Text(line, style: style),
        ],
      ),
    );
  }
}
