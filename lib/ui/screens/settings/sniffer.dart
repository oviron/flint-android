import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logic.dart';
import 'providers.dart';
import 'widgets.dart';

/// Back to the default sniffer: on, and the profile keeps its own.
void resetSniffer(WidgetRef ref) =>
    _update(ref, (_) => const SnifferSettings());

/// Re-applies the profile so a running core gets the new sniffer: it is not
/// part of the hot config update. The apply is debounced and skipped when
/// nothing changed (`SetupState.needSetup` compares the sniffer).
final reapplyProfileProvider = Provider<void Function()>(
  (ref) =>
      () => appController.applyProfileDebounce(silence: true),
);

void _update(WidgetRef ref, SnifferSettings Function(SnifferSettings) apply) {
  final before = ref.read(patchClashConfigProvider).sniffer;
  ref
      .read(patchClashConfigProvider.notifier)
      .update((s) => s.copyWith(sniffer: apply(s.sniffer)));
  if (ref.read(patchClashConfigProvider).sniffer != before) {
    ref.read(reapplyProfileProvider)();
  }
}

void _updateConfig(WidgetRef ref, Sniffer Function(Sniffer) apply) =>
    _update(ref, (s) => s.copyWith(config: apply(s.config)));

/// «Распознавание сайтов»: the sniffer Flint adds when the profile has none,
/// or puts over the profile's when asked to.
class SnifferView extends ConsumerWidget {
  const SnifferView({super.key});

  Future<void> _editPorts(
    BuildContext context,
    WidgetRef ref,
    String protocol,
    SnifferConfig config,
  ) async {
    final l = AppLocalizations.of(context);
    final text = await showSetInputDialog(
      context,
      title: l.setSnifferPortsTitle(protocol),
      field: SetField(
        label: l.setSnifferPortsField,
        initial: config.ports.join(', '),
        helper: l.setSnifferPortsHelp,
        mono: true,
        validator: (v) =>
            parseSniffPorts(v) == null ? l.setSnifferPortsError : null,
      ),
      resetTo: defaultSniff[protocol]?.ports.join(', '),
    );
    if (text == null) return;
    final ports = parseSniffPorts(text)!;
    _updateConfig(
      ref,
      (s) => s.copyWith(
        sniff: {
          ...s.sniff,
          protocol: config.copyWith(ports: ports),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(
      patchClashConfigProvider.select((s) => s.sniffer),
    );
    final sniffer = settings.config;
    final profile = ref.watch(currentProfileProvider);
    final profileSniffer = ref.watch(profileSnifferProvider).value;
    return SettingsPage(
      title: l.setSniffer,
      onReset: () => resetSniffer(ref),
      resetText: l.setSnifferResetText,
      children: [
        IskraCardList(
          children: [
            IskraRow(
              title: l.setSnifferEnable,
              subtitle: l.setSnifferEnableDesc,
              trailing: IskraTrailing.switcher(
                value: sniffer.enable,
                onChanged: (v) =>
                    _updateConfig(ref, (s) => s.copyWith(enable: v)),
              ),
            ),
          ],
        ),
        if (profile != null && profileSniffer != null) ...[
          const SizedBox(height: IskraSpace.s3),
          ReasonLine(
            icon: IskraIcons.info,
            text: snifferSourceText(
              l,
              snifferSourceOf(
                enabled: sniffer.enable,
                policy: settings.policy,
                profile: profileSniffer,
              ),
              profile.realLabel,
            ),
          ),
          // The label reads the YAML; a script runs after it.
          if (profile.overwriteType == OverwriteType.script)
            SetHint(l.setSnifferScriptNote),
        ],
        SectionHeader(l.setSectionSnifferPolicy),
        IskraSegmented<SnifferPolicy>(
          segments: [
            IskraSegment(
              value: SnifferPolicy.keepProfile,
              label: l.setSnifferKeep,
            ),
            IskraSegment(
              value: SnifferPolicy.replace,
              label: l.setSnifferReplace,
            ),
          ],
          value: settings.policy,
          onChanged: (v) => _update(ref, (s) => s.copyWith(policy: v)),
          hint: l.setSnifferPolicyHint,
        ),
        SectionHeader(l.setSectionProtocols),
        IskraCardList(
          children: [
            for (final protocol in sniffProtocols)
              _ProtocolRow(
                protocol: protocol,
                config: sniffer.sniff[protocol],
                on: sniffProtocolOn(settings, protocol),
                onEdit: () => _editPorts(
                  context,
                  ref,
                  protocol,
                  sniffer.sniff[protocol] ??
                      defaultSniff[protocol] ??
                      const SnifferConfig(),
                ),
                onToggle: (v) =>
                    _update(ref, (s) => toggleSniffProtocol(s, protocol, v)),
              ),
          ],
        ),
        const SizedBox(height: IskraSpace.s3),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setSnifferMore,
              subtitle: snifferMoreSummary(l, sniffer),
              trailing: const IskraTrailing.chevron(),
              onTap: () => pushSettingsPage(context, const SnifferMoreView()),
            ),
          ],
        ),
      ],
    );
  }
}

String snifferSourceText(
  AppLocalizations l,
  SnifferSource source,
  String profile,
) => switch (source) {
  SnifferSource.flint => l.setSnifferFromFlint(profile),
  SnifferSource.profile => l.setSnifferFromProfile(profile),
  SnifferSource.profileOff => l.setSnifferProfileOff(profile),
  SnifferSource.flintOverProfile => l.setSnifferOverProfile(profile),
  SnifferSource.none => l.setSnifferNone(profile),
};

/// «Подставлять адрес, чистый IP, сверка с DNS · исключений нет».
String snifferMoreSummary(AppLocalizations l, Sniffer s) {
  final on = [
    if (s.overrideDest) l.setSnifferMoreOverride,
    if (s.parsePureIp) l.setSnifferMorePureIp,
    if (s.forceDnsMapping) l.setSnifferMoreDnsMapping,
  ].join(', ');
  final skips = s.skipDomain.length + s.skipDstAddress.length;
  final tail = skips == 0
      ? l.setSnifferMoreNoSkips
      : l.setSnifferMoreSkips(skips);
  final text = on.isEmpty ? tail : '$on · $tail';
  return text[0].toUpperCase() + text.substring(1);
}

class _ProtocolRow extends StatelessWidget {
  final String protocol;
  final SnifferConfig? config;

  /// Switched on; when off, [config] keeps its ports for later.
  final bool on;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;

  const _ProtocolRow({
    required this.protocol,
    required this.config,
    required this.on,
    required this.onEdit,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final config = this.config;
    final ports = config?.ports ?? const <String>[];
    final detail = [
      if (ports.isNotEmpty) l.setSnifferPorts(sniffPortsLabel(ports)),
      if (config?.overrideDest == true) l.setSnifferOverrideDest,
    ].join(' · ');
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            enabled: on,
            label: l.setSnifferPortsEdit(protocol),
            child: InkWell(
              onTap: on ? onEdit : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: IskraSize.row),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        protocol,
                        style: IskraType.bodyL
                            .weight(FontWeight.w500)
                            .copyWith(color: t.text),
                      ),
                      if (detail.isNotEmpty)
                        Text(
                          detail,
                          style: IskraType.caption.copyWith(color: t.text2),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Container(
          width: 1,
          height: 32,
          color: t.line,
          margin: const EdgeInsets.only(right: 12),
        ),
        // A 48 dp target around the 32 dp switch.
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onToggle(!on),
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: SizedBox(
              height: IskraSize.touch,
              child: Center(
                child: IskraSwitch(
                  value: on,
                  onChanged: onToggle,
                  semanticLabel: protocol,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The finer sniffer options and its exceptions.
class SnifferMoreView extends ConsumerWidget {
  const SnifferMoreView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(
      patchClashConfigProvider.select((c) => c.sniffer.config),
    );
    Widget toggle(
      String title,
      String desc,
      bool value,
      Sniffer Function(Sniffer current, bool value) apply,
    ) => IskraRow(
      title: title,
      subtitle: desc,
      trailing: IskraTrailing.switcher(
        value: value,
        onChanged: (v) => _updateConfig(ref, (cur) => apply(cur, v)),
      ),
    );
    Widget list(
      String title,
      String desc,
      List<String> items,
      String addLabel,
      String fieldLabel,
      List<String> reset,
      Sniffer Function(Sniffer current, List<String> value) apply,
    ) => IskraRow(
      title: title,
      subtitle: desc,
      trailing: IskraTrailing.value('${items.length}'),
      onTap: () => pushSettingsPage(
        context,
        SetListEditorPage(
          title: title,
          hint: desc,
          items: items,
          addLabel: addLabel,
          fieldLabel: fieldLabel,
          resetTo: reset,
          // The current config, not the one this page was built with.
          onChanged: (v) => _updateConfig(ref, (cur) => apply(cur, v)),
        ),
      ),
    );
    return SettingsPage(
      title: l.setSnifferMore,
      onReset: () => resetSniffer(ref),
      resetText: l.setSnifferResetText,
      children: [
        IskraCardList(
          children: [
            toggle(
              l.setSnifferOverrideDestTitle,
              l.setSnifferOverrideDestDesc,
              s.overrideDest,
              (cur, v) => cur.copyWith(overrideDest: v),
            ),
            toggle(
              l.setSnifferPureIp,
              l.setSnifferPureIpDesc,
              s.parsePureIp,
              (cur, v) => cur.copyWith(parsePureIp: v),
            ),
            toggle(
              l.setSnifferDnsMapping,
              l.setSnifferDnsMappingDesc,
              s.forceDnsMapping,
              (cur, v) => cur.copyWith(forceDnsMapping: v),
            ),
          ],
        ),
        SectionHeader(l.setSectionSnifferSkips),
        IskraCardList(
          children: [
            list(
              l.setSnifferSkipDomain,
              l.setSnifferSkipDomainDesc,
              s.skipDomain,
              l.setSnifferSkipDomainAdd,
              l.setDnsDomainField,
              const Sniffer().skipDomain,
              (cur, v) => cur.copyWith(skipDomain: v),
            ),
            list(
              l.setSnifferSkipDst,
              l.setSnifferSkipDstDesc,
              s.skipDstAddress,
              l.setSnifferSkipDstAdd,
              l.setRouteAddressField,
              const Sniffer().skipDstAddress,
              (cur, v) => cur.copyWith(skipDstAddress: v),
            ),
          ],
        ),
      ],
    );
  }
}
