import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/state.dart';
import 'package:flint/telemetry/providers.dart';
import 'package:flint/telemetry/telemetry.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets.dart';

const privacyUrl = 'https://github.com/$repository/blob/main/PRIVACY.md';

/// The state in one word for the settings list.
String telemetrySummary(AppLocalizations l, AppSettingProps app) =>
    switch ((app.crashReports == true, app.usageStats == true)) {
      (true, true) => l.setTelemetryAll,
      (true, false) => l.setTelemetryCrashesOnly,
      (false, true) => l.setTelemetryStatsOnly,
      (false, false) => l.setTelemetryOff,
    };

/// Settings › Отчёты и статистика: what is sent, the switches, the queue and
/// a way to tell the developers about a problem.
class TelemetryView extends ConsumerWidget {
  const TelemetryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final app = ref.watch(appSettingProvider);
    final queue = ref.watch(telemetryQueueProvider).value;
    Future<void> update(
      AppSettingProps Function(AppSettingProps) change,
    ) async {
      ref.read(appSettingProvider.notifier).update(change);
      final after = ref.read(appSettingProvider);
      // The native side drops or starts its queues when it applies the
      // answer; the queue is read after that, not after a guess.
      final asked = (crashes: after.crashReports, stats: after.usageStats);
      final held = await telemetry.apply(
        crashes: asked.crashes,
        stats: asked.stats,
      );
      if (!context.mounted) return;
      // The switches show what the native side holds, as every process
      // goes by it.
      if (held != asked) {
        ref
            .read(appSettingProvider.notifier)
            .update(
              (s) => s.copyWith(
                crashReports: held.crashes,
                usageStats: held.stats,
              ),
            );
      }
      ref.invalidate(telemetryQueueProvider);
    }

    return SettingsPage(
      title: l.setTelemetry,
      children: [
        SectionHeader(l.setTelemetrySend, first: true),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setTelemetryCrashes,
              subtitle: l.setTelemetryCrashesDesc,
              trailing: IskraTrailing.switcher(
                value: app.crashReports == true,
                onChanged: (v) => update((s) => s.copyWith(crashReports: v)),
              ),
            ),
            IskraRow(
              title: l.setTelemetryStats,
              subtitle: l.setTelemetryStatsDesc,
              trailing: IskraTrailing.switcher(
                value: app.usageStats == true,
                onChanged: (v) => update((s) => s.copyWith(usageStats: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: IskraSpace.s3),
        IskraCard(
          padding: const EdgeInsets.all(IskraSpace.card),
          child: Text(
            l.setTelemetryNever,
            style: IskraType.bodyS.copyWith(color: t.text2),
          ),
        ),
        const SizedBox(height: IskraSpace.s3),
        IskraCardList(
          children: [
            IskraRow(
              icon: IskraIcons.upload,
              title: l.setTelemetryQueue,
              trailing: IskraTrailing.value('${queue?.total ?? 0}'),
            ),
            IskraRow(
              icon: IskraIcons.trash,
              title: l.setTelemetryClear,
              subtitle: l.setTelemetryClearDesc,
              onTap: () async {
                await telemetry.clearQueues();
                ref.invalidate(telemetryQueueProvider);
                if (context.mounted) {
                  showIskraToast(context, l.setTelemetryCleared);
                }
              },
            ),
            IskraRow(
              icon: IskraIcons.external,
              title: l.setTelemetryPrivacy,
              trailing: const IskraTrailing.chevron(),
              onTap: () => globalState.openUrl(privacyUrl),
            ),
          ],
        ),
        SectionHeader(l.reportProblem),
        IskraCardList(
          children: [
            IskraRow(
              icon: IskraIcons.bug,
              title: l.reportProblem,
              subtitle: l.reportProblemDesc,
              trailing: const IskraTrailing.chevron(),
              onTap: () => showReportProblem(context),
            ),
          ],
        ),
      ],
    );
  }
}

/// The form for telling the developers what went wrong; sent at once.
Future<void> showReportProblem(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showIskraSheet<void>(
    context: context,
    title: l.reportProblem,
    builder: (_) => const _ReportForm(),
  );
}

class _ReportForm extends StatefulWidget {
  const _ReportForm();

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _text = TextEditingController();
  // The log names servers and groups: sent only when asked for.
  bool _withLog = false;
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final message = _text.text.trim();
    if (message.isEmpty) return;
    setState(() => _sending = true);
    try {
      final log = _withLog ? await appController.reportLog() : null;
      await telemetry.sendReport(message, log: log);
      if (!mounted) return;
      showIskraToast(context, l.reportSent);
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      showIskraToast(context, l.reportFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        0,
        IskraSpace.pageX,
        IskraSpace.s4 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: IskraSpace.s3,
        children: [
          IskraTextField(
            controller: _text,
            label: l.reportProblemLabel,
            hint: l.reportProblemHint,
            autofocus: true,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            onChanged: (_) => setState(() {}),
          ),
          IskraCardList(
            children: [
              IskraRow(
                title: l.reportAttachLog,
                subtitle: l.reportAttachLogDesc,
                trailing: IskraTrailing.switcher(
                  value: _withLog,
                  onChanged: (v) => setState(() => _withLog = v),
                ),
              ),
            ],
          ),
          IskraButton.primary(
            label: l.reportSend,
            onPressed: _sending || _text.text.trim().isEmpty ? null : _send,
          ),
        ],
      ),
    );
  }
}
