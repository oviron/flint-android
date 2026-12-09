import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'diag_logic.dart';
import 'diag_source.dart';

/// What the app has cost the phone, from the system's own counters: since
/// this connection when it came up during this run, else since boot.
class DiagResourcesView extends ConsumerStatefulWidget {
  const DiagResourcesView({super.key});

  @override
  ConsumerState<DiagResourcesView> createState() => _DiagResourcesViewState();
}

class _DiagResourcesViewState extends ConsumerState<DiagResourcesView> {
  HealthStats? _stats;
  bool _sinceConnect = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final source = ref.read(diagSourceProvider);
    final now = await source.healthStats();
    if (!mounted) return;
    final baseline = source.healthBaseline;
    setState(() {
      _loading = false;
      _sinceConnect = now != null && baseline != null;
      _stats = now == null || baseline == null ? now : now.since(baseline);
    });
  }

  static String _unbroken(String text) => text.replaceAll(' ', '\u00a0');

  static String duration(AppLocalizations l10n, int ms) {
    final d = splitDuration(ms);
    if (d.h > 0) return l10n.diagDurationHours(d.h, d.m);
    if (d.m > 0) return l10n.diagDurationMinutes(d.m, d.s);
    return l10n.diagDurationSeconds(d.s);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final stats = _stats;
    return IskraScaffold(
      appBar: IskraAppBar(
        title: l10n.resourceUsageTitle,
        actions: [
          IskraIconButton(
            icon: IskraIcons.refresh,
            tooltip: l10n.refresh,
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: IskraSpinner())
          : stats == null
          ? EmptyState(
              icon: IskraIcons.activity,
              title: l10n.resourceUsageTitle,
              text: l10n.resourceUsageUnavailable,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                IskraSpace.pageX,
                0,
                IskraSpace.pageX,
                IskraSpace.s6,
              ),
              children: [
                SectionHeader(
                  _sinceConnect
                      ? l10n.resourceUsageSinceConnect
                      : l10n.resourceUsageSinceBoot,
                  first: true,
                ),
                IskraCardList(
                  children: [
                    _row(
                      t,
                      icon: IskraIcons.chip,
                      title: l10n.resourceUsageCpu,
                      subtitle:
                          '${_unbroken(duration(l10n, stats.cpuUserMs))} + '
                          '${_unbroken(duration(l10n, stats.cpuSystemMs))}',
                      value: duration(l10n, stats.cpuTotalMs),
                    ),
                    _row(
                      t,
                      icon: IskraIcons.lock,
                      title: l10n.resourceUsageWakeLock,
                      subtitle: l10n.resourceUsageWakeLockDesc,
                      value: duration(l10n, stats.wakeLockMs),
                    ),
                    _row(
                      t,
                      icon: IskraIcons.arrowDown,
                      title: l10n.resourceUsageTraffic,
                      subtitle: l10n.resourceUsageTrafficDesc,
                      value:
                          '↓ ${bytesText(stats.rxBytes)}\n'
                          '↑ ${bytesText(stats.txBytes)}',
                    ),
                    _row(
                      t,
                      icon: IskraIcons.clock,
                      title: l10n.resourceUsageWindow,
                      subtitle: l10n.resourceUsageWindowDesc,
                      value: duration(l10n, stats.realtimeBatteryMs),
                    ),
                  ],
                ),
                const SizedBox(height: IskraSpace.s4),
                EventCard(
                  kind: EventKind.info,
                  title: l10n.diagBatteryTitle,
                  text: l10n.diagBatteryText,
                ),
              ],
            ),
    );
  }

  Widget _row(
    IskraTokens t, {
    required IskraIcons icon,
    required String title,
    required String subtitle,
    required String value,
  }) {
    return IskraRow(
      title: title,
      subtitle: subtitle,
      icon: icon,
      trailing: IskraTrailing.widget(
        Text(
          value,
          textAlign: TextAlign.right,
          style: IskraType.bodyS
              .weight(FontWeight.w500)
              .copyWith(
                color: t.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
      ),
    );
  }
}
