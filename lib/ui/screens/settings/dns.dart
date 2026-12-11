import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/cold_config.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logic.dart';
import 'widgets.dart';

/// Back to the default DNS, overriding nothing of the profile's.
void resetDns(WidgetRef ref) {
  ref.read(overrideDnsProvider.notifier).value = false;
  ref
      .read(patchClashConfigProvider.notifier)
      .update((s) => s.copyWith(dns: defaultDns, dnsOverrideKeys: {}));
  ref
      .read(networkSettingProvider.notifier)
      .update((s) => s.copyWith(appendSystemDns: false));
}

void _updateDns(WidgetRef ref, Dns Function(Dns) apply) {
  ref
      .read(patchClashConfigProvider.notifier)
      .update((s) => s.withDns(apply(s.dns)));
}

String dnsServerTag(AppLocalizations l, String server) =>
    switch (dnsServerKindOf(server)) {
      DnsServerKind.doh => 'DoH',
      DnsServerKind.dot => 'DoT',
      DnsServerKind.doq => 'DoQ',
      DnsServerKind.system => l.setDnsSystem,
      DnsServerKind.plain => l.setDnsPlain,
    };

/// The modes mihomo takes for `enhanced-mode` (`constant/dns.go`,
/// `DNSModeMapping`): `hosts` is not among them and stops the core.
const supportedDnsModes = [DnsMode.fakeIp, DnsMode.normal, DnsMode.redirHost];

/// «Все 15 ключей», «3 из 15», «Ничего».
String dnsKeysSummary(AppLocalizations l, Set<String> keys) {
  final count = allDnsKeys.where(keys.contains).length;
  if (count == 0) return l.setDnsKeysNone;
  if (count == allDnsKeys.length) return l.setDnsKeysAll(count);
  return l.setDnsKeysSome(count, allDnsKeys.length);
}

/// A DNS of Flint's own over the profile's: mode, servers, which keys it
/// replaces, and the rarer options.
class DnsView extends ConsumerWidget {
  const DnsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final override = ref.watch(overrideDnsProvider);
    final dns = ref.watch(patchClashConfigProvider.select((s) => s.dns));
    final keys = ref.watch(
      patchClashConfigProvider.select((s) => s.dnsOverrideKeys),
    );
    final source = override ? null : ref.watch(dnsSourceProvider).value;
    final appendSystem = ref.watch(
      networkSettingProvider.select((s) => s.appendSystemDns),
    );
    return SettingsPage(
      title: l.setDns,
      onReset: () => resetDns(ref),
      resetText: l.setDnsResetText,
      children: [
        IskraCardList(
          children: [
            IskraRow(
              title: l.setDnsOverride,
              subtitle: l.setDnsOverrideDesc,
              trailing: IskraTrailing.switcher(
                value: override,
                onChanged: (v) =>
                    ref.read(overrideDnsProvider.notifier).value = v,
              ),
            ),
          ],
        ),
        if (!override) ...[
          SetHint(
            source == DnsSource.appFallback
                ? l.setDnsUsingFlint
                : appendSystem
                ? l.setDnsUsingProfileWithSystem
                : l.setDnsUsingProfile,
          ),
          const SizedBox(height: IskraSpace.s4),
          // It applies to the profile's DNS too, so it is not folded away.
          IskraCardList(children: [_AppendSystemRow(value: appendSystem)]),
        ] else ...[
          if (!dnsComplete(overrideDns: true, dns: dns, keys: keys)) ...[
            const SizedBox(height: IskraSpace.s3),
            ReasonLine(
              icon: IskraIcons.warning,
              tone: IskraTone.warn,
              text: l.setDnsServersEmptyWarning,
            ),
          ],
          SectionHeader(l.setSectionDnsMode),
          IskraSegmented<DnsMode>(
            segments: [
              for (final mode in supportedDnsModes)
                IskraSegment(value: mode, label: mode.name),
            ],
            value: dns.enhancedMode,
            onChanged: (v) =>
                _updateDns(ref, (d) => d.copyWith(enhancedMode: v)),
            hint: switch (dns.enhancedMode) {
              DnsMode.fakeIp => l.setDnsModeFakeIp,
              DnsMode.normal => l.setDnsModeNormal,
              DnsMode.redirHost => l.setDnsModeRedirHost,
              // Saved by an older build; the core gets fake-ip instead.
              DnsMode.hosts => l.setDnsModeUnsupported(DnsMode.hosts.name),
            },
          ),
          SectionHeader(l.setSectionNameservers),
          SetStringList(
            items: dns.nameserver,
            onChanged: (v) => _updateDns(ref, (d) => d.copyWith(nameserver: v)),
            addLabel: l.setDnsAddServer,
            fieldLabel: l.setDnsServerField,
            fieldHint: 'https://…/dns-query',
            keyboardType: TextInputType.url,
            tagOf: (v) => dnsServerTag(l, v),
            emptyHint: l.setDnsServersEmpty,
            validator: (v) => dnsServerValid(v) ? null : l.setDnsServerInvalid,
          ),
          const SizedBox(height: IskraSpace.s4),
          IskraCardList(
            children: [
              IskraRow(
                title: l.setDnsKeys,
                trailing: IskraTrailing.value(dnsKeysSummary(l, keys)),
                onTap: () => pushSettingsPage(context, const DnsKeysView()),
              ),
            ],
          ),
          const SizedBox(height: IskraSpace.s3),
          IskraCardList(
            children: [
              IskraRow(
                title: l.setDnsMore,
                subtitle: l.setDnsMoreDesc,
                trailing: const IskraTrailing.chevron(),
                onTap: () => pushSettingsPage(context, const DnsMoreView()),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// «Добавлять системный DNS»: works with the profile's DNS and with Flint's.
class _AppendSystemRow extends ConsumerWidget {
  final bool value;

  const _AppendSystemRow({required this.value});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return IskraRow(
      title: l.setDnsAppendSystem,
      subtitle: l.setDnsAppendSystemDesc,
      trailing: IskraTrailing.switcher(
        value: value,
        onChanged: (v) => ref
            .read(networkSettingProvider.notifier)
            .update((s) => s.copyWith(appendSystemDns: v)),
      ),
    );
  }
}

String dnsKeyDescription(AppLocalizations l, String key) => switch (key) {
  'enable' => l.setDnsKeyEnable,
  'listen' => l.setDnsKeyListen,
  'prefer-h3' => l.setDnsKeyPreferH3,
  'use-hosts' => l.setDnsKeyUseHosts,
  'use-system-hosts' => l.setDnsKeyUseSystemHosts,
  'respect-rules' => l.setDnsKeyRespectRules,
  'ipv6' => l.setDnsKeyIpv6,
  'default-nameserver' => l.setDnsKeyDefaultNameserver,
  'enhanced-mode' => l.setDnsKeyEnhancedMode,
  'fake-ip-range' => l.setDnsKeyFakeIpRange,
  'fake-ip-filter' => l.setDnsKeyFakeIpFilter,
  'nameserver-policy' => l.setDnsKeyNameserverPolicy,
  'nameserver' => l.setDnsKeyNameserver,
  'proxy-server-nameserver-policy' => l.setDnsKeyProxyPolicy,
  'proxy-server-nameserver' => l.setDnsKeyProxyNameserver,
  _ => '',
};

enum _KeysAction { all, reset }

/// Which DNS keys Flint replaces in the profile's DNS.
class DnsKeysView extends ConsumerWidget {
  const DnsKeysView({super.key});

  void _set(WidgetRef ref, Set<String> keys) => ref
      .read(patchClashConfigProvider.notifier)
      .update((s) => s.copyWith(dnsOverrideKeys: keys));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final keys = ref.watch(
      patchClashConfigProvider.select((s) => s.dnsOverrideKeys),
    );
    final count = allDnsKeys.where(keys.contains).length;
    return SettingsPage(
      title: l.setDnsKeys,
      subtitle: l.setDnsKeysCounter(count, allDnsKeys.length),
      actions: [
        IskraMenuButton<_KeysAction>(
          items: [
            IskraMenuItem(
              value: _KeysAction.all,
              label: l.setSelectAll,
              icon: IskraIcons.check,
            ),
            IskraMenuItem(
              value: _KeysAction.reset,
              label: l.actionReset,
              icon: IskraIcons.reset,
            ),
          ],
          onSelected: (action) async {
            if (action == _KeysAction.all) {
              _set(ref, {...allDnsKeys});
              return;
            }
            final ok = await showIskraDialog(
              context: context,
              icon: IskraIcons.reset,
              title: l.resetConfirmTitle,
              text: l.setDnsKeysResetText,
              confirmLabel: l.actionReset,
              danger: true,
            );
            if (ok) _set(ref, {});
          },
        ),
      ],
      children: [
        SetHint(
          l.setDnsKeysHint,
          padding: const EdgeInsets.fromLTRB(
            IskraSpace.s1,
            0,
            IskraSpace.s1,
            IskraSpace.s3,
          ),
        ),
        IskraCardList(
          children: [
            // A checkbox row as IskraRow draws one: a button that the
            // checkbox inside marks as checked or not.
            for (final key in allDnsKeys)
              Semantics(
                container: true,
                button: true,
                enabled: true,
                child: InkWell(
                  onTap: () => _set(
                    ref,
                    keys.contains(key)
                        ? ({...keys}..remove(key))
                        : {...keys, key},
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: IskraSize.row),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: IskraSpace.s4,
                        vertical: IskraSpace.s2_5,
                      ),
                      child: Row(
                        spacing: IskraSpace.s3_5,
                        children: [
                          IskraCheckbox(value: keys.contains(key)),
                          Expanded(
                            child: Text(
                              key,
                              style: IskraType.monoS.copyWith(color: t.text),
                            ),
                          ),
                          Flexible(
                            child: Text(
                              dnsKeyDescription(l, key),
                              textAlign: TextAlign.right,
                              style: IskraType.caption.copyWith(color: t.text2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The rarer DNS options: other servers, policies, fake-ip and behaviour.
class DnsMoreView extends ConsumerWidget {
  const DnsMoreView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final dns = ref.watch(patchClashConfigProvider.select((s) => s.dns));
    final appendSystem = ref.watch(
      networkSettingProvider.select((s) => s.appendSystemDns),
    );
    Widget servers(
      String title,
      String subtitle,
      List<String> items,
      List<String> reset,
      Dns Function(Dns, List<String>) apply, {
      bool required = false,
      bool Function(String)? valid,
    }) => IskraRow(
      title: title,
      subtitle: subtitle,
      trailing: IskraTrailing.value('${items.length}'),
      onTap: () => pushSettingsPage(
        context,
        SetListEditorPage(
          title: title,
          hint: subtitle,
          items: items,
          addLabel: l.setDnsAddServer,
          fieldLabel: l.setDnsServerField,
          tagOf: (v) => dnsServerTag(l, v),
          resetTo: reset,
          emptyHint: required ? l.setDnsServersEmpty : null,
          validator: (v) => (valid ?? dnsServerValid)(v)
              ? null
              : (valid == null
                    ? l.setDnsServerInvalid
                    : l.setDnsBootstrapInvalid),
          onChanged: (v) => _updateDns(ref, (d) => apply(d, v)),
        ),
      ),
    );
    Widget policy(
      String title,
      String subtitle,
      Map<String, String> map,
      Map<String, String> reset,
      Dns Function(Dns, Map<String, String>) apply,
    ) => IskraRow(
      title: title,
      subtitle: subtitle,
      trailing: IskraTrailing.value('${map.length}'),
      onTap: () => pushSettingsPage(
        context,
        SetMapEditorPage(
          title: title,
          hint: subtitle,
          map: map,
          addLabel: l.setDnsPolicyAdd,
          keyLabel: l.setDnsPolicyKey,
          valueLabel: l.setDnsPolicyValue,
          resetTo: reset,
          onChanged: (v) => _updateDns(ref, (d) => apply(d, v)),
        ),
      ),
    );
    Widget toggle(
      String title,
      String? subtitle,
      bool value,
      Dns Function(Dns, bool) apply,
    ) => IskraRow(
      title: title,
      subtitle: subtitle,
      trailing: IskraTrailing.switcher(
        value: value,
        onChanged: (v) => _updateDns(ref, (d) => apply(d, v)),
      ),
    );
    Future<void> input(
      String title,
      String value,
      Dns Function(Dns, String) apply, {
      String? Function(String)? check,
    }) async {
      final text = await showSetInputDialog(
        context,
        title: title,
        field: SetField(
          label: title,
          initial: value,
          mono: true,
          validator: (v) => v.isEmpty ? l.setErrorEmpty : check?.call(v),
        ),
      );
      if (text != null) _updateDns(ref, (d) => apply(d, text));
    }

    return SettingsPage(
      title: l.setDnsMore,
      onReset: () => resetDns(ref),
      resetText: l.setDnsResetText,
      children: [
        SectionHeader(l.setSectionServers, first: true),
        IskraCardList(
          children: [
            servers(
              l.setDnsDefaultNameserver,
              l.setDnsDefaultNameserverDesc,
              dns.defaultNameserver,
              defaultDns.defaultNameserver,
              (d, v) => d.copyWith(defaultNameserver: v),
              required: true,
              valid: dnsBootstrapValid,
            ),
            servers(
              l.setDnsProxyNameserver,
              l.setDnsProxyNameserverDesc,
              dns.proxyServerNameserver,
              defaultDns.proxyServerNameserver,
              (d, v) => d.copyWith(proxyServerNameserver: v),
            ),
            policy(
              l.setDnsPolicy,
              l.setDnsPolicyDesc,
              dns.nameserverPolicy,
              defaultDns.nameserverPolicy,
              (d, v) => d.copyWith(nameserverPolicy: v),
            ),
            policy(
              l.setDnsProxyPolicy,
              l.setDnsProxyPolicyDesc,
              dns.proxyServerNameserverPolicy,
              defaultDns.proxyServerNameserverPolicy,
              (d, v) => d.copyWith(proxyServerNameserverPolicy: v),
            ),
          ],
        ),
        SectionHeader(l.setSectionFakeIp),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setDnsFakeIpFilter,
              subtitle: l.setDnsFakeIpFilterDesc,
              trailing: IskraTrailing.value('${dns.fakeIpFilter.length}'),
              onTap: () => pushSettingsPage(
                context,
                SetListEditorPage(
                  title: l.setDnsFakeIpFilter,
                  hint: l.setDnsFakeIpFilterDesc,
                  items: dns.fakeIpFilter,
                  resetTo: defaultDns.fakeIpFilter,
                  addLabel: l.setDnsFakeIpFilterAdd,
                  fieldLabel: l.setDnsDomainField,
                  onChanged: (v) =>
                      _updateDns(ref, (d) => d.copyWith(fakeIpFilter: v)),
                ),
              ),
            ),
            IskraRow(
              title: l.setDnsFakeIpRange,
              trailing: IskraTrailing.value(dns.fakeIpRange),
              onTap: () => input(
                l.setDnsFakeIpRange,
                dns.fakeIpRange,
                (d, v) => d.copyWith(fakeIpRange: v),
              ),
            ),
          ],
        ),
        SectionHeader(l.setSectionBehavior),
        IskraCardList(
          children: [
            toggle(
              l.setDnsRespectRules,
              l.setDnsRespectRulesDesc,
              dns.respectRules,
              (d, v) => d.copyWith(respectRules: v),
            ),
            _AppendSystemRow(value: appendSystem),
            toggle(
              l.setDnsPreferH3,
              null,
              dns.preferH3,
              (d, v) => d.copyWith(preferH3: v),
            ),
            toggle(
              l.setDnsUseHosts,
              l.setDnsUseHostsDesc,
              dns.useHosts,
              (d, v) => d.copyWith(useHosts: v),
            ),
            toggle(
              l.setDnsUseSystemHosts,
              null,
              dns.useSystemHosts,
              (d, v) => d.copyWith(useSystemHosts: v),
            ),
            toggle(
              l.setDnsEnable,
              l.setDnsEnableDesc,
              dns.enable,
              (d, v) => d.copyWith(enable: v),
            ),
            IskraRow(
              title: l.setDnsListen,
              trailing: IskraTrailing.value(dns.listen),
              onTap: () => input(
                l.setDnsListen,
                dns.listen,
                (d, v) => d.copyWith(listen: v),
                check: (v) =>
                    listenAddressValid(v) ? null : l.setDnsListenInvalid,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
