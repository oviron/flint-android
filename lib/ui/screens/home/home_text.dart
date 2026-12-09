// The words Home puts on its facts.

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/ui/iskra/icons.dart';

String modeHint(AppLocalizations l10n, Mode mode) => switch (mode) {
  Mode.rule => l10n.homeModeRuleHint,
  Mode.global => l10n.homeModeGlobalHint,
  Mode.direct => l10n.homeModeDirectHint,
};

/// «Wi‑Fi HOME», «мобильная сеть».
String networkLabel(AppLocalizations l10n, NetworkSnapshot network) {
  final ssid = network.ssid;
  return switch (network.type) {
    NetworkType.wifi =>
      ssid == null || ssid.isEmpty
          ? l10n.homeNetworkWifiUnnamed
          : l10n.homeNetworkWifi(ssid),
    NetworkType.cellular => l10n.homeNetworkCellular,
    NetworkType.ethernet => l10n.homeNetworkEthernet,
    NetworkType.none => l10n.homeNetworkNone,
  };
}

/// The icon of the network a rule matched.
IskraIcons networkIcon(NetworkSnapshot network) => switch (network.type) {
  NetworkType.wifi => IskraIcons.wifi,
  NetworkType.cellular => IskraIcons.cellular,
  NetworkType.ethernet || NetworkType.none => IskraIcons.globe,
};

/// «10 дней назад»; null when [time] is unknown.
String? agoText(AppLocalizations l10n, DateTime? time, {DateTime? now}) {
  if (time == null) return null;
  final passed = (now ?? DateTime.now()).difference(time);
  if (passed.inDays >= 1) return l10n.daysAgo(passed.inDays);
  if (passed.inHours >= 1) return l10n.hoursAgo(passed.inHours);
  if (passed.inMinutes >= 1) return l10n.minutesAgo(passed.inMinutes);
  return l10n.justNow;
}

/// «↓ 12 КБ/с ↑ 3 КБ/с»; a narrow screen may break it between the two.
String speedText(AppLocalizations l10n, Traffic traffic) {
  String one(String arrow, num bytes) =>
      '$arrow ${l10n.speedPerSecond(bytes.traffic.show)}'.replaceAll(
        ' ',
        '\u00a0',
      );
  return '${one('↓', traffic.down)} ${one('↑', traffic.up)}';
}
