import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core_version.dart';
import 'logic.dart';
import 'widgets.dart';

/// Back to the defaults of «Ядро».
void resetCore(WidgetRef ref) {
  ref
      .read(appSettingProvider.notifier)
      .update((s) => s.copyWith(testUrl: defaultTestUrl, userAgent: ''));
  ref
      .read(patchClashConfigProvider.notifier)
      .update(
        (s) => s.copyWith(
          hosts: const {},
          tcpConcurrent: true,
          geodataLoader: GeodataLoader.memconservative,
          findProcessMode: FindProcessMode.strict,
        ),
      );
}

/// The core: its version, the latency test address, process lookup, the
/// subscription User-Agent and a few switches.
class CoreView extends ConsumerWidget {
  const CoreView({super.key});

  void _setUserAgent(WidgetRef ref, String value) => ref
      .read(appSettingProvider.notifier)
      .update((s) => s.copyWith(userAgent: value));

  Future<void> _customUserAgent(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final l = AppLocalizations.of(context);
    final custom = userAgentChoiceOf(current) == UserAgentChoice.custom;
    final value = await showSetInputDialog(
      context,
      title: l.setUaCustomTitle,
      field: SetField(
        label: l.userAgent,
        initial: custom ? current : '',
        mono: true,
        validator: (v) {
          if (v.isEmpty) return l.setErrorEmpty;
          return isValidUserAgent(v) ? null : l.userAgentInvalid;
        },
      ),
    );
    if (value != null) _setUserAgent(ref, value);
  }

  Future<void> _testUrl(BuildContext context, WidgetRef ref, String url) async {
    final l = AppLocalizations.of(context);
    final value = await showSetInputDialog(
      context,
      title: l.setTestUrl,
      field: SetField(
        label: l.setTestUrl,
        initial: url,
        mono: true,
        keyboardType: TextInputType.url,
        validator: (v) => v.isUrl ? null : l.setErrorUrl,
      ),
      resetTo: defaultTestUrl,
    );
    if (value == null) return;
    ref
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(testUrl: value));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final testUrl = ref.watch(appSettingProvider.select((s) => s.testUrl));
    final userAgent = ref.watch(appSettingProvider.select((s) => s.userAgent));
    final config = ref.watch(patchClashConfigProvider);
    final choice = userAgentChoiceOf(userAgent);
    final patch = ref.read(patchClashConfigProvider.notifier);
    return SettingsPage(
      title: l.setCore,
      onReset: () => resetCore(ref),
      resetText: l.setCoreResetText,
      children: [
        IskraCardList(
          children: [
            IskraRow(
              title: l.setCoreVersion,
              subtitle: coreVersionSummary(context, ref),
              trailing: const IskraTrailing.chevron(),
              onTap: () => pushSettingsPage(context, const CoreVersionView()),
            ),
            IskraRow(
              title: l.setTestUrl,
              subtitle: testUrl,
              trailing: const IskraTrailing.chevron(),
              onTap: () => _testUrl(context, ref, testUrl),
            ),
          ],
        ),
        SectionHeader(l.setSectionFindProcess),
        IskraSegmented<FindProcessMode>(
          segments: [
            IskraSegment(value: FindProcessMode.off, label: l.setOff),
            IskraSegment(value: FindProcessMode.strict, label: l.setFindStrict),
            IskraSegment(value: FindProcessMode.always, label: l.setFindAlways),
          ],
          value: config.findProcessMode,
          onChanged: (v) => patch.update((s) => s.copyWith(findProcessMode: v)),
          hint: l.setFindHint,
        ),
        SectionHeader(l.setSectionUserAgent),
        IskraSegmented<UserAgentChoice>(
          segments: [
            IskraSegment(
              value: UserAgentChoice.standard,
              label: l.setUaStandard,
            ),
            const IskraSegment(value: UserAgentChoice.verge, label: 'Verge'),
            const IskraSegment(value: UserAgentChoice.cfw, label: 'CFW'),
            IskraSegment(
              value: UserAgentChoice.custom,
              label: l.userAgentCustom,
            ),
          ],
          value: choice,
          onChanged: (v) => switch (v) {
            UserAgentChoice.standard => _setUserAgent(ref, ''),
            UserAgentChoice.verge => _setUserAgent(ref, vergeUserAgent),
            UserAgentChoice.cfw => _setUserAgent(ref, cfwUserAgent),
            UserAgentChoice.custom => _customUserAgent(context, ref, userAgent),
          },
          hint: choice == UserAgentChoice.custom
              ? l.setUaCustomHint(userAgent)
              : l.setUaHint(vergeUserAgent, cfwUserAgent),
        ),
        if (choice == UserAgentChoice.custom)
          Align(
            alignment: Alignment.centerLeft,
            child: IskraButton.text(
              label: l.setUaEdit,
              icon: IskraIcons.edit,
              accent: true,
              onPressed: () => _customUserAgent(context, ref, userAgent),
            ),
          ),
        const SizedBox(height: IskraSpace.s4),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setTcpConcurrent,
              subtitle: l.setTcpConcurrentDesc,
              trailing: IskraTrailing.switcher(
                value: config.tcpConcurrent,
                onChanged: (v) =>
                    patch.update((s) => s.copyWith(tcpConcurrent: v)),
              ),
            ),
            IskraRow(
              title: l.setGeoLoader,
              subtitle: l.setGeoLoaderDesc,
              trailing: IskraTrailing.switcher(
                value: config.geodataLoader == GeodataLoader.memconservative,
                onChanged: (v) => patch.update(
                  (s) => s.copyWith(
                    geodataLoader: v
                        ? GeodataLoader.memconservative
                        : GeodataLoader.standard,
                  ),
                ),
              ),
            ),
            IskraRow(
              title: l.setHosts,
              subtitle: config.hosts.isEmpty
                  ? l.setHostsNone
                  : l.setHostsCount(config.hosts.length),
              trailing: const IskraTrailing.chevron(),
              onTap: () => pushSettingsPage(
                context,
                SetMapEditorPage(
                  title: l.setHosts,
                  hint: l.setHostsHint,
                  map: config.hosts,
                  resetTo: const {},
                  addLabel: l.setHostsAdd,
                  keyLabel: l.setDnsDomainField,
                  valueLabel: l.setHostsValue,
                  onChanged: (v) => ref
                      .read(patchClashConfigProvider.notifier)
                      .update((s) => s.copyWith(hosts: v)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
