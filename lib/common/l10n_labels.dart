import 'package:flint/common/app_localizations.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

// Typed labels for enum-driven UI. These used to be dynamic
// Intl.message('${e.name}...') lookups, which no static tool could tie back
// to the arb keys — one over-eager cleanup away from rendering raw key names.

extension ModeLabel on Mode {
  String get label => switch (this) {
    Mode.rule => appLocalizations.rule,
    Mode.global => appLocalizations.global,
    Mode.direct => appLocalizations.direct,
  };
}

extension PageLabelL10n on PageLabel {
  String get title => switch (this) {
    PageLabel.dashboard => appLocalizations.dashboard,
    PageLabel.proxies => appLocalizations.proxies,
    PageLabel.tools => appLocalizations.tools,
  };
}

extension DnsSourceLabel on DnsSource {
  String get description => switch (this) {
    DnsSource.appOverride => appLocalizations.dnsSourceAppOverride,
    DnsSource.appFallback => appLocalizations.dnsSourceAppFallback,
    DnsSource.profile => appLocalizations.dnsSourceProfile,
  };
}

extension RouteModeLabel on RouteMode {
  String get label => switch (this) {
    RouteMode.bypassPrivate => appLocalizations.routeMode_bypassPrivate,
    RouteMode.config => appLocalizations.routeMode_config,
  };
}

extension FindProcessModeLabel on FindProcessMode {
  String get label => switch (this) {
    FindProcessMode.always => appLocalizations.findProcessModeAlways,
    FindProcessMode.strict => appLocalizations.findProcessModeStrict,
    FindProcessMode.off => appLocalizations.findProcessModeOff,
  };
}

extension RestoreStrategyLabel on RestoreStrategy {
  String get label => switch (this) {
    RestoreStrategy.compatible => appLocalizations.restoreStrategy_compatible,
    RestoreStrategy.override => appLocalizations.restoreStrategy_override,
  };
}

extension SchemeVariantLabel on DynamicSchemeVariant {
  String get label => switch (this) {
    DynamicSchemeVariant.tonalSpot => appLocalizations.tonalSpotScheme,
    DynamicSchemeVariant.fidelity => appLocalizations.fidelityScheme,
    DynamicSchemeVariant.monochrome => appLocalizations.monochromeScheme,
    DynamicSchemeVariant.neutral => appLocalizations.neutralScheme,
    DynamicSchemeVariant.vibrant => appLocalizations.vibrantScheme,
    DynamicSchemeVariant.expressive => appLocalizations.expressiveScheme,
    DynamicSchemeVariant.content => appLocalizations.contentScheme,
    DynamicSchemeVariant.rainbow => appLocalizations.rainbowScheme,
    DynamicSchemeVariant.fruitSalad => appLocalizations.fruitSaladScheme,
  };
}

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

/// How a group picks its node, in words: «Вручную», «Резерв».
String groupTypeLabel(AppLocalizations l10n, GroupType type) => switch (type) {
  GroupType.Selector => l10n.srvTypeSelect,
  GroupType.URLTest => l10n.srvTypeUrlTest,
  GroupType.Fallback => l10n.srvTypeFallback,
  GroupType.LoadBalance => l10n.srvTypeLoadBalance,
  GroupType.Relay => l10n.srvTypeRelay,
};
