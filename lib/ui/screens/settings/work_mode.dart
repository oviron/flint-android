import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logic.dart';
import 'providers.dart';
import 'widgets.dart';

/// Back to the defaults of «Режим работы».
void resetWorkMode(WidgetRef ref) {
  ref
      .read(vpnSettingProvider.notifier)
      .update((s) => s.copyWith(enable: true, systemProxy: false));
  ref
      .read(networkSettingProvider.notifier)
      .update((s) => s.copyWith(bypassDomain: defaultBypassDomain));
  ref
      .read(patchClashConfigProvider.notifier)
      .update(
        (s) => s.copyWith(
          mixedPort: defaultMixedPort,
          port: 0,
          socksPort: 0,
          redirPort: 0,
          tproxyPort: 0,
          allowLan: false,
        ),
      );
}

String? portErrorText(AppLocalizations l, PortError? error) => switch (error) {
  null => null,
  PortError.empty => l.setErrorEmpty,
  PortError.notNumber => l.setErrorNumber,
  PortError.range => l.setErrorPortRange,
  PortError.conflict => l.setErrorPortConflict,
};

/// VPN for the whole phone or the local port only, and everything about
/// that port.
class WorkModeView extends ConsumerWidget {
  const WorkModeView({super.key});

  Future<void> _editPort(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required int value,
    required bool allowZero,
    required ClashConfig Function(ClashConfig, int) apply,
  }) async {
    final l = AppLocalizations.of(context);
    final config = ref.read(patchClashConfigProvider);
    final others = [
      config.mixedPort,
      config.port,
      config.socksPort,
      config.redirPort,
      config.tproxyPort,
    ]..remove(value);
    final text = await showSetInputDialog(
      context,
      title: title,
      text: allowZero ? l.setPortZeroHint : null,
      field: SetField(
        label: title,
        initial: '$value',
        mono: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (v) => portErrorText(
          l,
          validatePort(
            v,
            allowZero: allowZero,
            others: others.where((p) => p != 0),
          ),
        ),
      ),
    );
    if (text == null) return;
    final port = int.parse(text);
    ref.read(patchClashConfigProvider.notifier).update((s) => apply(s, port));
  }

  Future<void> _showPassword(
    BuildContext context,
    WidgetRef ref,
    List<String>? profileAuth,
  ) async {
    final l = AppLocalizations.of(context);
    final systemProxy = ref.read(vpnSettingProvider).systemProxy;
    final port = ref.read(patchClashConfigProvider).mixedPort;
    // What the core uses: the profile's own logins win over Flint's, and
    // with the system proxy on Flint sets none.
    final String text;
    final Widget? content;
    if (profileAuth != null) {
      text = l.setPasswordProfileText;
      content = Column(
        mainAxisSize: MainAxisSize.min,
        spacing: IskraSpace.s2,
        children: [
          for (final entry in profileAuth)
            _Credentials(
              user: entry.split(':').first,
              password: entry.contains(':')
                  ? entry.substring(entry.indexOf(':') + 1)
                  : '',
            ),
        ],
      );
    } else if (systemProxy) {
      text = l.setPasswordOffText;
      content = null;
    } else {
      text = l.setPasswordText(port);
      content = const _FlintCredentials();
    }
    await showDialog<void>(
      context: context,
      barrierColor: context.iskra.scrim,
      builder: (ctx) => IskraDialog(
        icon: IskraIcons.key,
        title: l.setPasswordTitle,
        text: text,
        content: content,
        actions: [
          IskraButton.text(
            label: l.actionClose,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final vpn = ref.watch(vpnSettingProvider);
    final config = ref.watch(patchClashConfigProvider);
    final bypass = ref.watch(
      networkSettingProvider.select((s) => s.bypassDomain),
    );
    final ip = ref.watch(localIpProvider);
    final profileAuth = ref.watch(profileAuthenticationProvider).value;
    final port = config.mixedPort;
    String portValue(int p) => p == 0 ? l.setOff : '$p';
    return SettingsPage(
      title: l.setWorkMode,
      onReset: () => resetWorkMode(ref),
      resetText: l.setWorkModeResetText,
      children: [
        IskraSegmented<bool>(
          segments: [
            IskraSegment(value: true, label: l.setWorkModeVpn),
            IskraSegment(value: false, label: l.setWorkModePort),
          ],
          value: vpn.enable,
          onChanged: (v) => ref
              .read(vpnSettingProvider.notifier)
              .update((s) => s.copyWith(enable: v)),
          hint: vpn.enable
              ? l.setWorkModeVpnHint(port)
              : l.setWorkModePortHint(port),
        ),
        SectionHeader(l.setSectionPorts),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setMixedPort,
              subtitle: l.setMixedPortDesc,
              trailing: IskraTrailing.value('$port'),
              onTap: () => _editPort(
                context,
                ref,
                title: l.setMixedPort,
                value: port,
                allowZero: false,
                apply: (s, p) => s.copyWith(mixedPort: p),
              ),
            ),
            IskraRow(
              title: l.setHttpPort,
              trailing: IskraTrailing.value(portValue(config.port)),
              onTap: () => _editPort(
                context,
                ref,
                title: l.setHttpPort,
                value: config.port,
                allowZero: true,
                apply: (s, p) => s.copyWith(port: p),
              ),
            ),
            IskraRow(
              title: l.setSocksPort,
              trailing: IskraTrailing.value(portValue(config.socksPort)),
              onTap: () => _editPort(
                context,
                ref,
                title: l.setSocksPort,
                value: config.socksPort,
                allowZero: true,
                apply: (s, p) => s.copyWith(socksPort: p),
              ),
            ),
            IskraRow(
              title: l.setPassword,
              subtitle: l.setPasswordDesc,
              trailing: IskraTrailing.value(
                profileAuth != null
                    ? l.setPasswordProfile
                    : vpn.systemProxy
                    ? l.setPasswordNone
                    : l.setPasswordAuto,
              ),
              onTap: () => _showPassword(context, ref, profileAuth),
            ),
            IskraRow(
              title: l.setLan,
              subtitle: l.setLanDesc(
                ip == null || ip.isEmpty ? '$port' : '$ip:$port',
              ),
              trailing: IskraTrailing.switcher(
                value: config.allowLan,
                onChanged: (v) => ref
                    .read(patchClashConfigProvider.notifier)
                    .update((s) => s.copyWith(allowLan: v)),
              ),
            ),
          ],
        ),
        SectionHeader(l.setSectionSystemProxy),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setSystemProxy,
              subtitle: l.setSystemProxyDesc,
              trailing: IskraTrailing.switcher(
                value: vpn.systemProxy,
                onChanged: (v) => ref
                    .read(vpnSettingProvider.notifier)
                    .update((s) => s.copyWith(systemProxy: v)),
              ),
            ),
            IskraRow(
              title: l.setBypass,
              subtitle: l.setBypassDesc,
              enabled: vpn.systemProxy,
              trailing: IskraTrailing.value('${bypass.length}'),
              onTap: () => pushSettingsPage(
                context,
                SetListEditorPage(
                  title: l.setBypass,
                  hint: l.setBypassHint,
                  items: bypass,
                  addLabel: l.setBypassAdd,
                  fieldLabel: l.setBypassField,
                  onChanged: (items) => ref
                      .read(networkSettingProvider.notifier)
                      .update((s) => s.copyWith(bypassDomain: items)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Flint's own login for the port, once it has made the password.
class _FlintCredentials extends ConsumerWidget {
  const _FlintCredentials();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final password = ref.watch(inboundPasswordProvider).value;
    return _Credentials(user: inboundAuthUser, password: password ?? '');
  }
}

/// A login and its password, each with a copy button.
class _Credentials extends StatelessWidget {
  final String user;
  final String password;

  const _Credentials({required this.user, required this.password});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget copy(String value) => IskraIconButton(
      icon: IskraIcons.copy,
      tooltip: l.setCopy,
      variant: IskraIconButtonVariant.muted,
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: value));
        if (context.mounted) showIskraToast(context, l.setCopied);
      },
    );
    Widget value(String text) => Row(
      children: [
        Expanded(child: SelectableText(text)),
        copy(text),
      ],
    );
    return KeyValueList(
      items: [
        KeyValue.widget(l.setLogin, value(user)),
        if (password.isEmpty)
          KeyValue(l.setPassword, l.setPasswordPending)
        else
          KeyValue.widget(l.setPassword, value(password)),
      ],
    );
  }
}
