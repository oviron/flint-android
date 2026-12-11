import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/ip_quality.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The IP quality sheet. Nothing is sent until «Проверить» is tapped, and
/// closing the sheet cancels a check that is still running: the check lives
/// as long as the sheet watches it.
Future<void> showDiagIpQualitySheet(
  BuildContext context, {
  required String ip,
}) {
  return showIskraSheet<void>(
    context: context,
    title: AppLocalizations.of(context).ipQualityCheck,
    builder: (_) => DiagIpQualityBody(ip: ip),
  );
}

class DiagIpQualityBody extends ConsumerWidget {
  final String ip;

  const DiagIpQualityBody({super.key, required this.ip});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(ipQualityCheckProvider);
    void run() => ref.read(ipQualityCheckProvider.notifier).run(ip);
    return switch (state) {
      IpQualityIdle() => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: IskraSpace.s3,
        children: [
          Text(
            l10n.ipQualityIntro(ip),
            style: IskraType.bodyS.copyWith(color: context.iskra.text2),
          ),
          SectionHeader(l10n.ipQualitySources, first: true),
          IskraCardList(
            children: [
              for (final source in IpQualitySource.values)
                IskraRow(
                  title: source.label,
                  icon: IskraIcons.dns,
                  iconStyle: IskraRowIcon.plain,
                ),
            ],
          ),
          IskraButton.primary(
            label: l10n.ipQualityCheckAction,
            expand: true,
            onPressed: run,
          ),
        ],
      ),
      IpQualityChecking() => const Padding(
        padding: EdgeInsets.symmetric(vertical: IskraSpace.s12),
        child: Center(child: IskraSpinner()),
      ),
      IpQualityChecked(:final report) => _Result(report: report, onRetry: run),
    };
  }
}

class _Result extends StatelessWidget {
  final IpQualityReport report;
  final VoidCallback onRetry;

  const _Result({required this.report, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final verdict = report.verdict;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (verdict != null) ...[
          SectionHeader(l10n.ipQualityResult, first: true),
          KeyValueList(items: _verdict(l10n, t, verdict)),
        ] else
          Text(
            l10n.ipQualityFailed,
            style: IskraType.body.copyWith(color: t.danger),
          ),
        SectionHeader(l10n.ipQualitySources),
        KeyValueList(
          items: [
            for (final result in report.results)
              result.answer != null
                  ? KeyValue(
                      result.source.label,
                      _typeLabel(l10n, result.answer!.quality.type),
                    )
                  : KeyValue.widget(
                      result.source.label,
                      Text(
                        _failureLabel(l10n, result.failure!),
                        style: IskraType.body.copyWith(color: t.danger),
                      ),
                    ),
          ],
        ),
        const SizedBox(height: IskraSpace.s4),
        IskraButton.secondary(
          label: l10n.ipQualityRetry,
          icon: IskraIcons.refresh,
          expand: true,
          onPressed: onRetry,
        ),
      ],
    );
  }

  List<KeyValue> _verdict(
    AppLocalizations l10n,
    IskraTokens t,
    IpQuality verdict,
  ) {
    final flags = [
      if (verdict.isTor) l10n.ipFlagTor,
      if (verdict.isAbuser) l10n.ipFlagAbuser,
      if (verdict.isVpn) l10n.ipFlagVpn,
      if (verdict.isProxy) l10n.ipFlagProxy,
    ];
    final level = verdict.level;
    return [
      KeyValue(l10n.ipAddress, report.ip, mono: true),
      KeyValue.widget(
        l10n.ipQualityLevel,
        Text(
          switch (level) {
            IpQualityLevel.good => l10n.ipQualityGood,
            IpQualityLevel.normal => l10n.ipQualityNormal,
            IpQualityLevel.risky => l10n.ipQualityRisky,
          },
          style: IskraType.body
              .weight(FontWeight.w500)
              .copyWith(
                color: switch (level) {
                  IpQualityLevel.good => t.ok,
                  IpQualityLevel.normal => t.text,
                  IpQualityLevel.risky => t.danger,
                },
              ),
        ),
      ),
      KeyValue(l10n.ipType, _typeLabel(l10n, verdict.type)),
      if (verdict.organization case final organization?)
        KeyValue(l10n.ipOrganization, organization),
      if (verdict.asn case final asn?) KeyValue(l10n.ipAsn, 'AS$asn'),
      KeyValue(l10n.ipFlags, flags.isEmpty ? l10n.none : flags.join(', ')),
    ];
  }

  static String _typeLabel(AppLocalizations l10n, IpType type) =>
      switch (type) {
        IpType.residential => l10n.ipTypeResidential,
        IpType.mobile => l10n.ipTypeMobile,
        IpType.business => l10n.ipTypeBusiness,
        IpType.hosting => l10n.ipTypeHosting,
      };

  static String _failureLabel(
    AppLocalizations l10n,
    IpQualitySourceStatus status,
  ) => switch (status) {
    IpQualitySourceStatus.noType => l10n.ipSourceNoType,
    IpQualitySourceStatus.timeout => l10n.detectionTimeout,
    IpQualitySourceStatus.rateLimited => l10n.ipSourceRateLimited,
    IpQualitySourceStatus.failed => l10n.ipSourceFailed,
    IpQualitySourceStatus.ipMismatch => l10n.ipSourceIpMismatch,
  };
}
