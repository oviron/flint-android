import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'diag_logic.dart';
import 'diag_source.dart';

/// A list of rows in one card (`.card.list`), built lazily as a sliver.
class DiagCardSliver extends StatelessWidget {
  final int count;
  final IndexedWidgetBuilder builder;

  const DiagCardSliver({super.key, required this.count, required this.builder});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return DecoratedSliver(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: IskraRadius.all(IskraRadius.l),
        border: Border.all(color: t.line),
      ),
      sliver: SliverList.separated(
        itemCount: count,
        separatorBuilder: (_, _) => Divider(height: 1, color: t.line),
        // Transparent material above the card's fill, so ink shows.
        itemBuilder: (context, i) => Material(
          type: MaterialType.transparency,
          child: builder(context, i),
        ),
      ),
    );
  }
}

/// The country flag of [ip], once the core has resolved it.
class DiagFlag extends ConsumerStatefulWidget {
  final String ip;
  final Widget Function(String? flag) builder;

  const DiagFlag({super.key, required this.ip, required this.builder});

  @override
  ConsumerState<DiagFlag> createState() => _DiagFlagState();
}

class _DiagFlagState extends ConsumerState<DiagFlag> {
  String? _flag;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant DiagFlag oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ip != widget.ip) {
      _flag = null;
      _resolve();
    }
  }

  // A cached country shows in the first frame, so rows do not shift when
  // they scroll back in.
  void _resolve() {
    final ip = widget.ip;
    if (ip.isEmpty) return;
    final source = ref.read(diagSourceProvider);
    final cached = source.peekCountry(ip);
    if (cached != null) {
      _flag = countryCodeToEmoji(cached.countryCode);
      return;
    }
    source.country(ip).then((info) {
      if (!mounted || widget.ip != ip || info == null) return;
      final flag = countryCodeToEmoji(info.countryCode);
      if (flag != null) setState(() => _flag = flag);
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(_flag);
}

/// Keeps «↑ 1.6 KB» on one line.
String _unbroken(String text) => text.replaceAll(' ', '\u00a0');

/// «🇷🇺 tcp · app · 4 мин назад · ↑ 1.6 KB ↓ 5 KB».
String connectionSummary(TrackerInfo info, {String? flag}) {
  final parts = [
    if (info.metadata.network.isNotEmpty) info.metadata.network,
    if (info.metadata.process.isNotEmpty) info.metadata.process,
    info.start.lastUpdateTimeDesc,
    [
      _unbroken('↑ ${bytesText(info.upload)}'),
      _unbroken('↓ ${bytesText(info.download)}'),
    ].join(' '),
  ];
  final text = parts.join(' · ');
  return flag == null ? text : '$flag $text';
}

/// One connection: address, summary and where it went.
class DiagConnectionRow extends StatelessWidget {
  final TrackerInfo info;
  final VoidCallback onTap;

  const DiagConnectionRow({super.key, required this.info, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final kind = routeKindOf(info);
    return DiagFlag(
      ip: info.metadata.destinationIP,
      builder: (flag) => IskraRow(
        title: connectionAddress(info),
        subtitle: connectionSummary(info, flag: flag),
        wrapTitle: false,
        trailing: kind == null
            ? null
            : IskraTrailing.widget(RoutePill(kind: kind)),
        onTap: onTap,
      ),
    );
  }
}

/// One DNS answer: the record type, the domain and what came back.
class DiagDnsRow extends StatelessWidget {
  final DnsQuery query;

  const DiagDnsRow({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final failed =
        query.error.isNotEmpty ||
        (query.rcode.isNotEmpty && query.rcode != 'NOERROR');
    final result = query.error.isNotEmpty
        ? query.error
        : query.answers.isNotEmpty
        ? query.answers
              .map((a) => isFakeIp(a) ? '$a · ${l10n.diagFakeIp}' : a)
              .join(', ')
        : failed
        ? query.rcode
        : l10n.diagDnsNoAddress(query.rcode.isEmpty ? 'NOERROR' : query.rcode);
    final detail = query.delay > 0
        ? '$result · ${query.delay} ${l10n.latencyUnit}'
        : result;
    // A long press copies the whole domain and answer the row may cut; a
    // screen reader says so, as nothing on the row does.
    return Semantics(
      onLongPressHint: l10n.copy,
      child: InkWell(
        onLongPress: () {
          Clipboard.setData(
            ClipboardData(
              text:
                  '${query.domain} '
                  '${query.answers.isNotEmpty ? query.answers.join(' ') : result}',
            ),
          );
          showIskraToast(context, l10n.copySuccess);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: IskraSpace.s4,
            vertical: IskraSpace.s2_5,
          ),
          child: Row(
            spacing: IskraSpace.s3_5,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 60),
                child: Center(
                  widthFactor: 1,
                  child: IskraBadge(query.type, outlined: true),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      query.domain,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: IskraType.bodyL
                          .weight(FontWeight.w500)
                          .copyWith(color: t.text),
                    ),
                    const SizedBox(height: IskraSpace.s0_5),
                    Text(
                      detail,
                      style: IskraType.caption.copyWith(
                        color: failed ? t.danger : t.text2,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                query.time.toLocal().showTime.trim(),
                style: IskraType.bodyS
                    .weight(FontWeight.w500)
                    .copyWith(color: t.text2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line of the core's log.
class DiagLogRow extends StatelessWidget {
  final Log log;

  const DiagLogRow({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final tone = switch (log.logLevel) {
      LogLevel.error => IskraTone.danger,
      LogLevel.warning => IskraTone.warn,
      LogLevel.info => IskraTone.info,
      LogLevel.debug || LogLevel.silent => IskraTone.neutral,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: IskraSpace.s4,
        vertical: IskraSpace.s2_5,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: IskraSpace.s1_5,
        children: [
          SelectableText(
            log.payload,
            style: IskraType.monoS.copyWith(color: t.text),
          ),
          Row(
            spacing: IskraSpace.s2,
            children: [
              IskraBadge(log.logLevel.name, tone: tone, outlined: true),
              Expanded(
                child: Text(
                  log.dateTime,
                  textAlign: TextAlign.right,
                  style: IskraType.caption.copyWith(color: t.text3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
