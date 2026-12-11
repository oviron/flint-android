import 'package:flint/common/app_localizations.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';

/// Display name for a stored locale code; the code doubles as the arb key.
String localeDisplayName(String locale) => switch (locale) {
  'en' => appLocalizations.en,
  'ja' => appLocalizations.ja,
  'ru' => appLocalizations.ru,
  'zh_CN' => appLocalizations.zh_CN,
  _ => locale,
};

/// The routing mode in the person's words, wherever it is chosen.
String modeLabel(AppLocalizations l10n, Mode mode) => switch (mode) {
  Mode.rule => l10n.srvModeRule,
  Mode.global => l10n.srvModeGlobal,
  Mode.direct => l10n.srvModeDirect,
};

/// How a group picks its node, in words: "Manual", "Fallback".
String groupTypeLabel(AppLocalizations l10n, GroupType type) => switch (type) {
  GroupType.Selector => l10n.srvTypeSelect,
  GroupType.URLTest => l10n.srvTypeUrlTest,
  GroupType.Fallback => l10n.srvTypeFallback,
  GroupType.LoadBalance => l10n.srvTypeLoadBalance,
  GroupType.Relay => l10n.srvTypeRelay,
};
