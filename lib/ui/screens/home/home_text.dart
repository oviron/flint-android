// The words Home puts on its facts.

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/ui/iskra/icons.dart';

String modeLabel(AppLocalizations l10n, Mode mode) => switch (mode) {
  Mode.rule => l10n.homeModeRule,
  Mode.global => l10n.homeModeGlobal,
  Mode.direct => l10n.homeModeDirect,
};

String modeHint(AppLocalizations l10n, Mode mode) => switch (mode) {
  Mode.rule => l10n.homeModeRuleHint,
  Mode.global => l10n.homeModeGlobalHint,
  Mode.direct => l10n.homeModeDirectHint,
};

/// How a group picks its node, in words: «Вручную», «Резерв».
String groupTypeLabel(AppLocalizations l10n, GroupType type) => switch (type) {
  GroupType.Selector => l10n.homeGroupManual,
  GroupType.URLTest => l10n.homeGroupAuto,
  GroupType.Fallback => l10n.homeGroupFallback,
  GroupType.LoadBalance => l10n.homeGroupBalance,
  GroupType.Relay => l10n.homeGroupRelay,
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

/// «10 дн. назад»; null when [time] is unknown.
String? agoText(AppLocalizations l10n, DateTime? time, {DateTime? now}) {
  if (time == null) return null;
  final passed = (now ?? DateTime.now()).difference(time);
  if (passed.inDays >= 1) return l10n.homeAgoDays(passed.inDays);
  if (passed.inHours >= 1) return l10n.homeAgoHours(passed.inHours);
  if (passed.inMinutes >= 1) return l10n.homeAgoMinutes(passed.inMinutes);
  return l10n.homeAgoJustNow;
}

/// «↓ 12 KB ↑ 3 KB».
String speedText(Traffic traffic) {
  String show(num bytes) {
    final value = bytes.traffic;
    return '${value.value} ${value.unit}';
  }

  return '↓ ${show(traffic.down)} ↑ ${show(traffic.up)}';
}
