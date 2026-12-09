import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/tun_stack.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logic.dart';
import 'widgets.dart';

/// Back to the defaults of «Туннель».
void resetTunnel(WidgetRef ref) {
  ref
      .read(vpnSettingProvider.notifier)
      .update(
        (s) => s.copyWith(ipv6: false, allowBypass: false, dnsHijacking: true),
      );
  ref
      .read(networkSettingProvider.notifier)
      .update((s) => s.copyWith(routeMode: RouteMode.config));
  ref
      .read(patchClashConfigProvider.notifier)
      .update(
        (s) => s.copyWith(
          ipv6: false,
          dns: s.dns.copyWith(ipv6: false),
          tun: defaultTun.copyWith(enable: s.tun.enable),
        ),
      );
}

/// IPv6 is one switch over three layers: the tunnel, the core and DNS.
/// When they disagree (an older build, a hand edit) the majority shows.
bool ipv6Enabled(VpnProps vpn, ClashConfig config) =>
    [vpn.ipv6, config.ipv6, config.dns.ipv6].where((v) => v).length >= 2;

/// The VPN tunnel: what it carries, its network stack, MTU and routes.
class TunnelView extends ConsumerWidget {
  const TunnelView({super.key});

  Future<void> _customMtu(BuildContext context, WidgetRef ref, int mtu) async {
    final l = AppLocalizations.of(context);
    final text = await showSetInputDialog(
      context,
      title: l.setMtuTitle,
      field: SetField(
        label: 'MTU',
        initial: '$mtu',
        helper: l.setMtuRange(minMtu, maxMtu),
        mono: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (v) =>
            isValidMtu(int.tryParse(v)) ? null : l.setMtuRange(minMtu, maxMtu),
      ),
    );
    if (text == null) return;
    ref
        .read(patchClashConfigProvider.notifier)
        .update((s) => s.copyWith.tun(mtu: int.parse(text)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final vpn = ref.watch(vpnSettingProvider);
    final config = ref.watch(patchClashConfigProvider);
    final routeMode = ref.watch(
      networkSettingProvider.select((s) => s.routeMode),
    );
    final tun = config.tun;
    final effectiveStack = ref.watch(effectiveTunStackProvider);
    final customMtu = !mtuPresets.contains(tun.mtu);
    void updateVpn(VpnProps Function(VpnProps) apply) =>
        ref.read(vpnSettingProvider.notifier).update(apply);
    return SettingsPage(
      title: l.setTunnel,
      onReset: () => resetTunnel(ref),
      resetText: l.setTunnelResetText,
      children: [
        IskraCardList(
          children: [
            IskraRow(
              title: l.setIpv6,
              subtitle: l.setIpv6Desc,
              trailing: IskraTrailing.switcher(
                value: ipv6Enabled(vpn, config),
                onChanged: (v) {
                  updateVpn((s) => s.copyWith(ipv6: v));
                  ref
                      .read(patchClashConfigProvider.notifier)
                      .update(
                        (s) => s.copyWith(
                          ipv6: v,
                          dns: s.dns.copyWith(ipv6: v),
                        ),
                      );
                },
              ),
            ),
            IskraRow(
              title: l.setDnsHijack,
              subtitle: l.setDnsHijackDesc,
              trailing: IskraTrailing.switcher(
                value: vpn.dnsHijacking,
                onChanged: (v) => updateVpn((s) => s.copyWith(dnsHijacking: v)),
              ),
            ),
            IskraRow(
              title: l.setAllowBypass,
              subtitle: l.setAllowBypassDesc,
              trailing: IskraTrailing.switcher(
                value: vpn.allowBypass,
                onChanged: (v) => updateVpn((s) => s.copyWith(allowBypass: v)),
              ),
            ),
          ],
        ),
        SectionHeader(l.setSectionStack),
        IskraSegmented<TunStack>(
          segments: [
            for (final stack in TunStack.values)
              IskraSegment(value: stack, label: stack.name),
          ],
          value: tun.stack,
          onChanged: (v) => ref
              .read(patchClashConfigProvider.notifier)
              .update((s) => s.copyWith.tun(stack: v)),
          hint: switch (tun.stack) {
            TunStack.gvisor => l.setStackGvisor,
            TunStack.system => l.setStackSystem,
            TunStack.mixed => l.setStackMixed,
            TunStack.mips when effectiveStack != TunStack.mips =>
              l.setStackMipsMissing(effectiveStack.name),
            TunStack.mips => l.setStackMips,
          },
        ),
        SectionHeader(l.setSectionMtu),
        IskraSegmented<int>(
          segments: [
            for (final mtu in mtuPresets)
              IskraSegment(value: mtu, label: '$mtu'),
            IskraSegment(
              value: -1,
              label: customMtu ? l.setMtuCustomValue(tun.mtu) : l.setMtuCustom,
            ),
          ],
          value: customMtu ? -1 : tun.mtu,
          onChanged: (v) => v == -1
              ? _customMtu(context, ref, tun.mtu)
              : ref
                    .read(patchClashConfigProvider.notifier)
                    .update((s) => s.copyWith.tun(mtu: v)),
          hint: l.setMtuHint,
        ),
        if (customMtu)
          Align(
            alignment: Alignment.centerLeft,
            child: IskraButton.text(
              label: l.setMtuEdit,
              icon: IskraIcons.edit,
              accent: true,
              onPressed: () => _customMtu(context, ref, tun.mtu),
            ),
          ),
        SectionHeader(l.setSectionRouting),
        IskraSegmented<RouteMode>(
          segments: [
            IskraSegment(value: RouteMode.config, label: l.setRouteConfig),
            IskraSegment(
              value: RouteMode.bypassPrivate,
              label: l.setRouteBypassPrivate,
            ),
          ],
          value: routeMode,
          onChanged: (v) => ref
              .read(networkSettingProvider.notifier)
              .update((s) => s.copyWith(routeMode: v)),
          hint: routeMode == RouteMode.config
              ? l.setRouteConfigHint
              : l.setRouteBypassHint,
        ),
        const SizedBox(height: IskraSpace.s4),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setRouteAddress,
              subtitle: routeMode == RouteMode.bypassPrivate
                  ? l.setRouteAddressOff
                  : l.setRouteAddressDesc,
              enabled: routeMode == RouteMode.config,
              trailing: IskraTrailing.value('${tun.routeAddress.length}'),
              onTap: () => pushSettingsPage(
                context,
                SetListEditorPage(
                  title: l.setRouteAddress,
                  hint: l.setRouteAddressHint,
                  items: tun.routeAddress,
                  resetTo: defaultTun.routeAddress,
                  addLabel: l.setRouteAddressAdd,
                  fieldLabel: l.setRouteAddressField,
                  onChanged: (items) => ref
                      .read(patchClashConfigProvider.notifier)
                      .update((s) => s.copyWith.tun(routeAddress: items)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
