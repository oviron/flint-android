import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/diag/diag_logic.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'widgets.dart';

/// Back to the defaults of «Логирование».
void resetLogging(WidgetRef ref) {
  ref
      .read(patchClashConfigProvider.notifier)
      .update((s) => s.copyWith(logLevel: LogLevel.error));
  ref
      .read(appSettingProvider.notifier)
      .update(
        (s) => s.copyWith(
          logcatLevel: LogLevel.info,
          fileLogLevel: LogLevel.info,
          fileLogEnabled: false,
          inAppLogsEnabled: false,
        ),
      );
}

/// The levels offered, most quiet first.
const _levels = [
  LogLevel.error,
  LogLevel.warning,
  LogLevel.info,
  LogLevel.debug,
];

String logLevelLabel(AppLocalizations l, LogLevel level) => switch (level) {
  LogLevel.error => l.setLogError,
  LogLevel.warning => l.setLogWarning,
  LogLevel.info => l.setLogInfo,
  LogLevel.debug => l.setLogDebug,
  LogLevel.silent => l.setLogSilent,
};

String _levelDesc(AppLocalizations l, LogLevel level) => switch (level) {
  LogLevel.error => l.setLogErrorDesc,
  LogLevel.warning => l.setLogWarningDesc,
  LogLevel.info => l.setLogInfoDesc,
  LogLevel.debug => l.setLogDebugDesc,
  LogLevel.silent => '',
};

/// How much the core logs and where it goes.
class LoggingView extends ConsumerWidget {
  const LoggingView({super.key});

  Future<void> _sinkLevels(BuildContext context) {
    final l = AppLocalizations.of(context);
    return showIskraSheet<void>(
      context: context,
      title: l.setLogSinks,
      dismiss: IskraSheetDismiss.done,
      builder: (_) => const _SinkLevels(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final level = ref.watch(patchClashConfigProvider.select((c) => c.logLevel));
    final app = ref.watch(appSettingProvider);
    final sink = app.logcatLevel == app.fileLogLevel
        ? logLevelLabel(l, app.logcatLevel)
        : '${logLevelLabel(l, app.logcatLevel)} / ${logLevelLabel(l, app.fileLogLevel)}';
    void update(AppSettingProps Function(AppSettingProps) apply) =>
        ref.read(appSettingProvider.notifier).update(apply);
    return SettingsPage(
      title: l.setLogging,
      onReset: () => resetLogging(ref),
      resetText: l.setLoggingResetText,
      children: [
        SectionHeader(l.setSectionLogLevel, first: true),
        IskraSegmented<LogLevel>(
          segments: [
            for (final level in _levels)
              IskraSegment(value: level, label: logLevelLabel(l, level)),
          ],
          value: level,
          onChanged: (v) => ref
              .read(patchClashConfigProvider.notifier)
              .update((c) => c.copyWith(logLevel: v)),
        ),
        const SizedBox(height: IskraSpace.s3),
        // `silent` stays reachable: a fifth segment would not fit.
        IskraCardList(
          children: [
            IskraRow(
              title: l.setLogSilentSwitch,
              subtitle: l.setLogSilentDesc,
              trailing: IskraTrailing.switcher(
                value: level == LogLevel.silent,
                onChanged: (v) => ref
                    .read(patchClashConfigProvider.notifier)
                    .update(
                      (c) => c.copyWith(
                        logLevel: v ? LogLevel.silent : LogLevel.error,
                      ),
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: IskraSpace.s3),
        IskraCard(
          padding: const EdgeInsets.all(IskraSpace.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: IskraSpace.s2,
            children: [
              for (final item in _levels)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: logLevelLabel(l, item),
                        style: IskraType.bodyS
                            .weight(FontWeight.w700)
                            .copyWith(
                              color: item == level ? t.accentText : t.text,
                            ),
                      ),
                      TextSpan(text: ' — ${_levelDesc(l, item)}'),
                    ],
                  ),
                  style: IskraType.bodyS.copyWith(color: t.text2),
                ),
            ],
          ),
        ),
        SectionHeader(l.setSectionLogSinks),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setLogInApp,
              subtitle: l.setLogInAppDesc,
              trailing: IskraTrailing.switcher(
                value: app.inAppLogsEnabled,
                onChanged: (v) =>
                    update((s) => s.copyWith(inAppLogsEnabled: v)),
              ),
            ),
            IskraRow(
              title: l.setLogFile,
              subtitle: l.setLogFileDesc,
              trailing: IskraTrailing.switcher(
                value: app.fileLogEnabled,
                onChanged: (v) => update((s) => s.copyWith(fileLogEnabled: v)),
              ),
            ),
            IskraRow(
              title: l.setLogSinks,
              subtitle: l.setLogSinksDesc(sink),
              trailing: const IskraTrailing.chevron(),
              onTap: () => _sinkLevels(context),
            ),
          ],
        ),
        const SizedBox(height: IskraSpace.s3),
        IskraCardList(
          children: [
            IskraRow(
              icon: IskraIcons.list,
              title: l.setLogOpen,
              subtitle: l.setLogOpenDesc,
              trailing: const IskraTrailing.chevron(),
              onTap: () => IskraRoutes.openDiagnostics(
                context,
                segment: DiagSegment.logs,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SinkLevels extends ConsumerWidget {
  const _SinkLevels();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final app = ref.watch(appSettingProvider);
    final dir = ref.watch(logDirectoryProvider).value;
    void update(AppSettingProps Function(AppSettingProps) apply) =>
        ref.read(appSettingProvider.notifier).update(apply);
    Widget levels(LogLevel value, ValueChanged<LogLevel> onPick) =>
        IskraCardList(
          children: [
            for (final level in [..._levels, LogLevel.silent])
              IskraRow(
                title: logLevelLabel(l, level),
                trailing: IskraTrailing.radio(level == value),
                onTap: () => onPick(level),
              ),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('logcat', first: true),
        levels(
          app.logcatLevel,
          (v) => update((s) => s.copyWith(logcatLevel: v)),
        ),
        SectionHeader(l.setLogFile),
        levels(
          app.fileLogLevel,
          (v) => update((s) => s.copyWith(fileLogLevel: v)),
        ),
        SetHint(dir == null ? l.setLogCap : '${l.setLogCap}\n$dir/debug.log'),
        Text(
          l.setLogRotation,
          style: IskraType.caption.copyWith(color: t.text3),
        ),
      ],
    );
  }
}
