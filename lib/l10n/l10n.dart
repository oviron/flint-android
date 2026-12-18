// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class AppLocalizations {
  AppLocalizations();

  static AppLocalizations? _current;

  static AppLocalizations get current {
    assert(
      _current != null,
      'No instance of AppLocalizations was loaded. Try to initialize the AppLocalizations delegate before accessing AppLocalizations.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<AppLocalizations> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = AppLocalizations();
      AppLocalizations._current = instance;

      return instance;
    });
  }

  static AppLocalizations of(BuildContext context) {
    final instance = AppLocalizations.maybeOf(context);
    assert(
      instance != null,
      'No instance of AppLocalizations present in the widget tree. Did you add AppLocalizations.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static AppLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `Logs`
  String get logs {
    return Intl.message('Logs', name: 'logs', desc: '', args: []);
  }

  /// `English`
  String get en {
    return Intl.message('English', name: 'en', desc: '', args: []);
  }

  /// `Japanese`
  String get ja {
    return Intl.message('Japanese', name: 'ja', desc: '', args: []);
  }

  /// `Russian`
  String get ru {
    return Intl.message('Russian', name: 'ru', desc: '', args: []);
  }

  /// `Simplified Chinese`
  String get zh_CN {
    return Intl.message(
      'Simplified Chinese',
      name: 'zh_CN',
      desc: '',
      args: [],
    );
  }

  /// `Quick Settings tile`
  String get quickTileTitle {
    return Intl.message(
      'Quick Settings tile',
      name: 'quickTileTitle',
      desc: '',
      args: [],
    );
  }

  /// `Add a Flint toggle next to the flashlight`
  String get quickTileDesc {
    return Intl.message(
      'Add a Flint toggle next to the flashlight',
      name: 'quickTileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Tile is in Quick Settings`
  String get quickTileAdded {
    return Intl.message(
      'Tile is in Quick Settings',
      name: 'quickTileAdded',
      desc: '',
      args: [],
    );
  }

  /// `Tile was not added`
  String get quickTileNotAdded {
    return Intl.message(
      'Tile was not added',
      name: 'quickTileNotAdded',
      desc: '',
      args: [],
    );
  }

  /// `Add it from the Quick Settings editor: pull the shade down fully, tap the pencil, drag Flint in`
  String get quickTileManual {
    return Intl.message(
      'Add it from the Quick Settings editor: pull the shade down fully, tap the pencil, drag Flint in',
      name: 'quickTileManual',
      desc: '',
      args: [],
    );
  }

  /// `Collapse Quick Settings after tap`
  String get quickTileCollapsePanel {
    return Intl.message(
      'Collapse Quick Settings after tap',
      name: 'quickTileCollapsePanel',
      desc: '',
      args: [],
    );
  }

  /// `Turn off to toggle the tile without closing the panel`
  String get quickTileCollapsePanelDesc {
    return Intl.message(
      'Turn off to toggle the tile without closing the panel',
      name: 'quickTileCollapsePanelDesc',
      desc: '',
      args: [],
    );
  }

  /// `Refresh`
  String get refresh {
    return Intl.message('Refresh', name: 'refresh', desc: '', args: []);
  }

  /// `Resource usage`
  String get resourceUsageTitle {
    return Intl.message(
      'Resource usage',
      name: 'resourceUsageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Since this connection`
  String get resourceUsageSinceConnect {
    return Intl.message(
      'Since this connection',
      name: 'resourceUsageSinceConnect',
      desc: '',
      args: [],
    );
  }

  /// `Since device boot`
  String get resourceUsageSinceBoot {
    return Intl.message(
      'Since device boot',
      name: 'resourceUsageSinceBoot',
      desc: '',
      args: [],
    );
  }

  /// `The system did not return usage data for this app.`
  String get resourceUsageUnavailable {
    return Intl.message(
      'The system did not return usage data for this app.',
      name: 'resourceUsageUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `CPU time`
  String get resourceUsageCpu {
    return Intl.message(
      'CPU time',
      name: 'resourceUsageCpu',
      desc: '',
      args: [],
    );
  }

  /// `Wake lock`
  String get resourceUsageWakeLock {
    return Intl.message(
      'Wake lock',
      name: 'resourceUsageWakeLock',
      desc: '',
      args: [],
    );
  }

  /// `Held while the screen is on and for 20 s after, released in Doze`
  String get resourceUsageWakeLockDesc {
    return Intl.message(
      'Held while the screen is on and for 20 s after, released in Doze',
      name: 'resourceUsageWakeLockDesc',
      desc: '',
      args: [],
    );
  }

  /// `Traffic`
  String get resourceUsageTraffic {
    return Intl.message(
      'Traffic',
      name: 'resourceUsageTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi and mobile, as billed to this app`
  String get resourceUsageTrafficDesc {
    return Intl.message(
      'Wi-Fi and mobile, as billed to this app',
      name: 'resourceUsageTrafficDesc',
      desc: '',
      args: [],
    );
  }

  /// `Measured window`
  String get resourceUsageWindow {
    return Intl.message(
      'Measured window',
      name: 'resourceUsageWindow',
      desc: '',
      args: [],
    );
  }

  /// `Time on battery this report covers`
  String get resourceUsageWindowDesc {
    return Intl.message(
      'Time on battery this report covers',
      name: 'resourceUsageWindowDesc',
      desc: '',
      args: [],
    );
  }

  /// `Diagnostics`
  String get diagnostics {
    return Intl.message('Diagnostics', name: 'diagnostics', desc: '', args: []);
  }

  /// `Legal & disclaimer`
  String get legalAndDisclaimer {
    return Intl.message(
      'Legal & disclaimer',
      name: 'legalAndDisclaimer',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `URL`
  String get url {
    return Intl.message('URL', name: 'url', desc: '', args: []);
  }

  /// `No available proxies`
  String get noProxy {
    return Intl.message(
      'No available proxies',
      name: 'noProxy',
      desc: '',
      args: [],
    );
  }

  /// `Do you want to pass`
  String get doYouWantToPass {
    return Intl.message(
      'Do you want to pass',
      name: 'doYouWantToPass',
      desc: '',
      args: [],
    );
  }

  /// `Create`
  String get create {
    return Intl.message('Create', name: 'create', desc: '', args: []);
  }

  /// `No QR code found in that image`
  String get qrNotRecognized {
    return Intl.message(
      'No QR code found in that image',
      name: 'qrNotRecognized',
      desc: '',
      args: [],
    );
  }

  /// `QR code read, but it is not a subscription, link or config`
  String get qrNotImportable {
    return Intl.message(
      'QR code read, but it is not a subscription, link or config',
      name: 'qrNotImportable',
      desc: '',
      args: [],
    );
  }

  /// `The file is too large to open (over {size})`
  String fileTooLarge(Object size) {
    return Intl.message(
      'The file is too large to open (over $size)',
      name: 'fileTooLarge',
      desc: '',
      args: [size],
    );
  }

  /// `Torch`
  String get scanTorch {
    return Intl.message('Torch', name: 'scanTorch', desc: '', args: []);
  }

  /// `From the gallery`
  String get scanFromGallery {
    return Intl.message(
      'From the gallery',
      name: 'scanFromGallery',
      desc: '',
      args: [],
    );
  }

  /// `No access to the camera`
  String get scanNoCamera {
    return Intl.message(
      'No access to the camera',
      name: 'scanNoCamera',
      desc: '',
      args: [],
    );
  }

  /// `Select all`
  String get selectAll {
    return Intl.message('Select all', name: 'selectAll', desc: '', args: []);
  }

  /// `Exit`
  String get exit {
    return Intl.message('Exit', name: 'exit', desc: '', args: []);
  }

  /// `Core`
  String get core {
    return Intl.message('Core', name: 'core', desc: '', args: []);
  }

  /// `Android mihomo proxy client. Open source, no ads, no telemetry.`
  String get desc {
    return Intl.message(
      'Android mihomo proxy client. Open source, no ads, no telemetry.',
      name: 'desc',
      desc: '',
      args: [],
    );
  }

  /// `Starting VPN…`
  String get startVpn {
    return Intl.message('Starting VPN…', name: 'startVpn', desc: '', args: []);
  }

  /// `Stopping VPN…`
  String get stopVpn {
    return Intl.message('Stopping VPN…', name: 'stopVpn', desc: '', args: []);
  }

  /// `The current proxy group cannot be selected.`
  String get notSelectedTip {
    return Intl.message(
      'The current proxy group cannot be selected.',
      name: 'notSelectedTip',
      desc: '',
      args: [],
    );
  }

  /// `tip`
  String get tip {
    return Intl.message('tip', name: 'tip', desc: '', args: []);
  }

  /// `Search`
  String get search {
    return Intl.message('Search', name: 'search', desc: '', args: []);
  }

  /// `Long term effective`
  String get infiniteTime {
    return Intl.message(
      'Long term effective',
      name: 'infiniteTime',
      desc: '',
      args: [],
    );
  }

  /// `Connections`
  String get connections {
    return Intl.message('Connections', name: 'connections', desc: '', args: []);
  }

  /// `Cut`
  String get cut {
    return Intl.message('Cut', name: 'cut', desc: '', args: []);
  }

  /// `Copy`
  String get copy {
    return Intl.message('Copy', name: 'copy', desc: '', args: []);
  }

  /// `Paste`
  String get paste {
    return Intl.message('Paste', name: 'paste', desc: '', args: []);
  }

  /// `All applications`
  String get allApplications {
    return Intl.message(
      'All applications',
      name: 'allApplications',
      desc: '',
      args: [],
    );
  }

  /// `Go`
  String get go {
    return Intl.message('Go', name: 'go', desc: '', args: []);
  }

  /// `External link`
  String get externalLink {
    return Intl.message(
      'External link',
      name: 'externalLink',
      desc: '',
      args: [],
    );
  }

  /// `Stop`
  String get stop {
    return Intl.message('Stop', name: 'stop', desc: '', args: []);
  }

  /// `Disclaimer`
  String get disclaimer {
    return Intl.message('Disclaimer', name: 'disclaimer', desc: '', args: []);
  }

  /// `Flint is free and open-source software licensed under GNU GPL-3.0 and is provided as-is without any warranty. You are responsible for complying with applicable laws.`
  String get disclaimerDesc {
    return Intl.message(
      'Flint is free and open-source software licensed under GNU GPL-3.0 and is provided as-is without any warranty. You are responsible for complying with applicable laws.',
      name: 'disclaimerDesc',
      desc: '',
      args: [],
    );
  }

  /// `Agree`
  String get agree {
    return Intl.message('Agree', name: 'agree', desc: '', args: []);
  }

  /// `No network`
  String get noNetwork {
    return Intl.message('No network', name: 'noNetwork', desc: '', args: []);
  }

  /// `Export Success`
  String get exportSuccess {
    return Intl.message(
      'Export Success',
      name: 'exportSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Toggle`
  String get toggle {
    return Intl.message('Toggle', name: 'toggle', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Copy success`
  String get copySuccess {
    return Intl.message(
      'Copy success',
      name: 'copySuccess',
      desc: '',
      args: [],
    );
  }

  /// `The cache is corrupt. Do you want to clear it?`
  String get cacheCorrupt {
    return Intl.message(
      'The cache is corrupt. Do you want to clear it?',
      name: 'cacheCorrupt',
      desc: '',
      args: [],
    );
  }

  /// `none`
  String get none {
    return Intl.message('none', name: 'none', desc: '', args: []);
  }

  /// `Previous match`
  String get codeFindPrevious {
    return Intl.message(
      'Previous match',
      name: 'codeFindPrevious',
      desc: '',
      args: [],
    );
  }

  /// `Next match`
  String get codeFindNext {
    return Intl.message('Next match', name: 'codeFindNext', desc: '', args: []);
  }

  /// `Match case`
  String get codeFindCase {
    return Intl.message('Match case', name: 'codeFindCase', desc: '', args: []);
  }

  /// `Regular expression`
  String get codeFindRegex {
    return Intl.message(
      'Regular expression',
      name: 'codeFindRegex',
      desc: '',
      args: [],
    );
  }

  /// `Add rule`
  String get addRule {
    return Intl.message('Add rule', name: 'addRule', desc: '', args: []);
  }

  /// `Content`
  String get content {
    return Intl.message('Content', name: 'content', desc: '', args: []);
  }

  /// `Source IP`
  String get sourceIp {
    return Intl.message('Source IP', name: 'sourceIp', desc: '', args: []);
  }

  /// `No resolve IP`
  String get noResolve {
    return Intl.message('No resolve IP', name: 'noResolve', desc: '', args: []);
  }

  /// `Developer mode`
  String get developerMode {
    return Intl.message(
      'Developer mode',
      name: 'developerMode',
      desc: '',
      args: [],
    );
  }

  /// `Developer mode is enabled.`
  String get developerModeEnableTip {
    return Intl.message(
      'Developer mode is enabled.',
      name: 'developerModeEnableTip',
      desc: '',
      args: [],
    );
  }

  /// `Message test`
  String get messageTest {
    return Intl.message(
      'Message test',
      name: 'messageTest',
      desc: '',
      args: [],
    );
  }

  /// `This is a message.`
  String get messageTestTip {
    return Intl.message(
      'This is a message.',
      name: 'messageTestTip',
      desc: '',
      args: [],
    );
  }

  /// `Crash test`
  String get crashTest {
    return Intl.message('Crash test', name: 'crashTest', desc: '', args: []);
  }

  /// `Logs test`
  String get logsTest {
    return Intl.message('Logs test', name: 'logsTest', desc: '', args: []);
  }

  /// `No {label} yet`
  String nullTip(Object label) {
    return Intl.message(
      'No $label yet',
      name: 'nullTip',
      desc: '',
      args: [label],
    );
  }

  /// `Unnamed`
  String get unnamed {
    return Intl.message('Unnamed', name: 'unnamed', desc: '', args: []);
  }

  /// `Import from file`
  String get importFile {
    return Intl.message(
      'Import from file',
      name: 'importFile',
      desc: '',
      args: [],
    );
  }

  /// `Import from URL`
  String get importUrl {
    return Intl.message(
      'Import from URL',
      name: 'importUrl',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to force crash the core?`
  String get confirmForceCrashCore {
    return Intl.message(
      'Are you sure you want to force crash the core?',
      name: 'confirmForceCrashCore',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 year ago} other{{count} years ago}}`
  String yearsAgo(num count) {
    return Intl.plural(
      count,
      one: '1 year ago',
      other: '$count years ago',
      name: 'yearsAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 month ago} other{{count} months ago}}`
  String monthsAgo(num count) {
    return Intl.plural(
      count,
      one: '1 month ago',
      other: '$count months ago',
      name: 'monthsAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 day ago} other{{count} days ago}}`
  String daysAgo(num count) {
    return Intl.plural(
      count,
      one: '1 day ago',
      other: '$count days ago',
      name: 'daysAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 hour ago} other{{count} hours ago}}`
  String hoursAgo(num count) {
    return Intl.plural(
      count,
      one: '1 hour ago',
      other: '$count hours ago',
      name: 'hoursAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 minute ago} other{{count} minutes ago}}`
  String minutesAgo(num count) {
    return Intl.plural(
      count,
      one: '1 minute ago',
      other: '$count minutes ago',
      name: 'minutesAgo',
      desc: '',
      args: [count],
    );
  }

  /// `just now`
  String get justNow {
    return Intl.message('just now', name: 'justNow', desc: '', args: []);
  }

  /// `B`
  String get sizeUnitB {
    return Intl.message('B', name: 'sizeUnitB', desc: '', args: []);
  }

  /// `KB`
  String get sizeUnitKb {
    return Intl.message('KB', name: 'sizeUnitKb', desc: '', args: []);
  }

  /// `MB`
  String get sizeUnitMb {
    return Intl.message('MB', name: 'sizeUnitMb', desc: '', args: []);
  }

  /// `GB`
  String get sizeUnitGb {
    return Intl.message('GB', name: 'sizeUnitGb', desc: '', args: []);
  }

  /// `TB`
  String get sizeUnitTb {
    return Intl.message('TB', name: 'sizeUnitTb', desc: '', args: []);
  }

  /// `{size}/s`
  String speedPerSecond(Object size) {
    return Intl.message(
      '$size/s',
      name: 'speedPerSecond',
      desc: '',
      args: [size],
    );
  }

  /// `Reconnecting to apply the change. Active connections briefly drop.`
  String get vpnReestablishing {
    return Intl.message(
      'Reconnecting to apply the change. Active connections briefly drop.',
      name: 'vpnReestablishing',
      desc: '',
      args: [],
    );
  }

  /// `Restoring the tunnel…`
  String get vpnRestoringTunnel {
    return Intl.message(
      'Restoring the tunnel…',
      name: 'vpnRestoringTunnel',
      desc: '',
      args: [],
    );
  }

  /// `Unknown network error`
  String get unknownNetworkError {
    return Intl.message(
      'Unknown network error',
      name: 'unknownNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `Network exception, please check your connection and try again`
  String get networkException {
    return Intl.message(
      'Network exception, please check your connection and try again',
      name: 'networkException',
      desc: '',
      args: [],
    );
  }

  /// `Server responded with HTTP {code}`
  String serverHttpError(Object code) {
    return Intl.message(
      'Server responded with HTTP $code',
      name: 'serverHttpError',
      desc: '',
      args: [code],
    );
  }

  /// `The subscription server can't be reached`
  String get subscriptionUnreachable {
    return Intl.message(
      'The subscription server can\'t be reached',
      name: 'subscriptionUnreachable',
      desc: '',
      args: [],
    );
  }

  /// `Invalid backup file`
  String get invalidBackupFile {
    return Intl.message(
      'Invalid backup file',
      name: 'invalidBackupFile',
      desc: '',
      args: [],
    );
  }

  /// `Prune cache`
  String get pruneCache {
    return Intl.message('Prune cache', name: 'pruneCache', desc: '', args: []);
  }

  /// `Add Profile`
  String get addProfile {
    return Intl.message('Add Profile', name: 'addProfile', desc: '', args: []);
  }

  /// `Location permission`
  String get locationPermissionTitle {
    return Intl.message(
      'Location permission',
      name: 'locationPermissionTitle',
      desc: '',
      args: [],
    );
  }

  /// `To detect the name of your Wi-Fi network, Android requires location permission. We use it only to read the SSID and do not store any coordinates.`
  String get locationPermissionExplanation {
    return Intl.message(
      'To detect the name of your Wi-Fi network, Android requires location permission. We use it only to read the SSID and do not store any coordinates.',
      name: 'locationPermissionExplanation',
      desc: '',
      args: [],
    );
  }

  /// `Allow`
  String get permissionAllow {
    return Intl.message('Allow', name: 'permissionAllow', desc: '', args: []);
  }

  /// `Not now`
  String get permissionNotNow {
    return Intl.message(
      'Not now',
      name: 'permissionNotNow',
      desc: '',
      args: [],
    );
  }

  /// `Permission required`
  String get permissionRequiredHint {
    return Intl.message(
      'Permission required',
      name: 'permissionRequiredHint',
      desc: '',
      args: [],
    );
  }

  /// `Open settings`
  String get openSettings {
    return Intl.message(
      'Open settings',
      name: 'openSettings',
      desc: '',
      args: [],
    );
  }

  /// `Permission is granted, but Location is turned off on the device. Turn on Location in system settings so the Wi-Fi network name can be read.`
  String get locationServicesDisabled {
    return Intl.message(
      'Permission is granted, but Location is turned off on the device. Turn on Location in system settings so the Wi-Fi network name can be read.',
      name: 'locationServicesDisabled',
      desc: '',
      args: [],
    );
  }

  /// `To switch automatically while the app is in the background, allow location access all the time.`
  String get backgroundLocationRationale {
    return Intl.message(
      'To switch automatically while the app is in the background, allow location access all the time.',
      name: 'backgroundLocationRationale',
      desc: '',
      args: [],
    );
  }

  /// `Network rules`
  String get networkRulesTitle {
    return Intl.message(
      'Network rules',
      name: 'networkRulesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Any Wi-Fi`
  String get networkRulesConditionAnyWifi {
    return Intl.message(
      'Any Wi-Fi',
      name: 'networkRulesConditionAnyWifi',
      desc: '',
      args: [],
    );
  }

  /// `Cellular`
  String get networkRulesConditionAnyCellular {
    return Intl.message(
      'Cellular',
      name: 'networkRulesConditionAnyCellular',
      desc: '',
      args: [],
    );
  }

  /// `Ethernet`
  String get networkRulesConditionAnyEthernet {
    return Intl.message(
      'Ethernet',
      name: 'networkRulesConditionAnyEthernet',
      desc: '',
      args: [],
    );
  }

  /// `Delete this rule?`
  String get networkRulesConfirmDelete {
    return Intl.message(
      'Delete this rule?',
      name: 'networkRulesConfirmDelete',
      desc: '',
      args: [],
    );
  }

  /// `Releases`
  String get releases {
    return Intl.message('Releases', name: 'releases', desc: '', args: []);
  }

  /// `Based on {upstream} (GPL-3.0), modified since 2026 · No warranty`
  String forkOf(Object upstream) {
    return Intl.message(
      'Based on $upstream (GPL-3.0), modified since 2026 · No warranty',
      name: 'forkOf',
      desc: '',
      args: [upstream],
    );
  }

  /// `timeout`
  String get detectionTimeout {
    return Intl.message(
      'timeout',
      name: 'detectionTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Per-app routing updated: {overlaid} re-added, {conflicts} kept yours`
  String appRoutingRulesReapplied(Object overlaid, Object conflicts) {
    return Intl.message(
      'Per-app routing updated: $overlaid re-added, $conflicts kept yours',
      name: 'appRoutingRulesReapplied',
      desc: '',
      args: [overlaid, conflicts],
    );
  }

  /// `{count} routing target(s) no longer exist after the update`
  String appRoutingDanglingTargets(Object count) {
    return Intl.message(
      '$count routing target(s) no longer exist after the update',
      name: 'appRoutingDanglingTargets',
      desc: '',
      args: [count],
    );
  }

  /// `Switch core version`
  String get libSwitchTitle {
    return Intl.message(
      'Switch core version',
      name: 'libSwitchTitle',
      desc: '',
      args: [],
    );
  }

  /// `Switching reloads the engine and drops your current connection. Continue?`
  String get libSwitchBody {
    return Intl.message(
      'Switching reloads the engine and drops your current connection. Continue?',
      name: 'libSwitchBody',
      desc: '',
      args: [],
    );
  }

  /// `Installed`
  String get libInstalledTag {
    return Intl.message(
      'Installed',
      name: 'libInstalledTag',
      desc: '',
      args: [],
    );
  }

  /// `In use`
  String get libInUse {
    return Intl.message('In use', name: 'libInUse', desc: '', args: []);
  }

  /// `Bundled (default)`
  String get libBundled {
    return Intl.message(
      'Bundled (default)',
      name: 'libBundled',
      desc: '',
      args: [],
    );
  }

  /// `Bundled`
  String get libBundledShort {
    return Intl.message('Bundled', name: 'libBundledShort', desc: '', args: []);
  }

  /// `Bundled`
  String get libBundledTag {
    return Intl.message('Bundled', name: 'libBundledTag', desc: '', args: []);
  }

  /// `Use`
  String get libUse {
    return Intl.message('Use', name: 'libUse', desc: '', args: []);
  }

  /// `Delete`
  String get libDelete {
    return Intl.message('Delete', name: 'libDelete', desc: '', args: []);
  }

  /// `Failed to load releases`
  String get libLoadError {
    return Intl.message(
      'Failed to load releases',
      name: 'libLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Requires app update`
  String get libNeedsUpdate {
    return Intl.message(
      'Requires app update',
      name: 'libNeedsUpdate',
      desc: '',
      args: [],
    );
  }

  /// `No servers found in what you pasted`
  String get quickStartNoServers {
    return Intl.message(
      'No servers found in what you pasted',
      name: 'quickStartNoServers',
      desc: '',
      args: [],
    );
  }

  /// `Imported`
  String get quickStartImported {
    return Intl.message(
      'Imported',
      name: 'quickStartImported',
      desc: '',
      args: [],
    );
  }

  /// `Some nodes of an unsupported type were skipped`
  String get routingSkippedNodes {
    return Intl.message(
      'Some nodes of an unsupported type were skipped',
      name: 'routingSkippedNodes',
      desc: '',
      args: [],
    );
  }

  /// `This link was not imported: {reason}`
  String linkRefused(Object reason) {
    return Intl.message(
      'This link was not imported: $reason',
      name: 'linkRefused',
      desc: '',
      args: [reason],
    );
  }

  /// `Some servers were skipped:\n{reasons}`
  String serversRefused(Object reasons) {
    return Intl.message(
      'Some servers were skipped:\n$reasons',
      name: 'serversRefused',
      desc: '',
      args: [reasons],
    );
  }

  /// `and {count} more`
  String refusedMore(Object count) {
    return Intl.message(
      'and $count more',
      name: 'refusedMore',
      desc: '',
      args: [count],
    );
  }

  /// `Switch mode?`
  String get routingModeSwitchTitle {
    return Intl.message(
      'Switch mode?',
      name: 'routingModeSwitchTitle',
      desc: '',
      args: [],
    );
  }

  /// `All apps will use the VPN, with no exceptions. The connection drops for a second.`
  String get routingSwitchBodyAll {
    return Intl.message(
      'All apps will use the VPN, with no exceptions. The connection drops for a second.',
      name: 'routingSwitchBodyAll',
      desc: '',
      args: [],
    );
  }

  /// `Only the apps you pick will use the VPN; the rest go direct. The connection drops for a second.`
  String get routingSwitchBodyOnlySelected {
    return Intl.message(
      'Only the apps you pick will use the VPN; the rest go direct. The connection drops for a second.',
      name: 'routingSwitchBodyOnlySelected',
      desc: '',
      args: [],
    );
  }

  /// `All apps will use the VPN except the ones you pick. The connection drops for a second.`
  String get routingSwitchBodyAllExcept {
    return Intl.message(
      'All apps will use the VPN except the ones you pick. The connection drops for a second.',
      name: 'routingSwitchBodyAllExcept',
      desc: '',
      args: [],
    );
  }

  /// `Can't delete: it's still in use. Remove the reference first.`
  String get routingDeleteInUse {
    return Intl.message(
      'Can\'t delete: it\'s still in use. Remove the reference first.',
      name: 'routingDeleteInUse',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't read that link`
  String get routingImportFailed {
    return Intl.message(
      'Couldn\'t read that link',
      name: 'routingImportFailed',
      desc: '',
      args: [],
    );
  }

  /// `Subscription added`
  String get routingSubscriptionAdded {
    return Intl.message(
      'Subscription added',
      name: 'routingSubscriptionAdded',
      desc: '',
      args: [],
    );
  }

  /// `Filter (regex)`
  String get routingGroupFilter {
    return Intl.message(
      'Filter (regex)',
      name: 'routingGroupFilter',
      desc: '',
      args: [],
    );
  }

  /// `e.g. main|premium`
  String get routingGroupFilterHint {
    return Intl.message(
      'e.g. main|premium',
      name: 'routingGroupFilterHint',
      desc: '',
      args: [],
    );
  }

  /// `Test interval (seconds)`
  String get routingGroupInterval {
    return Intl.message(
      'Test interval (seconds)',
      name: 'routingGroupInterval',
      desc: '',
      args: [],
    );
  }

  /// `Lazy testing`
  String get routingGroupLazy {
    return Intl.message(
      'Lazy testing',
      name: 'routingGroupLazy',
      desc: '',
      args: [],
    );
  }

  /// `Subscription URL`
  String get routingSubscriptionUrl {
    return Intl.message(
      'Subscription URL',
      name: 'routingSubscriptionUrl',
      desc: '',
      args: [],
    );
  }

  /// `Health-check URL`
  String get routingGroupTestUrl {
    return Intl.message(
      'Health-check URL',
      name: 'routingGroupTestUrl',
      desc: '',
      args: [],
    );
  }

  /// `Tolerance (ms)`
  String get routingGroupTolerance {
    return Intl.message(
      'Tolerance (ms)',
      name: 'routingGroupTolerance',
      desc: '',
      args: [],
    );
  }

  /// `Hidden`
  String get routingGroupHidden {
    return Intl.message(
      'Hidden',
      name: 'routingGroupHidden',
      desc: '',
      args: [],
    );
  }

  /// `Incompatible (older core)`
  String get libIncompatibleOld {
    return Intl.message(
      'Incompatible (older core)',
      name: 'libIncompatibleOld',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 day left} other{{count} days left}}`
  String subDaysLeft(num count) {
    return Intl.plural(
      count,
      one: '1 day left',
      other: '$count days left',
      name: 'subDaysLeft',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 hour left} other{{count} hours left}}`
  String subHoursLeft(num count) {
    return Intl.plural(
      count,
      one: '1 hour left',
      other: '$count hours left',
      name: 'subHoursLeft',
      desc: '',
      args: [count],
    );
  }

  /// `Expired`
  String get subExpired {
    return Intl.message('Expired', name: 'subExpired', desc: '', args: []);
  }

  /// `IP quality check`
  String get ipQualityCheck {
    return Intl.message(
      'IP quality check',
      name: 'ipQualityCheck',
      desc: '',
      args: [],
    );
  }

  /// `Checking will send {ip} to each service below over HTTPS, so it can look up its ownership, risk and network type.`
  String ipQualityIntro(Object ip) {
    return Intl.message(
      'Checking will send $ip to each service below over HTTPS, so it can look up its ownership, risk and network type.',
      name: 'ipQualityIntro',
      desc: '',
      args: [ip],
    );
  }

  /// `Check`
  String get ipQualityCheckAction {
    return Intl.message(
      'Check',
      name: 'ipQualityCheckAction',
      desc: '',
      args: [],
    );
  }

  /// `Services`
  String get ipQualitySources {
    return Intl.message(
      'Services',
      name: 'ipQualitySources',
      desc: '',
      args: [],
    );
  }

  /// `Result`
  String get ipQualityResult {
    return Intl.message('Result', name: 'ipQualityResult', desc: '', args: []);
  }

  /// `Quality`
  String get ipQualityLevel {
    return Intl.message('Quality', name: 'ipQualityLevel', desc: '', args: []);
  }

  /// `Good`
  String get ipQualityGood {
    return Intl.message('Good', name: 'ipQualityGood', desc: '', args: []);
  }

  /// `Normal`
  String get ipQualityNormal {
    return Intl.message('Normal', name: 'ipQualityNormal', desc: '', args: []);
  }

  /// `Risky`
  String get ipQualityRisky {
    return Intl.message('Risky', name: 'ipQualityRisky', desc: '', args: []);
  }

  /// `IP address`
  String get ipAddress {
    return Intl.message('IP address', name: 'ipAddress', desc: '', args: []);
  }

  /// `Type`
  String get ipType {
    return Intl.message('Type', name: 'ipType', desc: '', args: []);
  }

  /// `Residential`
  String get ipTypeResidential {
    return Intl.message(
      'Residential',
      name: 'ipTypeResidential',
      desc: '',
      args: [],
    );
  }

  /// `Mobile`
  String get ipTypeMobile {
    return Intl.message('Mobile', name: 'ipTypeMobile', desc: '', args: []);
  }

  /// `Business`
  String get ipTypeBusiness {
    return Intl.message('Business', name: 'ipTypeBusiness', desc: '', args: []);
  }

  /// `Hosting`
  String get ipTypeHosting {
    return Intl.message('Hosting', name: 'ipTypeHosting', desc: '', args: []);
  }

  /// `Organization`
  String get ipOrganization {
    return Intl.message(
      'Organization',
      name: 'ipOrganization',
      desc: '',
      args: [],
    );
  }

  /// `ASN`
  String get ipAsn {
    return Intl.message('ASN', name: 'ipAsn', desc: '', args: []);
  }

  /// `Flags`
  String get ipFlags {
    return Intl.message('Flags', name: 'ipFlags', desc: '', args: []);
  }

  /// `Tor`
  String get ipFlagTor {
    return Intl.message('Tor', name: 'ipFlagTor', desc: '', args: []);
  }

  /// `Abuse reports`
  String get ipFlagAbuser {
    return Intl.message(
      'Abuse reports',
      name: 'ipFlagAbuser',
      desc: '',
      args: [],
    );
  }

  /// `VPN`
  String get ipFlagVpn {
    return Intl.message('VPN', name: 'ipFlagVpn', desc: '', args: []);
  }

  /// `Proxy`
  String get ipFlagProxy {
    return Intl.message('Proxy', name: 'ipFlagProxy', desc: '', args: []);
  }

  /// `Every service failed to answer`
  String get ipQualityFailed {
    return Intl.message(
      'Every service failed to answer',
      name: 'ipQualityFailed',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get ipQualityRetry {
    return Intl.message('Retry', name: 'ipQualityRetry', desc: '', args: []);
  }

  /// `No type reported`
  String get ipSourceNoType {
    return Intl.message(
      'No type reported',
      name: 'ipSourceNoType',
      desc: '',
      args: [],
    );
  }

  /// `Rate limited`
  String get ipSourceRateLimited {
    return Intl.message(
      'Rate limited',
      name: 'ipSourceRateLimited',
      desc: '',
      args: [],
    );
  }

  /// `Failed`
  String get ipSourceFailed {
    return Intl.message('Failed', name: 'ipSourceFailed', desc: '', args: []);
  }

  /// `IP mismatch`
  String get ipSourceIpMismatch {
    return Intl.message(
      'IP mismatch',
      name: 'ipSourceIpMismatch',
      desc: '',
      args: [],
    );
  }

  /// `User-Agent`
  String get userAgent {
    return Intl.message('User-Agent', name: 'userAgent', desc: '', args: []);
  }

  /// `Custom`
  String get userAgentCustom {
    return Intl.message('Custom', name: 'userAgentCustom', desc: '', args: []);
  }

  /// `Printable ASCII only, on one line`
  String get userAgentInvalid {
    return Intl.message(
      'Printable ASCII only, on one line',
      name: 'userAgentInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Transfer from {app}`
  String transferFrom(Object app) {
    return Intl.message(
      'Transfer from $app',
      name: 'transferFrom',
      desc: '',
      args: [app],
    );
  }

  /// `Replace all data here with the data from {app}? Android permissions are granted per app and will be asked again.`
  String transferConfirm(Object app) {
    return Intl.message(
      'Replace all data here with the data from $app? Android permissions are granted per app and will be asked again.',
      name: 'transferConfirm',
      desc: '',
      args: [app],
    );
  }

  /// `Data transferred`
  String get transferSuccess {
    return Intl.message(
      'Data transferred',
      name: 'transferSuccess',
      desc: '',
      args: [],
    );
  }

  /// `The backup comes from a newer version of the app; update this one first`
  String get backupFromNewerApp {
    return Intl.message(
      'The backup comes from a newer version of the app; update this one first',
      name: 'backupFromNewerApp',
      desc: '',
      args: [],
    );
  }

  /// `The backup could not be written out on this device. Free some storage and try again`
  String get backupNoRoom {
    return Intl.message(
      'The backup could not be written out on this device. Free some storage and try again',
      name: 'backupNoRoom',
      desc: '',
      args: [],
    );
  }

  /// `This backup is from FlClash or another app Flint does not restore`
  String get backupUnsupported {
    return Intl.message(
      'This backup is from FlClash or another app Flint does not restore',
      name: 'backupUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `Running`
  String get libRunning {
    return Intl.message('Running', name: 'libRunning', desc: '', args: []);
  }

  /// `Selected {version} did not attach`
  String libNotAttached(Object version) {
    return Intl.message(
      'Selected $version did not attach',
      name: 'libNotAttached',
      desc: '',
      args: [version],
    );
  }

  /// `Cannot tell`
  String get libRunningUnknown {
    return Intl.message(
      'Cannot tell',
      name: 'libRunningUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Selected {version} failed to load`
  String libLoadFailed(Object version) {
    return Intl.message(
      'Selected $version failed to load',
      name: 'libLoadFailed',
      desc: '',
      args: [version],
    );
  }

  /// `License`
  String get license {
    return Intl.message('License', name: 'license', desc: '', args: []);
  }

  /// `Updates`
  String get updates {
    return Intl.message('Updates', name: 'updates', desc: '', args: []);
  }

  /// `Check for updates`
  String get checkForUpdates {
    return Intl.message(
      'Check for updates',
      name: 'checkForUpdates',
      desc: '',
      args: [],
    );
  }

  /// `Check automatically`
  String get autoCheckUpdates {
    return Intl.message(
      'Check automatically',
      name: 'autoCheckUpdates',
      desc: '',
      args: [],
    );
  }

  /// `Check GitHub releases once a day`
  String get autoCheckUpdatesDesc {
    return Intl.message(
      'Check GitHub releases once a day',
      name: 'autoCheckUpdatesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Checking for updates…`
  String get checkingForUpdates {
    return Intl.message(
      'Checking for updates…',
      name: 'checkingForUpdates',
      desc: '',
      args: [],
    );
  }

  /// `Up to date`
  String get upToDate {
    return Intl.message('Up to date', name: 'upToDate', desc: '', args: []);
  }

  /// `Flint {version} available`
  String updateAvailable(Object version) {
    return Intl.message(
      'Flint $version available',
      name: 'updateAvailable',
      desc: '',
      args: [version],
    );
  }

  /// `Update to {version}`
  String updateToVersion(Object version) {
    return Intl.message(
      'Update to $version',
      name: 'updateToVersion',
      desc: '',
      args: [version],
    );
  }

  /// `Downloading update…`
  String get updateDownloading {
    return Intl.message(
      'Downloading update…',
      name: 'updateDownloading',
      desc: '',
      args: [],
    );
  }

  /// `Installing update…`
  String get updateInstalling {
    return Intl.message(
      'Installing update…',
      name: 'updateInstalling',
      desc: '',
      args: [],
    );
  }

  /// `Install`
  String get updateInstall {
    return Intl.message('Install', name: 'updateInstall', desc: '', args: []);
  }

  /// `Later`
  String get updateLater {
    return Intl.message('Later', name: 'updateLater', desc: '', args: []);
  }

  /// `Updates are delivered to release builds`
  String get updateReleaseBuildsOnly {
    return Intl.message(
      'Updates are delivered to release builds',
      name: 'updateReleaseBuildsOnly',
      desc: '',
      args: [],
    );
  }

  /// `Could not check for updates`
  String get updateCheckFailed {
    return Intl.message(
      'Could not check for updates',
      name: 'updateCheckFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not install update`
  String get updateInstallFailed {
    return Intl.message(
      'Could not install update',
      name: 'updateInstallFailed',
      desc: '',
      args: [],
    );
  }

  /// `The update did not come from Flint's release page`
  String get updateErrUntrusted {
    return Intl.message(
      'The update did not come from Flint\'s release page',
      name: 'updateErrUntrusted',
      desc: '',
      args: [],
    );
  }

  /// `The update is larger than allowed`
  String get updateErrTooLarge {
    return Intl.message(
      'The update is larger than allowed',
      name: 'updateErrTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `The downloaded update is damaged. Try again.`
  String get updateErrDamaged {
    return Intl.message(
      'The downloaded update is damaged. Try again.',
      name: 'updateErrDamaged',
      desc: '',
      args: [],
    );
  }

  /// `Could not save the update on this device`
  String get updateErrStorage {
    return Intl.message(
      'Could not save the update on this device',
      name: 'updateErrStorage',
      desc: '',
      args: [],
    );
  }

  /// `Android needs a network connection to verify the update's developer. Connect and try again.`
  String get updateErrVerificationOffline {
    return Intl.message(
      'Android needs a network connection to verify the update\'s developer. Connect and try again.',
      name: 'updateErrVerificationOffline',
      desc: '',
      args: [],
    );
  }

  /// `Android's developer verification blocked this update`
  String get updateErrVerificationBlocked {
    return Intl.message(
      'Android\'s developer verification blocked this update',
      name: 'updateErrVerificationBlocked',
      desc: '',
      args: [],
    );
  }

  /// `The downloaded file is not an update of this Flint, so it was not installed`
  String get updateErrNotThisApp {
    return Intl.message(
      'The downloaded file is not an update of this Flint, so it was not installed',
      name: 'updateErrNotThisApp',
      desc: '',
      args: [],
    );
  }

  /// `Flint is not allowed to install apps. Allow it in Settings, then try again.`
  String get updateErrPermission {
    return Intl.message(
      'Flint is not allowed to install apps. Allow it in Settings, then try again.',
      name: 'updateErrPermission',
      desc: '',
      args: [],
    );
  }

  /// `This phone blocked the update: a device policy or Android's app checks refused it`
  String get updateErrInstallBlocked {
    return Intl.message(
      'This phone blocked the update: a device policy or Android\'s app checks refused it',
      name: 'updateErrInstallBlocked',
      desc: '',
      args: [],
    );
  }

  /// `This update does not work on this phone`
  String get updateErrIncompatible {
    return Intl.message(
      'This update does not work on this phone',
      name: 'updateErrIncompatible',
      desc: '',
      args: [],
    );
  }

  /// `Android could not install the update: it clashes with another installed app`
  String get updateErrConflict {
    return Intl.message(
      'Android could not install the update: it clashes with another installed app',
      name: 'updateErrConflict',
      desc: '',
      args: [],
    );
  }

  /// `An update is already being installed`
  String get updateErrBusy {
    return Intl.message(
      'An update is already being installed',
      name: 'updateErrBusy',
      desc: '',
      args: [],
    );
  }

  /// `This version needs Android {need}; your device has Android {have}. Flint keeps working on this version.`
  String updateNeedsNewerAndroid(Object need, Object have) {
    return Intl.message(
      'This version needs Android $need; your device has Android $have. Flint keeps working on this version.',
      name: 'updateNeedsNewerAndroid',
      desc: '',
      args: [need, have],
    );
  }

  /// `Allow app installs`
  String get updatePermissionTitle {
    return Intl.message(
      'Allow app installs',
      name: 'updatePermissionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Android requires permission to install updates from Flint. Allow it in Settings, then return here.`
  String get updatePermissionBody {
    return Intl.message(
      'Android requires permission to install updates from Flint. Allow it in Settings, then return here.',
      name: 'updatePermissionBody',
      desc: '',
      args: [],
    );
  }

  /// `Open settings`
  String get updateOpenSettings {
    return Intl.message(
      'Open settings',
      name: 'updateOpenSettings',
      desc: '',
      args: [],
    );
  }

  /// `Tap to view and install`
  String get updateTapToInstall {
    return Intl.message(
      'Tap to view and install',
      name: 'updateTapToInstall',
      desc: '',
      args: [],
    );
  }

  /// `Home`
  String get tabHome {
    return Intl.message('Home', name: 'tabHome', desc: '', args: []);
  }

  /// `Servers`
  String get tabServers {
    return Intl.message('Servers', name: 'tabServers', desc: '', args: []);
  }

  /// `Settings`
  String get tabSettings {
    return Intl.message('Settings', name: 'tabSettings', desc: '', args: []);
  }

  /// `Save`
  String get actionSave {
    return Intl.message('Save', name: 'actionSave', desc: '', args: []);
  }

  /// `Cancel`
  String get actionCancel {
    return Intl.message('Cancel', name: 'actionCancel', desc: '', args: []);
  }

  /// `Reset`
  String get actionReset {
    return Intl.message('Reset', name: 'actionReset', desc: '', args: []);
  }

  /// `Done`
  String get actionDone {
    return Intl.message('Done', name: 'actionDone', desc: '', args: []);
  }

  /// `Back`
  String get actionBack {
    return Intl.message('Back', name: 'actionBack', desc: '', args: []);
  }

  /// `Close`
  String get actionClose {
    return Intl.message('Close', name: 'actionClose', desc: '', args: []);
  }

  /// `Undo`
  String get actionUndo {
    return Intl.message('Undo', name: 'actionUndo', desc: '', args: []);
  }

  /// `Apply`
  String get actionApply {
    return Intl.message('Apply', name: 'actionApply', desc: '', args: []);
  }

  /// `More`
  String get actionMore {
    return Intl.message('More', name: 'actionMore', desc: '', args: []);
  }

  /// `Clear`
  String get actionClear {
    return Intl.message('Clear', name: 'actionClear', desc: '', args: []);
  }

  /// `Unsaved changes`
  String get pendingChanges {
    return Intl.message(
      'Unsaved changes',
      name: 'pendingChanges',
      desc: '',
      args: [],
    );
  }

  /// `Latency not measured`
  String get latencyUntested {
    return Intl.message(
      'Latency not measured',
      name: 'latencyUntested',
      desc: '',
      args: [],
    );
  }

  /// `measuring`
  String get latencyMeasuring {
    return Intl.message(
      'measuring',
      name: 'latencyMeasuring',
      desc: '',
      args: [],
    );
  }

  /// `timeout`
  String get latencyTimeout {
    return Intl.message('timeout', name: 'latencyTimeout', desc: '', args: []);
  }

  /// `ms`
  String get latencyUnit {
    return Intl.message('ms', name: 'latencyUnit', desc: '', args: []);
  }

  /// `Test latency`
  String get latencyTest {
    return Intl.message(
      'Test latency',
      name: 'latencyTest',
      desc: '',
      args: [],
    );
  }

  /// `Pin`
  String get pinAction {
    return Intl.message('Pin', name: 'pinAction', desc: '', args: []);
  }

  /// `Back to auto`
  String get pinUnpin {
    return Intl.message('Back to auto', name: 'pinUnpin', desc: '', args: []);
  }

  /// `Pinned {name}`
  String pinnedNode(Object name) {
    return Intl.message(
      'Pinned $name',
      name: 'pinnedNode',
      desc: '',
      args: [name],
    );
  }

  /// `now via {name}`
  String pinNowVia(Object name) {
    return Intl.message(
      'now via $name',
      name: 'pinNowVia',
      desc: '',
      args: [name],
    );
  }

  /// `now`
  String get groupNow {
    return Intl.message('now', name: 'groupNow', desc: '', args: []);
  }

  /// `Open group {name}`
  String groupOpen(Object name) {
    return Intl.message(
      'Open group $name',
      name: 'groupOpen',
      desc: '',
      args: [name],
    );
  }

  /// `Via VPN`
  String get routeViaVpn {
    return Intl.message('Via VPN', name: 'routeViaVpn', desc: '', args: []);
  }

  /// `Bypass VPN`
  String get routeDirect {
    return Intl.message('Bypass VPN', name: 'routeDirect', desc: '', args: []);
  }

  /// `Block`
  String get routeBlock {
    return Intl.message('Block', name: 'routeBlock', desc: '', args: []);
  }

  /// `Connect`
  String get powerConnect {
    return Intl.message('Connect', name: 'powerConnect', desc: '', args: []);
  }

  /// `Disconnect`
  String get powerDisconnect {
    return Intl.message(
      'Disconnect',
      name: 'powerDisconnect',
      desc: '',
      args: [],
    );
  }

  /// `Save changes?`
  String get saveChangesTitle {
    return Intl.message(
      'Save changes?',
      name: 'saveChangesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Don't save`
  String get actionDiscard {
    return Intl.message(
      'Don\'t save',
      name: 'actionDiscard',
      desc: '',
      args: [],
    );
  }

  /// `Reset to defaults?`
  String get resetConfirmTitle {
    return Intl.message(
      'Reset to defaults?',
      name: 'resetConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `By rules`
  String get srvModeRule {
    return Intl.message('By rules', name: 'srvModeRule', desc: '', args: []);
  }

  /// `Everything via proxy`
  String get srvModeGlobal {
    return Intl.message(
      'Everything via proxy',
      name: 'srvModeGlobal',
      desc: '',
      args: [],
    );
  }

  /// `No proxy`
  String get srvModeDirect {
    return Intl.message('No proxy', name: 'srvModeDirect', desc: '', args: []);
  }

  /// `Routing mode: {mode}`
  String srvModeChip(Object mode) {
    return Intl.message(
      'Routing mode: $mode',
      name: 'srvModeChip',
      desc: '',
      args: [mode],
    );
  }

  /// `Groups`
  String get srvGroupsJump {
    return Intl.message('Groups', name: 'srvGroupsJump', desc: '', args: []);
  }

  /// `Collapse all groups`
  String get srvCollapseAll {
    return Intl.message(
      'Collapse all groups',
      name: 'srvCollapseAll',
      desc: '',
      args: [],
    );
  }

  /// `Current route`
  String get srvRoute {
    return Intl.message('Current route', name: 'srvRoute', desc: '', args: []);
  }

  /// `Search`
  String get srvSearch {
    return Intl.message('Search', name: 'srvSearch', desc: '', args: []);
  }

  /// `Node name`
  String get srvSearchHint {
    return Intl.message('Node name', name: 'srvSearchHint', desc: '', args: []);
  }

  /// `Close search`
  String get srvSearchClose {
    return Intl.message(
      'Close search',
      name: 'srvSearchClose',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{in 1 group} other{in {count} groups}}`
  String srvSearchInGroups(num count) {
    return Intl.plural(
      count,
      one: 'in 1 group',
      other: 'in $count groups',
      name: 'srvSearchInGroups',
      desc: '',
      args: [count],
    );
  }

  /// `Nothing found`
  String get srvSearchEmpty {
    return Intl.message(
      'Nothing found',
      name: 'srvSearchEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Search looks through node names in every group.`
  String get srvSearchEmptyText {
    return Intl.message(
      'Search looks through node names in every group.',
      name: 'srvSearchEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `Sort: {order}`
  String srvSort(Object order) {
    return Intl.message(
      'Sort: $order',
      name: 'srvSort',
      desc: '',
      args: [order],
    );
  }

  /// `As in profile`
  String get srvSortProfile {
    return Intl.message(
      'As in profile',
      name: 'srvSortProfile',
      desc: '',
      args: [],
    );
  }

  /// `Latency`
  String get srvSortDelay {
    return Intl.message('Latency', name: 'srvSortDelay', desc: '', args: []);
  }

  /// `Name`
  String get srvSortName {
    return Intl.message('Name', name: 'srvSortName', desc: '', args: []);
  }

  /// `Providers`
  String get srvProviders {
    return Intl.message('Providers', name: 'srvProviders', desc: '', args: []);
  }

  /// `Manual`
  String get srvTypeSelect {
    return Intl.message('Manual', name: 'srvTypeSelect', desc: '', args: []);
  }

  /// `Auto`
  String get srvTypeUrlTest {
    return Intl.message('Auto', name: 'srvTypeUrlTest', desc: '', args: []);
  }

  /// `Fallback`
  String get srvTypeFallback {
    return Intl.message(
      'Fallback',
      name: 'srvTypeFallback',
      desc: '',
      args: [],
    );
  }

  /// `Load balance`
  String get srvTypeLoadBalance {
    return Intl.message(
      'Load balance',
      name: 'srvTypeLoadBalance',
      desc: '',
      args: [],
    );
  }

  /// `Relay`
  String get srvTypeRelay {
    return Intl.message('Relay', name: 'srvTypeRelay', desc: '', args: []);
  }

  /// `{count, plural, =1{1 node} other{{count} nodes}}`
  String srvNodeCount(num count) {
    return Intl.plural(
      count,
      one: '1 node',
      other: '$count nodes',
      name: 'srvNodeCount',
      desc: '',
      args: [count],
    );
  }

  /// `pinned {pin}`
  String srvPinnedLine(Object pin) {
    return Intl.message(
      'pinned $pin',
      name: 'srvPinnedLine',
      desc: '',
      args: [pin],
    );
  }

  /// `pinned {pin} · going via {now}`
  String srvPinnedVia(Object pin, Object now) {
    return Intl.message(
      'pinned $pin · going via $now',
      name: 'srvPinnedVia',
      desc: '',
      args: [pin, now],
    );
  }

  /// `All groups`
  String get srvTestAll {
    return Intl.message('All groups', name: 'srvTestAll', desc: '', args: []);
  }

  /// `Test all groups`
  String get srvTestAllTooltip {
    return Intl.message(
      'Test all groups',
      name: 'srvTestAllTooltip',
      desc: '',
      args: [],
    );
  }

  /// `No servers yet`
  String get srvEmptyTitle {
    return Intl.message(
      'No servers yet',
      name: 'srvEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Add a profile on Home, and its groups and nodes will show up here.`
  String get srvEmptyText {
    return Intl.message(
      'Add a profile on Home, and its groups and nodes will show up here.',
      name: 'srvEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `No servers in this profile`
  String get srvNoServersTitle {
    return Intl.message(
      'No servers in this profile',
      name: 'srvNoServersTitle',
      desc: '',
      args: [],
    );
  }

  /// `Add nodes in the profile editor or pick another profile.`
  String get srvNoServersText {
    return Intl.message(
      'Add nodes in the profile editor or pick another profile.',
      name: 'srvNoServersText',
      desc: '',
      args: [],
    );
  }

  /// `No visible groups`
  String get srvHiddenGroupsTitle {
    return Intl.message(
      'No visible groups',
      name: 'srvHiddenGroupsTitle',
      desc: '',
      args: [],
    );
  }

  /// `This profile hides its groups. Its rules still send traffic through their servers.`
  String get srvHiddenGroupsText {
    return Intl.message(
      'This profile hides its groups. Its rules still send traffic through their servers.',
      name: 'srvHiddenGroupsText',
      desc: '',
      args: [],
    );
  }

  /// `Traffic goes direct, without servers. Groups are not used until the mode changes.`
  String get srvDirectText {
    return Intl.message(
      'Traffic goes direct, without servers. Groups are not used until the mode changes.',
      name: 'srvDirectText',
      desc: '',
      args: [],
    );
  }

  /// `Nodes`
  String get srvProvidersNodes {
    return Intl.message('Nodes', name: 'srvProvidersNodes', desc: '', args: []);
  }

  /// `Rules`
  String get srvProvidersRules {
    return Intl.message('Rules', name: 'srvProvidersRules', desc: '', args: []);
  }

  /// `{count, plural, =1{1 node} other{{n} nodes}}`
  String srvProviderNodeCount(num count, Object n) {
    return Intl.plural(
      count,
      one: '1 node',
      other: '$n nodes',
      name: 'srvProviderNodeCount',
      desc: '',
      args: [count, n],
    );
  }

  /// `{count, plural, =1{1 entry} other{{n} entries}}`
  String srvProviderRuleCount(num count, Object n) {
    return Intl.plural(
      count,
      one: '1 entry',
      other: '$n entries',
      name: 'srvProviderRuleCount',
      desc: '',
      args: [count, n],
    );
  }

  /// `updated {ago}`
  String srvProviderUpdated(Object ago) {
    return Intl.message(
      'updated $ago',
      name: 'srvProviderUpdated',
      desc: '',
      args: [ago],
    );
  }

  /// `Update`
  String get srvProviderUpdate {
    return Intl.message(
      'Update',
      name: 'srvProviderUpdate',
      desc: '',
      args: [],
    );
  }

  /// `From file`
  String get srvProviderFromFile {
    return Intl.message(
      'From file',
      name: 'srvProviderFromFile',
      desc: '',
      args: [],
    );
  }

  /// `Update all`
  String get srvProvidersUpdateAll {
    return Intl.message(
      'Update all',
      name: 'srvProvidersUpdateAll',
      desc: '',
      args: [],
    );
  }

  /// `Providers come from the profile. Remaining traffic shows when a provider reports it.`
  String get srvProvidersHint {
    return Intl.message(
      'Providers come from the profile. Remaining traffic shows when a provider reports it.',
      name: 'srvProvidersHint',
      desc: '',
      args: [],
    );
  }

  /// `This profile has no providers`
  String get srvProvidersEmpty {
    return Intl.message(
      'This profile has no providers',
      name: 'srvProvidersEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Node subscriptions and rule lists show up here when the profile sets them.`
  String get srvProvidersEmptyText {
    return Intl.message(
      'Node subscriptions and rule lists show up here when the profile sets them.',
      name: 'srvProvidersEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `{used} of {total} · {left} left`
  String srvProviderQuota(Object used, Object total, Object left) {
    return Intl.message(
      '$used of $total · $left left',
      name: 'srvProviderQuota',
      desc: '',
      args: [used, total, left],
    );
  }

  /// `{name} updated`
  String srvProviderDone(Object name) {
    return Intl.message(
      '$name updated',
      name: 'srvProviderDone',
      desc: '',
      args: [name],
    );
  }

  /// `{name} loaded from file`
  String srvProviderLoaded(Object name) {
    return Intl.message(
      '$name loaded from file',
      name: 'srvProviderLoaded',
      desc: '',
      args: [name],
    );
  }

  /// `Providers updated`
  String get srvProvidersDone {
    return Intl.message(
      'Providers updated',
      name: 'srvProvidersDone',
      desc: '',
      args: [],
    );
  }

  /// `Nothing to update: these providers are built in or local files`
  String get srvProvidersNothing {
    return Intl.message(
      'Nothing to update: these providers are built in or local files',
      name: 'srvProvidersNothing',
      desc: '',
      args: [],
    );
  }

  /// `Some providers did not update`
  String get srvProvidersFailed {
    return Intl.message(
      'Some providers did not update',
      name: 'srvProvidersFailed',
      desc: '',
      args: [],
    );
  }

  /// `Tap a latency to test that node alone.`
  String get srvLatencyHint {
    return Intl.message(
      'Tap a latency to test that node alone.',
      name: 'srvLatencyHint',
      desc: '',
      args: [],
    );
  }

  /// `Show the selected node`
  String get srvShowSelected {
    return Intl.message(
      'Show the selected node',
      name: 'srvShowSelected',
      desc: '',
      args: [],
    );
  }

  /// `The provider is already updating`
  String get srvProviderBusy {
    return Intl.message(
      'The provider is already updating',
      name: 'srvProviderBusy',
      desc: '',
      args: [],
    );
  }

  /// `The profile changed, so the file was not loaded`
  String get srvProviderProfileChanged {
    return Intl.message(
      'The profile changed, so the file was not loaded',
      name: 'srvProviderProfileChanged',
      desc: '',
      args: [],
    );
  }

  /// `The file has no rules for this list`
  String get srvRuleFileEmpty {
    return Intl.message(
      'The file has no rules for this list',
      name: 'srvRuleFileEmpty',
      desc: '',
      args: [],
    );
  }

  /// `The core did not take the file; the previous one is back`
  String get srvRuleFileRefused {
    return Intl.message(
      'The core did not take the file; the previous one is back',
      name: 'srvRuleFileRefused',
      desc: '',
      args: [],
    );
  }

  /// `This is not a rule list in the provider’s format`
  String get srvRuleFileNotList {
    return Intl.message(
      'This is not a rule list in the provider’s format',
      name: 'srvRuleFileNotList',
      desc: '',
      args: [],
    );
  }

  /// `The core took {held} of {total} rules, so the file was not loaded and the previous one is back`
  String srvRuleFilePartial(Object held, Object total) {
    return Intl.message(
      'The core took $held of $total rules, so the file was not loaded and the previous one is back',
      name: 'srvRuleFilePartial',
      desc: '',
      args: [held, total],
    );
  }

  /// `The core did not confirm it took the new list, so the previous one is back`
  String get srvRuleFileUnconfirmed {
    return Intl.message(
      'The core did not confirm it took the new list, so the previous one is back',
      name: 'srvRuleFileUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Pin {name}`
  String srvPinNode(Object name) {
    return Intl.message(
      'Pin $name',
      name: 'srvPinNode',
      desc: '',
      args: [name],
    );
  }

  /// `Unpin {name}`
  String srvUnpinNode(Object name) {
    return Intl.message(
      'Unpin $name',
      name: 'srvUnpinNode',
      desc: '',
      args: [name],
    );
  }

  /// `There is no way to check the core would take this list, so the file was not loaded`
  String get srvRuleFileUnverifiable {
    return Intl.message(
      'There is no way to check the core would take this list, so the file was not loaded',
      name: 'srvRuleFileUnverifiable',
      desc: '',
      args: [],
    );
  }

  /// `The core did not confirm the load, so the file was not loaded`
  String get srvProviderNoAnswer {
    return Intl.message(
      'The core did not confirm the load, so the file was not loaded',
      name: 'srvProviderNoAnswer',
      desc: '',
      args: [],
    );
  }

  /// `The core did not confirm the update`
  String get srvProviderUpdateNoAnswer {
    return Intl.message(
      'The core did not confirm the update',
      name: 'srvProviderUpdateNoAnswer',
      desc: '',
      args: [],
    );
  }

  /// `built in, nothing to update`
  String get srvProviderInline {
    return Intl.message(
      'built in, nothing to update',
      name: 'srvProviderInline',
      desc: '',
      args: [],
    );
  }

  /// `local file, nothing to update`
  String get srvProviderLocal {
    return Intl.message(
      'local file, nothing to update',
      name: 'srvProviderLocal',
      desc: '',
      args: [],
    );
  }

  /// `Check`
  String get diagCheckTitle {
    return Intl.message('Check', name: 'diagCheckTitle', desc: '', args: []);
  }

  /// `Check`
  String get diagCheckRun {
    return Intl.message('Check', name: 'diagCheckRun', desc: '', args: []);
  }

  /// `VPN is off`
  String get diagVpnOff {
    return Intl.message('VPN is off', name: 'diagVpnOff', desc: '', args: []);
  }

  /// `checking…`
  String get diagChecking {
    return Intl.message('checking…', name: 'diagChecking', desc: '', args: []);
  }

  /// `not checked yet`
  String get diagNotChecked {
    return Intl.message(
      'not checked yet',
      name: 'diagNotChecked',
      desc: '',
      args: [],
    );
  }

  /// `Internet through VPN`
  String get diagInternet {
    return Intl.message(
      'Internet through VPN',
      name: 'diagInternet',
      desc: '',
      args: [],
    );
  }

  /// `External IP`
  String get diagExternalIp {
    return Intl.message(
      'External IP',
      name: 'diagExternalIp',
      desc: '',
      args: [],
    );
  }

  /// `DNS`
  String get diagDnsTitle {
    return Intl.message('DNS', name: 'diagDnsTitle', desc: '', args: []);
  }

  /// `responds`
  String get diagDnsOk {
    return Intl.message('responds', name: 'diagDnsOk', desc: '', args: []);
  }

  /// `no response`
  String get diagDnsFail {
    return Intl.message('no response', name: 'diagDnsFail', desc: '', args: []);
  }

  /// `no answer`
  String get diagNoAnswer {
    return Intl.message('no answer', name: 'diagNoAnswer', desc: '', args: []);
  }

  /// `blocked (REJECT)`
  String get diagBlocked {
    return Intl.message(
      'blocked (REJECT)',
      name: 'diagBlocked',
      desc: '',
      args: [],
    );
  }

  /// `IP quality`
  String get diagIpQuality {
    return Intl.message(
      'IP quality',
      name: 'diagIpQuality',
      desc: '',
      args: [],
    );
  }

  /// `open`
  String get diagIpQualityOpen {
    return Intl.message('open', name: 'diagIpQualityOpen', desc: '', args: []);
  }

  /// `History`
  String get diagHistory {
    return Intl.message('History', name: 'diagHistory', desc: '', args: []);
  }

  /// `Address or app`
  String get diagSearchConnections {
    return Intl.message(
      'Address or app',
      name: 'diagSearchConnections',
      desc: '',
      args: [],
    );
  }

  /// `Filter: app`
  String get diagFilterApp {
    return Intl.message(
      'Filter: app',
      name: 'diagFilterApp',
      desc: '',
      args: [],
    );
  }

  /// `Sort: {order}`
  String diagSortTooltip(Object order) {
    return Intl.message(
      'Sort: $order',
      name: 'diagSortTooltip',
      desc: '',
      args: [order],
    );
  }

  /// `By time`
  String get diagSortTime {
    return Intl.message('By time', name: 'diagSortTime', desc: '', args: []);
  }

  /// `By traffic`
  String get diagSortTraffic {
    return Intl.message(
      'By traffic',
      name: 'diagSortTraffic',
      desc: '',
      args: [],
    );
  }

  /// `By speed`
  String get diagSortSpeed {
    return Intl.message('By speed', name: 'diagSortSpeed', desc: '', args: []);
  }

  /// `{count, plural, =1{1 active} other{{count} active}}`
  String diagActiveCount(num count) {
    return Intl.plural(
      count,
      one: '1 active',
      other: '$count active',
      name: 'diagActiveCount',
      desc: '',
      args: [count],
    );
  }

  /// `Close all`
  String get diagCloseAll {
    return Intl.message('Close all', name: 'diagCloseAll', desc: '', args: []);
  }

  /// `No active connections`
  String get diagNoActiveTitle {
    return Intl.message(
      'No active connections',
      name: 'diagNoActiveTitle',
      desc: '',
      args: [],
    );
  }

  /// `VPN is off. Closed connections are kept in History.`
  String get diagNoActiveOffText {
    return Intl.message(
      'VPN is off. Closed connections are kept in History.',
      name: 'diagNoActiveOffText',
      desc: '',
      args: [],
    );
  }

  /// `Closed connections are kept in History.`
  String get diagNoActiveOnText {
    return Intl.message(
      'Closed connections are kept in History.',
      name: 'diagNoActiveOnText',
      desc: '',
      args: [],
    );
  }

  /// `Open history`
  String get diagOpenHistory {
    return Intl.message(
      'Open history',
      name: 'diagOpenHistory',
      desc: '',
      args: [],
    );
  }

  /// `Nothing found`
  String get diagNothingFound {
    return Intl.message(
      'Nothing found',
      name: 'diagNothingFound',
      desc: '',
      args: [],
    );
  }

  /// `{count} in history`
  String diagHistoryCount(Object count) {
    return Intl.message(
      '$count in history',
      name: 'diagHistoryCount',
      desc: '',
      args: [count],
    );
  }

  /// `History is empty`
  String get diagHistoryEmptyTitle {
    return Intl.message(
      'History is empty',
      name: 'diagHistoryEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Connections the core handles while it runs show up here.`
  String get diagHistoryEmptyText {
    return Intl.message(
      'Connections the core handles while it runs show up here.',
      name: 'diagHistoryEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get diagSearchDns {
    return Intl.message('Domain', name: 'diagSearchDns', desc: '', args: []);
  }

  /// `Clear the DNS log`
  String get diagDnsClear {
    return Intl.message(
      'Clear the DNS log',
      name: 'diagDnsClear',
      desc: '',
      args: [],
    );
  }

  /// `No DNS queries`
  String get diagDnsEmptyTitle {
    return Intl.message(
      'No DNS queries',
      name: 'diagDnsEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Queries show up once the core resolves names.`
  String get diagDnsEmptyText {
    return Intl.message(
      'Queries show up once the core resolves names.',
      name: 'diagDnsEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `no address ({rcode})`
  String diagDnsNoAddress(Object rcode) {
    return Intl.message(
      'no address ($rcode)',
      name: 'diagDnsNoAddress',
      desc: '',
      args: [rcode],
    );
  }

  /// `fake-ip`
  String get diagFakeIp {
    return Intl.message('fake-ip', name: 'diagFakeIp', desc: '', args: []);
  }

  /// `198.18.x.x are stand-in addresses of fake-ip mode; the server learns the real address.`
  String get diagFakeIpHint {
    return Intl.message(
      '198.18.x.x are stand-in addresses of fake-ip mode; the server learns the real address.',
      name: 'diagFakeIpHint',
      desc: '',
      args: [],
    );
  }

  /// `Logging is off`
  String get diagLogsOffTitle {
    return Intl.message(
      'Logging is off',
      name: 'diagLogsOffTitle',
      desc: '',
      args: [],
    );
  }

  /// `Turn it on to see what the core is doing. The level of detail and writing to a file are in Logging.`
  String get diagLogsOffText {
    return Intl.message(
      'Turn it on to see what the core is doing. The level of detail and writing to a file are in Logging.',
      name: 'diagLogsOffText',
      desc: '',
      args: [],
    );
  }

  /// `Turn on`
  String get diagLogsEnable {
    return Intl.message('Turn on', name: 'diagLogsEnable', desc: '', args: []);
  }

  /// `No log lines yet`
  String get diagLogsEmpty {
    return Intl.message(
      'No log lines yet',
      name: 'diagLogsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Text in the log`
  String get diagSearchLogs {
    return Intl.message(
      'Text in the log',
      name: 'diagSearchLogs',
      desc: '',
      args: [],
    );
  }

  /// `Level: {level}`
  String diagLogLevel(Object level) {
    return Intl.message(
      'Level: $level',
      name: 'diagLogLevel',
      desc: '',
      args: [level],
    );
  }

  /// `all levels`
  String get diagAllLevels {
    return Intl.message(
      'all levels',
      name: 'diagAllLevels',
      desc: '',
      args: [],
    );
  }

  /// `Auto-scroll`
  String get diagAutoScroll {
    return Intl.message(
      'Auto-scroll',
      name: 'diagAutoScroll',
      desc: '',
      args: [],
    );
  }

  /// `Export debug.log`
  String get diagExportDebugLog {
    return Intl.message(
      'Export debug.log',
      name: 'diagExportDebugLog',
      desc: '',
      args: [],
    );
  }

  /// `There is no debug.log: writing to a file is off in Logging.`
  String get diagExportMissing {
    return Intl.message(
      'There is no debug.log: writing to a file is off in Logging.',
      name: 'diagExportMissing',
      desc: '',
      args: [],
    );
  }

  /// `Restart core`
  String get diagRestartCore {
    return Intl.message(
      'Restart core',
      name: 'diagRestartCore',
      desc: '',
      args: [],
    );
  }

  /// `Connections drop, Flint connects again`
  String get diagRestartCoreSub {
    return Intl.message(
      'Connections drop, Flint connects again',
      name: 'diagRestartCoreSub',
      desc: '',
      args: [],
    );
  }

  /// `CPU, wake lock, traffic`
  String get diagResourcesSub {
    return Intl.message(
      'CPU, wake lock, traffic',
      name: 'diagResourcesSub',
      desc: '',
      args: [],
    );
  }

  /// `Memory {memory} · Local IP {ip}`
  String diagMemoryAndIp(Object memory, Object ip) {
    return Intl.message(
      'Memory $memory · Local IP $ip',
      name: 'diagMemoryAndIp',
      desc: '',
      args: [memory, ip],
    );
  }

  /// `Restart the core?`
  String get diagRestartTitle {
    return Intl.message(
      'Restart the core?',
      name: 'diagRestartTitle',
      desc: '',
      args: [],
    );
  }

  /// `Connections drop, Flint connects again.`
  String get diagRestartText {
    return Intl.message(
      'Connections drop, Flint connects again.',
      name: 'diagRestartText',
      desc: '',
      args: [],
    );
  }

  /// `Restart`
  String get diagRestartConfirm {
    return Intl.message(
      'Restart',
      name: 'diagRestartConfirm',
      desc: '',
      args: [],
    );
  }

  /// `started today at {time}`
  String diagStartedToday(Object time) {
    return Intl.message(
      'started today at $time',
      name: 'diagStartedToday',
      desc: '',
      args: [time],
    );
  }

  /// `started {date}`
  String diagStartedOn(Object date) {
    return Intl.message(
      'started $date',
      name: 'diagStartedOn',
      desc: '',
      args: [date],
    );
  }

  /// `Goes`
  String get diagRoute {
    return Intl.message('Goes', name: 'diagRoute', desc: '', args: []);
  }

  /// `Rule`
  String get diagRule {
    return Intl.message('Rule', name: 'diagRule', desc: '', args: []);
  }

  /// `Chain`
  String get diagChain {
    return Intl.message('Chain', name: 'diagChain', desc: '', args: []);
  }

  /// `App`
  String get diagApp {
    return Intl.message('App', name: 'diagApp', desc: '', args: []);
  }

  /// `unknown`
  String get diagAppUnknown {
    return Intl.message('unknown', name: 'diagAppUnknown', desc: '', args: []);
  }

  /// `Traffic`
  String get diagTraffic {
    return Intl.message('Traffic', name: 'diagTraffic', desc: '', args: []);
  }

  /// `DNS mode`
  String get diagDnsMode {
    return Intl.message('DNS mode', name: 'diagDnsMode', desc: '', args: []);
  }

  /// `This address`
  String get diagThisAddress {
    return Intl.message(
      'This address',
      name: 'diagThisAddress',
      desc: '',
      args: [],
    );
  }

  /// `Rule for {address}`
  String diagRuleFor(Object address) {
    return Intl.message(
      'Rule for $address',
      name: 'diagRuleFor',
      desc: '',
      args: [address],
    );
  }

  /// `Adds the rule “{rule}” to {profile} and applies it at once. You can undo it.`
  String diagAddRuleHint(Object rule, Object profile) {
    return Intl.message(
      'Adds the rule “$rule” to $profile and applies it at once. You can undo it.',
      name: 'diagAddRuleHint',
      desc: '',
      args: [rule, profile],
    );
  }

  /// `No active profile to add a rule to.`
  String get diagNoProfile {
    return Intl.message(
      'No active profile to add a rule to.',
      name: 'diagNoProfile',
      desc: '',
      args: [],
    );
  }

  /// `Rule added: {rule}`
  String diagRuleAdded(Object rule) {
    return Intl.message(
      'Rule added: $rule',
      name: 'diagRuleAdded',
      desc: '',
      args: [rule],
    );
  }

  /// `The core did not accept the rule: {error}`
  String diagRuleFailed(Object error) {
    return Intl.message(
      'The core did not accept the rule: $error',
      name: 'diagRuleFailed',
      desc: '',
      args: [error],
    );
  }

  /// `App route`
  String get diagAppRoute {
    return Intl.message('App route', name: 'diagAppRoute', desc: '', args: []);
  }

  /// `App unknown: process lookup is on only when rules need it`
  String get diagAppUnknownStrict {
    return Intl.message(
      'App unknown: process lookup is on only when rules need it',
      name: 'diagAppUnknownStrict',
      desc: '',
      args: [],
    );
  }

  /// `App unknown: process lookup is off`
  String get diagAppUnknownOff {
    return Intl.message(
      'App unknown: process lookup is off',
      name: 'diagAppUnknownOff',
      desc: '',
      args: [],
    );
  }

  /// `App unknown: the core found no process`
  String get diagAppUnknownAlways {
    return Intl.message(
      'App unknown: the core found no process',
      name: 'diagAppUnknownAlways',
      desc: '',
      args: [],
    );
  }

  /// `Close connection`
  String get diagCloseConnection {
    return Intl.message(
      'Close connection',
      name: 'diagCloseConnection',
      desc: '',
      args: [],
    );
  }

  /// `Connection closed`
  String get diagConnectionClosed {
    return Intl.message(
      'Connection closed',
      name: 'diagConnectionClosed',
      desc: '',
      args: [],
    );
  }

  /// `{hours} h {minutes} min`
  String diagDurationHours(Object hours, Object minutes) {
    return Intl.message(
      '$hours h $minutes min',
      name: 'diagDurationHours',
      desc: '',
      args: [hours, minutes],
    );
  }

  /// `{minutes} min {seconds} s`
  String diagDurationMinutes(Object minutes, Object seconds) {
    return Intl.message(
      '$minutes min $seconds s',
      name: 'diagDurationMinutes',
      desc: '',
      args: [minutes, seconds],
    );
  }

  /// `{seconds} s`
  String diagDurationSeconds(Object seconds) {
    return Intl.message(
      '$seconds s',
      name: 'diagDurationSeconds',
      desc: '',
      args: [seconds],
    );
  }

  /// `Why the VPN barely shows in battery use`
  String get diagBatteryTitle {
    return Intl.message(
      'Why the VPN barely shows in battery use',
      name: 'diagBatteryTitle',
      desc: '',
      args: [],
    );
  }

  /// `The system bills tunnelled traffic to the app it came from, and Flint releases its wake lock 20 s after the screen goes off. The numbers here come from the system's own counters.`
  String get diagBatteryText {
    return Intl.message(
      'The system bills tunnelled traffic to the app it came from, and Flint releases its wake lock 20 s after the screen goes off. The numbers here come from the system\'s own counters.',
      name: 'diagBatteryText',
      desc: '',
      args: [],
    );
  }

  /// `Could not undo: {error}`
  String diagUndoFailed(Object error) {
    return Intl.message(
      'Could not undo: $error',
      name: 'diagUndoFailed',
      desc: '',
      args: [error],
    );
  }

  /// `Export the lines shown`
  String get diagExportShown {
    return Intl.message(
      'Export the lines shown',
      name: 'diagExportShown',
      desc: '',
      args: [],
    );
  }

  /// `It would not take effect: “{rule}” comes first. Change or remove that rule in the profile or in Override.`
  String diagRuleShadowed(Object rule) {
    return Intl.message(
      'It would not take effect: “$rule” comes first. Change or remove that rule in the profile or in Override.',
      name: 'diagRuleShadowed',
      desc: '',
      args: [rule],
    );
  }

  /// `This is the address of a VPN server: such a rule would cut the connection.`
  String get diagServerAddress {
    return Intl.message(
      'This is the address of a VPN server: such a rule would cut the connection.',
      name: 'diagServerAddress',
      desc: '',
      args: [],
    );
  }

  /// `In “All through proxy” mode the profile's rules do not apply. Add a rule for this address in “By rules” mode.`
  String get diagModeGlobal {
    return Intl.message(
      'In “All through proxy” mode the profile\'s rules do not apply. Add a rule for this address in “By rules” mode.',
      name: 'diagModeGlobal',
      desc: '',
      args: [],
    );
  }

  /// `In “No proxy” mode the profile's rules do not apply. Add a rule for this address in “By rules” mode.`
  String get diagModeDirect {
    return Intl.message(
      'In “No proxy” mode the profile\'s rules do not apply. Add a rule for this address in “By rules” mode.',
      name: 'diagModeDirect',
      desc: '',
      args: [],
    );
  }

  /// `Rule saved, but “{rule}” comes first and may catch this address.`
  String diagRuleMaybe(Object rule) {
    return Intl.message(
      'Rule saved, but “$rule” comes first and may catch this address.',
      name: 'diagRuleMaybe',
      desc: '',
      args: [rule],
    );
  }

  /// `Internet without proxy`
  String get diagInternetDirect {
    return Intl.message(
      'Internet without proxy',
      name: 'diagInternetDirect',
      desc: '',
      args: [],
    );
  }

  /// `To new entries`
  String get diagToNewest {
    return Intl.message(
      'To new entries',
      name: 'diagToNewest',
      desc: '',
      args: [],
    );
  }

  /// `Internet, route unknown`
  String get diagInternetUnknown {
    return Intl.message(
      'Internet, route unknown',
      name: 'diagInternetUnknown',
      desc: '',
      args: [],
    );
  }

  /// `The rule did not reach the core's config: the profile's override script leaves it out.`
  String get diagRuleMissing {
    return Intl.message(
      'The rule did not reach the core\'s config: the profile\'s override script leaves it out.',
      name: 'diagRuleMissing',
      desc: '',
      args: [],
    );
  }

  /// `Adds the rule “{rule}” to the Override of {profile}, so it survives subscription updates, and applies it at once. You can undo it.`
  String diagAddRuleHintOverride(Object rule, Object profile) {
    return Intl.message(
      'Adds the rule “$rule” to the Override of $profile, so it survives subscription updates, and applies it at once. You can undo it.',
      name: 'diagAddRuleHintOverride',
      desc: '',
      args: [rule, profile],
    );
  }

  /// `Adds the rule “{rule}” to the file of {profile} and applies it at once. Its override script builds the config, so the rule lasts until the next subscription update. You can undo it.`
  String diagAddRuleHintUntilUpdate(Object rule, Object profile) {
    return Intl.message(
      'Adds the rule “$rule” to the file of $profile and applies it at once. Its override script builds the config, so the rule lasts until the next subscription update. You can undo it.',
      name: 'diagAddRuleHintUntilUpdate',
      desc: '',
      args: [rule, profile],
    );
  }

  /// `Rule added until the next subscription update: {rule}`
  String diagRuleAddedUntilUpdate(Object rule) {
    return Intl.message(
      'Rule added until the next subscription update: $rule',
      name: 'diagRuleAddedUntilUpdate',
      desc: '',
      args: [rule],
    );
  }

  /// `Flint`
  String get homeAppTitle {
    return Intl.message('Flint', name: 'homeAppTitle', desc: '', args: []);
  }

  /// `Diagnostics`
  String get homeDiagnostics {
    return Intl.message(
      'Diagnostics',
      name: 'homeDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `Disconnected`
  String get homeOff {
    return Intl.message('Disconnected', name: 'homeOff', desc: '', args: []);
  }

  /// `Tap to connect`
  String get homeTapToConnect {
    return Intl.message(
      'Tap to connect',
      name: 'homeTapToConnect',
      desc: '',
      args: [],
    );
  }

  /// `Tap to turn it on until the network changes`
  String get homeTapManual {
    return Intl.message(
      'Tap to turn it on until the network changes',
      name: 'homeTapManual',
      desc: '',
      args: [],
    );
  }

  /// `Turn on by hand until the network changes`
  String get homeConnectManual {
    return Intl.message(
      'Turn on by hand until the network changes',
      name: 'homeConnectManual',
      desc: '',
      args: [],
    );
  }

  /// `Connecting…`
  String get homeConnecting {
    return Intl.message(
      'Connecting…',
      name: 'homeConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Cancel connecting`
  String get homeCancelConnect {
    return Intl.message(
      'Cancel connecting',
      name: 'homeCancelConnect',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get homeCancelCheck {
    return Intl.message('Cancel', name: 'homeCancelCheck', desc: '', args: []);
  }

  /// `Connected`
  String get homeConnected {
    return Intl.message('Connected', name: 'homeConnected', desc: '', args: []);
  }

  /// `Checking the internet…`
  String get homeCheckingInternet {
    return Intl.message(
      'Checking the internet…',
      name: 'homeCheckingInternet',
      desc: '',
      args: [],
    );
  }

  /// `Verified through VPN`
  String get homeVerified {
    return Intl.message(
      'Verified through VPN',
      name: 'homeVerified',
      desc: '',
      args: [],
    );
  }

  /// `The answer came around the VPN`
  String get homeAnsweredAround {
    return Intl.message(
      'The answer came around the VPN',
      name: 'homeAnsweredAround',
      desc: '',
      args: [],
    );
  }

  /// `The route is not confirmed`
  String get homeRouteUnconfirmed {
    return Intl.message(
      'The route is not confirmed',
      name: 'homeRouteUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Profile rules block the check`
  String get homeCheckByRules {
    return Intl.message(
      'Profile rules block the check',
      name: 'homeCheckByRules',
      desc: '',
      args: [],
    );
  }

  /// `Profile rules send the check direct`
  String get homeCheckDirectByRules {
    return Intl.message(
      'Profile rules send the check direct',
      name: 'homeCheckDirectByRules',
      desc: '',
      args: [],
    );
  }

  /// `The tunnel passes no traffic`
  String get homeTunnelBroken {
    return Intl.message(
      'The tunnel passes no traffic',
      name: 'homeTunnelBroken',
      desc: '',
      args: [],
    );
  }

  /// `No internet`
  String get homeNoInternet {
    return Intl.message(
      'No internet',
      name: 'homeNoInternet',
      desc: '',
      args: [],
    );
  }

  /// `Tunnel on · {time}`
  String homeTunnelOnFor(Object time) {
    return Intl.message(
      'Tunnel on · $time',
      name: 'homeTunnelOnFor',
      desc: '',
      args: [time],
    );
  }

  /// `Port {port} is working`
  String homePortWorks(Object port) {
    return Intl.message(
      'Port $port is working',
      name: 'homePortWorks',
      desc: '',
      args: [port],
    );
  }

  /// `Stop the proxy port`
  String get homeStopPort {
    return Intl.message(
      'Stop the proxy port',
      name: 'homeStopPort',
      desc: '',
      args: [],
    );
  }

  /// `VPN off · “Port only” mode`
  String get homePortOnlyLink {
    return Intl.message(
      'VPN off · “Port only” mode',
      name: 'homePortOnlyLink',
      desc: '',
      args: [],
    );
  }

  /// `As the profile says`
  String get homeModeRuleHint {
    return Intl.message(
      'As the profile says',
      name: 'homeModeRuleHint',
      desc: '',
      args: [],
    );
  }

  /// `Through the chosen node`
  String get homeModeGlobalHint {
    return Intl.message(
      'Through the chosen node',
      name: 'homeModeGlobalHint',
      desc: '',
      args: [],
    );
  }

  /// `Direct; the tunnel stays up`
  String get homeModeDirectHint {
    return Intl.message(
      'Direct; the tunnel stays up',
      name: 'homeModeDirectHint',
      desc: '',
      args: [],
    );
  }

  /// `Turned off by a network rule: `
  String get homeRuleOff {
    return Intl.message(
      'Turned off by a network rule: ',
      name: 'homeRuleOff',
      desc: '',
      args: [],
    );
  }

  /// `Manual until the network changes`
  String get homeManualTitle {
    return Intl.message(
      'Manual until the network changes',
      name: 'homeManualTitle',
      desc: '',
      args: [],
    );
  }

  /// `VPN on against the rule for `
  String get homeManualVpnOn {
    return Intl.message(
      'VPN on against the rule for ',
      name: 'homeManualVpnOn',
      desc: '',
      args: [],
    );
  }

  /// `VPN off against the rule for `
  String get homeManualVpnOff {
    return Intl.message(
      'VPN off against the rule for ',
      name: 'homeManualVpnOff',
      desc: '',
      args: [],
    );
  }

  /// `Profile picked by hand for `
  String get homeManualProfile {
    return Intl.message(
      'Profile picked by hand for ',
      name: 'homeManualProfile',
      desc: '',
      args: [],
    );
  }

  /// `Resume automation`
  String get homeResumeAutomation {
    return Intl.message(
      'Resume automation',
      name: 'homeResumeAutomation',
      desc: '',
      args: [],
    );
  }

  /// `Wi‑Fi {name}`
  String homeNetworkWifi(Object name) {
    return Intl.message(
      'Wi‑Fi $name',
      name: 'homeNetworkWifi',
      desc: '',
      args: [name],
    );
  }

  /// `Wi‑Fi`
  String get homeNetworkWifiUnnamed {
    return Intl.message(
      'Wi‑Fi',
      name: 'homeNetworkWifiUnnamed',
      desc: '',
      args: [],
    );
  }

  /// `mobile data`
  String get homeNetworkCellular {
    return Intl.message(
      'mobile data',
      name: 'homeNetworkCellular',
      desc: '',
      args: [],
    );
  }

  /// `Ethernet`
  String get homeNetworkEthernet {
    return Intl.message(
      'Ethernet',
      name: 'homeNetworkEthernet',
      desc: '',
      args: [],
    );
  }

  /// `no network`
  String get homeNetworkNone {
    return Intl.message(
      'no network',
      name: 'homeNetworkNone',
      desc: '',
      args: [],
    );
  }

  /// `The internet doesn't work through the VPN`
  String get homeCheckFailedTitle {
    return Intl.message(
      'The internet doesn\'t work through the VPN',
      name: 'homeCheckFailedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Server {name} didn't answer.`
  String homeCheckFailedText(Object name) {
    return Intl.message(
      'Server $name didn\'t answer.',
      name: 'homeCheckFailedText',
      desc: '',
      args: [name],
    );
  }

  /// `Retry`
  String get homeRetry {
    return Intl.message('Retry', name: 'homeRetry', desc: '', args: []);
  }

  /// `The core didn't start`
  String get homeCoreFailedTitle {
    return Intl.message(
      'The core didn\'t start',
      name: 'homeCoreFailedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Running core {version} (downloaded).`
  String homeCoreDownloaded(Object version) {
    return Intl.message(
      'Running core $version (downloaded).',
      name: 'homeCoreDownloaded',
      desc: '',
      args: [version],
    );
  }

  /// `Restart`
  String get homeCoreRestart {
    return Intl.message('Restart', name: 'homeCoreRestart', desc: '', args: []);
  }

  /// `Back to built-in`
  String get homeCoreResetBundled {
    return Intl.message(
      'Back to built-in',
      name: 'homeCoreResetBundled',
      desc: '',
      args: [],
    );
  }

  /// `Core`
  String get homeCoreOpen {
    return Intl.message('Core', name: 'homeCoreOpen', desc: '', args: []);
  }

  /// `Server`
  String get homeServer {
    return Intl.message('Server', name: 'homeServer', desc: '', args: []);
  }

  /// `Route`
  String get homeRouteSection {
    return Intl.message('Route', name: 'homeRouteSection', desc: '', args: []);
  }

  /// `Group {name}`
  String homeGroupSection(Object name) {
    return Intl.message(
      'Group $name',
      name: 'homeGroupSection',
      desc: '',
      args: [name],
    );
  }

  /// `All servers`
  String get homeAllServers {
    return Intl.message(
      'All servers',
      name: 'homeAllServers',
      desc: '',
      args: [],
    );
  }

  /// `Groups show up once the profile loads`
  String get homeNoGroups {
    return Intl.message(
      'Groups show up once the profile loads',
      name: 'homeNoGroups',
      desc: '',
      args: [],
    );
  }

  /// `updated {when}`
  String homeUpdatedAgo(Object when) {
    return Intl.message(
      'updated $when',
      name: 'homeUpdatedAgo',
      desc: '',
      args: [when],
    );
  }

  /// `Updated {when}`
  String homeUpdatedAgoTitle(Object when) {
    return Intl.message(
      'Updated $when',
      name: 'homeUpdatedAgoTitle',
      desc: '',
      args: [when],
    );
  }

  /// `applying…`
  String get homeApplying {
    return Intl.message('applying…', name: 'homeApplying', desc: '', args: []);
  }

  /// `adding a profile…`
  String get homeAdding {
    return Intl.message(
      'adding a profile…',
      name: 'homeAdding',
      desc: '',
      args: [],
    );
  }

  /// `Profiles`
  String get homeProfiles {
    return Intl.message('Profiles', name: 'homeProfiles', desc: '', args: []);
  }

  /// `Update all`
  String get homeUpdateAll {
    return Intl.message(
      'Update all',
      name: 'homeUpdateAll',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{{count} group} other{{count} groups}}`
  String homeGroups(num count) {
    return Intl.plural(
      count,
      one: '$count group',
      other: '$count groups',
      name: 'homeGroups',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{{count} node} other{{count} nodes}}`
  String homeNodes(num count) {
    return Intl.plural(
      count,
      one: '$count node',
      other: '$count nodes',
      name: 'homeNodes',
      desc: '',
      args: [count],
    );
  }

  /// `Not updated: {reason}`
  String homeUpdateFailed(Object reason) {
    return Intl.message(
      'Not updated: $reason',
      name: 'homeUpdateFailed',
      desc: '',
      args: [reason],
    );
  }

  /// `Active`
  String get homeActive {
    return Intl.message('Active', name: 'homeActive', desc: '', args: []);
  }

  /// `Actions for {name}`
  String homeProfileActions(Object name) {
    return Intl.message(
      'Actions for $name',
      name: 'homeProfileActions',
      desc: '',
      args: [name],
    );
  }

  /// `Drag`
  String get homeDrag {
    return Intl.message('Drag', name: 'homeDrag', desc: '', args: []);
  }

  /// `Add profile`
  String get homeAddProfile {
    return Intl.message(
      'Add profile',
      name: 'homeAddProfile',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get homeEdit {
    return Intl.message('Edit', name: 'homeEdit', desc: '', args: []);
  }

  /// `Update`
  String get homeUpdate {
    return Intl.message('Update', name: 'homeUpdate', desc: '', args: []);
  }

  /// `Copy link`
  String get homeCopyLink {
    return Intl.message('Copy link', name: 'homeCopyLink', desc: '', args: []);
  }

  /// `YAML`
  String get homeYaml {
    return Intl.message('YAML', name: 'homeYaml', desc: '', args: []);
  }

  /// `Export`
  String get homeExport {
    return Intl.message('Export', name: 'homeExport', desc: '', args: []);
  }

  /// `Delete`
  String get homeDelete {
    return Intl.message('Delete', name: 'homeDelete', desc: '', args: []);
  }

  /// `Delete {name}?`
  String homeDeleteTitle(Object name) {
    return Intl.message(
      'Delete $name?',
      name: 'homeDeleteTitle',
      desc: '',
      args: [name],
    );
  }

  /// `The profile and its file are deleted for good.`
  String get homeDeleteText {
    return Intl.message(
      'The profile and its file are deleted for good.',
      name: 'homeDeleteText',
      desc: '',
      args: [],
    );
  }

  /// `This is the active profile. {next} becomes active.`
  String homeDeleteActiveText(Object next) {
    return Intl.message(
      'This is the active profile. $next becomes active.',
      name: 'homeDeleteActiveText',
      desc: '',
      args: [next],
    );
  }

  /// `This is the last profile: the VPN turns off.`
  String get homeDeleteLastText {
    return Intl.message(
      'This is the last profile: the VPN turns off.',
      name: 'homeDeleteLastText',
      desc: '',
      args: [],
    );
  }

  /// `Link copied`
  String get homeLinkCopied {
    return Intl.message(
      'Link copied',
      name: 'homeLinkCopied',
      desc: '',
      args: [],
    );
  }

  /// `Profile saved`
  String get homeExported {
    return Intl.message(
      'Profile saved',
      name: 'homeExported',
      desc: '',
      args: [],
    );
  }

  /// `Paste from clipboard`
  String get homePasteClipboard {
    return Intl.message(
      'Paste from clipboard',
      name: 'homePasteClipboard',
      desc: '',
      args: [],
    );
  }

  /// `QR code`
  String get homeQr {
    return Intl.message('QR code', name: 'homeQr', desc: '', args: []);
  }

  /// `Scan with the camera`
  String get homeQrHint {
    return Intl.message(
      'Scan with the camera',
      name: 'homeQrHint',
      desc: '',
      args: [],
    );
  }

  /// `File`
  String get homeFile {
    return Intl.message('File', name: 'homeFile', desc: '', args: []);
  }

  /// `A YAML profile from the phone`
  String get homeFileHint {
    return Intl.message(
      'A YAML profile from the phone',
      name: 'homeFileHint',
      desc: '',
      args: [],
    );
  }

  /// `Link`
  String get homeLink {
    return Intl.message('Link', name: 'homeLink', desc: '', args: []);
  }

  /// `Type a subscription address`
  String get homeLinkHint {
    return Intl.message(
      'Type a subscription address',
      name: 'homeLinkHint',
      desc: '',
      args: [],
    );
  }

  /// `Empty profile`
  String get homeEmptyProfile {
    return Intl.message(
      'Empty profile',
      name: 'homeEmptyProfile',
      desc: '',
      args: [],
    );
  }

  /// `Build nodes and rules yourself`
  String get homeEmptyProfileHint {
    return Intl.message(
      'Build nodes and rules yourself',
      name: 'homeEmptyProfileHint',
      desc: '',
      args: [],
    );
  }

  /// `New profile`
  String get homeEmptyProfileName {
    return Intl.message(
      'New profile',
      name: 'homeEmptyProfileName',
      desc: '',
      args: [],
    );
  }

  /// `The clipboard is read only while this window is open.`
  String get homeClipboardNote {
    return Intl.message(
      'The clipboard is read only while this window is open.',
      name: 'homeClipboardNote',
      desc: '',
      args: [],
    );
  }

  /// `Profile text`
  String get homeClipboardText {
    return Intl.message(
      'Profile text',
      name: 'homeClipboardText',
      desc: '',
      args: [],
    );
  }

  /// `Link or subscription address`
  String get homeLinkField {
    return Intl.message(
      'Link or subscription address',
      name: 'homeLinkField',
      desc: '',
      args: [],
    );
  }

  /// `vless://, https://…`
  String get homeLinkFieldHint {
    return Intl.message(
      'vless://, https://…',
      name: 'homeLinkFieldHint',
      desc: '',
      args: [],
    );
  }

  /// `Add by link`
  String get homeAddByLink {
    return Intl.message(
      'Add by link',
      name: 'homeAddByLink',
      desc: '',
      args: [],
    );
  }

  /// `Add`
  String get homeAdd {
    return Intl.message('Add', name: 'homeAdd', desc: '', args: []);
  }

  /// `Flint found no link or profile here`
  String get homeLinkInvalid {
    return Intl.message(
      'Flint found no link or profile here',
      name: 'homeLinkInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Add a profile`
  String get homeOnboardTitle {
    return Intl.message(
      'Add a profile',
      name: 'homeOnboardTitle',
      desc: '',
      args: [],
    );
  }

  /// `A subscription or server link. Flint works out the format.`
  String get homeOnboardText {
    return Intl.message(
      'A subscription or server link. Flint works out the format.',
      name: 'homeOnboardText',
      desc: '',
      args: [],
    );
  }

  /// `There is a link on the clipboard`
  String get homeClipboardHasLink {
    return Intl.message(
      'There is a link on the clipboard',
      name: 'homeClipboardHasLink',
      desc: '',
      args: [],
    );
  }

  /// `Paste and connect`
  String get homePasteAndConnect {
    return Intl.message(
      'Paste and connect',
      name: 'homePasteAndConnect',
      desc: '',
      args: [],
    );
  }

  /// `Or another way`
  String get homeOtherWays {
    return Intl.message(
      'Or another way',
      name: 'homeOtherWays',
      desc: '',
      args: [],
    );
  }

  /// `Checking…`
  String get homeCheckingFirst {
    return Intl.message(
      'Checking…',
      name: 'homeCheckingFirst',
      desc: '',
      args: [],
    );
  }

  /// `First connection to {name}`
  String homeFirstConnect(Object name) {
    return Intl.message(
      'First connection to $name',
      name: 'homeFirstConnect',
      desc: '',
      args: [name],
    );
  }

  /// `Link recognised`
  String get homeStepLink {
    return Intl.message(
      'Link recognised',
      name: 'homeStepLink',
      desc: '',
      args: [],
    );
  }

  /// `not recognised`
  String get homeStepLinkFailed {
    return Intl.message(
      'not recognised',
      name: 'homeStepLinkFailed',
      desc: '',
      args: [],
    );
  }

  /// `Link`
  String get homeStepLinkTitle {
    return Intl.message('Link', name: 'homeStepLinkTitle', desc: '', args: []);
  }

  /// `Subscription`
  String get homeStepSubscriptionTitle {
    return Intl.message(
      'Subscription',
      name: 'homeStepSubscriptionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get homeStepProfileTitle {
    return Intl.message(
      'Profile',
      name: 'homeStepProfileTitle',
      desc: '',
      args: [],
    );
  }

  /// `Android permission`
  String get homeStepPermission {
    return Intl.message(
      'Android permission',
      name: 'homeStepPermission',
      desc: '',
      args: [],
    );
  }

  /// `granted`
  String get homeStepGranted {
    return Intl.message('granted', name: 'homeStepGranted', desc: '', args: []);
  }

  /// `not granted`
  String get homeStepNotGranted {
    return Intl.message(
      'not granted',
      name: 'homeStepNotGranted',
      desc: '',
      args: [],
    );
  }

  /// `Tunnel`
  String get homeStepTunnel {
    return Intl.message('Tunnel', name: 'homeStepTunnel', desc: '', args: []);
  }

  /// `up`
  String get homeStepTunnelUp {
    return Intl.message('up', name: 'homeStepTunnelUp', desc: '', args: []);
  }

  /// `Internet through VPN`
  String get homeStepInternet {
    return Intl.message(
      'Internet through VPN',
      name: 'homeStepInternet',
      desc: '',
      args: [],
    );
  }

  /// `no answer`
  String get homeStepNoAnswer {
    return Intl.message(
      'no answer',
      name: 'homeStepNoAnswer',
      desc: '',
      args: [],
    );
  }

  /// `around the VPN`
  String get homeStepAround {
    return Intl.message(
      'around the VPN',
      name: 'homeStepAround',
      desc: '',
      args: [],
    );
  }

  /// `passes no traffic`
  String get homeStepTunnelBroken {
    return Intl.message(
      'passes no traffic',
      name: 'homeStepTunnelBroken',
      desc: '',
      args: [],
    );
  }

  /// `The link isn't recognised`
  String get homeErrLinkTitle {
    return Intl.message(
      'The link isn\'t recognised',
      name: 'homeErrLinkTitle',
      desc: '',
      args: [],
    );
  }

  /// `Android didn't allow the VPN`
  String get homeErrPermTitle {
    return Intl.message(
      'Android didn\'t allow the VPN',
      name: 'homeErrPermTitle',
      desc: '',
      args: [],
    );
  }

  /// `The profile is saved. Allow Flint to create a VPN connection.`
  String get homeErrPermText {
    return Intl.message(
      'The profile is saved. Allow Flint to create a VPN connection.',
      name: 'homeErrPermText',
      desc: '',
      args: [],
    );
  }

  /// `The server isn't answering`
  String get homeErrCheckTitle {
    return Intl.message(
      'The server isn\'t answering',
      name: 'homeErrCheckTitle',
      desc: '',
      args: [],
    );
  }

  /// `The tunnel came up, but {name} didn't answer. The profile is saved; you can retry later.`
  String homeErrCheckText(Object name) {
    return Intl.message(
      'The tunnel came up, but $name didn\'t answer. The profile is saved; you can retry later.',
      name: 'homeErrCheckText',
      desc: '',
      args: [name],
    );
  }

  /// `The core reaches {name}, but the phone's traffic does not pass through the tunnel.`
  String homeErrTunnelText(Object name) {
    return Intl.message(
      'The core reaches $name, but the phone\'s traffic does not pass through the tunnel.',
      name: 'homeErrTunnelText',
      desc: '',
      args: [name],
    );
  }

  /// `The page loaded, but not through the VPN: check the tunnel's routes.`
  String get homeErrAroundText {
    return Intl.message(
      'The page loaded, but not through the VPN: check the tunnel\'s routes.',
      name: 'homeErrAroundText',
      desc: '',
      args: [],
    );
  }

  /// `Port {port} is taken by another program`
  String homePortTaken(Object port) {
    return Intl.message(
      'Port $port is taken by another program',
      name: 'homePortTaken',
      desc: '',
      args: [port],
    );
  }

  /// `Change the port`
  String get homeChangePort {
    return Intl.message(
      'Change the port',
      name: 'homeChangePort',
      desc: '',
      args: [],
    );
  }

  /// `Choose another port in the work mode, or close the program that holds it.`
  String get homePortTakenText {
    return Intl.message(
      'Choose another port in the work mode, or close the program that holds it.',
      name: 'homePortTakenText',
      desc: '',
      args: [],
    );
  }

  /// `Allow`
  String get homeAllow {
    return Intl.message('Allow', name: 'homeAllow', desc: '', args: []);
  }

  /// `Later`
  String get homeLater {
    return Intl.message('Later', name: 'homeLater', desc: '', args: []);
  }

  /// `{used} of {total}`
  String homeQuota(Object used, Object total) {
    return Intl.message(
      '$used of $total',
      name: 'homeQuota',
      desc: '',
      args: [used, total],
    );
  }

  /// `until {date}`
  String homeQuotaUntil(Object date) {
    return Intl.message(
      'until $date',
      name: 'homeQuotaUntil',
      desc: '',
      args: [date],
    );
  }

  /// `The core didn't accept the profile: {reason} · {kept} stays`
  String homeProfileRefused(Object reason, Object kept) {
    return Intl.message(
      'The core didn\'t accept the profile: $reason · $kept stays',
      name: 'homeProfileRefused',
      desc: '',
      args: [reason, kept],
    );
  }

  /// `Applying…`
  String get homeApplyingTitle {
    return Intl.message(
      'Applying…',
      name: 'homeApplyingTitle',
      desc: '',
      args: [],
    );
  }

  /// `The profile didn't apply in time`
  String get homeApplyTimeout {
    return Intl.message(
      'The profile didn\'t apply in time',
      name: 'homeApplyTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Move up`
  String get homeMoveUp {
    return Intl.message('Move up', name: 'homeMoveUp', desc: '', args: []);
  }

  /// `Move down`
  String get homeMoveDown {
    return Intl.message('Move down', name: 'homeMoveDown', desc: '', args: []);
  }

  /// `Waiting for Android's permission`
  String get homeWaitingConsent {
    return Intl.message(
      'Waiting for Android\'s permission',
      name: 'homeWaitingConsent',
      desc: '',
      args: [],
    );
  }

  /// `Confirm the VPN connection in the Android window`
  String get homeWaitingConsentHint {
    return Intl.message(
      'Confirm the VPN connection in the Android window',
      name: 'homeWaitingConsentHint',
      desc: '',
      args: [],
    );
  }

  /// `Restoring…`
  String get homeRestoring {
    return Intl.message(
      'Restoring…',
      name: 'homeRestoring',
      desc: '',
      args: [],
    );
  }

  /// `The tunnel dropped; bringing it back`
  String get homeRestoringHint {
    return Intl.message(
      'The tunnel dropped; bringing it back',
      name: 'homeRestoringHint',
      desc: '',
      args: [],
    );
  }

  /// `Open diagnostics`
  String get homeOpenDiagnostics {
    return Intl.message(
      'Open diagnostics',
      name: 'homeOpenDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `not needed`
  String get homeStepNotNeeded {
    return Intl.message(
      'not needed',
      name: 'homeStepNotNeeded',
      desc: '',
      args: [],
    );
  }

  /// `port only`
  String get homeStepPortOnly {
    return Intl.message(
      'port only',
      name: 'homeStepPortOnly',
      desc: '',
      args: [],
    );
  }

  /// `Internet through the proxy`
  String get homeStepInternetProxy {
    return Intl.message(
      'Internet through the proxy',
      name: 'homeStepInternetProxy',
      desc: '',
      args: [],
    );
  }

  /// `waiting`
  String get homeStepWaiting {
    return Intl.message('waiting', name: 'homeStepWaiting', desc: '', args: []);
  }

  /// `in progress`
  String get homeStepRunning {
    return Intl.message(
      'in progress',
      name: 'homeStepRunning',
      desc: '',
      args: [],
    );
  }

  /// `done`
  String get homeStepDone {
    return Intl.message('done', name: 'homeStepDone', desc: '', args: []);
  }

  /// `failed`
  String get homeStepFailed {
    return Intl.message('failed', name: 'homeStepFailed', desc: '', args: []);
  }

  /// `no groups to pick from`
  String get homeNoGroupsToPick {
    return Intl.message(
      'no groups to pick from',
      name: 'homeNoGroupsToPick',
      desc: '',
      args: [],
    );
  }

  /// `The core didn't answer — the profile is saved`
  String get homeErrNoReplyTitle {
    return Intl.message(
      'The core didn\'t answer — the profile is saved',
      name: 'homeErrNoReplyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Retry once the core answers again.`
  String get homeErrNoReplyText {
    return Intl.message(
      'Retry once the core answers again.',
      name: 'homeErrNoReplyText',
      desc: '',
      args: [],
    );
  }

  /// `The VPN was turned off`
  String get homeErrStoppedTitle {
    return Intl.message(
      'The VPN was turned off',
      name: 'homeErrStoppedTitle',
      desc: '',
      args: [],
    );
  }

  /// `It went off while the connection was being checked. The profile is saved.`
  String get homeErrStoppedText {
    return Intl.message(
      'It went off while the connection was being checked. The profile is saved.',
      name: 'homeErrStoppedText',
      desc: '',
      args: [],
    );
  }

  /// `not applied`
  String get homeStepNotApplied {
    return Intl.message(
      'not applied',
      name: 'homeStepNotApplied',
      desc: '',
      args: [],
    );
  }

  /// `The proxy port is working, but {name} didn't answer. The profile is saved; you can retry later.`
  String homeErrCheckTextPort(Object name) {
    return Intl.message(
      'The proxy port is working, but $name didn\'t answer. The profile is saved; you can retry later.',
      name: 'homeErrCheckTextPort',
      desc: '',
      args: [name],
    );
  }

  /// `The profile has no servers — traffic follows its rules directly`
  String get homeNoServersNotice {
    return Intl.message(
      'The profile has no servers — traffic follows its rules directly',
      name: 'homeNoServersNotice',
      desc: '',
      args: [],
    );
  }

  /// `no servers`
  String get homeStepNoServers {
    return Intl.message(
      'no servers',
      name: 'homeStepNoServers',
      desc: '',
      args: [],
    );
  }

  /// `Profile · subscription link`
  String get edAEditorSubtitleUrl {
    return Intl.message(
      'Profile · subscription link',
      name: 'edAEditorSubtitleUrl',
      desc: '',
      args: [],
    );
  }

  /// `Profile · local file`
  String get edAEditorSubtitleFile {
    return Intl.message(
      'Profile · local file',
      name: 'edAEditorSubtitleFile',
      desc: '',
      args: [],
    );
  }

  /// `Rename`
  String get edARename {
    return Intl.message('Rename', name: 'edARename', desc: '', args: []);
  }

  /// `Profile name`
  String get edAProfileName {
    return Intl.message(
      'Profile name',
      name: 'edAProfileName',
      desc: '',
      args: [],
    );
  }

  /// `Subscription`
  String get edASubscription {
    return Intl.message(
      'Subscription',
      name: 'edASubscription',
      desc: '',
      args: [],
    );
  }

  /// `Updated {time}`
  String edAUpdatedAgo(Object time) {
    return Intl.message(
      'Updated $time',
      name: 'edAUpdatedAgo',
      desc: '',
      args: [time],
    );
  }

  /// `Not updated yet`
  String get edANeverUpdated {
    return Intl.message(
      'Not updated yet',
      name: 'edANeverUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Not updated: {reason}`
  String edANotUpdated(Object reason) {
    return Intl.message(
      'Not updated: $reason',
      name: 'edANotUpdated',
      desc: '',
      args: [reason],
    );
  }

  /// `Not updated: {reason} · last updated {time}`
  String edANotUpdatedLast(Object reason, Object time) {
    return Intl.message(
      'Not updated: $reason · last updated $time',
      name: 'edANotUpdatedLast',
      desc: '',
      args: [reason, time],
    );
  }

  /// `Update now`
  String get edAUpdateNow {
    return Intl.message('Update now', name: 'edAUpdateNow', desc: '', args: []);
  }

  /// `Couldn't update: {error}`
  String edAUpdateFailed(Object error) {
    return Intl.message(
      'Couldn\'t update: $error',
      name: 'edAUpdateFailed',
      desc: '',
      args: [error],
    );
  }

  /// `Subscription link`
  String get edASubscriptionUrl {
    return Intl.message(
      'Subscription link',
      name: 'edASubscriptionUrl',
      desc: '',
      args: [],
    );
  }

  /// `This isn't a link`
  String get edAUrlInvalid {
    return Intl.message(
      'This isn\'t a link',
      name: 'edAUrlInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Update by itself`
  String get edAAutoUpdate {
    return Intl.message(
      'Update by itself',
      name: 'edAAutoUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get edAAutoUpdateOff {
    return Intl.message('Off', name: 'edAAutoUpdateOff', desc: '', args: []);
  }

  /// `Every hour`
  String get edAEveryHour {
    return Intl.message('Every hour', name: 'edAEveryHour', desc: '', args: []);
  }

  /// `Every 6 hours`
  String get edAEvery6Hours {
    return Intl.message(
      'Every 6 hours',
      name: 'edAEvery6Hours',
      desc: '',
      args: [],
    );
  }

  /// `Once a day`
  String get edAEveryDay {
    return Intl.message('Once a day', name: 'edAEveryDay', desc: '', args: []);
  }

  /// `Once a week`
  String get edAEveryWeek {
    return Intl.message(
      'Once a week',
      name: 'edAEveryWeek',
      desc: '',
      args: [],
    );
  }

  /// `Every {count} min`
  String edAEveryMinutes(Object count) {
    return Intl.message(
      'Every $count min',
      name: 'edAEveryMinutes',
      desc: '',
      args: [count],
    );
  }

  /// `File`
  String get edAFile {
    return Intl.message('File', name: 'edAFile', desc: '', args: []);
  }

  /// `Changed {time}`
  String edAFileChanged(Object time) {
    return Intl.message(
      'Changed $time',
      name: 'edAFileChanged',
      desc: '',
      args: [time],
    );
  }

  /// `Replace file`
  String get edAReplaceFile {
    return Intl.message(
      'Replace file',
      name: 'edAReplaceFile',
      desc: '',
      args: [],
    );
  }

  /// `The subscription replaces some edits`
  String get edAUrlWarnTitle {
    return Intl.message(
      'The subscription replaces some edits',
      name: 'edAUrlWarnTitle',
      desc: '',
      args: [],
    );
  }

  /// `When it updates, the nodes, groups, rules, scenarios and lists from the subscription are replaced along with your edits; app routes stay. Add rules that must survive this in More → Override.`
  String get edAUrlWarnText {
    return Intl.message(
      'When it updates, the nodes, groups, rules, scenarios and lists from the subscription are replaced along with your edits; app routes stay. Add rules that must survive this in More → Override.',
      name: 'edAUrlWarnText',
      desc: '',
      args: [],
    );
  }

  /// `Got it`
  String get edAGotIt {
    return Intl.message('Got it', name: 'edAGotIt', desc: '', args: []);
  }

  /// `Override`
  String get edAOverride {
    return Intl.message('Override', name: 'edAOverride', desc: '', args: []);
  }

  /// `Apps`
  String get edAApps {
    return Intl.message('Apps', name: 'edAApps', desc: '', args: []);
  }

  /// `{mode} · {count} changed`
  String edAAppsSummary(Object mode, Object count) {
    return Intl.message(
      '$mode · $count changed',
      name: 'edAAppsSummary',
      desc: '',
      args: [mode, count],
    );
  }

  /// `Rules`
  String get edARules {
    return Intl.message('Rules', name: 'edARules', desc: '', args: []);
  }

  /// `{count, plural, =1{1 rule} other{{count} rules}}`
  String edARulesCount(num count) {
    return Intl.plural(
      count,
      one: '1 rule',
      other: '$count rules',
      name: 'edARulesCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 scenario} other{{count} scenarios}}`
  String edAScenariosCount(num count) {
    return Intl.plural(
      count,
      one: '1 scenario',
      other: '$count scenarios',
      name: 'edAScenariosCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 list} other{{count} lists}}`
  String edAListsCount(num count) {
    return Intl.plural(
      count,
      one: '1 list',
      other: '$count lists',
      name: 'edAListsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Nodes`
  String get edANodes {
    return Intl.message('Nodes', name: 'edANodes', desc: '', args: []);
  }

  /// `{count, plural, =1{1 node} other{{count} nodes}}`
  String edANodesCount(num count) {
    return Intl.plural(
      count,
      one: '1 node',
      other: '$count nodes',
      name: 'edANodesCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 subscription} other{{count} subscriptions}}`
  String edASubscriptionsCount(num count) {
    return Intl.plural(
      count,
      one: '1 subscription',
      other: '$count subscriptions',
      name: 'edASubscriptionsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Groups`
  String get edAGroups {
    return Intl.message('Groups', name: 'edAGroups', desc: '', args: []);
  }

  /// `{count, plural, =1{1 group} other{{count} groups}}`
  String edAGroupsCount(num count) {
    return Intl.plural(
      count,
      one: '1 group',
      other: '$count groups',
      name: 'edAGroupsCount',
      desc: '',
      args: [count],
    );
  }

  /// `More`
  String get edAMore {
    return Intl.message('More', name: 'edAMore', desc: '', args: []);
  }

  /// `Override, YAML, export`
  String get edAMoreSubtitle {
    return Intl.message(
      'Override, YAML, export',
      name: 'edAMoreSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `This profile no longer exists`
  String get edANotFound {
    return Intl.message(
      'This profile no longer exists',
      name: 'edANotFound',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't read the profile: {error}`
  String edALoadFailed(Object error) {
    return Intl.message(
      'Couldn\'t read the profile: $error',
      name: 'edALoadFailed',
      desc: '',
      args: [error],
    );
  }

  /// `All`
  String get edAModeAll {
    return Intl.message('All', name: 'edAModeAll', desc: '', args: []);
  }

  /// `Selected`
  String get edAModeSelected {
    return Intl.message(
      'Selected',
      name: 'edAModeSelected',
      desc: '',
      args: [],
    );
  }

  /// `Except`
  String get edAModeExcept {
    return Intl.message('Except', name: 'edAModeExcept', desc: '', args: []);
  }

  /// `Every app goes through the VPN.`
  String get edAModeAllHint {
    return Intl.message(
      'Every app goes through the VPN.',
      name: 'edAModeAllHint',
      desc: '',
      args: [],
    );
  }

  /// `Only the selected apps go through the VPN, the rest bypass it.`
  String get edAModeSelectedHint {
    return Intl.message(
      'Only the selected apps go through the VPN, the rest bypass it.',
      name: 'edAModeSelectedHint',
      desc: '',
      args: [],
    );
  }

  /// `Every app goes through the VPN except the selected ones.`
  String get edAModeExceptHint {
    return Intl.message(
      'Every app goes through the VPN except the selected ones.',
      name: 'edAModeExceptHint',
      desc: '',
      args: [],
    );
  }

  /// `Switch`
  String get edASwitch {
    return Intl.message('Switch', name: 'edASwitch', desc: '', args: []);
  }

  /// `Search apps`
  String get edASearchApps {
    return Intl.message(
      'Search apps',
      name: 'edASearchApps',
      desc: '',
      args: [],
    );
  }

  /// `Changed`
  String get edAChanged {
    return Intl.message('Changed', name: 'edAChanged', desc: '', args: []);
  }

  /// `All apps`
  String get edAAllApps {
    return Intl.message('All apps', name: 'edAAllApps', desc: '', args: []);
  }

  /// `No apps found`
  String get edANoApps {
    return Intl.message('No apps found', name: 'edANoApps', desc: '', args: []);
  }

  /// `Show system apps`
  String get edAShowSystem {
    return Intl.message(
      'Show system apps',
      name: 'edAShowSystem',
      desc: '',
      args: [],
    );
  }

  /// `Reset`
  String get edAResetApps {
    return Intl.message('Reset', name: 'edAResetApps', desc: '', args: []);
  }

  /// `Every app goes back to what the mode sets.`
  String get edAResetAppsConfirm {
    return Intl.message(
      'Every app goes back to what the mode sets.',
      name: 'edAResetAppsConfirm',
      desc: '',
      args: [],
    );
  }

  /// `More: system apps, reset`
  String get edAAppsMenu {
    return Intl.message(
      'More: system apps, reset',
      name: 'edAAppsMenu',
      desc: '',
      args: [],
    );
  }

  /// `Some apps are hidden`
  String get edAAppsHiddenTitle {
    return Intl.message(
      'Some apps are hidden',
      name: 'edAAppsHiddenTitle',
      desc: '',
      args: [],
    );
  }

  /// `The phone hides some apps from Flint. Allow the list of installed apps to see them all.`
  String get edAAppsHiddenText {
    return Intl.message(
      'The phone hides some apps from Flint. Allow the list of installed apps to see them all.',
      name: 'edAAppsHiddenText',
      desc: '',
      args: [],
    );
  }

  /// `Allow`
  String get edAAllow {
    return Intl.message('Allow', name: 'edAAllow', desc: '', args: []);
  }

  /// `Both app lists are set`
  String get edABothTitle {
    return Intl.message(
      'Both app lists are set',
      name: 'edABothTitle',
      desc: '',
      args: [],
    );
  }

  /// `The profile has both “only these” and “except these” apps. It works as “only these” without the excluded ones. Fix it to edit.`
  String get edABothText {
    return Intl.message(
      'The profile has both “only these” and “except these” apps. It works as “only these” without the excluded ones. Fix it to edit.',
      name: 'edABothText',
      desc: '',
      args: [],
    );
  }

  /// `Fix`
  String get edAFix {
    return Intl.message('Fix', name: 'edAFix', desc: '', args: []);
  }

  /// `{app} → {route}`
  String edAAppRouted(Object app, Object route) {
    return Intl.message(
      '$app → $route',
      name: 'edAAppRouted',
      desc: '',
      args: [app, route],
    );
  }

  /// `Where the app's traffic goes`
  String get edARouteSheetCrumb {
    return Intl.message(
      'Where the app\'s traffic goes',
      name: 'edARouteSheetCrumb',
      desc: '',
      args: [],
    );
  }

  /// `All of the app's traffic through the server`
  String get edARouteVpnHint {
    return Intl.message(
      'All of the app\'s traffic through the server',
      name: 'edARouteVpnHint',
      desc: '',
      args: [],
    );
  }

  /// `Directly, without the tunnel`
  String get edARouteDirectHint {
    return Intl.message(
      'Directly, without the tunnel',
      name: 'edARouteDirectHint',
      desc: '',
      args: [],
    );
  }

  /// `Block`
  String get edARouteBlock {
    return Intl.message('Block', name: 'edARouteBlock', desc: '', args: []);
  }

  /// `The app won't reach the network`
  String get edARouteBlockHint {
    return Intl.message(
      'The app won\'t reach the network',
      name: 'edARouteBlockHint',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{Scenario: 1 rule} other{Scenario: {count} rules}}`
  String edAScenarioRulesHint(num count) {
    return Intl.plural(
      count,
      one: 'Scenario: 1 rule',
      other: 'Scenario: $count rules',
      name: 'edAScenarioRulesHint',
      desc: '',
      args: [count],
    );
  }

  /// `used by {names}`
  String edAScenarioGoes(Object names) {
    return Intl.message(
      'used by $names',
      name: 'edAScenarioGoes',
      desc: '',
      args: [names],
    );
  }

  /// `{first} and {second}`
  String edANamesTwo(Object first, Object second) {
    return Intl.message(
      '$first and $second',
      name: 'edANamesTwo',
      desc: '',
      args: [first, second],
    );
  }

  /// `{names} and {count} more`
  String edANamesMore(Object names, Object count) {
    return Intl.message(
      '$names and $count more',
      name: 'edANamesMore',
      desc: '',
      args: [names, count],
    );
  }

  /// `Applies at once; undo it in the hint below.`
  String get edAAppliesAtOnce {
    return Intl.message(
      'Applies at once; undo it in the hint below.',
      name: 'edAAppliesAtOnce',
      desc: '',
      args: [],
    );
  }

  /// `Checked top to bottom until the first match.`
  String get edARulesHint {
    return Intl.message(
      'Checked top to bottom until the first match.',
      name: 'edARulesHint',
      desc: '',
      args: [],
    );
  }

  /// `Scenarios`
  String get edASegScenarios {
    return Intl.message(
      'Scenarios',
      name: 'edASegScenarios',
      desc: '',
      args: [],
    );
  }

  /// `Lists`
  String get edASegLists {
    return Intl.message('Lists', name: 'edASegLists', desc: '', args: []);
  }

  /// `Search`
  String get edASearch {
    return Intl.message('Search', name: 'edASearch', desc: '', args: []);
  }

  /// `Search rules`
  String get edASearchRules {
    return Intl.message(
      'Search rules',
      name: 'edASearchRules',
      desc: '',
      args: [],
    );
  }

  /// `Everything else`
  String get edAEverythingElse {
    return Intl.message(
      'Everything else',
      name: 'edAEverythingElse',
      desc: '',
      args: [],
    );
  }

  /// `If nothing matched`
  String get edAIfNothingMatched {
    return Intl.message(
      'If nothing matched',
      name: 'edAIfNothingMatched',
      desc: '',
      args: [],
    );
  }

  /// `New rule`
  String get edANewRule {
    return Intl.message('New rule', name: 'edANewRule', desc: '', args: []);
  }

  /// `New scenario`
  String get edANewScenario {
    return Intl.message(
      'New scenario',
      name: 'edANewScenario',
      desc: '',
      args: [],
    );
  }

  /// `New list`
  String get edANewList {
    return Intl.message('New list', name: 'edANewList', desc: '', args: []);
  }

  /// `No rules yet`
  String get edANoRules {
    return Intl.message('No rules yet', name: 'edANoRules', desc: '', args: []);
  }

  /// `Everything goes where “Everything else” says.`
  String get edANoRulesText {
    return Intl.message(
      'Everything goes where “Everything else” says.',
      name: 'edANoRulesText',
      desc: '',
      args: [],
    );
  }

  /// `Nothing found`
  String get edANothingFound {
    return Intl.message(
      'Nothing found',
      name: 'edANothingFound',
      desc: '',
      args: [],
    );
  }

  /// `Rule deleted`
  String get edARuleDeleted {
    return Intl.message(
      'Rule deleted',
      name: 'edARuleDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Rule moved`
  String get edARuleMoved {
    return Intl.message('Rule moved', name: 'edARuleMoved', desc: '', args: []);
  }

  /// `{rule} → {route}`
  String edARuleRouted(Object rule, Object route) {
    return Intl.message(
      '$rule → $route',
      name: 'edARuleRouted',
      desc: '',
      args: [rule, route],
    );
  }

  /// `Delete rule`
  String get edADeleteRule {
    return Intl.message(
      'Delete rule',
      name: 'edADeleteRule',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get edATypeDomain {
    return Intl.message('Domain', name: 'edATypeDomain', desc: '', args: []);
  }

  /// `Domain and subdomains`
  String get edATypeSuffix {
    return Intl.message(
      'Domain and subdomains',
      name: 'edATypeSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Word in the address`
  String get edATypeKeyword {
    return Intl.message(
      'Word in the address',
      name: 'edATypeKeyword',
      desc: '',
      args: [],
    );
  }

  /// `Domain by mask`
  String get edATypeWildcard {
    return Intl.message(
      'Domain by mask',
      name: 'edATypeWildcard',
      desc: '',
      args: [],
    );
  }

  /// `Address by regex`
  String get edATypeRegex {
    return Intl.message(
      'Address by regex',
      name: 'edATypeRegex',
      desc: '',
      args: [],
    );
  }

  /// `Geo category`
  String get edATypeGeosite {
    return Intl.message(
      'Geo category',
      name: 'edATypeGeosite',
      desc: '',
      args: [],
    );
  }

  /// `IP range`
  String get edATypeIp {
    return Intl.message('IP range', name: 'edATypeIp', desc: '', args: []);
  }

  /// `Source IP`
  String get edATypeSrcIp {
    return Intl.message('Source IP', name: 'edATypeSrcIp', desc: '', args: []);
  }

  /// `Country`
  String get edATypeCountry {
    return Intl.message('Country', name: 'edATypeCountry', desc: '', args: []);
  }

  /// `Network operator (ASN)`
  String get edATypeAsn {
    return Intl.message(
      'Network operator (ASN)',
      name: 'edATypeAsn',
      desc: '',
      args: [],
    );
  }

  /// `Port`
  String get edATypePort {
    return Intl.message('Port', name: 'edATypePort', desc: '', args: []);
  }

  /// `Source port`
  String get edATypeSrcPort {
    return Intl.message(
      'Source port',
      name: 'edATypeSrcPort',
      desc: '',
      args: [],
    );
  }

  /// `App`
  String get edATypeApp {
    return Intl.message('App', name: 'edATypeApp', desc: '', args: []);
  }

  /// `List`
  String get edATypeList {
    return Intl.message('List', name: 'edATypeList', desc: '', args: []);
  }

  /// `Network`
  String get edATypeNetwork {
    return Intl.message('Network', name: 'edATypeNetwork', desc: '', args: []);
  }

  /// `Combined`
  String get edATypeComposite {
    return Intl.message(
      'Combined',
      name: 'edATypeComposite',
      desc: '',
      args: [],
    );
  }

  /// `Rule`
  String get edATypeOther {
    return Intl.message('Rule', name: 'edATypeOther', desc: '', args: []);
  }

  /// `All conditions`
  String get edAOpAnd {
    return Intl.message('All conditions', name: 'edAOpAnd', desc: '', args: []);
  }

  /// `Any condition`
  String get edAOpOr {
    return Intl.message('Any condition', name: 'edAOpOr', desc: '', args: []);
  }

  /// `None`
  String get edAOpNot {
    return Intl.message('None', name: 'edAOpNot', desc: '', args: []);
  }

  /// `Ready-made`
  String get edAPresets {
    return Intl.message('Ready-made', name: 'edAPresets', desc: '', args: []);
  }

  /// `Local network`
  String get edAPresetLan {
    return Intl.message(
      'Local network',
      name: 'edAPresetLan',
      desc: '',
      args: [],
    );
  }

  /// `BitTorrent`
  String get edAPresetTorrent {
    return Intl.message(
      'BitTorrent',
      name: 'edAPresetTorrent',
      desc: '',
      args: [],
    );
  }

  /// `System services`
  String get edAPresetSystem {
    return Intl.message(
      'System services',
      name: 'edAPresetSystem',
      desc: '',
      args: [],
    );
  }

  /// `QUIC, STUN, DoT`
  String get edAPresetQuic {
    return Intl.message(
      'QUIC, STUN, DoT',
      name: 'edAPresetQuic',
      desc: '',
      args: [],
    );
  }

  /// `Added: {name}`
  String edAPresetAdded(Object name) {
    return Intl.message(
      'Added: $name',
      name: 'edAPresetAdded',
      desc: '',
      args: [name],
    );
  }

  /// `What`
  String get edAWhat {
    return Intl.message('What', name: 'edAWhat', desc: '', args: []);
  }

  /// ` · understood from the input, can be changed`
  String get edAWhatHint {
    return Intl.message(
      ' · understood from the input, can be changed',
      name: 'edAWhatHint',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get edASrcAddress {
    return Intl.message('Address', name: 'edASrcAddress', desc: '', args: []);
  }

  /// `From a list`
  String get edASrcList {
    return Intl.message('From a list', name: 'edASrcList', desc: '', args: []);
  }

  /// `Address, IP, country or app`
  String get edAValueLabel {
    return Intl.message(
      'Address, IP, country or app',
      name: 'edAValueLabel',
      desc: '',
      args: [],
    );
  }

  /// `Not an address, IP, country or app`
  String get edAValueInvalid {
    return Intl.message(
      'Not an address, IP, country or app',
      name: 'edAValueInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Doesn't fit “{type}”`
  String edAValueNotType(Object type) {
    return Intl.message(
      'Doesn\'t fit “$type”',
      name: 'edAValueNotType',
      desc: '',
      args: [type],
    );
  }

  /// `With subdomains`
  String get edAHelpSuffix {
    return Intl.message(
      'With subdomains',
      name: 'edAHelpSuffix',
      desc: '',
      args: [],
    );
  }

  /// `With subdomains: {names}`
  String edAHelpSuffixKnown(Object names) {
    return Intl.message(
      'With subdomains: $names',
      name: 'edAHelpSuffixKnown',
      desc: '',
      args: [names],
    );
  }

  /// `Only this domain`
  String get edAHelpDomain {
    return Intl.message(
      'Only this domain',
      name: 'edAHelpDomain',
      desc: '',
      args: [],
    );
  }

  /// `Any address with “{word}”`
  String edAHelpKeyword(Object word) {
    return Intl.message(
      'Any address with “$word”',
      name: 'edAHelpKeyword',
      desc: '',
      args: [word],
    );
  }

  /// `Where to`
  String get edAWhere {
    return Intl.message('Where to', name: 'edAWhere', desc: '', args: []);
  }

  /// `More precisely`
  String get edAMoreExact {
    return Intl.message(
      'More precisely',
      name: 'edAMoreExact',
      desc: '',
      args: [],
    );
  }

  /// `Port, network, how to compare`
  String get edAMoreExactHint {
    return Intl.message(
      'Port, network, how to compare',
      name: 'edAMoreExactHint',
      desc: '',
      args: [],
    );
  }

  /// `How to compare the address`
  String get edACompareAs {
    return Intl.message(
      'How to compare the address',
      name: 'edACompareAs',
      desc: '',
      args: [],
    );
  }

  /// `With subdomains`
  String get edACmpSuffix {
    return Intl.message(
      'With subdomains',
      name: 'edACmpSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Only this domain`
  String get edACmpDomain {
    return Intl.message(
      'Only this domain',
      name: 'edACmpDomain',
      desc: '',
      args: [],
    );
  }

  /// `Contains the word`
  String get edACmpKeyword {
    return Intl.message(
      'Contains the word',
      name: 'edACmpKeyword',
      desc: '',
      args: [],
    );
  }

  /// `Regex`
  String get edACmpRegex {
    return Intl.message('Regex', name: 'edACmpRegex', desc: '', args: []);
  }

  /// `Any`
  String get edAPortAny {
    return Intl.message('Any', name: 'edAPortAny', desc: '', args: []);
  }

  /// `Any`
  String get edANetAny {
    return Intl.message('Any', name: 'edANetAny', desc: '', args: []);
  }

  /// `Match by IP only`
  String get edANoResolve {
    return Intl.message(
      'Match by IP only',
      name: 'edANoResolve',
      desc: '',
      args: [],
    );
  }

  /// `Don't look up the domain's IP`
  String get edANoResolveHint {
    return Intl.message(
      'Don\'t look up the domain\'s IP',
      name: 'edANoResolveHint',
      desc: '',
      args: [],
    );
  }

  /// `The profile has no lists. Add one on the Lists tab.`
  String get edANoLists {
    return Intl.message(
      'The profile has no lists. Add one on the Lists tab.',
      name: 'edANoLists',
      desc: '',
      args: [],
    );
  }

  /// `App name or package`
  String get edAAppLabel {
    return Intl.message(
      'App name or package',
      name: 'edAAppLabel',
      desc: '',
      args: [],
    );
  }

  /// `Add condition`
  String get edAAddCondition {
    return Intl.message(
      'Add condition',
      name: 'edAAddCondition',
      desc: '',
      args: [],
    );
  }

  /// `Match when`
  String get edAMatchWhen {
    return Intl.message('Match when', name: 'edAMatchWhen', desc: '', args: []);
  }

  /// `A combined rule can't go to a scenario`
  String get edANoScenarioForCombined {
    return Intl.message(
      'A combined rule can\'t go to a scenario',
      name: 'edANoScenarioForCombined',
      desc: '',
      args: [],
    );
  }

  /// `The scenarios of this profile use YAML anchors. Change them in the YAML editor`
  String get edAScenarioAnchors {
    return Intl.message(
      'The scenarios of this profile use YAML anchors. Change them in the YAML editor',
      name: 'edAScenarioAnchors',
      desc: '',
      args: [],
    );
  }

  /// `The “{section}” section of this profile uses YAML anchors. Change it in the YAML editor`
  String edASectionAnchors(Object section) {
    return Intl.message(
      'The “$section” section of this profile uses YAML anchors. Change it in the YAML editor',
      name: 'edASectionAnchors',
      desc: '',
      args: [section],
    );
  }

  /// `The “{section}” section couldn't be written. Change it in the YAML editor`
  String edASectionNotWritten(Object section) {
    return Intl.message(
      'The “$section” section couldn\'t be written. Change it in the YAML editor',
      name: 'edASectionNotWritten',
      desc: '',
      args: [section],
    );
  }

  /// `YAML error: line {line}, column {column}`
  String edBYamlSyntax(Object line, Object column) {
    return Intl.message(
      'YAML error: line $line, column $column',
      name: 'edBYamlSyntax',
      desc: '',
      args: [line, column],
    );
  }

  /// `The value on line {line} begins with “!”: put it in quotes`
  String edBYamlLocalTag(Object line) {
    return Intl.message(
      'The value on line $line begins with “!”: put it in quotes',
      name: 'edBYamlLocalTag',
      desc: '',
      args: [line],
    );
  }

  /// `Line {line} has a tag and no value after it: add the value in quotes`
  String edBYamlEmptyTag(Object line) {
    return Intl.message(
      'Line $line has a tag and no value after it: add the value in quotes',
      name: 'edBYamlEmptyTag',
      desc: '',
      args: [line],
    );
  }

  /// `This YAML cannot be read: put values that begin with “!” in quotes`
  String get edBYamlUnreadable {
    return Intl.message(
      'This YAML cannot be read: put values that begin with “!” in quotes',
      name: 'edBYamlUnreadable',
      desc: '',
      args: [],
    );
  }

  /// `Open YAML`
  String get edAOpenYaml {
    return Intl.message('Open YAML', name: 'edAOpenYaml', desc: '', args: []);
  }

  /// `Rule added`
  String get edARuleAdded {
    return Intl.message('Rule added', name: 'edARuleAdded', desc: '', args: []);
  }

  /// `A scenario is a set of rules of its own. It is given to an app or a rule as “Where to”.`
  String get edAScenariosHint {
    return Intl.message(
      'A scenario is a set of rules of its own. It is given to an app or a rule as “Where to”.',
      name: 'edAScenariosHint',
      desc: '',
      args: [],
    );
  }

  /// `used by {names}`
  String edAUsedBy(Object names) {
    return Intl.message(
      'used by $names',
      name: 'edAUsedBy',
      desc: '',
      args: [names],
    );
  }

  /// `not used`
  String get edANotUsed {
    return Intl.message('not used', name: 'edANotUsed', desc: '', args: []);
  }

  /// `No scenarios yet`
  String get edANoScenarios {
    return Intl.message(
      'No scenarios yet',
      name: 'edANoScenarios',
      desc: '',
      args: [],
    );
  }

  /// `Scenario name`
  String get edAScenarioName {
    return Intl.message(
      'Scenario name',
      name: 'edAScenarioName',
      desc: '',
      args: [],
    );
  }

  /// `Create`
  String get edACreate {
    return Intl.message('Create', name: 'edACreate', desc: '', args: []);
  }

  /// `{count, plural, =1{Scenario · 1 rule} other{Scenario · {count} rules}}`
  String edAScenarioSubtitle(num count) {
    return Intl.plural(
      count,
      one: 'Scenario · 1 rule',
      other: 'Scenario · $count rules',
      name: 'edAScenarioSubtitle',
      desc: '',
      args: [count],
    );
  }

  /// `More: rename, delete`
  String get edAScenarioMenu {
    return Intl.message(
      'More: rename, delete',
      name: 'edAScenarioMenu',
      desc: '',
      args: [],
    );
  }

  /// `Used by: {names}`
  String edAUsedByTitle(Object names) {
    return Intl.message(
      'Used by: $names',
      name: 'edAUsedByTitle',
      desc: '',
      args: [names],
    );
  }

  /// `No app uses it`
  String get edANobodyUses {
    return Intl.message(
      'No app uses it',
      name: 'edANobodyUses',
      desc: '',
      args: [],
    );
  }

  /// `Change in “Apps”`
  String get edAChangeInApps {
    return Intl.message(
      'Change in “Apps”',
      name: 'edAChangeInApps',
      desc: '',
      args: [],
    );
  }

  /// `Delete scenario`
  String get edADeleteScenario {
    return Intl.message(
      'Delete scenario',
      name: 'edADeleteScenario',
      desc: '',
      args: [],
    );
  }

  /// `“{name}” and its rules will be deleted.`
  String edADeleteScenarioText(Object name) {
    return Intl.message(
      '“$name” and its rules will be deleted.',
      name: 'edADeleteScenarioText',
      desc: '',
      args: [name],
    );
  }

  /// `Can't delete: it is used by {names}`
  String edAScenarioInUse(Object names) {
    return Intl.message(
      'Can\'t delete: it is used by $names',
      name: 'edAScenarioInUse',
      desc: '',
      args: [names],
    );
  }

  /// `On to the main rules`
  String get edAFallThrough {
    return Intl.message(
      'On to the main rules',
      name: 'edAFallThrough',
      desc: '',
      args: [],
    );
  }

  /// `A list is a set of domains or IPs from a link. Rules use it through “From a list”.`
  String get edAListsHint {
    return Intl.message(
      'A list is a set of domains or IPs from a link. Rules use it through “From a list”.',
      name: 'edAListsHint',
      desc: '',
      args: [],
    );
  }

  /// `Domains`
  String get edAListDomains {
    return Intl.message('Domains', name: 'edAListDomains', desc: '', args: []);
  }

  /// `IPs`
  String get edAListIps {
    return Intl.message('IPs', name: 'edAListIps', desc: '', args: []);
  }

  /// `Mixed`
  String get edAListMixed {
    return Intl.message('Mixed', name: 'edAListMixed', desc: '', args: []);
  }

  /// `Own link`
  String get edAListOwnLink {
    return Intl.message('Own link', name: 'edAListOwnLink', desc: '', args: []);
  }

  /// `Pasted`
  String get edAListPasted {
    return Intl.message('Pasted', name: 'edAListPasted', desc: '', args: []);
  }

  /// `used in {names}`
  String edAListUsedIn(Object names) {
    return Intl.message(
      'used in $names',
      name: 'edAListUsedIn',
      desc: '',
      args: [names],
    );
  }

  /// `rules`
  String get edAListInRules {
    return Intl.message('rules', name: 'edAListInRules', desc: '', args: []);
  }

  /// `No lists yet`
  String get edANoLists2 {
    return Intl.message(
      'No lists yet',
      name: 'edANoLists2',
      desc: '',
      args: [],
    );
  }

  /// `Type`
  String get edATypeChip {
    return Intl.message('Type', name: 'edATypeChip', desc: '', args: []);
  }

  /// `Another type…`
  String get edAOtherType {
    return Intl.message(
      'Another type…',
      name: 'edAOtherType',
      desc: '',
      args: [],
    );
  }

  /// `What to compare`
  String get edAAllTypes {
    return Intl.message(
      'What to compare',
      name: 'edAAllTypes',
      desc: '',
      args: [],
    );
  }

  /// `Choose a category`
  String get edAPickCategory {
    return Intl.message(
      'Choose a category',
      name: 'edAPickCategory',
      desc: '',
      args: [],
    );
  }

  /// `Choose a country`
  String get edAPickCountry {
    return Intl.message(
      'Choose a country',
      name: 'edAPickCountry',
      desc: '',
      args: [],
    );
  }

  /// `Russia`
  String get edACountryRU {
    return Intl.message('Russia', name: 'edACountryRU', desc: '', args: []);
  }

  /// `United States`
  String get edACountryUS {
    return Intl.message(
      'United States',
      name: 'edACountryUS',
      desc: '',
      args: [],
    );
  }

  /// `Germany`
  String get edACountryDE {
    return Intl.message('Germany', name: 'edACountryDE', desc: '', args: []);
  }

  /// `Netherlands`
  String get edACountryNL {
    return Intl.message(
      'Netherlands',
      name: 'edACountryNL',
      desc: '',
      args: [],
    );
  }

  /// `United Kingdom`
  String get edACountryGB {
    return Intl.message(
      'United Kingdom',
      name: 'edACountryGB',
      desc: '',
      args: [],
    );
  }

  /// `France`
  String get edACountryFR {
    return Intl.message('France', name: 'edACountryFR', desc: '', args: []);
  }

  /// `Finland`
  String get edACountryFI {
    return Intl.message('Finland', name: 'edACountryFI', desc: '', args: []);
  }

  /// `Sweden`
  String get edACountrySE {
    return Intl.message('Sweden', name: 'edACountrySE', desc: '', args: []);
  }

  /// `Türkiye`
  String get edACountryTR {
    return Intl.message('Türkiye', name: 'edACountryTR', desc: '', args: []);
  }

  /// `Japan`
  String get edACountryJP {
    return Intl.message('Japan', name: 'edACountryJP', desc: '', args: []);
  }

  /// `Singapore`
  String get edACountrySG {
    return Intl.message('Singapore', name: 'edACountrySG', desc: '', args: []);
  }

  /// `1 to 65535`
  String get edAPortInvalid {
    return Intl.message(
      '1 to 65535',
      name: 'edAPortInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Leave without saving?`
  String get edADiscardTitle {
    return Intl.message(
      'Leave without saving?',
      name: 'edADiscardTitle',
      desc: '',
      args: [],
    );
  }

  /// `The rule is not complete, so it cannot be saved.`
  String get edADiscardText {
    return Intl.message(
      'The rule is not complete, so it cannot be saved.',
      name: 'edADiscardText',
      desc: '',
      args: [],
    );
  }

  /// `Another interval…`
  String get edACustomInterval {
    return Intl.message(
      'Another interval…',
      name: 'edACustomInterval',
      desc: '',
      args: [],
    );
  }

  /// `Minutes`
  String get edAMinutes {
    return Intl.message('Minutes', name: 'edAMinutes', desc: '', args: []);
  }

  /// `Turn off auto update?`
  String get edAKeepFileTitle {
    return Intl.message(
      'Turn off auto update?',
      name: 'edAKeepFileTitle',
      desc: '',
      args: [],
    );
  }

  /// `Otherwise the next subscription update replaces this file.`
  String get edAKeepFileText {
    return Intl.message(
      'Otherwise the next subscription update replaces this file.',
      name: 'edAKeepFileText',
      desc: '',
      args: [],
    );
  }

  /// `Turn off`
  String get edATurnOff {
    return Intl.message('Turn off', name: 'edATurnOff', desc: '', args: []);
  }

  /// `IP suffix`
  String get edATypeIpSuffix {
    return Intl.message(
      'IP suffix',
      name: 'edATypeIpSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Source IP suffix`
  String get edATypeSrcIpSuffix {
    return Intl.message(
      'Source IP suffix',
      name: 'edATypeSrcIpSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Source operator (ASN)`
  String get edATypeSrcAsn {
    return Intl.message(
      'Source operator (ASN)',
      name: 'edATypeSrcAsn',
      desc: '',
      args: [],
    );
  }

  /// `Source country`
  String get edATypeSrcCountry {
    return Intl.message(
      'Source country',
      name: 'edATypeSrcCountry',
      desc: '',
      args: [],
    );
  }

  /// `App by mask`
  String get edATypeAppWildcard {
    return Intl.message(
      'App by mask',
      name: 'edATypeAppWildcard',
      desc: '',
      args: [],
    );
  }

  /// `App by regex`
  String get edATypeAppRegex {
    return Intl.message(
      'App by regex',
      name: 'edATypeAppRegex',
      desc: '',
      args: [],
    );
  }

  /// `App path`
  String get edATypeAppPath {
    return Intl.message('App path', name: 'edATypeAppPath', desc: '', args: []);
  }

  /// `App path by mask`
  String get edATypeAppPathWildcard {
    return Intl.message(
      'App path by mask',
      name: 'edATypeAppPathWildcard',
      desc: '',
      args: [],
    );
  }

  /// `App path by regex`
  String get edATypeAppPathRegex {
    return Intl.message(
      'App path by regex',
      name: 'edATypeAppPathRegex',
      desc: '',
      args: [],
    );
  }

  /// `App user ID (UID)`
  String get edATypeUid {
    return Intl.message(
      'App user ID (UID)',
      name: 'edATypeUid',
      desc: '',
      args: [],
    );
  }

  /// `above app routes`
  String get edAAboveApps {
    return Intl.message(
      'above app routes',
      name: 'edAAboveApps',
      desc: '',
      args: [],
    );
  }

  /// `Through this group of the profile`
  String get edARouteGroupHint {
    return Intl.message(
      'Through this group of the profile',
      name: 'edARouteGroupHint',
      desc: '',
      args: [],
    );
  }

  /// `Mode: {mode}`
  String edAModeSwitched(Object mode) {
    return Intl.message(
      'Mode: $mode',
      name: 'edAModeSwitched',
      desc: '',
      args: [mode],
    );
  }

  /// `Drop port and network`
  String get edADropConditions {
    return Intl.message(
      'Drop port and network',
      name: 'edADropConditions',
      desc: '',
      args: [],
    );
  }

  /// `the geo database does not know a category or country of the rules`
  String get edAGeoRefused {
    return Intl.message(
      'the geo database does not know a category or country of the rules',
      name: 'edAGeoRefused',
      desc: '',
      args: [],
    );
  }

  /// `Directly`
  String get edARouteDirectly {
    return Intl.message(
      'Directly',
      name: 'edARouteDirectly',
      desc: '',
      args: [],
    );
  }

  /// `Past the server, but still inside the VPN tunnel. The “{mode}” mode takes an app out of it.`
  String edARouteDirectlyHint(Object mode) {
    return Intl.message(
      'Past the server, but still inside the VPN tunnel. The “$mode” mode takes an app out of it.',
      name: 'edARouteDirectlyHint',
      desc: '',
      args: [mode],
    );
  }

  /// `Choose an app`
  String get edAPickApp {
    return Intl.message(
      'Choose an app',
      name: 'edAPickApp',
      desc: '',
      args: [],
    );
  }

  /// `By the rules`
  String get edARouteByRules {
    return Intl.message(
      'By the rules',
      name: 'edARouteByRules',
      desc: '',
      args: [],
    );
  }

  /// `As the rules and “Everything else” decide`
  String get edARouteByRulesHint {
    return Intl.message(
      'As the rules and “Everything else” decide',
      name: 'edARouteByRulesHint',
      desc: '',
      args: [],
    );
  }

  /// `there is a spare MATCH: {target}`
  String edASpareMatch(Object target) {
    return Intl.message(
      'there is a spare MATCH: $target',
      name: 'edASpareMatch',
      desc: '',
      args: [target],
    );
  }

  /// `Spare MATCH: {target}. It takes the UDP traffic the main one cannot carry; change it in the YAML.`
  String edASpareMatchHint(Object target) {
    return Intl.message(
      'Spare MATCH: $target. It takes the UDP traffic the main one cannot carry; change it in the YAML.',
      name: 'edASpareMatchHint',
      desc: '',
      args: [target],
    );
  }

  /// `{count, plural, =1{1 app now goes} other{{count} apps now go}} through “{group}”: the scenario or group is gone from the subscription`
  String edAAppsRerouted(num count, Object group) {
    return Intl.message(
      '${Intl.plural(count, one: '1 app now goes', other: '$count apps now go')} through “$group”: the scenario or group is gone from the subscription',
      name: 'edAAppsRerouted',
      desc: '',
      args: [count, group],
    );
  }

  /// `Settings`
  String get setTitle {
    return Intl.message('Settings', name: 'setTitle', desc: '', args: []);
  }

  /// `Updated {time}`
  String setProfileUpdated(Object time) {
    return Intl.message(
      'Updated $time',
      name: 'setProfileUpdated',
      desc: '',
      args: [time],
    );
  }

  /// `No profile selected`
  String get setProfileNone {
    return Intl.message(
      'No profile selected',
      name: 'setProfileNone',
      desc: '',
      args: [],
    );
  }

  /// `Add a profile`
  String get setProfileAdd {
    return Intl.message(
      'Add a profile',
      name: 'setProfileAdd',
      desc: '',
      args: [],
    );
  }

  /// `Apps`
  String get setApps {
    return Intl.message('Apps', name: 'setApps', desc: '', args: []);
  }

  /// `All apps`
  String get setAppsAll {
    return Intl.message('All apps', name: 'setAppsAll', desc: '', args: []);
  }

  /// `Selected`
  String get setAppsSelected {
    return Intl.message(
      'Selected',
      name: 'setAppsSelected',
      desc: '',
      args: [],
    );
  }

  /// `All except`
  String get setAppsExcept {
    return Intl.message(
      'All except',
      name: 'setAppsExcept',
      desc: '',
      args: [],
    );
  }

  /// `{mode} · {count} changed`
  String setAppsSummary(Object mode, Object count) {
    return Intl.message(
      '$mode · $count changed',
      name: 'setAppsSummary',
      desc: '',
      args: [mode, count],
    );
  }

  /// `Rules`
  String get setRules {
    return Intl.message('Rules', name: 'setRules', desc: '', args: []);
  }

  /// `Connection`
  String get setSectionConnection {
    return Intl.message(
      'Connection',
      name: 'setSectionConnection',
      desc: '',
      args: [],
    );
  }

  /// `Allow running in the background`
  String get setBatteryTitle {
    return Intl.message(
      'Allow running in the background',
      name: 'setBatteryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Otherwise Android may stop the VPN`
  String get setBatteryText {
    return Intl.message(
      'Otherwise Android may stop the VPN',
      name: 'setBatteryText',
      desc: '',
      args: [],
    );
  }

  /// `Work mode`
  String get setWorkMode {
    return Intl.message('Work mode', name: 'setWorkMode', desc: '', args: []);
  }

  /// `VPN`
  String get setWorkModeVpnShort {
    return Intl.message('VPN', name: 'setWorkModeVpnShort', desc: '', args: []);
  }

  /// `Port only`
  String get setWorkModePortShort {
    return Intl.message(
      'Port only',
      name: 'setWorkModePortShort',
      desc: '',
      args: [],
    );
  }

  /// `On · now: {state}`
  String setNetRulesOnSummary(Object state) {
    return Intl.message(
      'On · now: $state',
      name: 'setNetRulesOnSummary',
      desc: '',
      args: [state],
    );
  }

  /// `On · manual until the network changes`
  String get setNetRulesManualSummary {
    return Intl.message(
      'On · manual until the network changes',
      name: 'setNetRulesManualSummary',
      desc: '',
      args: [],
    );
  }

  /// `VPN on`
  String get setNetRulesWantOn {
    return Intl.message(
      'VPN on',
      name: 'setNetRulesWantOn',
      desc: '',
      args: [],
    );
  }

  /// `VPN off`
  String get setNetRulesWantOff {
    return Intl.message(
      'VPN off',
      name: 'setNetRulesWantOff',
      desc: '',
      args: [],
    );
  }

  /// `VPN left as is`
  String get setNetRulesWantLeave {
    return Intl.message(
      'VPN left as is',
      name: 'setNetRulesWantLeave',
      desc: '',
      args: [],
    );
  }

  /// `Checking the rules…`
  String get setNetRulesChecking {
    return Intl.message(
      'Checking the rules…',
      name: 'setNetRulesChecking',
      desc: '',
      args: [],
    );
  }

  /// `No answer from the rules service`
  String get setNetRulesNoAnswer {
    return Intl.message(
      'No answer from the rules service',
      name: 'setNetRulesNoAnswer',
      desc: '',
      args: [],
    );
  }

  /// `Connect when Flint opens`
  String get setAutoRun {
    return Intl.message(
      'Connect when Flint opens',
      name: 'setAutoRun',
      desc: '',
      args: [],
    );
  }

  /// `Connect when the phone starts`
  String get setAutoStart {
    return Intl.message(
      'Connect when the phone starts',
      name: 'setAutoStart',
      desc: '',
      args: [],
    );
  }

  /// `Quick Settings tile`
  String get setTile {
    return Intl.message(
      'Quick Settings tile',
      name: 'setTile',
      desc: '',
      args: [],
    );
  }

  /// `The shade will collapse after a tap on the tile again.`
  String get setTileResetText {
    return Intl.message(
      'The shade will collapse after a tap on the tile again.',
      name: 'setTileResetText',
      desc: '',
      args: [],
    );
  }

  /// `Look`
  String get setSectionView {
    return Intl.message('Look', name: 'setSectionView', desc: '', args: []);
  }

  /// `Appearance`
  String get setAppearance {
    return Intl.message(
      'Appearance',
      name: 'setAppearance',
      desc: '',
      args: [],
    );
  }

  /// `System`
  String get setThemeSystem {
    return Intl.message('System', name: 'setThemeSystem', desc: '', args: []);
  }

  /// `Light`
  String get setThemeLight {
    return Intl.message('Light', name: 'setThemeLight', desc: '', args: []);
  }

  /// `Dark`
  String get setThemeDark {
    return Intl.message('Dark', name: 'setThemeDark', desc: '', args: []);
  }

  /// `from wallpaper`
  String get setAccentWallpaperShort {
    return Intl.message(
      'from wallpaper',
      name: 'setAccentWallpaperShort',
      desc: '',
      args: [],
    );
  }

  /// `System`
  String get setLanguageSystem {
    return Intl.message(
      'System',
      name: 'setLanguageSystem',
      desc: '',
      args: [],
    );
  }

  /// `Data`
  String get setSectionData {
    return Intl.message('Data', name: 'setSectionData', desc: '', args: []);
  }

  /// `Backups`
  String get setBackup {
    return Intl.message('Backups', name: 'setBackup', desc: '', args: []);
  }

  /// `WebDAV not linked`
  String get setBackupNotBound {
    return Intl.message(
      'WebDAV not linked',
      name: 'setBackupNotBound',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV: {host}`
  String setBackupBound(Object host) {
    return Intl.message(
      'WebDAV: $host',
      name: 'setBackupBound',
      desc: '',
      args: [host],
    );
  }

  /// `Help`
  String get setSectionHelp {
    return Intl.message('Help', name: 'setSectionHelp', desc: '', args: []);
  }

  /// `Diagnostics`
  String get setDiagnostics {
    return Intl.message(
      'Diagnostics',
      name: 'setDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get setAbout {
    return Intl.message('About', name: 'setAbout', desc: '', args: []);
  }

  /// `Advanced`
  String get setAdvanced {
    return Intl.message('Advanced', name: 'setAdvanced', desc: '', args: []);
  }

  /// `Tunnel, DNS, core, geo databases, logs`
  String get setAdvancedDesc {
    return Intl.message(
      'Tunnel, DNS, core, geo databases, logs',
      name: 'setAdvancedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get setOff {
    return Intl.message('Off', name: 'setOff', desc: '', args: []);
  }

  /// `On`
  String get setOn {
    return Intl.message('On', name: 'setOn', desc: '', args: []);
  }

  /// `VPN — whole phone`
  String get setWorkModeVpn {
    return Intl.message(
      'VPN — whole phone',
      name: 'setWorkModeVpn',
      desc: '',
      args: [],
    );
  }

  /// `Port only`
  String get setWorkModePort {
    return Intl.message(
      'Port only',
      name: 'setWorkModePort',
      desc: '',
      args: [],
    );
  }

  /// `All phone traffic goes through Flint. In “Port only” mode only apps set up to use 127.0.0.1:{port} do.`
  String setWorkModeVpnHint(Object port) {
    return Intl.message(
      'All phone traffic goes through Flint. In “Port only” mode only apps set up to use 127.0.0.1:$port do.',
      name: 'setWorkModeVpnHint',
      desc: '',
      args: [port],
    );
  }

  /// `Only apps set up to use 127.0.0.1:{port} go through Flint. Everything else goes direct.`
  String setWorkModePortHint(Object port) {
    return Intl.message(
      'Only apps set up to use 127.0.0.1:$port go through Flint. Everything else goes direct.',
      name: 'setWorkModePortHint',
      desc: '',
      args: [port],
    );
  }

  /// `The mode, ports, LAN access and system proxy go back to their defaults.`
  String get setWorkModeResetText {
    return Intl.message(
      'The mode, ports, LAN access and system proxy go back to their defaults.',
      name: 'setWorkModeResetText',
      desc: '',
      args: [],
    );
  }

  /// `Ports`
  String get setSectionPorts {
    return Intl.message('Ports', name: 'setSectionPorts', desc: '', args: []);
  }

  /// `Mixed port`
  String get setMixedPort {
    return Intl.message('Mixed port', name: 'setMixedPort', desc: '', args: []);
  }

  /// `HTTP and SOCKS on one port`
  String get setMixedPortDesc {
    return Intl.message(
      'HTTP and SOCKS on one port',
      name: 'setMixedPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `HTTP port`
  String get setHttpPort {
    return Intl.message('HTTP port', name: 'setHttpPort', desc: '', args: []);
  }

  /// `SOCKS port`
  String get setSocksPort {
    return Intl.message('SOCKS port', name: 'setSocksPort', desc: '', args: []);
  }

  /// `0 turns the port off.`
  String get setPortZeroHint {
    return Intl.message(
      '0 turns the port off.',
      name: 'setPortZeroHint',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get setPassword {
    return Intl.message('Password', name: 'setPassword', desc: '', args: []);
  }

  /// `Ask connections for a login and password`
  String get setPasswordDesc {
    return Intl.message(
      'Ask connections for a login and password',
      name: 'setPasswordDesc',
      desc: '',
      args: [],
    );
  }

  /// `Set`
  String get setPasswordAuto {
    return Intl.message('Set', name: 'setPasswordAuto', desc: '', args: []);
  }

  /// `Not needed`
  String get setPasswordNone {
    return Intl.message(
      'Not needed',
      name: 'setPasswordNone',
      desc: '',
      args: [],
    );
  }

  /// `Port login and password`
  String get setPasswordTitle {
    return Intl.message(
      'Port login and password',
      name: 'setPasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `Flint sets a password itself so other apps cannot use the port unasked. Enter these in the app you set up to use 127.0.0.1:{port}.`
  String setPasswordText(Object port) {
    return Intl.message(
      'Flint sets a password itself so other apps cannot use the port unasked. Enter these in the app you set up to use 127.0.0.1:$port.',
      name: 'setPasswordText',
      desc: '',
      args: [port],
    );
  }

  /// `The core lets anyone onto the port without a password now.`
  String get setPasswordOffText {
    return Intl.message(
      'The core lets anyone onto the port without a password now.',
      name: 'setPasswordOffText',
      desc: '',
      args: [],
    );
  }

  /// `Appears after the first connection`
  String get setPasswordPending {
    return Intl.message(
      'Appears after the first connection',
      name: 'setPasswordPending',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get setLogin {
    return Intl.message('Login', name: 'setLogin', desc: '', args: []);
  }

  /// `Copy`
  String get setCopy {
    return Intl.message('Copy', name: 'setCopy', desc: '', args: []);
  }

  /// `Copied`
  String get setCopied {
    return Intl.message('Copied', name: 'setCopied', desc: '', args: []);
  }

  /// `Access from the local network`
  String get setLan {
    return Intl.message(
      'Access from the local network',
      name: 'setLan',
      desc: '',
      args: [],
    );
  }

  /// `Other devices can connect to {address}`
  String setLanDesc(Object address) {
    return Intl.message(
      'Other devices can connect to $address',
      name: 'setLanDesc',
      desc: '',
      args: [address],
    );
  }

  /// `System proxy`
  String get setSectionSystemProxy {
    return Intl.message(
      'System proxy',
      name: 'setSectionSystemProxy',
      desc: '',
      args: [],
    );
  }

  /// `System proxy`
  String get setSystemProxy {
    return Intl.message(
      'System proxy',
      name: 'setSystemProxy',
      desc: '',
      args: [],
    );
  }

  /// `Tell apps the port address; works together with the VPN`
  String get setSystemProxyDesc {
    return Intl.message(
      'Tell apps the port address; works together with the VPN',
      name: 'setSystemProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy exceptions`
  String get setBypass {
    return Intl.message(
      'Proxy exceptions',
      name: 'setBypass',
      desc: '',
      args: [],
    );
  }

  /// `Addresses that bypass the proxy`
  String get setBypassDesc {
    return Intl.message(
      'Addresses that bypass the proxy',
      name: 'setBypassDesc',
      desc: '',
      args: [],
    );
  }

  /// `Works while the system proxy is on.`
  String get setBypassHint {
    return Intl.message(
      'Works while the system proxy is on.',
      name: 'setBypassHint',
      desc: '',
      args: [],
    );
  }

  /// `Add an address`
  String get setBypassAdd {
    return Intl.message(
      'Add an address',
      name: 'setBypassAdd',
      desc: '',
      args: [],
    );
  }

  /// `Address or pattern`
  String get setBypassField {
    return Intl.message(
      'Address or pattern',
      name: 'setBypassField',
      desc: '',
      args: [],
    );
  }

  /// `Enter a value`
  String get setErrorEmpty {
    return Intl.message(
      'Enter a value',
      name: 'setErrorEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Enter a number`
  String get setErrorNumber {
    return Intl.message(
      'Enter a number',
      name: 'setErrorNumber',
      desc: '',
      args: [],
    );
  }

  /// `A port from 1024 to 49151`
  String get setErrorPortRange {
    return Intl.message(
      'A port from 1024 to 49151',
      name: 'setErrorPortRange',
      desc: '',
      args: [],
    );
  }

  /// `Another inbound already uses this port`
  String get setErrorPortConflict {
    return Intl.message(
      'Another inbound already uses this port',
      name: 'setErrorPortConflict',
      desc: '',
      args: [],
    );
  }

  /// `Enter an address like https://…`
  String get setErrorUrl {
    return Intl.message(
      'Enter an address like https://…',
      name: 'setErrorUrl',
      desc: '',
      args: [],
    );
  }

  /// `Remove`
  String get setRemove {
    return Intl.message('Remove', name: 'setRemove', desc: '', args: []);
  }

  /// `Add`
  String get setAdd {
    return Intl.message('Add', name: 'setAdd', desc: '', args: []);
  }

  /// `Delete`
  String get setDelete {
    return Intl.message('Delete', name: 'setDelete', desc: '', args: []);
  }

  /// `Edit`
  String get setEdit {
    return Intl.message('Edit', name: 'setEdit', desc: '', args: []);
  }

  /// `Show`
  String get setShow {
    return Intl.message('Show', name: 'setShow', desc: '', args: []);
  }

  /// `Hide`
  String get setHide {
    return Intl.message('Hide', name: 'setHide', desc: '', args: []);
  }

  /// `Select all`
  String get setSelectAll {
    return Intl.message('Select all', name: 'setSelectAll', desc: '', args: []);
  }

  /// `The rules stay. The master switch and “If nothing matches” go back to their defaults.`
  String get setNetRulesResetText {
    return Intl.message(
      'The rules stay. The master switch and “If nothing matches” go back to their defaults.',
      name: 'setNetRulesResetText',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi`
  String get setNetWifi {
    return Intl.message('Wi-Fi', name: 'setNetWifi', desc: '', args: []);
  }

  /// `Wi-Fi {ssid}`
  String setNetWifiNamed(Object ssid) {
    return Intl.message(
      'Wi-Fi $ssid',
      name: 'setNetWifiNamed',
      desc: '',
      args: [ssid],
    );
  }

  /// `No network`
  String get setNetNone {
    return Intl.message('No network', name: 'setNetNone', desc: '', args: []);
  }

  /// `Now: {network}`
  String setNetNow(Object network) {
    return Intl.message(
      'Now: $network',
      name: 'setNetNow',
      desc: '',
      args: [network],
    );
  }

  /// `Rule {number}: {action}`
  String setNetNowRule(Object number, Object action) {
    return Intl.message(
      'Rule $number: $action',
      name: 'setNetNowRule',
      desc: '',
      args: [number, action],
    );
  }

  /// `Nothing matched: {action}`
  String setNetNowDefault(Object action) {
    return Intl.message(
      'Nothing matched: $action',
      name: 'setNetNowDefault',
      desc: '',
      args: [action],
    );
  }

  /// `turn the VPN on`
  String get setNetActionOn {
    return Intl.message(
      'turn the VPN on',
      name: 'setNetActionOn',
      desc: '',
      args: [],
    );
  }

  /// `turn the VPN off`
  String get setNetActionOff {
    return Intl.message(
      'turn the VPN off',
      name: 'setNetActionOff',
      desc: '',
      args: [],
    );
  }

  /// `leave the VPN as is`
  String get setNetActionLeave {
    return Intl.message(
      'leave the VPN as is',
      name: 'setNetActionLeave',
      desc: '',
      args: [],
    );
  }

  /// `Manual until the network changes`
  String get setNetManualTitle {
    return Intl.message(
      'Manual until the network changes',
      name: 'setNetManualTitle',
      desc: '',
      args: [],
    );
  }

  /// `The VPN was turned on by hand`
  String get setNetManualVpnOn {
    return Intl.message(
      'The VPN was turned on by hand',
      name: 'setNetManualVpnOn',
      desc: '',
      args: [],
    );
  }

  /// `The VPN was turned off by hand`
  String get setNetManualVpnOff {
    return Intl.message(
      'The VPN was turned off by hand',
      name: 'setNetManualVpnOff',
      desc: '',
      args: [],
    );
  }

  /// `The profile was picked by hand`
  String get setNetManualProfile {
    return Intl.message(
      'The profile was picked by hand',
      name: 'setNetManualProfile',
      desc: '',
      args: [],
    );
  }

  /// `Resume automation`
  String get setNetResume {
    return Intl.message(
      'Resume automation',
      name: 'setNetResume',
      desc: '',
      args: [],
    );
  }

  /// `Location access is needed to see the Wi-Fi name`
  String get setNetLocationNeeded {
    return Intl.message(
      'Location access is needed to see the Wi-Fi name',
      name: 'setNetLocationNeeded',
      desc: '',
      args: [],
    );
  }

  /// `Turn on location to see the Wi-Fi name`
  String get setNetLocationOff {
    return Intl.message(
      'Turn on location to see the Wi-Fi name',
      name: 'setNetLocationOff',
      desc: '',
      args: [],
    );
  }

  /// `Rule {number}`
  String setNetRuleN(Object number) {
    return Intl.message(
      'Rule $number',
      name: 'setNetRuleN',
      desc: '',
      args: [number],
    );
  }

  /// `Edit rule {number}`
  String setNetRuleEdit(Object number) {
    return Intl.message(
      'Edit rule $number',
      name: 'setNetRuleEdit',
      desc: '',
      args: [number],
    );
  }

  /// `matched`
  String get setNetRuleMatched {
    return Intl.message(
      'matched',
      name: 'setNetRuleMatched',
      desc: '',
      args: [],
    );
  }

  /// `or`
  String get setNetJoinOr {
    return Intl.message('or', name: 'setNetJoinOr', desc: '', args: []);
  }

  /// `and`
  String get setNetJoinAnd {
    return Intl.message('and', name: 'setNetJoinAnd', desc: '', args: []);
  }

  /// `VPN on`
  String get setNetVpnOn {
    return Intl.message('VPN on', name: 'setNetVpnOn', desc: '', args: []);
  }

  /// `VPN off`
  String get setNetVpnOff {
    return Intl.message('VPN off', name: 'setNetVpnOff', desc: '', args: []);
  }

  /// `VPN as is`
  String get setNetVpnLeave {
    return Intl.message(
      'VPN as is',
      name: 'setNetVpnLeave',
      desc: '',
      args: [],
    );
  }

  /// `Rule not recognised`
  String get setNetRuleInvalid {
    return Intl.message(
      'Rule not recognised',
      name: 'setNetRuleInvalid',
      desc: '',
      args: [],
    );
  }

  /// `No rules yet`
  String get setNetRulesEmpty {
    return Intl.message(
      'No rules yet',
      name: 'setNetRulesEmpty',
      desc: '',
      args: [],
    );
  }

  /// `For example: turn the VPN off on home Wi-Fi and on in mobile data.`
  String get setNetRulesEmptyText {
    return Intl.message(
      'For example: turn the VPN off on home Wi-Fi and on in mobile data.',
      name: 'setNetRulesEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `An exact network beats a general rule; when equally exact, top to bottom.`
  String get setNetOrderHint {
    return Intl.message(
      'An exact network beats a general rule; when equally exact, top to bottom.',
      name: 'setNetOrderHint',
      desc: '',
      args: [],
    );
  }

  /// `If nothing matches`
  String get setNetDefaultSection {
    return Intl.message(
      'If nothing matches',
      name: 'setNetDefaultSection',
      desc: '',
      args: [],
    );
  }

  /// `Turn on`
  String get setNetTurnOn {
    return Intl.message('Turn on', name: 'setNetTurnOn', desc: '', args: []);
  }

  /// `Turn off`
  String get setNetTurnOff {
    return Intl.message('Turn off', name: 'setNetTurnOff', desc: '', args: []);
  }

  /// `Leave as is`
  String get setNetLeave {
    return Intl.message('Leave as is', name: 'setNetLeave', desc: '', args: []);
  }

  /// `not {condition}`
  String setNetNot(Object condition) {
    return Intl.message(
      'not $condition',
      name: 'setNetNot',
      desc: '',
      args: [condition],
    );
  }

  /// `Profile {name}`
  String setNetProfileIs(Object name) {
    return Intl.message(
      'Profile $name',
      name: 'setNetProfileIs',
      desc: '',
      args: [name],
    );
  }

  /// `New rule`
  String get setNetRuleNew {
    return Intl.message('New rule', name: 'setNetRuleNew', desc: '', args: []);
  }

  /// `Name`
  String get setNetRuleName {
    return Intl.message('Name', name: 'setNetRuleName', desc: '', args: []);
  }

  /// `Optional`
  String get setNetRuleNameHint {
    return Intl.message(
      'Optional',
      name: 'setNetRuleNameHint',
      desc: '',
      args: [],
    );
  }

  /// `If`
  String get setNetIf {
    return Intl.message('If', name: 'setNetIf', desc: '', args: []);
  }

  /// `OR`
  String get setNetOr {
    return Intl.message('OR', name: 'setNetOr', desc: '', args: []);
  }

  /// `AND`
  String get setNetAnd {
    return Intl.message('AND', name: 'setNetAnd', desc: '', args: []);
  }

  /// `Condition`
  String get setNetAddCondition {
    return Intl.message(
      'Condition',
      name: 'setNetAddCondition',
      desc: '',
      args: [],
    );
  }

  /// `This network: {network}`
  String setNetThisNetwork(Object network) {
    return Intl.message(
      'This network: $network',
      name: 'setNetThisNetwork',
      desc: '',
      args: [network],
    );
  }

  /// `OR — any condition is enough, AND — all are needed.`
  String get setNetMatchHint {
    return Intl.message(
      'OR — any condition is enough, AND — all are needed.',
      name: 'setNetMatchHint',
      desc: '',
      args: [],
    );
  }

  /// `VPN`
  String get setNetVpn {
    return Intl.message('VPN', name: 'setNetVpn', desc: '', args: []);
  }

  /// `Profile`
  String get setNetProfile {
    return Intl.message('Profile', name: 'setNetProfile', desc: '', args: []);
  }

  /// `Do not switch`
  String get setNetProfileKeep {
    return Intl.message(
      'Do not switch',
      name: 'setNetProfileKeep',
      desc: '',
      args: [],
    );
  }

  /// `Add at least one condition.`
  String get setNetProblemNoConditions {
    return Intl.message(
      'Add at least one condition.',
      name: 'setNetProblemNoConditions',
      desc: '',
      args: [],
    );
  }

  /// `The rule changes nothing: pick a VPN action or a profile.`
  String get setNetProblemNoop {
    return Intl.message(
      'The rule changes nothing: pick a VPN action or a profile.',
      name: 'setNetProblemNoop',
      desc: '',
      args: [],
    );
  }

  /// `Condition`
  String get setNetConditionTitle {
    return Intl.message(
      'Condition',
      name: 'setNetConditionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi by name`
  String get setNetKindWifiNamed {
    return Intl.message(
      'Wi-Fi by name',
      name: 'setNetKindWifiNamed',
      desc: '',
      args: [],
    );
  }

  /// `Active profile`
  String get setNetKindProfile {
    return Intl.message(
      'Active profile',
      name: 'setNetKindProfile',
      desc: '',
      args: [],
    );
  }

  /// `Inverted`
  String get setNetNegate {
    return Intl.message('Inverted', name: 'setNetNegate', desc: '', args: []);
  }

  /// `Matches when the condition is not met`
  String get setNetNegateDesc {
    return Intl.message(
      'Matches when the condition is not met',
      name: 'setNetNegateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Network name (SSID)`
  String get setNetSsid {
    return Intl.message(
      'Network name (SSID)',
      name: 'setNetSsid',
      desc: '',
      args: [],
    );
  }

  /// `Exact`
  String get setNetMatchExact {
    return Intl.message('Exact', name: 'setNetMatchExact', desc: '', args: []);
  }

  /// `Starts with`
  String get setNetMatchPrefix {
    return Intl.message(
      'Starts with',
      name: 'setNetMatchPrefix',
      desc: '',
      args: [],
    );
  }

  /// `Contains`
  String get setNetMatchContains {
    return Intl.message(
      'Contains',
      name: 'setNetMatchContains',
      desc: '',
      args: [],
    );
  }

  /// `The theme, accent, background, text size and language go back to their defaults.`
  String get setAppearanceResetText {
    return Intl.message(
      'The theme, accent, background, text size and language go back to their defaults.',
      name: 'setAppearanceResetText',
      desc: '',
      args: [],
    );
  }

  /// `Theme`
  String get setSectionTheme {
    return Intl.message('Theme', name: 'setSectionTheme', desc: '', args: []);
  }

  /// `Accent`
  String get setSectionAccent {
    return Intl.message('Accent', name: 'setSectionAccent', desc: '', args: []);
  }

  /// `From wallpaper`
  String get setAccentWallpaper {
    return Intl.message(
      'From wallpaper',
      name: 'setAccentWallpaper',
      desc: '',
      args: [],
    );
  }

  /// `Material You: the colour comes from the wallpaper`
  String get setAccentWallpaperDesc {
    return Intl.message(
      'Material You: the colour comes from the wallpaper',
      name: 'setAccentWallpaperDesc',
      desc: '',
      args: [],
    );
  }

  /// `Colour: {name}`
  String setAccentColor(Object name) {
    return Intl.message(
      'Colour: $name',
      name: 'setAccentColor',
      desc: '',
      args: [name],
    );
  }

  /// `coral`
  String get setColorCoral {
    return Intl.message('coral', name: 'setColorCoral', desc: '', args: []);
  }

  /// `red`
  String get setColorRed {
    return Intl.message('red', name: 'setColorRed', desc: '', args: []);
  }

  /// `orange`
  String get setColorOrange {
    return Intl.message('orange', name: 'setColorOrange', desc: '', args: []);
  }

  /// `brown`
  String get setColorBrown {
    return Intl.message('brown', name: 'setColorBrown', desc: '', args: []);
  }

  /// `yellow`
  String get setColorYellow {
    return Intl.message('yellow', name: 'setColorYellow', desc: '', args: []);
  }

  /// `green`
  String get setColorGreen {
    return Intl.message('green', name: 'setColorGreen', desc: '', args: []);
  }

  /// `teal`
  String get setColorTeal {
    return Intl.message('teal', name: 'setColorTeal', desc: '', args: []);
  }

  /// `light blue`
  String get setColorLightBlue {
    return Intl.message(
      'light blue',
      name: 'setColorLightBlue',
      desc: '',
      args: [],
    );
  }

  /// `blue`
  String get setColorBlue {
    return Intl.message('blue', name: 'setColorBlue', desc: '', args: []);
  }

  /// `purple`
  String get setColorPurple {
    return Intl.message('purple', name: 'setColorPurple', desc: '', args: []);
  }

  /// `pink`
  String get setColorPink {
    return Intl.message('pink', name: 'setColorPink', desc: '', args: []);
  }

  /// `grey`
  String get setColorGrey {
    return Intl.message('grey', name: 'setColorGrey', desc: '', args: []);
  }

  /// `white`
  String get setColorWhite {
    return Intl.message('white', name: 'setColorWhite', desc: '', args: []);
  }

  /// `black`
  String get setColorBlack {
    return Intl.message('black', name: 'setColorBlack', desc: '', args: []);
  }

  /// `Custom colour`
  String get setAccentCustom {
    return Intl.message(
      'Custom colour',
      name: 'setAccentCustom',
      desc: '',
      args: [],
    );
  }

  /// `Hue`
  String get setAccentHue {
    return Intl.message('Hue', name: 'setAccentHue', desc: '', args: []);
  }

  /// `Saturation`
  String get setAccentSaturation {
    return Intl.message(
      'Saturation',
      name: 'setAccentSaturation',
      desc: '',
      args: [],
    );
  }

  /// `Brightness`
  String get setAccentBrightness {
    return Intl.message(
      'Brightness',
      name: 'setAccentBrightness',
      desc: '',
      args: [],
    );
  }

  /// `Screen`
  String get setSectionScreen {
    return Intl.message('Screen', name: 'setSectionScreen', desc: '', args: []);
  }

  /// `Black background`
  String get setPureBlack {
    return Intl.message(
      'Black background',
      name: 'setPureBlack',
      desc: '',
      args: [],
    );
  }

  /// `For OLED screens`
  String get setPureBlackDesc {
    return Intl.message(
      'For OLED screens',
      name: 'setPureBlackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Custom text size`
  String get setTextScale {
    return Intl.message(
      'Custom text size',
      name: 'setTextScale',
      desc: '',
      args: [],
    );
  }

  /// `Now as in the system`
  String get setTextScaleSystem {
    return Intl.message(
      'Now as in the system',
      name: 'setTextScaleSystem',
      desc: '',
      args: [],
    );
  }

  /// `Now {percent}%`
  String setTextScaleValue(Object percent) {
    return Intl.message(
      'Now $percent%',
      name: 'setTextScaleValue',
      desc: '',
      args: [percent],
    );
  }

  /// `Pirate icon`
  String get setPirateIcon {
    return Intl.message(
      'Pirate icon',
      name: 'setPirateIcon',
      desc: '',
      args: [],
    );
  }

  /// `Captain Flint on the home screen`
  String get setPirateIconDesc {
    return Intl.message(
      'Captain Flint on the home screen',
      name: 'setPirateIconDesc',
      desc: '',
      args: [],
    );
  }

  /// `Language`
  String get setLanguage {
    return Intl.message('Language', name: 'setLanguage', desc: '', args: []);
  }

  /// `The restore strategy and WebDAV data in backups go back to their defaults. The WebDAV link stays.`
  String get setBackupResetText {
    return Intl.message(
      'The restore strategy and WebDAV data in backups go back to their defaults. The WebDAV link stays.',
      name: 'setBackupResetText',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV`
  String get setSectionWebdav {
    return Intl.message('WebDAV', name: 'setSectionWebdav', desc: '', args: []);
  }

  /// `Not linked`
  String get setWebdavNotBound {
    return Intl.message(
      'Not linked',
      name: 'setWebdavNotBound',
      desc: '',
      args: [],
    );
  }

  /// `The backup is kept on your WebDAV server: address, login, password`
  String get setWebdavHint {
    return Intl.message(
      'The backup is kept on your WebDAV server: address, login, password',
      name: 'setWebdavHint',
      desc: '',
      args: [],
    );
  }

  /// `Link`
  String get setWebdavBind {
    return Intl.message('Link', name: 'setWebdavBind', desc: '', args: []);
  }

  /// `Edit`
  String get setWebdavEdit {
    return Intl.message('Edit', name: 'setWebdavEdit', desc: '', args: []);
  }

  /// `Checking the connection…`
  String get setWebdavChecking {
    return Intl.message(
      'Checking the connection…',
      name: 'setWebdavChecking',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get setWebdavOnline {
    return Intl.message(
      'Connected',
      name: 'setWebdavOnline',
      desc: '',
      args: [],
    );
  }

  /// `No connection`
  String get setWebdavOffline {
    return Intl.message(
      'No connection',
      name: 'setWebdavOffline',
      desc: '',
      args: [],
    );
  }

  /// `Back up to WebDAV`
  String get setWebdavBackup {
    return Intl.message(
      'Back up to WebDAV',
      name: 'setWebdavBackup',
      desc: '',
      args: [],
    );
  }

  /// `Restore from WebDAV`
  String get setWebdavRestore {
    return Intl.message(
      'Restore from WebDAV',
      name: 'setWebdavRestore',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV server`
  String get setWebdavTitle {
    return Intl.message(
      'WebDAV server',
      name: 'setWebdavTitle',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get setWebdavAddress {
    return Intl.message(
      'Address',
      name: 'setWebdavAddress',
      desc: '',
      args: [],
    );
  }

  /// `For example, https://dav.example.com/remote.php/dav`
  String get setWebdavAddressHelp {
    return Intl.message(
      'For example, https://dav.example.com/remote.php/dav',
      name: 'setWebdavAddressHelp',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get setWebdavUser {
    return Intl.message('Login', name: 'setWebdavUser', desc: '', args: []);
  }

  /// `Password`
  String get setWebdavPassword {
    return Intl.message(
      'Password',
      name: 'setWebdavPassword',
      desc: '',
      args: [],
    );
  }

  /// `File name`
  String get setWebdavFile {
    return Intl.message('File name', name: 'setWebdavFile', desc: '', args: []);
  }

  /// `Unlink`
  String get setWebdavUnbind {
    return Intl.message('Unlink', name: 'setWebdavUnbind', desc: '', args: []);
  }

  /// `Unlink WebDAV?`
  String get setWebdavUnbindConfirm {
    return Intl.message(
      'Unlink WebDAV?',
      name: 'setWebdavUnbindConfirm',
      desc: '',
      args: [],
    );
  }

  /// `The backups on the server stay.`
  String get setWebdavUnbindText {
    return Intl.message(
      'The backups on the server stay.',
      name: 'setWebdavUnbindText',
      desc: '',
      args: [],
    );
  }

  /// `On the phone`
  String get setSectionPhone {
    return Intl.message(
      'On the phone',
      name: 'setSectionPhone',
      desc: '',
      args: [],
    );
  }

  /// `Make a backup`
  String get setBackupMake {
    return Intl.message(
      'Make a backup',
      name: 'setBackupMake',
      desc: '',
      args: [],
    );
  }

  /// `Restore from a file`
  String get setBackupRestoreFile {
    return Intl.message(
      'Restore from a file',
      name: 'setBackupRestoreFile',
      desc: '',
      args: [],
    );
  }

  /// `Backup saved`
  String get setBackupDone {
    return Intl.message(
      'Backup saved',
      name: 'setBackupDone',
      desc: '',
      args: [],
    );
  }

  /// `Data restored`
  String get setRestoreDone {
    return Intl.message(
      'Data restored',
      name: 'setRestoreDone',
      desc: '',
      args: [],
    );
  }

  /// `Data restored, but the core did not take it and keeps the previous config: {reason}`
  String setRestoreNotApplied(Object reason) {
    return Intl.message(
      'Data restored, but the core did not take it and keeps the previous config: $reason',
      name: 'setRestoreNotApplied',
      desc: '',
      args: [reason],
    );
  }

  /// `A restore was cut off and could not be finished, so the data is half restored: {reason}. Start the app again to finish it.`
  String restoreNotFinished(Object reason) {
    return Intl.message(
      'A restore was cut off and could not be finished, so the data is half restored: $reason. Start the app again to finish it.',
      name: 'restoreNotFinished',
      desc: '',
      args: [reason],
    );
  }

  /// `When restoring`
  String get setSectionRestore {
    return Intl.message(
      'When restoring',
      name: 'setSectionRestore',
      desc: '',
      args: [],
    );
  }

  /// `Merge`
  String get setRestoreMerge {
    return Intl.message('Merge', name: 'setRestoreMerge', desc: '', args: []);
  }

  /// `Replace`
  String get setRestoreReplace {
    return Intl.message(
      'Replace',
      name: 'setRestoreReplace',
      desc: '',
      args: [],
    );
  }

  /// `Merge adds the backup's profiles, scripts and rules to the current ones. Replace deletes the current ones. When restoring “Everything”, settings come from the backup either way.`
  String get setRestoreHint {
    return Intl.message(
      'Merge adds the backup\'s profiles, scripts and rules to the current ones. Replace deletes the current ones. When restoring “Everything”, settings come from the backup either way.',
      name: 'setRestoreHint',
      desc: '',
      args: [],
    );
  }

  /// `Include WebDAV details in backups`
  String get setIncludeDav {
    return Intl.message(
      'Include WebDAV details in backups',
      name: 'setIncludeDav',
      desc: '',
      args: [],
    );
  }

  /// `The WebDAV password ends up in the backup file`
  String get setIncludeDavWarn {
    return Intl.message(
      'The WebDAV password ends up in the backup file',
      name: 'setIncludeDavWarn',
      desc: '',
      args: [],
    );
  }

  /// `Move over from another Flint build`
  String get setTransfer {
    return Intl.message(
      'Move over from another Flint build',
      name: 'setTransfer',
      desc: '',
      args: [],
    );
  }

  /// `From {app} on this phone`
  String setTransferDesc(Object app) {
    return Intl.message(
      'From $app on this phone',
      name: 'setTransferDesc',
      desc: '',
      args: [app],
    );
  }

  /// `Move over`
  String get setTransferAction {
    return Intl.message(
      'Move over',
      name: 'setTransferAction',
      desc: '',
      args: [],
    );
  }

  /// `What to restore`
  String get setRestoreWhatTitle {
    return Intl.message(
      'What to restore',
      name: 'setRestoreWhatTitle',
      desc: '',
      args: [],
    );
  }

  /// `Everything`
  String get setRestoreAll {
    return Intl.message(
      'Everything',
      name: 'setRestoreAll',
      desc: '',
      args: [],
    );
  }

  /// `Profiles and rules; settings are replaced by the backup's`
  String get setRestoreAllDesc {
    return Intl.message(
      'Profiles and rules; settings are replaced by the backup\'s',
      name: 'setRestoreAllDesc',
      desc: '',
      args: [],
    );
  }

  /// `Profiles only`
  String get setRestoreProfiles {
    return Intl.message(
      'Profiles only',
      name: 'setRestoreProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Settings stay as they are`
  String get setRestoreProfilesDesc {
    return Intl.message(
      'Settings stay as they are',
      name: 'setRestoreProfilesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Backup password`
  String get setPassphraseBackupTitle {
    return Intl.message(
      'Backup password',
      name: 'setPassphraseBackupTitle',
      desc: '',
      args: [],
    );
  }

  /// `The WebDAV backup is encrypted. It cannot be restored without this password.`
  String get setPassphraseBackupText {
    return Intl.message(
      'The WebDAV backup is encrypted. It cannot be restored without this password.',
      name: 'setPassphraseBackupText',
      desc: '',
      args: [],
    );
  }

  /// `Backup password`
  String get setPassphraseRestoreTitle {
    return Intl.message(
      'Backup password',
      name: 'setPassphraseRestoreTitle',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get setPassphrase {
    return Intl.message('Password', name: 'setPassphrase', desc: '', args: []);
  }

  /// `Repeat the password`
  String get setPassphraseRepeat {
    return Intl.message(
      'Repeat the password',
      name: 'setPassphraseRepeat',
      desc: '',
      args: [],
    );
  }

  /// `The passwords do not match`
  String get setErrorPassphraseMismatch {
    return Intl.message(
      'The passwords do not match',
      name: 'setErrorPassphraseMismatch',
      desc: '',
      args: [],
    );
  }

  /// `The tunnel, DNS, site detection, core, geo databases, behaviour and logging go back to their defaults. Rules, scripts and profiles stay.`
  String get setAdvancedResetText {
    return Intl.message(
      'The tunnel, DNS, site detection, core, geo databases, behaviour and logging go back to their defaults. Rules, scripts and profiles stay.',
      name: 'setAdvancedResetText',
      desc: '',
      args: [],
    );
  }

  /// `Network and core`
  String get setSectionNetCore {
    return Intl.message(
      'Network and core',
      name: 'setSectionNetCore',
      desc: '',
      args: [],
    );
  }

  /// `Tunnel`
  String get setTunnel {
    return Intl.message('Tunnel', name: 'setTunnel', desc: '', args: []);
  }

  /// `Stack {stack} · MTU {mtu}`
  String setTunnelSummary(Object stack, Object mtu) {
    return Intl.message(
      'Stack $stack · MTU $mtu',
      name: 'setTunnelSummary',
      desc: '',
      args: [stack, mtu],
    );
  }

  /// `DNS`
  String get setDns {
    return Intl.message('DNS', name: 'setDns', desc: '', args: []);
  }

  /// `Own · {mode}`
  String setDnsOwn(Object mode) {
    return Intl.message(
      'Own · $mode',
      name: 'setDnsOwn',
      desc: '',
      args: [mode],
    );
  }

  /// `From the profile`
  String get setDnsProfile {
    return Intl.message(
      'From the profile',
      name: 'setDnsProfile',
      desc: '',
      args: [],
    );
  }

  /// `Site detection`
  String get setSniffer {
    return Intl.message(
      'Site detection',
      name: 'setSniffer',
      desc: '',
      args: [],
    );
  }

  /// `Core`
  String get setCore {
    return Intl.message('Core', name: 'setCore', desc: '', args: []);
  }

  /// `Geo databases`
  String get setGeodata {
    return Intl.message(
      'Geo databases',
      name: 'setGeodata',
      desc: '',
      args: [],
    );
  }

  /// `Not updated automatically`
  String get setGeoSummaryOff {
    return Intl.message(
      'Not updated automatically',
      name: 'setGeoSummaryOff',
      desc: '',
      args: [],
    );
  }

  /// `Updated daily`
  String get setGeoSummaryDaily {
    return Intl.message(
      'Updated daily',
      name: 'setGeoSummaryDaily',
      desc: '',
      args: [],
    );
  }

  /// `Updated every 3 days`
  String get setGeoSummaryEvery3Days {
    return Intl.message(
      'Updated every 3 days',
      name: 'setGeoSummaryEvery3Days',
      desc: '',
      args: [],
    );
  }

  /// `Updated weekly`
  String get setGeoSummaryWeekly {
    return Intl.message(
      'Updated weekly',
      name: 'setGeoSummaryWeekly',
      desc: '',
      args: [],
    );
  }

  /// `Rules for all profiles`
  String get setGlobalRules {
    return Intl.message(
      'Rules for all profiles',
      name: 'setGlobalRules',
      desc: '',
      args: [],
    );
  }

  /// `No rules`
  String get setRulesNone {
    return Intl.message('No rules', name: 'setRulesNone', desc: '', args: []);
  }

  /// `{count, plural, =1{1 rule} other{{count} rules}}`
  String setRulesCount(num count) {
    return Intl.plural(
      count,
      one: '1 rule',
      other: '$count rules',
      name: 'setRulesCount',
      desc: '',
      args: [count],
    );
  }

  /// `Scripts`
  String get setScripts {
    return Intl.message('Scripts', name: 'setScripts', desc: '', args: []);
  }

  /// `No scripts`
  String get setScriptsNone {
    return Intl.message(
      'No scripts',
      name: 'setScriptsNone',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 script} other{{count} scripts}}`
  String setScriptsCount(num count) {
    return Intl.plural(
      count,
      one: '1 script',
      other: '$count scripts',
      name: 'setScriptsCount',
      desc: '',
      args: [count],
    );
  }

  /// `App`
  String get setSectionApp {
    return Intl.message('App', name: 'setSectionApp', desc: '', args: []);
  }

  /// `Behaviour`
  String get setBehavior {
    return Intl.message('Behaviour', name: 'setBehavior', desc: '', args: []);
  }

  /// `Node switch, “Back”`
  String get setBehaviorDesc {
    return Intl.message(
      'Node switch, “Back”',
      name: 'setBehaviorDesc',
      desc: '',
      args: [],
    );
  }

  /// `Logging`
  String get setLogging {
    return Intl.message('Logging', name: 'setLogging', desc: '', args: []);
  }

  /// `Core: {level}`
  String setLoggingSummary(Object level) {
    return Intl.message(
      'Core: $level',
      name: 'setLoggingSummary',
      desc: '',
      args: [level],
    );
  }

  /// `Developer`
  String get setDeveloper {
    return Intl.message('Developer', name: 'setDeveloper', desc: '', args: []);
  }

  /// `Developer mode turns off and this row leaves “Advanced”.`
  String get setDeveloperResetText {
    return Intl.message(
      'Developer mode turns off and this row leaves “Advanced”.',
      name: 'setDeveloperResetText',
      desc: '',
      args: [],
    );
  }

  /// `Checks`
  String get setSectionDevTools {
    return Intl.message(
      'Checks',
      name: 'setSectionDevTools',
      desc: '',
      args: [],
    );
  }

  /// `Reset all data`
  String get setClearData {
    return Intl.message(
      'Reset all data',
      name: 'setClearData',
      desc: '',
      args: [],
    );
  }

  /// `Reset all data?`
  String get setClearDataConfirm {
    return Intl.message(
      'Reset all data?',
      name: 'setClearDataConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Profiles, rules and settings are deleted for good. Flint starts from scratch.`
  String get setClearDataText {
    return Intl.message(
      'Profiles, rules and settings are deleted for good. Flint starts from scratch.',
      name: 'setClearDataText',
      desc: '',
      args: [],
    );
  }

  /// `IPv6, DNS hijacking, VPN bypass, stack, MTU and routing go back to their defaults.`
  String get setTunnelResetText {
    return Intl.message(
      'IPv6, DNS hijacking, VPN bypass, stack, MTU and routing go back to their defaults.',
      name: 'setTunnelResetText',
      desc: '',
      args: [],
    );
  }

  /// `IPv6`
  String get setIpv6 {
    return Intl.message('IPv6', name: 'setIpv6', desc: '', args: []);
  }

  /// `Pass IPv6 traffic through the tunnel`
  String get setIpv6Desc {
    return Intl.message(
      'Pass IPv6 traffic through the tunnel',
      name: 'setIpv6Desc',
      desc: '',
      args: [],
    );
  }

  /// `DNS hijacking`
  String get setDnsHijack {
    return Intl.message(
      'DNS hijacking',
      name: 'setDnsHijack',
      desc: '',
      args: [],
    );
  }

  /// `Answer apps' DNS queries itself`
  String get setDnsHijackDesc {
    return Intl.message(
      'Answer apps\' DNS queries itself',
      name: 'setDnsHijackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Apps may bypass the VPN`
  String get setAllowBypass {
    return Intl.message(
      'Apps may bypass the VPN',
      name: 'setAllowBypass',
      desc: '',
      args: [],
    );
  }

  /// `Apps can go around the VPN on their own`
  String get setAllowBypassDesc {
    return Intl.message(
      'Apps can go around the VPN on their own',
      name: 'setAllowBypassDesc',
      desc: '',
      args: [],
    );
  }

  /// `Stack`
  String get setSectionStack {
    return Intl.message('Stack', name: 'setSectionStack', desc: '', args: []);
  }

  /// `gvisor — its own network stack: more compatible, but slower.`
  String get setStackGvisor {
    return Intl.message(
      'gvisor — its own network stack: more compatible, but slower.',
      name: 'setStackGvisor',
      desc: '',
      args: [],
    );
  }

  /// `system — the system's stack: faster, but fails on some firmware.`
  String get setStackSystem {
    return Intl.message(
      'system — the system\'s stack: faster, but fails on some firmware.',
      name: 'setStackSystem',
      desc: '',
      args: [],
    );
  }

  /// `mixed — TCP through system, UDP through gvisor.`
  String get setStackMixed {
    return Intl.message(
      'mixed — TCP through system, UDP through gvisor.',
      name: 'setStackMixed',
      desc: '',
      args: [],
    );
  }

  /// `mips — mihomo's own light stack, the core's default: TCP and UDP in pure Go, newer than the rest.`
  String get setStackMips {
    return Intl.message(
      'mips — mihomo\'s own light stack, the core\'s default: TCP and UDP in pure Go, newer than the rest.',
      name: 'setStackMips',
      desc: '',
      args: [],
    );
  }

  /// `MTU`
  String get setSectionMtu {
    return Intl.message('MTU', name: 'setSectionMtu', desc: '', args: []);
  }

  /// `Custom`
  String get setMtuCustom {
    return Intl.message('Custom', name: 'setMtuCustom', desc: '', args: []);
  }

  /// `Custom · {mtu}`
  String setMtuCustomValue(Object mtu) {
    return Intl.message(
      'Custom · $mtu',
      name: 'setMtuCustomValue',
      desc: '',
      args: [mtu],
    );
  }

  /// `Edit the custom MTU`
  String get setMtuEdit {
    return Intl.message(
      'Edit the custom MTU',
      name: 'setMtuEdit',
      desc: '',
      args: [],
    );
  }

  /// `Smaller is safer on mobile networks and tunnels, bigger is faster at home.`
  String get setMtuHint {
    return Intl.message(
      'Smaller is safer on mobile networks and tunnels, bigger is faster at home.',
      name: 'setMtuHint',
      desc: '',
      args: [],
    );
  }

  /// `Custom MTU`
  String get setMtuTitle {
    return Intl.message('Custom MTU', name: 'setMtuTitle', desc: '', args: []);
  }

  /// `From {min} to {max}`
  String setMtuRange(Object min, Object max) {
    return Intl.message(
      'From $min to $max',
      name: 'setMtuRange',
      desc: '',
      args: [min, max],
    );
  }

  /// `Routing`
  String get setSectionRouting {
    return Intl.message(
      'Routing',
      name: 'setSectionRouting',
      desc: '',
      args: [],
    );
  }

  /// `From the profile`
  String get setRouteConfig {
    return Intl.message(
      'From the profile',
      name: 'setRouteConfig',
      desc: '',
      args: [],
    );
  }

  /// `Bypass private networks`
  String get setRouteBypassPrivate {
    return Intl.message(
      'Bypass private networks',
      name: 'setRouteBypassPrivate',
      desc: '',
      args: [],
    );
  }

  /// `The addresses in the list below go into the tunnel; an empty list sends all traffic.`
  String get setRouteConfigHint {
    return Intl.message(
      'The addresses in the list below go into the tunnel; an empty list sends all traffic.',
      name: 'setRouteConfigHint',
      desc: '',
      args: [],
    );
  }

  /// `Local networks (192.168.*, 10.* and others) go around the tunnel.`
  String get setRouteBypassHint {
    return Intl.message(
      'Local networks (192.168.*, 10.* and others) go around the tunnel.',
      name: 'setRouteBypassHint',
      desc: '',
      args: [],
    );
  }

  /// `Route addresses`
  String get setRouteAddress {
    return Intl.message(
      'Route addresses',
      name: 'setRouteAddress',
      desc: '',
      args: [],
    );
  }

  /// `Which addresses to send into the tunnel`
  String get setRouteAddressDesc {
    return Intl.message(
      'Which addresses to send into the tunnel',
      name: 'setRouteAddressDesc',
      desc: '',
      args: [],
    );
  }

  /// `Not used while “Bypass private networks” is chosen`
  String get setRouteAddressOff {
    return Intl.message(
      'Not used while “Bypass private networks” is chosen',
      name: 'setRouteAddressOff',
      desc: '',
      args: [],
    );
  }

  /// `An empty list sends all traffic into the tunnel.`
  String get setRouteAddressHint {
    return Intl.message(
      'An empty list sends all traffic into the tunnel.',
      name: 'setRouteAddressHint',
      desc: '',
      args: [],
    );
  }

  /// `Add a subnet`
  String get setRouteAddressAdd {
    return Intl.message(
      'Add a subnet',
      name: 'setRouteAddressAdd',
      desc: '',
      args: [],
    );
  }

  /// `Subnet (CIDR)`
  String get setRouteAddressField {
    return Intl.message(
      'Subnet (CIDR)',
      name: 'setRouteAddressField',
      desc: '',
      args: [],
    );
  }

  /// `All DNS settings go back to their defaults, and Flint overrides nothing in the profile's DNS.`
  String get setDnsResetText {
    return Intl.message(
      'All DNS settings go back to their defaults, and Flint overrides nothing in the profile\'s DNS.',
      name: 'setDnsResetText',
      desc: '',
      args: [],
    );
  }

  /// `Own DNS over the profile's`
  String get setDnsOverride {
    return Intl.message(
      'Own DNS over the profile\'s',
      name: 'setDnsOverride',
      desc: '',
      args: [],
    );
  }

  /// `Turn off to use the profile's DNS`
  String get setDnsOverrideDesc {
    return Intl.message(
      'Turn off to use the profile\'s DNS',
      name: 'setDnsOverrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `The profile's DNS is used.`
  String get setDnsUsingProfile {
    return Intl.message(
      'The profile\'s DNS is used.',
      name: 'setDnsUsingProfile',
      desc: '',
      args: [],
    );
  }

  /// `The profile sets no DNS, so Flint's DNS runs.`
  String get setDnsUsingFlint {
    return Intl.message(
      'The profile sets no DNS, so Flint\'s DNS runs.',
      name: 'setDnsUsingFlint',
      desc: '',
      args: [],
    );
  }

  /// `Mode`
  String get setSectionDnsMode {
    return Intl.message('Mode', name: 'setSectionDnsMode', desc: '', args: []);
  }

  /// `fakeIp — fastest: the app gets a stand-in address at once, and the server resolves the name.`
  String get setDnsModeFakeIp {
    return Intl.message(
      'fakeIp — fastest: the app gets a stand-in address at once, and the server resolves the name.',
      name: 'setDnsModeFakeIp',
      desc: '',
      args: [],
    );
  }

  /// `normal — plain DNS answers, no stand-in addresses.`
  String get setDnsModeNormal {
    return Intl.message(
      'normal — plain DNS answers, no stand-in addresses.',
      name: 'setDnsModeNormal',
      desc: '',
      args: [],
    );
  }

  /// `redirHost — real addresses, with the name checked against the rules.`
  String get setDnsModeRedirHost {
    return Intl.message(
      'redirHost — real addresses, with the name checked against the rules.',
      name: 'setDnsModeRedirHost',
      desc: '',
      args: [],
    );
  }

  /// `Name servers`
  String get setSectionNameservers {
    return Intl.message(
      'Name servers',
      name: 'setSectionNameservers',
      desc: '',
      args: [],
    );
  }

  /// `Add a server`
  String get setDnsAddServer {
    return Intl.message(
      'Add a server',
      name: 'setDnsAddServer',
      desc: '',
      args: [],
    );
  }

  /// `Server address`
  String get setDnsServerField {
    return Intl.message(
      'Server address',
      name: 'setDnsServerField',
      desc: '',
      args: [],
    );
  }

  /// `System`
  String get setDnsSystem {
    return Intl.message('System', name: 'setDnsSystem', desc: '', args: []);
  }

  /// `Plain DNS`
  String get setDnsPlain {
    return Intl.message('Plain DNS', name: 'setDnsPlain', desc: '', args: []);
  }

  /// `What to override`
  String get setDnsKeys {
    return Intl.message(
      'What to override',
      name: 'setDnsKeys',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{The 1 key} other{All {count} keys}}`
  String setDnsKeysAll(num count) {
    return Intl.plural(
      count,
      one: 'The 1 key',
      other: 'All $count keys',
      name: 'setDnsKeysAll',
      desc: '',
      args: [count],
    );
  }

  /// `{count} of {total}`
  String setDnsKeysSome(Object count, Object total) {
    return Intl.message(
      '$count of $total',
      name: 'setDnsKeysSome',
      desc: '',
      args: [count, total],
    );
  }

  /// `Nothing`
  String get setDnsKeysNone {
    return Intl.message('Nothing', name: 'setDnsKeysNone', desc: '', args: []);
  }

  /// `DNS · {count} of {total} ticked`
  String setDnsKeysCounter(Object count, Object total) {
    return Intl.message(
      'DNS · $count of $total ticked',
      name: 'setDnsKeysCounter',
      desc: '',
      args: [count, total],
    );
  }

  /// `Flint replaces only the ticked keys in the profile's DNS and takes the rest from the profile. A setting you change is ticked by itself.`
  String get setDnsKeysHint {
    return Intl.message(
      'Flint replaces only the ticked keys in the profile\'s DNS and takes the rest from the profile. A setting you change is ticked by itself.',
      name: 'setDnsKeysHint',
      desc: '',
      args: [],
    );
  }

  /// `Flint stops overriding the profile's DNS keys.`
  String get setDnsKeysResetText {
    return Intl.message(
      'Flint stops overriding the profile\'s DNS keys.',
      name: 'setDnsKeysResetText',
      desc: '',
      args: [],
    );
  }

  /// `More`
  String get setDnsMore {
    return Intl.message('More', name: 'setDnsMore', desc: '', args: []);
  }

  /// `Default and proxy servers, policies, the fake-ip filter, rules, system DNS`
  String get setDnsMoreDesc {
    return Intl.message(
      'Default and proxy servers, policies, the fake-ip filter, rules, system DNS',
      name: 'setDnsMoreDesc',
      desc: '',
      args: [],
    );
  }

  /// `Core DNS on`
  String get setDnsKeyEnable {
    return Intl.message(
      'Core DNS on',
      name: 'setDnsKeyEnable',
      desc: '',
      args: [],
    );
  }

  /// `DNS server address`
  String get setDnsKeyListen {
    return Intl.message(
      'DNS server address',
      name: 'setDnsKeyListen',
      desc: '',
      args: [],
    );
  }

  /// `HTTP/3 for DoH`
  String get setDnsKeyPreferH3 {
    return Intl.message(
      'HTTP/3 for DoH',
      name: 'setDnsKeyPreferH3',
      desc: '',
      args: [],
    );
  }

  /// `Own hosts`
  String get setDnsKeyUseHosts {
    return Intl.message(
      'Own hosts',
      name: 'setDnsKeyUseHosts',
      desc: '',
      args: [],
    );
  }

  /// `System hosts`
  String get setDnsKeyUseSystemHosts {
    return Intl.message(
      'System hosts',
      name: 'setDnsKeyUseSystemHosts',
      desc: '',
      args: [],
    );
  }

  /// `DNS by the rules`
  String get setDnsKeyRespectRules {
    return Intl.message(
      'DNS by the rules',
      name: 'setDnsKeyRespectRules',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 answers`
  String get setDnsKeyIpv6 {
    return Intl.message(
      'IPv6 answers',
      name: 'setDnsKeyIpv6',
      desc: '',
      args: [],
    );
  }

  /// `Bootstrap DNS`
  String get setDnsKeyDefaultNameserver {
    return Intl.message(
      'Bootstrap DNS',
      name: 'setDnsKeyDefaultNameserver',
      desc: '',
      args: [],
    );
  }

  /// `DNS mode`
  String get setDnsKeyEnhancedMode {
    return Intl.message(
      'DNS mode',
      name: 'setDnsKeyEnhancedMode',
      desc: '',
      args: [],
    );
  }

  /// `fake-ip range`
  String get setDnsKeyFakeIpRange {
    return Intl.message(
      'fake-ip range',
      name: 'setDnsKeyFakeIpRange',
      desc: '',
      args: [],
    );
  }

  /// `fake-ip exceptions`
  String get setDnsKeyFakeIpFilter {
    return Intl.message(
      'fake-ip exceptions',
      name: 'setDnsKeyFakeIpFilter',
      desc: '',
      args: [],
    );
  }

  /// `Server policy`
  String get setDnsKeyNameserverPolicy {
    return Intl.message(
      'Server policy',
      name: 'setDnsKeyNameserverPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Name servers`
  String get setDnsKeyNameserver {
    return Intl.message(
      'Name servers',
      name: 'setDnsKeyNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Policy for nodes`
  String get setDnsKeyProxyPolicy {
    return Intl.message(
      'Policy for nodes',
      name: 'setDnsKeyProxyPolicy',
      desc: '',
      args: [],
    );
  }

  /// `DNS for nodes`
  String get setDnsKeyProxyNameserver {
    return Intl.message(
      'DNS for nodes',
      name: 'setDnsKeyProxyNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Servers`
  String get setSectionServers {
    return Intl.message(
      'Servers',
      name: 'setSectionServers',
      desc: '',
      args: [],
    );
  }

  /// `Bootstrap servers`
  String get setDnsDefaultNameserver {
    return Intl.message(
      'Bootstrap servers',
      name: 'setDnsDefaultNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Resolve the addresses of other name servers; IPs only`
  String get setDnsDefaultNameserverDesc {
    return Intl.message(
      'Resolve the addresses of other name servers; IPs only',
      name: 'setDnsDefaultNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Servers for node addresses`
  String get setDnsProxyNameserver {
    return Intl.message(
      'Servers for node addresses',
      name: 'setDnsProxyNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Resolve the domains of proxy servers`
  String get setDnsProxyNameserverDesc {
    return Intl.message(
      'Resolve the domains of proxy servers',
      name: 'setDnsProxyNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Name server policy`
  String get setDnsPolicy {
    return Intl.message(
      'Name server policy',
      name: 'setDnsPolicy',
      desc: '',
      args: [],
    );
  }

  /// `A server of its own for some domains`
  String get setDnsPolicyDesc {
    return Intl.message(
      'A server of its own for some domains',
      name: 'setDnsPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Policy for node addresses`
  String get setDnsProxyPolicy {
    return Intl.message(
      'Policy for node addresses',
      name: 'setDnsProxyPolicy',
      desc: '',
      args: [],
    );
  }

  /// `A server of its own for node domains`
  String get setDnsProxyPolicyDesc {
    return Intl.message(
      'A server of its own for node domains',
      name: 'setDnsProxyPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Add an entry`
  String get setDnsPolicyAdd {
    return Intl.message(
      'Add an entry',
      name: 'setDnsPolicyAdd',
      desc: '',
      args: [],
    );
  }

  /// `Domain or set (geosite:…)`
  String get setDnsPolicyKey {
    return Intl.message(
      'Domain or set (geosite:…)',
      name: 'setDnsPolicyKey',
      desc: '',
      args: [],
    );
  }

  /// `Servers, comma-separated`
  String get setDnsPolicyValue {
    return Intl.message(
      'Servers, comma-separated',
      name: 'setDnsPolicyValue',
      desc: '',
      args: [],
    );
  }

  /// `fake-ip`
  String get setSectionFakeIp {
    return Intl.message(
      'fake-ip',
      name: 'setSectionFakeIp',
      desc: '',
      args: [],
    );
  }

  /// `fake-ip exceptions`
  String get setDnsFakeIpFilter {
    return Intl.message(
      'fake-ip exceptions',
      name: 'setDnsFakeIpFilter',
      desc: '',
      args: [],
    );
  }

  /// `These domains get real addresses`
  String get setDnsFakeIpFilterDesc {
    return Intl.message(
      'These domains get real addresses',
      name: 'setDnsFakeIpFilterDesc',
      desc: '',
      args: [],
    );
  }

  /// `Add a domain`
  String get setDnsFakeIpFilterAdd {
    return Intl.message(
      'Add a domain',
      name: 'setDnsFakeIpFilterAdd',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get setDnsDomainField {
    return Intl.message(
      'Domain',
      name: 'setDnsDomainField',
      desc: '',
      args: [],
    );
  }

  /// `fake-ip range`
  String get setDnsFakeIpRange {
    return Intl.message(
      'fake-ip range',
      name: 'setDnsFakeIpRange',
      desc: '',
      args: [],
    );
  }

  /// `Behaviour`
  String get setSectionBehavior {
    return Intl.message(
      'Behaviour',
      name: 'setSectionBehavior',
      desc: '',
      args: [],
    );
  }

  /// `DNS by the rules`
  String get setDnsRespectRules {
    return Intl.message(
      'DNS by the rules',
      name: 'setDnsRespectRules',
      desc: '',
      args: [],
    );
  }

  /// `Queries to name servers follow the profile's rules`
  String get setDnsRespectRulesDesc {
    return Intl.message(
      'Queries to name servers follow the profile\'s rules',
      name: 'setDnsRespectRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Add the system DNS`
  String get setDnsAppendSystem {
    return Intl.message(
      'Add the system DNS',
      name: 'setDnsAppendSystem',
      desc: '',
      args: [],
    );
  }

  /// `The system server goes to the end of the name servers`
  String get setDnsAppendSystemDesc {
    return Intl.message(
      'The system server goes to the end of the name servers',
      name: 'setDnsAppendSystemDesc',
      desc: '',
      args: [],
    );
  }

  /// `HTTP/3 for DoH`
  String get setDnsPreferH3 {
    return Intl.message(
      'HTTP/3 for DoH',
      name: 'setDnsPreferH3',
      desc: '',
      args: [],
    );
  }

  /// `Own hosts`
  String get setDnsUseHosts {
    return Intl.message(
      'Own hosts',
      name: 'setDnsUseHosts',
      desc: '',
      args: [],
    );
  }

  /// `Answer from “Core › Own addresses”`
  String get setDnsUseHostsDesc {
    return Intl.message(
      'Answer from “Core › Own addresses”',
      name: 'setDnsUseHostsDesc',
      desc: '',
      args: [],
    );
  }

  /// `System hosts`
  String get setDnsUseSystemHosts {
    return Intl.message(
      'System hosts',
      name: 'setDnsUseSystemHosts',
      desc: '',
      args: [],
    );
  }

  /// `Core DNS`
  String get setDnsEnable {
    return Intl.message('Core DNS', name: 'setDnsEnable', desc: '', args: []);
  }

  /// `mihomo's built-in name server`
  String get setDnsEnableDesc {
    return Intl.message(
      'mihomo\'s built-in name server',
      name: 'setDnsEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS server address`
  String get setDnsListen {
    return Intl.message(
      'DNS server address',
      name: 'setDnsListen',
      desc: '',
      args: [],
    );
  }

  /// `Site detection goes back to its defaults: on, and the profile keeps its own.`
  String get setSnifferResetText {
    return Intl.message(
      'Site detection goes back to its defaults: on, and the profile keeps its own.',
      name: 'setSnifferResetText',
      desc: '',
      args: [],
    );
  }

  /// `Detect the site from the traffic`
  String get setSnifferEnable {
    return Intl.message(
      'Detect the site from the traffic',
      name: 'setSnifferEnable',
      desc: '',
      args: [],
    );
  }

  /// `Domain rules work even when an app connects by IP: Chrome's own DNS, QUIC, HTTP/3`
  String get setSnifferEnableDesc {
    return Intl.message(
      'Domain rules work even when an app connects by IP: Chrome\'s own DNS, QUIC, HTTP/3',
      name: 'setSnifferEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `The YAML of {profile} sets no site detection, so Flint's setting runs`
  String setSnifferFromFlint(Object profile) {
    return Intl.message(
      'The YAML of $profile sets no site detection, so Flint\'s setting runs',
      name: 'setSnifferFromFlint',
      desc: '',
      args: [profile],
    );
  }

  /// `The YAML of {profile} sets its own site detection, and it runs`
  String setSnifferFromProfile(Object profile) {
    return Intl.message(
      'The YAML of $profile sets its own site detection, and it runs',
      name: 'setSnifferFromProfile',
      desc: '',
      args: [profile],
    );
  }

  /// `The YAML of {profile} sets its own site detection; Flint replaces it`
  String setSnifferOverProfile(Object profile) {
    return Intl.message(
      'The YAML of $profile sets its own site detection; Flint replaces it',
      name: 'setSnifferOverProfile',
      desc: '',
      args: [profile],
    );
  }

  /// `Site detection is off: the YAML of {profile} has none either`
  String setSnifferNone(Object profile) {
    return Intl.message(
      'Site detection is off: the YAML of $profile has none either',
      name: 'setSnifferNone',
      desc: '',
      args: [profile],
    );
  }

  /// `If the profile sets its own`
  String get setSectionSnifferPolicy {
    return Intl.message(
      'If the profile sets its own',
      name: 'setSectionSnifferPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Keep the profile's`
  String get setSnifferKeep {
    return Intl.message(
      'Keep the profile\'s',
      name: 'setSnifferKeep',
      desc: '',
      args: [],
    );
  }

  /// `Replace with this`
  String get setSnifferReplace {
    return Intl.message(
      'Replace with this',
      name: 'setSnifferReplace',
      desc: '',
      args: [],
    );
  }

  /// `Flint leaves the YAML settings alone until you choose to replace them.`
  String get setSnifferPolicyHint {
    return Intl.message(
      'Flint leaves the YAML settings alone until you choose to replace them.',
      name: 'setSnifferPolicyHint',
      desc: '',
      args: [],
    );
  }

  /// `Protocols`
  String get setSectionProtocols {
    return Intl.message(
      'Protocols',
      name: 'setSectionProtocols',
      desc: '',
      args: [],
    );
  }

  /// `Ports {ports}`
  String setSnifferPorts(Object ports) {
    return Intl.message(
      'Ports $ports',
      name: 'setSnifferPorts',
      desc: '',
      args: [ports],
    );
  }

  /// `rewrite the address`
  String get setSnifferOverrideDest {
    return Intl.message(
      'rewrite the address',
      name: 'setSnifferOverrideDest',
      desc: '',
      args: [],
    );
  }

  /// `{protocol}: edit ports`
  String setSnifferPortsEdit(Object protocol) {
    return Intl.message(
      '$protocol: edit ports',
      name: 'setSnifferPortsEdit',
      desc: '',
      args: [protocol],
    );
  }

  /// `{protocol} ports`
  String setSnifferPortsTitle(Object protocol) {
    return Intl.message(
      '$protocol ports',
      name: 'setSnifferPortsTitle',
      desc: '',
      args: [protocol],
    );
  }

  /// `Ports and ranges`
  String get setSnifferPortsField {
    return Intl.message(
      'Ports and ranges',
      name: 'setSnifferPortsField',
      desc: '',
      args: [],
    );
  }

  /// `Comma-separated, for example 80, 8080-8880`
  String get setSnifferPortsHelp {
    return Intl.message(
      'Comma-separated, for example 80, 8080-8880',
      name: 'setSnifferPortsHelp',
      desc: '',
      args: [],
    );
  }

  /// `Use ports from 1 to 65535 or ranges like 8080-8880`
  String get setSnifferPortsError {
    return Intl.message(
      'Use ports from 1 to 65535 or ranges like 8080-8880',
      name: 'setSnifferPortsError',
      desc: '',
      args: [],
    );
  }

  /// `Fine-tuning`
  String get setSnifferMore {
    return Intl.message(
      'Fine-tuning',
      name: 'setSnifferMore',
      desc: '',
      args: [],
    );
  }

  /// `substitute the address`
  String get setSnifferMoreOverride {
    return Intl.message(
      'substitute the address',
      name: 'setSnifferMoreOverride',
      desc: '',
      args: [],
    );
  }

  /// `bare IP`
  String get setSnifferMorePureIp {
    return Intl.message(
      'bare IP',
      name: 'setSnifferMorePureIp',
      desc: '',
      args: [],
    );
  }

  /// `DNS matching`
  String get setSnifferMoreDnsMapping {
    return Intl.message(
      'DNS matching',
      name: 'setSnifferMoreDnsMapping',
      desc: '',
      args: [],
    );
  }

  /// `no exceptions`
  String get setSnifferMoreNoSkips {
    return Intl.message(
      'no exceptions',
      name: 'setSnifferMoreNoSkips',
      desc: '',
      args: [],
    );
  }

  /// `exceptions: {count}`
  String setSnifferMoreSkips(Object count) {
    return Intl.message(
      'exceptions: $count',
      name: 'setSnifferMoreSkips',
      desc: '',
      args: [count],
    );
  }

  /// `Substitute the address`
  String get setSnifferOverrideDestTitle {
    return Intl.message(
      'Substitute the address',
      name: 'setSnifferOverrideDestTitle',
      desc: '',
      args: [],
    );
  }

  /// `The connection goes to the detected domain instead of the IP`
  String get setSnifferOverrideDestDesc {
    return Intl.message(
      'The connection goes to the detected domain instead of the IP',
      name: 'setSnifferOverrideDestDesc',
      desc: '',
      args: [],
    );
  }

  /// `Detect on bare IP`
  String get setSnifferPureIp {
    return Intl.message(
      'Detect on bare IP',
      name: 'setSnifferPureIp',
      desc: '',
      args: [],
    );
  }

  /// `Even when the app made no DNS query`
  String get setSnifferPureIpDesc {
    return Intl.message(
      'Even when the app made no DNS query',
      name: 'setSnifferPureIpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Lists on demand`
  String get setOnDemandLists {
    return Intl.message(
      'Lists on demand',
      name: 'setOnDemandLists',
      desc: '',
      args: [],
    );
  }

  /// `Off: rules read the geo databases. On: before each of your plain GEOSITE and GEOIP rules goes a small list downloaded through the profile's exit group; the database rule stays behind it in case the list is empty. Rules of the profile and conditions inside AND, OR, NOT and SUB-RULE are left as they are`
  String get setOnDemandListsDesc {
    return Intl.message(
      'Off: rules read the geo databases. On: before each of your plain GEOSITE and GEOIP rules goes a small list downloaded through the profile\'s exit group; the database rule stays behind it in case the list is empty. Rules of the profile and conditions inside AND, OR, NOT and SUB-RULE are left as they are',
      name: 'setOnDemandListsDesc',
      desc: '',
      args: [],
    );
  }

  /// `There is no list “{list}” in the catalogue: the rule uses the built-in database`
  String ruleListMissing(Object list) {
    return Intl.message(
      'There is no list “$list” in the catalogue: the rule uses the built-in database',
      name: 'ruleListMissing',
      desc: '',
      args: [list],
    );
  }

  /// `The list “{list}” did not download ({error}): the rule uses the built-in database until it does`
  String ruleListFailed(Object list, Object error) {
    return Intl.message(
      'The list “$list” did not download ($error): the rule uses the built-in database until it does',
      name: 'ruleListFailed',
      desc: '',
      args: [list, error],
    );
  }

  /// `DNS matching`
  String get setSnifferDnsMapping {
    return Intl.message(
      'DNS matching',
      name: 'setSnifferDnsMapping',
      desc: '',
      args: [],
    );
  }

  /// `Take domains from DNS answers`
  String get setSnifferDnsMappingDesc {
    return Intl.message(
      'Take domains from DNS answers',
      name: 'setSnifferDnsMappingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Exceptions`
  String get setSectionSnifferSkips {
    return Intl.message(
      'Exceptions',
      name: 'setSectionSnifferSkips',
      desc: '',
      args: [],
    );
  }

  /// `Domains to skip`
  String get setSnifferSkipDomain {
    return Intl.message(
      'Domains to skip',
      name: 'setSnifferSkipDomain',
      desc: '',
      args: [],
    );
  }

  /// `The address is not swapped for these domains`
  String get setSnifferSkipDomainDesc {
    return Intl.message(
      'The address is not swapped for these domains',
      name: 'setSnifferSkipDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Add a domain`
  String get setSnifferSkipDomainAdd {
    return Intl.message(
      'Add a domain',
      name: 'setSnifferSkipDomainAdd',
      desc: '',
      args: [],
    );
  }

  /// `Addresses to skip`
  String get setSnifferSkipDst {
    return Intl.message(
      'Addresses to skip',
      name: 'setSnifferSkipDst',
      desc: '',
      args: [],
    );
  }

  /// `IPs and subnets site detection does not touch`
  String get setSnifferSkipDstDesc {
    return Intl.message(
      'IPs and subnets site detection does not touch',
      name: 'setSnifferSkipDstDesc',
      desc: '',
      args: [],
    );
  }

  /// `Add a subnet`
  String get setSnifferSkipDstAdd {
    return Intl.message(
      'Add a subnet',
      name: 'setSnifferSkipDstAdd',
      desc: '',
      args: [],
    );
  }

  /// `The test address, User-Agent, process lookup, TCP concurrency, geo loading and hosts go back to their defaults.`
  String get setCoreResetText {
    return Intl.message(
      'The test address, User-Agent, process lookup, TCP concurrency, geo loading and hosts go back to their defaults.',
      name: 'setCoreResetText',
      desc: '',
      args: [],
    );
  }

  /// `Core version`
  String get setCoreVersion {
    return Intl.message(
      'Core version',
      name: 'setCoreVersion',
      desc: '',
      args: [],
    );
  }

  /// `{version} · running`
  String setCoreRunningSummary(Object version) {
    return Intl.message(
      '$version · running',
      name: 'setCoreRunningSummary',
      desc: '',
      args: [version],
    );
  }

  /// `Latency test address`
  String get setTestUrl {
    return Intl.message(
      'Latency test address',
      name: 'setTestUrl',
      desc: '',
      args: [],
    );
  }

  /// `Find the app of a connection`
  String get setSectionFindProcess {
    return Intl.message(
      'Find the app of a connection',
      name: 'setSectionFindProcess',
      desc: '',
      args: [],
    );
  }

  /// `For rules`
  String get setFindStrict {
    return Intl.message('For rules', name: 'setFindStrict', desc: '', args: []);
  }

  /// `Always`
  String get setFindAlways {
    return Intl.message('Always', name: 'setFindAlways', desc: '', args: []);
  }

  /// `“Always” costs battery. A mode set in the profile wins.`
  String get setFindHint {
    return Intl.message(
      '“Always” costs battery. A mode set in the profile wins.',
      name: 'setFindHint',
      desc: '',
      args: [],
    );
  }

  /// `Subscription User-Agent`
  String get setSectionUserAgent {
    return Intl.message(
      'Subscription User-Agent',
      name: 'setSectionUserAgent',
      desc: '',
      args: [],
    );
  }

  /// `Default`
  String get setUaStandard {
    return Intl.message('Default', name: 'setUaStandard', desc: '', args: []);
  }

  /// `Sent when updating subscriptions and providers. Verge is {verge}, CFW is {cfw}.`
  String setUaHint(Object verge, Object cfw) {
    return Intl.message(
      'Sent when updating subscriptions and providers. Verge is $verge, CFW is $cfw.',
      name: 'setUaHint',
      desc: '',
      args: [verge, cfw],
    );
  }

  /// `Custom: {value}`
  String setUaCustomHint(Object value) {
    return Intl.message(
      'Custom: $value',
      name: 'setUaCustomHint',
      desc: '',
      args: [value],
    );
  }

  /// `Custom User-Agent`
  String get setUaCustomTitle {
    return Intl.message(
      'Custom User-Agent',
      name: 'setUaCustomTitle',
      desc: '',
      args: [],
    );
  }

  /// `Edit the custom User-Agent`
  String get setUaEdit {
    return Intl.message(
      'Edit the custom User-Agent',
      name: 'setUaEdit',
      desc: '',
      args: [],
    );
  }

  /// `TCP concurrency`
  String get setTcpConcurrent {
    return Intl.message(
      'TCP concurrency',
      name: 'setTcpConcurrent',
      desc: '',
      args: [],
    );
  }

  /// `Use the fastest server address`
  String get setTcpConcurrentDesc {
    return Intl.message(
      'Use the fastest server address',
      name: 'setTcpConcurrentDesc',
      desc: '',
      args: [],
    );
  }

  /// `Light geo database loading`
  String get setGeoLoader {
    return Intl.message(
      'Light geo database loading',
      name: 'setGeoLoader',
      desc: '',
      args: [],
    );
  }

  /// `Less memory, slower loading`
  String get setGeoLoaderDesc {
    return Intl.message(
      'Less memory, slower loading',
      name: 'setGeoLoaderDesc',
      desc: '',
      args: [],
    );
  }

  /// `Own addresses (hosts)`
  String get setHosts {
    return Intl.message(
      'Own addresses (hosts)',
      name: 'setHosts',
      desc: '',
      args: [],
    );
  }

  /// `None set`
  String get setHostsNone {
    return Intl.message('None set', name: 'setHostsNone', desc: '', args: []);
  }

  /// `{count, plural, =1{1 address} other{{count} addresses}}`
  String setHostsCount(num count) {
    return Intl.plural(
      count,
      one: '1 address',
      other: '$count addresses',
      name: 'setHostsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Domain → address. Works while “Own hosts” is on in DNS.`
  String get setHostsHint {
    return Intl.message(
      'Domain → address. Works while “Own hosts” is on in DNS.',
      name: 'setHostsHint',
      desc: '',
      args: [],
    );
  }

  /// `Add an address`
  String get setHostsAdd {
    return Intl.message(
      'Add an address',
      name: 'setHostsAdd',
      desc: '',
      args: [],
    );
  }

  /// `IP addresses, comma-separated`
  String get setHostsValue {
    return Intl.message(
      'IP addresses, comma-separated',
      name: 'setHostsValue',
      desc: '',
      args: [],
    );
  }

  /// `Check available versions`
  String get setCoreCheckVersions {
    return Intl.message(
      'Check available versions',
      name: 'setCoreCheckVersions',
      desc: '',
      args: [],
    );
  }

  /// `Not running`
  String get setCoreStopped {
    return Intl.message(
      'Not running',
      name: 'setCoreStopped',
      desc: '',
      args: [],
    );
  }

  /// `The core starts with the connection.`
  String get setCoreStoppedHint {
    return Intl.message(
      'The core starts with the connection.',
      name: 'setCoreStoppedHint',
      desc: '',
      args: [],
    );
  }

  /// `Wrong core`
  String get setCoreProblem {
    return Intl.message(
      'Wrong core',
      name: 'setCoreProblem',
      desc: '',
      args: [],
    );
  }

  /// `The chosen and the running core are the same.`
  String get setCoreMatch {
    return Intl.message(
      'The chosen and the running core are the same.',
      name: 'setCoreMatch',
      desc: '',
      args: [],
    );
  }

  /// `Installed on the phone`
  String get setSectionInstalled {
    return Intl.message(
      'Installed on the phone',
      name: 'setSectionInstalled',
      desc: '',
      args: [],
    );
  }

  /// `Available to download`
  String get setSectionAvailable {
    return Intl.message(
      'Available to download',
      name: 'setSectionAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Looking for versions…`
  String get setCoreSearching {
    return Intl.message(
      'Looking for versions…',
      name: 'setCoreSearching',
      desc: '',
      args: [],
    );
  }

  /// `Download`
  String get setCoreDownload {
    return Intl.message(
      'Download',
      name: 'setCoreDownload',
      desc: '',
      args: [],
    );
  }

  /// `If the core does not start`
  String get setSectionCoreTrouble {
    return Intl.message(
      'If the core does not start',
      name: 'setSectionCoreTrouble',
      desc: '',
      args: [],
    );
  }

  /// `Back to the bundled core`
  String get setCoreRestoreBundled {
    return Intl.message(
      'Back to the bundled core',
      name: 'setCoreRestoreBundled',
      desc: '',
      args: [],
    );
  }

  /// `Flint runs the core that came with the app and reconnects`
  String get setCoreRestoreBundledDesc {
    return Intl.message(
      'Flint runs the core that came with the app and reconnects',
      name: 'setCoreRestoreBundledDesc',
      desc: '',
      args: [],
    );
  }

  /// `The bundled core is already chosen`
  String get setCoreAlreadyBundled {
    return Intl.message(
      'The bundled core is already chosen',
      name: 'setCoreAlreadyBundled',
      desc: '',
      args: [],
    );
  }

  /// `Database addresses and auto-update go back to their defaults.`
  String get setGeodataResetText {
    return Intl.message(
      'Database addresses and auto-update go back to their defaults.',
      name: 'setGeodataResetText',
      desc: '',
      args: [],
    );
  }

  /// `Rules use these databases to tell a country, a site or a provider's network.`
  String get setGeodataHint {
    return Intl.message(
      'Rules use these databases to tell a country, a site or a provider\'s network.',
      name: 'setGeodataHint',
      desc: '',
      args: [],
    );
  }

  /// `Update automatically`
  String get setSectionGeoAuto {
    return Intl.message(
      'Update automatically',
      name: 'setSectionGeoAuto',
      desc: '',
      args: [],
    );
  }

  /// `Daily`
  String get setGeoDaily {
    return Intl.message('Daily', name: 'setGeoDaily', desc: '', args: []);
  }

  /// `Every 3 days`
  String get setGeoEvery3Days {
    return Intl.message(
      'Every 3 days',
      name: 'setGeoEvery3Days',
      desc: '',
      args: [],
    );
  }

  /// `Weekly`
  String get setGeoWeekly {
    return Intl.message('Weekly', name: 'setGeoWeekly', desc: '', args: []);
  }

  /// `Databases`
  String get setSectionGeoBases {
    return Intl.message(
      'Databases',
      name: 'setSectionGeoBases',
      desc: '',
      args: [],
    );
  }

  /// `Country by IP address`
  String get setGeoipDesc {
    return Intl.message(
      'Country by IP address',
      name: 'setGeoipDesc',
      desc: '',
      args: [],
    );
  }

  /// `Site categories`
  String get setGeositeDesc {
    return Intl.message(
      'Site categories',
      name: 'setGeositeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Country by IP, MaxMind format`
  String get setMmdbDesc {
    return Intl.message(
      'Country by IP, MaxMind format',
      name: 'setMmdbDesc',
      desc: '',
      args: [],
    );
  }

  /// `Provider networks`
  String get setAsnDesc {
    return Intl.message(
      'Provider networks',
      name: 'setAsnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Not on the device; downloaded when a rule needs it`
  String get setGeoMissing {
    return Intl.message(
      'Not on the device; downloaded when a rule needs it',
      name: 'setGeoMissing',
      desc: '',
      args: [],
    );
  }

  /// `Update the ones in use`
  String get setGeoUpdateAll {
    return Intl.message(
      'Update the ones in use',
      name: 'setGeoUpdateAll',
      desc: '',
      args: [],
    );
  }

  /// `Databases updated`
  String get setGeoUpdated {
    return Intl.message(
      'Databases updated',
      name: 'setGeoUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Database address`
  String get setGeoUrl {
    return Intl.message(
      'Database address',
      name: 'setGeoUrl',
      desc: '',
      args: [],
    );
  }

  /// `Source: {source}. Tap a database to change its address.`
  String setGeoSource(Object source) {
    return Intl.message(
      'Source: $source. Tap a database to change its address.',
      name: 'setGeoSource',
      desc: '',
      args: [source],
    );
  }

  /// `Each database has its own source. Tap a database to change its address.`
  String get setGeoSourceMixed {
    return Intl.message(
      'Each database has its own source. Tap a database to change its address.',
      name: 'setGeoSourceMixed',
      desc: '',
      args: [],
    );
  }

  /// `Import {name} from a file`
  String setGeoImport(Object name) {
    return Intl.message(
      'Import $name from a file',
      name: 'setGeoImport',
      desc: '',
      args: [name],
    );
  }

  /// `This file is not a {name} database`
  String setGeoImportWrong(Object name) {
    return Intl.message(
      'This file is not a $name database',
      name: 'setGeoImportWrong',
      desc: '',
      args: [name],
    );
  }

  /// `{name} imported`
  String setGeoImported(Object name) {
    return Intl.message(
      '$name imported',
      name: 'setGeoImported',
      desc: '',
      args: [name],
    );
  }

  /// `The {names} database is not on the device and could not be downloaded. Connect to the internet or import it from a file in Settings → Geo databases`
  String geoRefusedMissing(Object names) {
    return Intl.message(
      'The $names database is not on the device and could not be downloaded. Connect to the internet or import it from a file in Settings → Geo databases',
      name: 'geoRefusedMissing',
      desc: '',
      args: [names],
    );
  }

  /// `A geo database could not be read ({message}). Update the databases in Settings → Geo databases`
  String geoRefusedUnreadable(Object message) {
    return Intl.message(
      'A geo database could not be read ($message). Update the databases in Settings → Geo databases',
      name: 'geoRefusedUnreadable',
      desc: '',
      args: [message],
    );
  }

  /// `The geo databases could not be copied to the device. Free some storage and start again`
  String get geoSeedFailed {
    return Intl.message(
      'The geo databases could not be copied to the device. Free some storage and start again',
      name: 'geoSeedFailed',
      desc: '',
      args: [],
    );
  }

  /// `No rules of your own`
  String get setGlobalRulesEmpty {
    return Intl.message(
      'No rules of your own',
      name: 'setGlobalRulesEmpty',
      desc: '',
      args: [],
    );
  }

  /// `These rules apply over any profile and survive subscription updates. For example: the bank's site goes around the VPN.`
  String get setGlobalRulesEmptyText {
    return Intl.message(
      'These rules apply over any profile and survive subscription updates. For example: the bank\'s site goes around the VPN.',
      name: 'setGlobalRulesEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `Add a rule`
  String get setGlobalRulesAdd {
    return Intl.message(
      'Add a rule',
      name: 'setGlobalRulesAdd',
      desc: '',
      args: [],
    );
  }

  /// `They apply over any profile and are checked before its rules, top to bottom.`
  String get setGlobalRulesHint {
    return Intl.message(
      'They apply over any profile and are checked before its rules, top to bottom.',
      name: 'setGlobalRulesHint',
      desc: '',
      args: [],
    );
  }

  /// `All rules for all profiles are deleted.`
  String get setGlobalRulesResetText {
    return Intl.message(
      'All rules for all profiles are deleted.',
      name: 'setGlobalRulesResetText',
      desc: '',
      args: [],
    );
  }

  /// `Rule deleted`
  String get setRuleDeleted {
    return Intl.message(
      'Rule deleted',
      name: 'setRuleDeleted',
      desc: '',
      args: [],
    );
  }

  /// `All scripts are deleted.`
  String get setScriptsResetText {
    return Intl.message(
      'All scripts are deleted.',
      name: 'setScriptsResetText',
      desc: '',
      args: [],
    );
  }

  /// `No scripts`
  String get setScriptsEmpty {
    return Intl.message(
      'No scripts',
      name: 'setScriptsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `A script changes a profile on every load: it adds rules, groups or nodes. It comes from a file or a link and is turned on in the profile editor, under “Override”.`
  String get setScriptsEmptyText {
    return Intl.message(
      'A script changes a profile on every load: it adds rules, groups or nodes. It comes from a file or a link and is turned on in the profile editor, under “Override”.',
      name: 'setScriptsEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `Add a script`
  String get setScriptsAdd {
    return Intl.message(
      'Add a script',
      name: 'setScriptsAdd',
      desc: '',
      args: [],
    );
  }

  /// `Turned on in the profile editor, under “Override”.`
  String get setScriptsHint {
    return Intl.message(
      'Turned on in the profile editor, under “Override”.',
      name: 'setScriptsHint',
      desc: '',
      args: [],
    );
  }

  /// `Update from the link`
  String get setScriptSync {
    return Intl.message(
      'Update from the link',
      name: 'setScriptSync',
      desc: '',
      args: [],
    );
  }

  /// `Delete the script “{name}”?`
  String setScriptDeleteConfirm(Object name) {
    return Intl.message(
      'Delete the script “$name”?',
      name: 'setScriptDeleteConfirm',
      desc: '',
      args: [name],
    );
  }

  /// `The script has no link`
  String get setScriptNoUrl {
    return Intl.message(
      'The script has no link',
      name: 'setScriptNoUrl',
      desc: '',
      args: [],
    );
  }

  /// `The script’s main returned no config`
  String get setScriptNoConfig {
    return Intl.message(
      'The script’s main returned no config',
      name: 'setScriptNoConfig',
      desc: '',
      args: [],
    );
  }

  /// `Nothing came from the link`
  String get setScriptEmptyDownload {
    return Intl.message(
      'Nothing came from the link',
      name: 'setScriptEmptyDownload',
      desc: '',
      args: [],
    );
  }

  /// `The script has not changed`
  String get setScriptUpToDate {
    return Intl.message(
      'The script has not changed',
      name: 'setScriptUpToDate',
      desc: '',
      args: [],
    );
  }

  /// `Script updated`
  String get setScriptUpdated {
    return Intl.message(
      'Script updated',
      name: 'setScriptUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Script name`
  String get setScriptName {
    return Intl.message(
      'Script name',
      name: 'setScriptName',
      desc: '',
      args: [],
    );
  }

  /// `A script with this name exists`
  String get setScriptNameTaken {
    return Intl.message(
      'A script with this name exists',
      name: 'setScriptNameTaken',
      desc: '',
      args: [],
    );
  }

  /// `Closing connections, “Back” and hiding from recents go back to their defaults.`
  String get setBehaviorResetText {
    return Intl.message(
      'Closing connections, “Back” and hiding from recents go back to their defaults.',
      name: 'setBehaviorResetText',
      desc: '',
      args: [],
    );
  }

  /// `Connections`
  String get setSectionConnections {
    return Intl.message(
      'Connections',
      name: 'setSectionConnections',
      desc: '',
      args: [],
    );
  }

  /// `Close connections when the node changes`
  String get setCloseConnections {
    return Intl.message(
      'Close connections when the node changes',
      name: 'setCloseConnections',
      desc: '',
      args: [],
    );
  }

  /// `Open connections drop so new ones go through the new node at once`
  String get setCloseConnectionsDesc {
    return Intl.message(
      'Open connections drop so new ones go through the new node at once',
      name: 'setCloseConnectionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `“Back” minimises Flint`
  String get setMinimizeOnBack {
    return Intl.message(
      '“Back” minimises Flint',
      name: 'setMinimizeOnBack',
      desc: '',
      args: [],
    );
  }

  /// `The app goes to the background instead of closing`
  String get setMinimizeOnBackDesc {
    return Intl.message(
      'The app goes to the background instead of closing',
      name: 'setMinimizeOnBackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Hide from recents`
  String get setHideFromRecents {
    return Intl.message(
      'Hide from recents',
      name: 'setHideFromRecents',
      desc: '',
      args: [],
    );
  }

  /// `Flint is not shown in recent apps while it runs in the background`
  String get setHideFromRecentsDesc {
    return Intl.message(
      'Flint is not shown in recent apps while it runs in the background',
      name: 'setHideFromRecentsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Live update`
  String get setLiveUpdate {
    return Intl.message(
      'Live update',
      name: 'setLiveUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Connection timer in the status bar and on the lock screen`
  String get setLiveUpdateDesc {
    return Intl.message(
      'Connection timer in the status bar and on the lock screen',
      name: 'setLiveUpdateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Live updates are off for Flint in Android settings.`
  String get setLiveUpdateOff {
    return Intl.message(
      'Live updates are off for Flint in Android settings.',
      name: 'setLiveUpdateOff',
      desc: '',
      args: [],
    );
  }

  /// `Open settings`
  String get setLiveUpdateOpen {
    return Intl.message(
      'Open settings',
      name: 'setLiveUpdateOpen',
      desc: '',
      args: [],
    );
  }

  /// `Log levels and destinations go back to their defaults.`
  String get setLoggingResetText {
    return Intl.message(
      'Log levels and destinations go back to their defaults.',
      name: 'setLoggingResetText',
      desc: '',
      args: [],
    );
  }

  /// `How much to log`
  String get setSectionLogLevel {
    return Intl.message(
      'How much to log',
      name: 'setSectionLogLevel',
      desc: '',
      args: [],
    );
  }

  /// `Errors`
  String get setLogError {
    return Intl.message('Errors', name: 'setLogError', desc: '', args: []);
  }

  /// `Important`
  String get setLogWarning {
    return Intl.message('Important', name: 'setLogWarning', desc: '', args: []);
  }

  /// `Normal`
  String get setLogInfo {
    return Intl.message('Normal', name: 'setLogInfo', desc: '', args: []);
  }

  /// `Everything`
  String get setLogDebug {
    return Intl.message('Everything', name: 'setLogDebug', desc: '', args: []);
  }

  /// `Nothing`
  String get setLogSilent {
    return Intl.message('Nothing', name: 'setLogSilent', desc: '', args: []);
  }

  /// `failures only`
  String get setLogErrorDesc {
    return Intl.message(
      'failures only',
      name: 'setLogErrorDesc',
      desc: '',
      args: [],
    );
  }

  /// `warnings too`
  String get setLogWarningDesc {
    return Intl.message(
      'warnings too',
      name: 'setLogWarningDesc',
      desc: '',
      args: [],
    );
  }

  /// `every connection too`
  String get setLogInfoDesc {
    return Intl.message(
      'every connection too',
      name: 'setLogInfoDesc',
      desc: '',
      args: [],
    );
  }

  /// `in detail, for finding problems; costs battery`
  String get setLogDebugDesc {
    return Intl.message(
      'in detail, for finding problems; costs battery',
      name: 'setLogDebugDesc',
      desc: '',
      args: [],
    );
  }

  /// `Where to log`
  String get setSectionLogSinks {
    return Intl.message(
      'Where to log',
      name: 'setSectionLogSinks',
      desc: '',
      args: [],
    );
  }

  /// `In-app log`
  String get setLogInApp {
    return Intl.message('In-app log', name: 'setLogInApp', desc: '', args: []);
  }

  /// `Recent events show in Diagnostics, the “Logs” tab`
  String get setLogInAppDesc {
    return Intl.message(
      'Recent events show in Diagnostics, the “Logs” tab',
      name: 'setLogInAppDesc',
      desc: '',
      args: [],
    );
  }

  /// `The debug.log file`
  String get setLogFile {
    return Intl.message(
      'The debug.log file',
      name: 'setLogFile',
      desc: '',
      args: [],
    );
  }

  /// `Old entries are removed on their own. Export the file from Diagnostics`
  String get setLogFileDesc {
    return Intl.message(
      'Old entries are removed on their own. Export the file from Diagnostics',
      name: 'setLogFileDesc',
      desc: '',
      args: [],
    );
  }

  /// `File and logcat level`
  String get setLogSinks {
    return Intl.message(
      'File and logcat level',
      name: 'setLogSinks',
      desc: '',
      args: [],
    );
  }

  /// `{level}, but no more than chosen above`
  String setLogSinksDesc(Object level) {
    return Intl.message(
      '$level, but no more than chosen above',
      name: 'setLogSinksDesc',
      desc: '',
      args: [level],
    );
  }

  /// `The core writes no more than “How much to log” allows.`
  String get setLogCap {
    return Intl.message(
      'The core writes no more than “How much to log” allows.',
      name: 'setLogCap',
      desc: '',
      args: [],
    );
  }

  /// `The file has a size cap: old entries are removed.`
  String get setLogRotation {
    return Intl.message(
      'The file has a size cap: old entries are removed.',
      name: 'setLogRotation',
      desc: '',
      args: [],
    );
  }

  /// `Open the logs`
  String get setLogOpen {
    return Intl.message(
      'Open the logs',
      name: 'setLogOpen',
      desc: '',
      args: [],
    );
  }

  /// `Diagnostics › Logs`
  String get setLogOpenDesc {
    return Intl.message(
      'Diagnostics › Logs',
      name: 'setLogOpenDesc',
      desc: '',
      args: [],
    );
  }

  /// `Automatic update checks and developer mode go back to their defaults.`
  String get setAboutResetText {
    return Intl.message(
      'Automatic update checks and developer mode go back to their defaults.',
      name: 'setAboutResetText',
      desc: '',
      args: [],
    );
  }

  /// `Version {version}`
  String setAppVersion(Object version) {
    return Intl.message(
      'Version $version',
      name: 'setAppVersion',
      desc: '',
      args: [version],
    );
  }

  /// `Updates`
  String get setSectionUpdates {
    return Intl.message(
      'Updates',
      name: 'setSectionUpdates',
      desc: '',
      args: [],
    );
  }

  /// `Not checked yet`
  String get setUpdatesNeverChecked {
    return Intl.message(
      'Not checked yet',
      name: 'setUpdatesNeverChecked',
      desc: '',
      args: [],
    );
  }

  /// `Links`
  String get setSectionLinks {
    return Intl.message('Links', name: 'setSectionLinks', desc: '', args: []);
  }

  /// `Source code`
  String get setSourceCode {
    return Intl.message(
      'Source code',
      name: 'setSourceCode',
      desc: '',
      args: [],
    );
  }

  /// `This value is already there`
  String get setErrorDuplicate {
    return Intl.message(
      'This value is already there',
      name: 'setErrorDuplicate',
      desc: '',
      args: [],
    );
  }

  /// `The profile's DNS is used, with the system DNS added at the end.`
  String get setDnsUsingProfileWithSystem {
    return Intl.message(
      'The profile\'s DNS is used, with the system DNS added at the end.',
      name: 'setDnsUsingProfileWithSystem',
      desc: '',
      args: [],
    );
  }

  /// `Log nothing`
  String get setLogSilentSwitch {
    return Intl.message(
      'Log nothing',
      name: 'setLogSilentSwitch',
      desc: '',
      args: [],
    );
  }

  /// `The core stays silent, even about errors`
  String get setLogSilentDesc {
    return Intl.message(
      'The core stays silent, even about errors',
      name: 'setLogSilentDesc',
      desc: '',
      args: [],
    );
  }

  /// `No other versions for this phone yet.`
  String get setCoreNoReleases {
    return Intl.message(
      'No other versions for this phone yet.',
      name: 'setCoreNoReleases',
      desc: '',
      args: [],
    );
  }

  /// `From the profile`
  String get setPasswordProfile {
    return Intl.message(
      'From the profile',
      name: 'setPasswordProfile',
      desc: '',
      args: [],
    );
  }

  /// `The profile or its script sets its own logins for the port, and the core uses them instead of Flint's password.`
  String get setPasswordProfileText {
    return Intl.message(
      'The profile or its script sets its own logins for the port, and the core uses them instead of Flint\'s password.',
      name: 'setPasswordProfileText',
      desc: '',
      args: [],
    );
  }

  /// `And after Flint updates`
  String get setAutoStartDesc {
    return Intl.message(
      'And after Flint updates',
      name: 'setAutoStartDesc',
      desc: '',
      args: [],
    );
  }

  /// `Remove this colour`
  String get setAccentRemove {
    return Intl.message(
      'Remove this colour',
      name: 'setAccentRemove',
      desc: '',
      args: [],
    );
  }

  /// `The YAML of {profile} turns site detection off, and Flint leaves it off`
  String setSnifferProfileOff(Object profile) {
    return Intl.message(
      'The YAML of $profile turns site detection off, and Flint leaves it off',
      name: 'setSnifferProfileOff',
      desc: '',
      args: [profile],
    );
  }

  /// `After connecting`
  String get setPasswordUnknown {
    return Intl.message(
      'After connecting',
      name: 'setPasswordUnknown',
      desc: '',
      args: [],
    );
  }

  /// `The port's login and password are known after the first connection: the profile, its script or Flint sets them.`
  String get setPasswordUnknownText {
    return Intl.message(
      'The port\'s login and password are known after the first connection: the profile, its script or Flint sets them.',
      name: 'setPasswordUnknownText',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 rule deleted} other{{count} rules deleted}}`
  String setRulesDeleted(num count) {
    return Intl.plural(
      count,
      one: '1 rule deleted',
      other: '$count rules deleted',
      name: 'setRulesDeleted',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{Delete 1 rule?} other{Delete {count} rules?}}`
  String setRulesDeleteConfirm(num count) {
    return Intl.plural(
      count,
      one: 'Delete 1 rule?',
      other: 'Delete $count rules?',
      name: 'setRulesDeleteConfirm',
      desc: '',
      args: [count],
    );
  }

  /// `Select`
  String get setPick {
    return Intl.message('Select', name: 'setPick', desc: '', args: []);
  }

  /// `Selected: {count}`
  String setPicked(Object count) {
    return Intl.message(
      'Selected: $count',
      name: 'setPicked',
      desc: '',
      args: [count],
    );
  }

  /// `Delete selected`
  String get setDeletePicked {
    return Intl.message(
      'Delete selected',
      name: 'setDeletePicked',
      desc: '',
      args: [],
    );
  }

  /// `As specific as rule {number}: that one is above and checked first`
  String setNetTieAfter(Object number) {
    return Intl.message(
      'As specific as rule $number: that one is above and checked first',
      name: 'setNetTieAfter',
      desc: '',
      args: [number],
    );
  }

  /// `As specific as rule {number}: this one is above and checked first`
  String setNetTieBefore(Object number) {
    return Intl.message(
      'As specific as rule $number: this one is above and checked first',
      name: 'setNetTieBefore',
      desc: '',
      args: [number],
    );
  }

  /// `Check earlier`
  String get setNetMoveEarlier {
    return Intl.message(
      'Check earlier',
      name: 'setNetMoveEarlier',
      desc: '',
      args: [],
    );
  }

  /// `Check later`
  String get setNetMoveLater {
    return Intl.message(
      'Check later',
      name: 'setNetMoveLater',
      desc: '',
      args: [],
    );
  }

  /// `Last backup: {time}`
  String setWebdavLastBackup(Object time) {
    return Intl.message(
      'Last backup: $time',
      name: 'setWebdavLastBackup',
      desc: '',
      args: [time],
    );
  }

  /// `The profile's override script may change this.`
  String get setSnifferScriptNote {
    return Intl.message(
      'The profile\'s override script may change this.',
      name: 'setSnifferScriptNote',
      desc: '',
      args: [],
    );
  }

  /// `At least one server is needed: while the list is empty, the profile's or the default servers are used.`
  String get setDnsServersEmpty {
    return Intl.message(
      'At least one server is needed: while the list is empty, the profile\'s or the default servers are used.',
      name: 'setDnsServersEmpty',
      desc: '',
      args: [],
    );
  }

  /// `A server list is empty, so the profile's or the default servers are used instead. Add a server here or under “More”.`
  String get setDnsServersEmptyWarning {
    return Intl.message(
      'A server list is empty, so the profile\'s or the default servers are used instead. Add a server here or under “More”.',
      name: 'setDnsServersEmptyWarning',
      desc: '',
      args: [],
    );
  }

  /// `The core refused the settings change, so the previous value is back`
  String get setChangeRefused {
    return Intl.message(
      'The core refused the settings change, so the previous value is back',
      name: 'setChangeRefused',
      desc: '',
      args: [],
    );
  }

  /// `The core does not support the “{mode}” mode, so fakeIp runs. Pick a mode.`
  String setDnsModeUnsupported(Object mode) {
    return Intl.message(
      'The core does not support the “$mode” mode, so fakeIp runs. Pick a mode.',
      name: 'setDnsModeUnsupported',
      desc: '',
      args: [mode],
    );
  }

  /// `This value does not fit this kind of rule`
  String get setRuleContentInvalid {
    return Intl.message(
      'This value does not fit this kind of rule',
      name: 'setRuleContentInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Enter a server: an IP, a name or https://, tls://, quic://…`
  String get setDnsServerInvalid {
    return Intl.message(
      'Enter a server: an IP, a name or https://, tls://, quic://…',
      name: 'setDnsServerInvalid',
      desc: '',
      args: [],
    );
  }

  /// `A bootstrap server must be an IP address`
  String get setDnsBootstrapInvalid {
    return Intl.message(
      'A bootstrap server must be an IP address',
      name: 'setDnsBootstrapInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Enter an address like 0.0.0.0:1053`
  String get setDnsListenInvalid {
    return Intl.message(
      'Enter an address like 0.0.0.0:1053',
      name: 'setDnsListenInvalid',
      desc: '',
      args: [],
    );
  }

  /// `The new version of the script failed the check, so the old one stays: {error}`
  String setScriptRefused(Object error) {
    return Intl.message(
      'The new version of the script failed the check, so the old one stays: $error',
      name: 'setScriptRefused',
      desc: '',
      args: [error],
    );
  }

  /// `The config lacks groups or proxies the rules point to: {names}`
  String setScriptMissingTargets(Object names) {
    return Intl.message(
      'The config lacks groups or proxies the rules point to: $names',
      name: 'setScriptMissingTargets',
      desc: '',
      args: [names],
    );
  }

  /// `No servers are left in the config after the script`
  String get setScriptNoProxies {
    return Intl.message(
      'No servers are left in the config after the script',
      name: 'setScriptNoProxies',
      desc: '',
      args: [],
    );
  }

  /// `Nodes`
  String get edBNodesTitle {
    return Intl.message('Nodes', name: 'edBNodesTitle', desc: '', args: []);
  }

  /// `{count, plural, =1{1 node} other{{count} nodes}}`
  String edBNodeCount(num count) {
    return Intl.plural(
      count,
      one: '1 node',
      other: '$count nodes',
      name: 'edBNodeCount',
      desc: '',
      args: [count],
    );
  }

  /// `Search nodes`
  String get edBNodesSearchHint {
    return Intl.message(
      'Search nodes',
      name: 'edBNodesSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Duplicate {name}`
  String edBDuplicateNode(Object name) {
    return Intl.message(
      'Duplicate $name',
      name: 'edBDuplicateNode',
      desc: '',
      args: [name],
    );
  }

  /// `More: {name}`
  String edBMoreFor(Object name) {
    return Intl.message(
      'More: $name',
      name: 'edBMoreFor',
      desc: '',
      args: [name],
    );
  }

  /// `Edit`
  String get edBEdit {
    return Intl.message('Edit', name: 'edBEdit', desc: '', args: []);
  }

  /// `Delete`
  String get edBDelete {
    return Intl.message('Delete', name: 'edBDelete', desc: '', args: []);
  }

  /// `YAML`
  String get edBYaml {
    return Intl.message('YAML', name: 'edBYaml', desc: '', args: []);
  }

  /// `Add node`
  String get edBAddNode {
    return Intl.message('Add node', name: 'edBAddNode', desc: '', args: []);
  }

  /// `to {profile}`
  String edBNodeAddCrumb(Object profile) {
    return Intl.message(
      'to $profile',
      name: 'edBNodeAddCrumb',
      desc: '',
      args: [profile],
    );
  }

  /// `Paste a link or subscription URL`
  String get edBAddByLink {
    return Intl.message(
      'Paste a link or subscription URL',
      name: 'edBAddByLink',
      desc: '',
      args: [],
    );
  }

  /// `vless://, ss://, trojan://… A subscription adds all its nodes`
  String get edBAddByLinkSub {
    return Intl.message(
      'vless://, ss://, trojan://… A subscription adds all its nodes',
      name: 'edBAddByLinkSub',
      desc: '',
      args: [],
    );
  }

  /// `QR code`
  String get edBAddByQr {
    return Intl.message('QR code', name: 'edBAddByQr', desc: '', args: []);
  }

  /// `Scan with the camera`
  String get edBAddByQrSub {
    return Intl.message(
      'Scan with the camera',
      name: 'edBAddByQrSub',
      desc: '',
      args: [],
    );
  }

  /// `Manually`
  String get edBAddManually {
    return Intl.message('Manually', name: 'edBAddManually', desc: '', args: []);
  }

  /// `Fill in the address, port and keys`
  String get edBAddManuallySub {
    return Intl.message(
      'Fill in the address, port and keys',
      name: 'edBAddManuallySub',
      desc: '',
      args: [],
    );
  }

  /// `Link or URL`
  String get edBLinkField {
    return Intl.message(
      'Link or URL',
      name: 'edBLinkField',
      desc: '',
      args: [],
    );
  }

  /// `Add`
  String get edBAdd {
    return Intl.message('Add', name: 'edBAdd', desc: '', args: []);
  }

  /// `{count, plural, =1{1 node added} other{{count} nodes added}}`
  String edBNodesAdded(num count) {
    return Intl.plural(
      count,
      one: '1 node added',
      other: '$count nodes added',
      name: 'edBNodesAdded',
      desc: '',
      args: [count],
    );
  }

  /// `No nodes yet`
  String get edBNodesEmpty {
    return Intl.message(
      'No nodes yet',
      name: 'edBNodesEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Paste a link or a subscription, or fill in a node by hand`
  String get edBNodesEmptyText {
    return Intl.message(
      'Paste a link or a subscription, or fill in a node by hand',
      name: 'edBNodesEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `Nothing found`
  String get edBNothingFound {
    return Intl.message(
      'Nothing found',
      name: 'edBNothingFound',
      desc: '',
      args: [],
    );
  }

  /// `From subscriptions`
  String get edBSubscriptionsSection {
    return Intl.message(
      'From subscriptions',
      name: 'edBSubscriptionsSection',
      desc: '',
      args: [],
    );
  }

  /// `Deleted: {name}`
  String edBDeleted(Object name) {
    return Intl.message(
      'Deleted: $name',
      name: 'edBDeleted',
      desc: '',
      args: [name],
    );
  }

  /// `Copy added: {name}`
  String edBDuplicated(Object name) {
    return Intl.message(
      'Copy added: $name',
      name: 'edBDuplicated',
      desc: '',
      args: [name],
    );
  }

  /// `Delete {name}?`
  String edBDeleteConfirm(Object name) {
    return Intl.message(
      'Delete $name?',
      name: 'edBDeleteConfirm',
      desc: '',
      args: [name],
    );
  }

  /// `Show`
  String get edBShow {
    return Intl.message('Show', name: 'edBShow', desc: '', args: []);
  }

  /// `The core did not accept it: {error}`
  String edBCoreRefused(Object error) {
    return Intl.message(
      'The core did not accept it: $error',
      name: 'edBCoreRefused',
      desc: '',
      args: [error],
    );
  }

  /// `The subscription is saved but did not download ({error})`
  String edBSubscriptionNotFetched(Object error) {
    return Intl.message(
      'The subscription is saved but did not download ($error)',
      name: 'edBSubscriptionNotFetched',
      desc: '',
      args: [error],
    );
  }

  /// `Saved`
  String get edBSaved {
    return Intl.message('Saved', name: 'edBSaved', desc: '', args: []);
  }

  /// `scenario {name}`
  String edBDestScenario(Object name) {
    return Intl.message(
      'scenario $name',
      name: 'edBDestScenario',
      desc: '',
      args: [name],
    );
  }

  /// `Can't delete: rule {number} points to the group`
  String edBBlockedGroupRule(Object number) {
    return Intl.message(
      'Can\'t delete: rule $number points to the group',
      name: 'edBBlockedGroupRule',
      desc: '',
      args: [number],
    );
  }

  /// `Can't delete: scenario {scenario} points to the group`
  String edBBlockedGroupScenario(Object scenario) {
    return Intl.message(
      'Can\'t delete: scenario $scenario points to the group',
      name: 'edBBlockedGroupScenario',
      desc: '',
      args: [scenario],
    );
  }

  /// `Can't delete: “Everything else” points to the group`
  String get edBBlockedGroupFallback {
    return Intl.message(
      'Can\'t delete: “Everything else” points to the group',
      name: 'edBBlockedGroupFallback',
      desc: '',
      args: [],
    );
  }

  /// `Can't delete: node {node} connects through the group`
  String edBBlockedGroupChain(Object node) {
    return Intl.message(
      'Can\'t delete: node $node connects through the group',
      name: 'edBBlockedGroupChain',
      desc: '',
      args: [node],
    );
  }

  /// `Can't delete: {name} is used in rule {number}`
  String edBBlockedServerRule(Object name, Object number) {
    return Intl.message(
      'Can\'t delete: $name is used in rule $number',
      name: 'edBBlockedServerRule',
      desc: '',
      args: [name, number],
    );
  }

  /// `Can't delete: {name} is used in scenario {scenario}`
  String edBBlockedServerScenario(Object name, Object scenario) {
    return Intl.message(
      'Can\'t delete: $name is used in scenario $scenario',
      name: 'edBBlockedServerScenario',
      desc: '',
      args: [name, scenario],
    );
  }

  /// `Can't delete: {name} is used in “Everything else”`
  String edBBlockedServerFallback(Object name) {
    return Intl.message(
      'Can\'t delete: $name is used in “Everything else”',
      name: 'edBBlockedServerFallback',
      desc: '',
      args: [name],
    );
  }

  /// `Can't delete: node {node} connects through {name}`
  String edBBlockedServerChain(Object name, Object node) {
    return Intl.message(
      'Can\'t delete: node $node connects through $name',
      name: 'edBBlockedServerChain',
      desc: '',
      args: [name, node],
    );
  }

  /// `New node`
  String get edBNewNode {
    return Intl.message('New node', name: 'edBNewNode', desc: '', args: []);
  }

  /// `Node · {profile}`
  String edBNodeSubtitle(Object profile) {
    return Intl.message(
      'Node · $profile',
      name: 'edBNodeSubtitle',
      desc: '',
      args: [profile],
    );
  }

  /// `Open the node's YAML`
  String get edBOpenNodeYaml {
    return Intl.message(
      'Open the node\'s YAML',
      name: 'edBOpenNodeYaml',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get edBFieldName {
    return Intl.message('Name', name: 'edBFieldName', desc: '', args: []);
  }

  /// `Address`
  String get edBFieldServer {
    return Intl.message('Address', name: 'edBFieldServer', desc: '', args: []);
  }

  /// `Type`
  String get edBFieldType {
    return Intl.message('Type', name: 'edBFieldType', desc: '', args: []);
  }

  /// `Port`
  String get edBFieldPort {
    return Intl.message('Port', name: 'edBFieldPort', desc: '', args: []);
  }

  /// `Password`
  String get edBFieldPassword {
    return Intl.message(
      'Password',
      name: 'edBFieldPassword',
      desc: '',
      args: [],
    );
  }

  /// `Cipher`
  String get edBFieldCipher {
    return Intl.message('Cipher', name: 'edBFieldCipher', desc: '', args: []);
  }

  /// `Server name (SNI)`
  String get edBFieldSni {
    return Intl.message(
      'Server name (SNI)',
      name: 'edBFieldSni',
      desc: '',
      args: [],
    );
  }

  /// `Public key`
  String get edBFieldRealityKey {
    return Intl.message(
      'Public key',
      name: 'edBFieldRealityKey',
      desc: '',
      args: [],
    );
  }

  /// `Fingerprint`
  String get edBFieldFingerprint {
    return Intl.message(
      'Fingerprint',
      name: 'edBFieldFingerprint',
      desc: '',
      args: [],
    );
  }

  /// `Network`
  String get edBFieldNetwork {
    return Intl.message('Network', name: 'edBFieldNetwork', desc: '', args: []);
  }

  /// `Path`
  String get edBFieldPath {
    return Intl.message('Path', name: 'edBFieldPath', desc: '', args: []);
  }

  /// `Service name`
  String get edBFieldServiceName {
    return Intl.message(
      'Service name',
      name: 'edBFieldServiceName',
      desc: '',
      args: [],
    );
  }

  /// `Mode`
  String get edBFieldMode {
    return Intl.message('Mode', name: 'edBFieldMode', desc: '', args: []);
  }

  /// `Packet encoding`
  String get edBFieldPacketEncoding {
    return Intl.message(
      'Packet encoding',
      name: 'edBFieldPacketEncoding',
      desc: '',
      args: [],
    );
  }

  /// `Skip certificate check`
  String get edBFieldSkipCert {
    return Intl.message(
      'Skip certificate check',
      name: 'edBFieldSkipCert',
      desc: '',
      args: [],
    );
  }

  /// `Obfuscation`
  String get edBFieldObfs {
    return Intl.message(
      'Obfuscation',
      name: 'edBFieldObfs',
      desc: '',
      args: [],
    );
  }

  /// `Obfuscation password`
  String get edBFieldObfsPassword {
    return Intl.message(
      'Obfuscation password',
      name: 'edBFieldObfsPassword',
      desc: '',
      args: [],
    );
  }

  /// `Upload speed`
  String get edBFieldUp {
    return Intl.message('Upload speed', name: 'edBFieldUp', desc: '', args: []);
  }

  /// `Download speed`
  String get edBFieldDown {
    return Intl.message(
      'Download speed',
      name: 'edBFieldDown',
      desc: '',
      args: [],
    );
  }

  /// `Congestion control`
  String get edBFieldCongestion {
    return Intl.message(
      'Congestion control',
      name: 'edBFieldCongestion',
      desc: '',
      args: [],
    );
  }

  /// `UDP relay mode`
  String get edBFieldUdpRelay {
    return Intl.message(
      'UDP relay mode',
      name: 'edBFieldUdpRelay',
      desc: '',
      args: [],
    );
  }

  /// `Show {field}`
  String edBShowField(Object field) {
    return Intl.message(
      'Show $field',
      name: 'edBShowField',
      desc: '',
      args: [field],
    );
  }

  /// `Hide {field}`
  String edBHideField(Object field) {
    return Intl.message(
      'Hide $field',
      name: 'edBHideField',
      desc: '',
      args: [field],
    );
  }

  /// `Encryption`
  String get edBSectionTls {
    return Intl.message(
      'Encryption',
      name: 'edBSectionTls',
      desc: '',
      args: [],
    );
  }

  /// `Key and short-id: {mask}`
  String edBRealitySubtitle(Object mask) {
    return Intl.message(
      'Key and short-id: $mask',
      name: 'edBRealitySubtitle',
      desc: '',
      args: [mask],
    );
  }

  /// `not set`
  String get edBNotSet {
    return Intl.message('not set', name: 'edBNotSet', desc: '', args: []);
  }

  /// `Transport`
  String get edBTransport {
    return Intl.message('Transport', name: 'edBTransport', desc: '', args: []);
  }

  /// `More options`
  String get edBMoreOptions {
    return Intl.message(
      'More options',
      name: 'edBMoreOptions',
      desc: '',
      args: [],
    );
  }

  /// `path {path}`
  String edBPathValue(Object path) {
    return Intl.message(
      'path $path',
      name: 'edBPathValue',
      desc: '',
      args: [path],
    );
  }

  /// `mode {mode}`
  String edBModeValue(Object mode) {
    return Intl.message(
      'mode $mode',
      name: 'edBModeValue',
      desc: '',
      args: [mode],
    );
  }

  /// `Separate values with commas`
  String get edBCommaList {
    return Intl.message(
      'Separate values with commas',
      name: 'edBCommaList',
      desc: '',
      args: [],
    );
  }

  /// `The form doesn't know this protocol: edit the rest of its fields in YAML`
  String get edBUnknownType {
    return Intl.message(
      'The form doesn\'t know this protocol: edit the rest of its fields in YAML',
      name: 'edBUnknownType',
      desc: '',
      args: [],
    );
  }

  /// `Enter a name`
  String get edBErrName {
    return Intl.message('Enter a name', name: 'edBErrName', desc: '', args: []);
  }

  /// `This name is taken`
  String get edBErrNameTaken {
    return Intl.message(
      'This name is taken',
      name: 'edBErrNameTaken',
      desc: '',
      args: [],
    );
  }

  /// `Enter an address`
  String get edBErrServer {
    return Intl.message(
      'Enter an address',
      name: 'edBErrServer',
      desc: '',
      args: [],
    );
  }

  /// `A port from 1 to 65535`
  String get edBErrPort {
    return Intl.message(
      'A port from 1 to 65535',
      name: 'edBErrPort',
      desc: '',
      args: [],
    );
  }

  /// `Groups`
  String get edBGroupsTitle {
    return Intl.message('Groups', name: 'edBGroupsTitle', desc: '', args: []);
  }

  /// `{count, plural, =1{1 group} other{{count} groups}}`
  String edBGroupCount(num count) {
    return Intl.plural(
      count,
      one: '1 group',
      other: '$count groups',
      name: 'edBGroupCount',
      desc: '',
      args: [count],
    );
  }

  /// `Create group`
  String get edBCreateGroup {
    return Intl.message(
      'Create group',
      name: 'edBCreateGroup',
      desc: '',
      args: [],
    );
  }

  /// `Auto`
  String get edBModeAuto {
    return Intl.message('Auto', name: 'edBModeAuto', desc: '', args: []);
  }

  /// `Fallback`
  String get edBModeFallback {
    return Intl.message(
      'Fallback',
      name: 'edBModeFallback',
      desc: '',
      args: [],
    );
  }

  /// `Manual`
  String get edBModeManual {
    return Intl.message('Manual', name: 'edBModeManual', desc: '', args: []);
  }

  /// `from subscription {name}`
  String edBFromSubscription(Object name) {
    return Intl.message(
      'from subscription $name',
      name: 'edBFromSubscription',
      desc: '',
      args: [name],
    );
  }

  /// `No groups yet`
  String get edBGroupsEmpty {
    return Intl.message(
      'No groups yet',
      name: 'edBGroupsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `A group picks a node for the rules: by itself or by your choice`
  String get edBGroupsEmptyText {
    return Intl.message(
      'A group picks a node for the rules: by itself or by your choice',
      name: 'edBGroupsEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `New group`
  String get edBNewGroup {
    return Intl.message('New group', name: 'edBNewGroup', desc: '', args: []);
  }

  /// `Group · {profile}`
  String edBGroupSubtitle(Object profile) {
    return Intl.message(
      'Group · $profile',
      name: 'edBGroupSubtitle',
      desc: '',
      args: [profile],
    );
  }

  /// `More: duplicate, delete`
  String get edBGroupMenu {
    return Intl.message(
      'More: duplicate, delete',
      name: 'edBGroupMenu',
      desc: '',
      args: [],
    );
  }

  /// `Duplicate`
  String get edBDuplicate {
    return Intl.message('Duplicate', name: 'edBDuplicate', desc: '', args: []);
  }

  /// `How to pick a node`
  String get edBHowToPick {
    return Intl.message(
      'How to pick a node',
      name: 'edBHowToPick',
      desc: '',
      args: [],
    );
  }

  /// `Picks the node with the lowest latency itself`
  String get edBModeAutoHint {
    return Intl.message(
      'Picks the node with the lowest latency itself',
      name: 'edBModeAutoHint',
      desc: '',
      args: [],
    );
  }

  /// `Takes the first working node, in order`
  String get edBModeFallbackHint {
    return Intl.message(
      'Takes the first working node, in order',
      name: 'edBModeFallbackHint',
      desc: '',
      args: [],
    );
  }

  /// `You pick the node on the Servers tab`
  String get edBModeManualHint {
    return Intl.message(
      'You pick the node on the Servers tab',
      name: 'edBModeManualHint',
      desc: '',
      args: [],
    );
  }

  /// `Pick nodes`
  String get edBSourcePick {
    return Intl.message(
      'Pick nodes',
      name: 'edBSourcePick',
      desc: '',
      args: [],
    );
  }

  /// `From subscription`
  String get edBSourceSubscription {
    return Intl.message(
      'From subscription',
      name: 'edBSourceSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Remove {name} from the group`
  String edBRemoveFromGroup(Object name) {
    return Intl.message(
      'Remove $name from the group',
      name: 'edBRemoveFromGroup',
      desc: '',
      args: [name],
    );
  }

  /// `Add subscription`
  String get edBAddSubscription {
    return Intl.message(
      'Add subscription',
      name: 'edBAddSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Add to the group`
  String get edBAddToGroup {
    return Intl.message(
      'Add to the group',
      name: 'edBAddToGroup',
      desc: '',
      args: [],
    );
  }

  /// `group`
  String get edBGroupMember {
    return Intl.message('group', name: 'edBGroupMember', desc: '', args: []);
  }

  /// `Everything is already in the group`
  String get edBNothingToAdd {
    return Intl.message(
      'Everything is already in the group',
      name: 'edBNothingToAdd',
      desc: '',
      args: [],
    );
  }

  /// `This profile has no subscriptions`
  String get edBNoSubscriptions {
    return Intl.message(
      'This profile has no subscriptions',
      name: 'edBNoSubscriptions',
      desc: '',
      args: [],
    );
  }

  /// `Add at least one node`
  String get edBErrNoMembers {
    return Intl.message(
      'Add at least one node',
      name: 'edBErrNoMembers',
      desc: '',
      args: [],
    );
  }

  /// `Add at least one subscription`
  String get edBErrNoSubscription {
    return Intl.message(
      'Add at least one subscription',
      name: 'edBErrNoSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Fine-tune`
  String get edBFineTune {
    return Intl.message('Fine-tune', name: 'edBFineTune', desc: '', args: []);
  }

  /// `Checks every {seconds} s`
  String edBCheckEvery(Object seconds) {
    return Intl.message(
      'Checks every $seconds s',
      name: 'edBCheckEvery',
      desc: '',
      args: [seconds],
    );
  }

  /// `Default check interval`
  String get edBCheckDefault {
    return Intl.message(
      'Default check interval',
      name: 'edBCheckDefault',
      desc: '',
      args: [],
    );
  }

  /// `More`
  String get edBMoreTitle {
    return Intl.message('More', name: 'edBMoreTitle', desc: '', args: []);
  }

  /// `Override`
  String get edBOverride {
    return Intl.message('Override', name: 'edBOverride', desc: '', args: []);
  }

  /// `Your own rules that survive an update · {mode}`
  String edBOverrideSubtitle(Object mode) {
    return Intl.message(
      'Your own rules that survive an update · $mode',
      name: 'edBOverrideSubtitle',
      desc: '',
      args: [mode],
    );
  }

  /// `Standard`
  String get edBModeStandard {
    return Intl.message(
      'Standard',
      name: 'edBModeStandard',
      desc: '',
      args: [],
    );
  }

  /// `Script`
  String get edBModeScript {
    return Intl.message('Script', name: 'edBModeScript', desc: '', args: []);
  }

  /// `View and edit the whole profile`
  String get edBYamlSubtitle {
    return Intl.message(
      'View and edit the whole profile',
      name: 'edBYamlSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Export`
  String get edBExport {
    return Intl.message('Export', name: 'edBExport', desc: '', args: []);
  }

  /// `Save {profile} to a file`
  String edBExportSubtitle(Object profile) {
    return Intl.message(
      'Save $profile to a file',
      name: 'edBExportSubtitle',
      desc: '',
      args: [profile],
    );
  }

  /// `Saved to a file`
  String get edBExported {
    return Intl.message(
      'Saved to a file',
      name: 'edBExported',
      desc: '',
      args: [],
    );
  }

  /// `Delete profile`
  String get edBDeleteProfile {
    return Intl.message(
      'Delete profile',
      name: 'edBDeleteProfile',
      desc: '',
      args: [],
    );
  }

  /// `Asks for confirmation`
  String get edBDeleteProfileSubtitle {
    return Intl.message(
      'Asks for confirmation',
      name: 'edBDeleteProfileSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Delete {profile}?`
  String edBDeleteProfileTitle(Object profile) {
    return Intl.message(
      'Delete $profile?',
      name: 'edBDeleteProfileTitle',
      desc: '',
      args: [profile],
    );
  }

  /// `The profile and its settings will be removed. This can't be undone.`
  String get edBDeleteProfileText {
    return Intl.message(
      'The profile and its settings will be removed. This can\'t be undone.',
      name: 'edBDeleteProfileText',
      desc: '',
      args: [],
    );
  }

  /// `This is the active profile: {next} becomes active. This can't be undone.`
  String edBDeleteActiveProfileText(Object next) {
    return Intl.message(
      'This is the active profile: $next becomes active. This can\'t be undone.',
      name: 'edBDeleteActiveProfileText',
      desc: '',
      args: [next],
    );
  }

  /// `This is the only profile: the VPN turns off. This can't be undone.`
  String get edBDeleteLastProfileText {
    return Intl.message(
      'This is the only profile: the VPN turns off. This can\'t be undone.',
      name: 'edBDeleteLastProfileText',
      desc: '',
      args: [],
    );
  }

  /// `Result`
  String get edBResult {
    return Intl.message('Result', name: 'edBResult', desc: '', args: []);
  }

  /// `{profile} · compiled config`
  String edBCompiledSubtitle(Object profile) {
    return Intl.message(
      '$profile · compiled config',
      name: 'edBCompiledSubtitle',
      desc: '',
      args: [profile],
    );
  }

  /// `Your rules are added to the profile and checked before its own rules. The profile itself doesn't change.`
  String get edBStandardHint {
    return Intl.message(
      'Your rules are added to the profile and checked before its own rules. The profile itself doesn\'t change.',
      name: 'edBStandardHint',
      desc: '',
      args: [],
    );
  }

  /// `The script gets the assembled config and can change it. The profile itself doesn't change.`
  String get edBScriptHint {
    return Intl.message(
      'The script gets the assembled config and can change it. The profile itself doesn\'t change.',
      name: 'edBScriptHint',
      desc: '',
      args: [],
    );
  }

  /// `When updated by link`
  String get edBOnUpdateTitle {
    return Intl.message(
      'When updated by link',
      name: 'edBOnUpdateTitle',
      desc: '',
      args: [],
    );
  }

  /// `Rules on this screen`
  String get edBOnUpdateRules {
    return Intl.message(
      'Rules on this screen',
      name: 'edBOnUpdateRules',
      desc: '',
      args: [],
    );
  }

  /// `App routes`
  String get edBOnUpdateApps {
    return Intl.message(
      'App routes',
      name: 'edBOnUpdateApps',
      desc: '',
      args: [],
    );
  }

  /// `Nodes, groups, rules, scenarios and lists from the subscription, with your edits`
  String get edBOnUpdateReplaced {
    return Intl.message(
      'Nodes, groups, rules, scenarios and lists from the subscription, with your edits',
      name: 'edBOnUpdateReplaced',
      desc: '',
      args: [],
    );
  }

  /// `stay`
  String get edBOnUpdateStay {
    return Intl.message('stay', name: 'edBOnUpdateStay', desc: '', args: []);
  }

  /// `are replaced`
  String get edBOnUpdateReplace {
    return Intl.message(
      'are replaced',
      name: 'edBOnUpdateReplace',
      desc: '',
      args: [],
    );
  }

  /// `Your rules`
  String get edBOwnRules {
    return Intl.message('Your rules', name: 'edBOwnRules', desc: '', args: []);
  }

  /// `none yet`
  String get edBNoneYet {
    return Intl.message('none yet', name: 'edBNoneYet', desc: '', args: []);
  }

  /// `Rules for all profiles`
  String get edBGlobalRules {
    return Intl.message(
      'Rules for all profiles',
      name: 'edBGlobalRules',
      desc: '',
      args: [],
    );
  }

  /// `Settings › Advanced`
  String get edBGlobalRulesSubtitle {
    return Intl.message(
      'Settings › Advanced',
      name: 'edBGlobalRulesSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `{profile} · for this profile`
  String edBForThisProfile(Object profile) {
    return Intl.message(
      '$profile · for this profile',
      name: 'edBForThisProfile',
      desc: '',
      args: [profile],
    );
  }

  /// `No rules for all profiles yet`
  String get edBGlobalRulesEmpty {
    return Intl.message(
      'No rules for all profiles yet',
      name: 'edBGlobalRulesEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Move up`
  String get edBMoveUp {
    return Intl.message('Move up', name: 'edBMoveUp', desc: '', args: []);
  }

  /// `Move down`
  String get edBMoveDown {
    return Intl.message('Move down', name: 'edBMoveDown', desc: '', args: []);
  }

  /// `Rule deleted`
  String get edBRuleDeleted {
    return Intl.message(
      'Rule deleted',
      name: 'edBRuleDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Scripts`
  String get edBScripts {
    return Intl.message('Scripts', name: 'edBScripts', desc: '', args: []);
  }

  /// `No scripts yet`
  String get edBScriptsEmpty {
    return Intl.message(
      'No scripts yet',
      name: 'edBScriptsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Manage scripts`
  String get edBScriptsManage {
    return Intl.message(
      'Manage scripts',
      name: 'edBScriptsManage',
      desc: '',
      args: [],
    );
  }

  /// `New rule`
  String get edBRuleNew {
    return Intl.message('New rule', name: 'edBRuleNew', desc: '', args: []);
  }

  /// `Rule`
  String get edBRuleEdit {
    return Intl.message('Rule', name: 'edBRuleEdit', desc: '', args: []);
  }

  /// `Address, IP, country or app`
  String get edBRuleValue {
    return Intl.message(
      'Address, IP, country or app',
      name: 'edBRuleValue',
      desc: '',
      args: [],
    );
  }

  /// `Rule type`
  String get edBRuleType {
    return Intl.message('Rule type', name: 'edBRuleType', desc: '', args: []);
  }

  /// `Where to`
  String get edBRuleWhere {
    return Intl.message('Where to', name: 'edBRuleWhere', desc: '', args: []);
  }

  /// `This doesn't fit the type`
  String get edBRuleBadValue {
    return Intl.message(
      'This doesn\'t fit the type',
      name: 'edBRuleBadValue',
      desc: '',
      args: [],
    );
  }

  /// `Find`
  String get edBFind {
    return Intl.message('Find', name: 'edBFind', desc: '', args: []);
  }

  /// `More: copy, export`
  String get edBYamlMenu {
    return Intl.message(
      'More: copy, export',
      name: 'edBYamlMenu',
      desc: '',
      args: [],
    );
  }

  /// `Copy`
  String get edBCopy {
    return Intl.message('Copy', name: 'edBCopy', desc: '', args: []);
  }

  /// `Copied`
  String get edBCopied {
    return Intl.message('Copied', name: 'edBCopied', desc: '', args: []);
  }

  /// `{profile} · editing`
  String edBYamlEditing(Object profile) {
    return Intl.message(
      '$profile · editing',
      name: 'edBYamlEditing',
      desc: '',
      args: [profile],
    );
  }

  /// `An update by link overwrites edits. Lasting ones go in `
  String get edBYamlUpdateWarning {
    return Intl.message(
      'An update by link overwrites edits. Lasting ones go in ',
      name: 'edBYamlUpdateWarning',
      desc: '',
      args: [],
    );
  }

  /// `Override`
  String get edBYamlUpdateWarningLink {
    return Intl.message(
      'Override',
      name: 'edBYamlUpdateWarningLink',
      desc: '',
      args: [],
    );
  }

  /// `Expected a YAML map`
  String get edBYamlNotMap {
    return Intl.message(
      'Expected a YAML map',
      name: 'edBYamlNotMap',
      desc: '',
      args: [],
    );
  }

  /// `Node · YAML`
  String get edBNodeYamlSubtitle {
    return Intl.message(
      'Node · YAML',
      name: 'edBNodeYamlSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Group · YAML`
  String get edBGroupYamlSubtitle {
    return Intl.message(
      'Group · YAML',
      name: 'edBGroupYamlSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `List`
  String get edBListTitle {
    return Intl.message('List', name: 'edBListTitle', desc: '', args: []);
  }

  /// `New list`
  String get edBNewList {
    return Intl.message('New list', name: 'edBNewList', desc: '', args: []);
  }

  /// `{profile} · Rules`
  String edBListSubtitle(Object profile) {
    return Intl.message(
      '$profile · Rules',
      name: 'edBListSubtitle',
      desc: '',
      args: [profile],
    );
  }

  /// `Source`
  String get edBListSource {
    return Intl.message('Source', name: 'edBListSource', desc: '', args: []);
  }

  /// `By link`
  String get edBListByLink {
    return Intl.message('By link', name: 'edBListByLink', desc: '', args: []);
  }

  /// `From file`
  String get edBListFromFile {
    return Intl.message(
      'From file',
      name: 'edBListFromFile',
      desc: '',
      args: [],
    );
  }

  /// `Link`
  String get edBListLink {
    return Intl.message('Link', name: 'edBListLink', desc: '', args: []);
  }

  /// `Entries`
  String get edBListEntries {
    return Intl.message('Entries', name: 'edBListEntries', desc: '', args: []);
  }

  /// `One per line`
  String get edBListEntriesHint {
    return Intl.message(
      'One per line',
      name: 'edBListEntriesHint',
      desc: '',
      args: [],
    );
  }

  /// `Load from file`
  String get edBListLoadFile {
    return Intl.message(
      'Load from file',
      name: 'edBListLoadFile',
      desc: '',
      args: [],
    );
  }

  /// `What's inside`
  String get edBListContents {
    return Intl.message(
      'What\'s inside',
      name: 'edBListContents',
      desc: '',
      args: [],
    );
  }

  /// `Domains`
  String get edBContentsDomains {
    return Intl.message(
      'Domains',
      name: 'edBContentsDomains',
      desc: '',
      args: [],
    );
  }

  /// `Mixed`
  String get edBContentsMixed {
    return Intl.message('Mixed', name: 'edBContentsMixed', desc: '', args: []);
  }

  /// `Each line is a domain; subdomains match too`
  String get edBContentsDomainsHint {
    return Intl.message(
      'Each line is a domain; subdomains match too',
      name: 'edBContentsDomainsHint',
      desc: '',
      args: [],
    );
  }

  /// `Each line is an IP address or a subnet`
  String get edBContentsIpHint {
    return Intl.message(
      'Each line is an IP address or a subnet',
      name: 'edBContentsIpHint',
      desc: '',
      args: [],
    );
  }

  /// `Each line is a rule, e.g. DOMAIN-SUFFIX,example.com`
  String get edBContentsMixedHint {
    return Intl.message(
      'Each line is a rule, e.g. DOMAIN-SUFFIX,example.com',
      name: 'edBContentsMixedHint',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 entry} other{{count} entries}}`
  String edBEntryCount(num count) {
    return Intl.plural(
      count,
      one: '1 entry',
      other: '$count entries',
      name: 'edBEntryCount',
      desc: '',
      args: [count],
    );
  }

  /// `Updated {ago}`
  String edBUpdatedAgo(Object ago) {
    return Intl.message(
      'Updated $ago',
      name: 'edBUpdatedAgo',
      desc: '',
      args: [ago],
    );
  }

  /// `Update list`
  String get edBRefreshList {
    return Intl.message(
      'Update list',
      name: 'edBRefreshList',
      desc: '',
      args: [],
    );
  }

  /// `Counted once this profile is connected`
  String get edBListNotLoaded {
    return Intl.message(
      'Counted once this profile is connected',
      name: 'edBListNotLoaded',
      desc: '',
      args: [],
    );
  }

  /// `Used`
  String get edBUsed {
    return Intl.message('Used', name: 'edBUsed', desc: '', args: []);
  }

  /// `Rules → {dest}`
  String edBUsedInRules(Object dest) {
    return Intl.message(
      'Rules → $dest',
      name: 'edBUsedInRules',
      desc: '',
      args: [dest],
    );
  }

  /// `Scenario {name} → {dest}`
  String edBUsedInScenario(Object name, Object dest) {
    return Intl.message(
      'Scenario $name → $dest',
      name: 'edBUsedInScenario',
      desc: '',
      args: [name, dest],
    );
  }

  /// `{text} and {count} more`
  String edBUsedMore(Object text, Object count) {
    return Intl.message(
      '$text and $count more',
      name: 'edBUsedMore',
      desc: '',
      args: [text, count],
    );
  }

  /// `Not used yet`
  String get edBNotUsed {
    return Intl.message('Not used yet', name: 'edBNotUsed', desc: '', args: []);
  }

  /// `Enter a link`
  String get edBErrLink {
    return Intl.message('Enter a link', name: 'edBErrLink', desc: '', args: []);
  }

  /// `Add at least one entry`
  String get edBErrEntries {
    return Intl.message(
      'Add at least one entry',
      name: 'edBErrEntries',
      desc: '',
      args: [],
    );
  }

  /// `Can't undo: the profile changed since`
  String get edBUndoConflict {
    return Intl.message(
      'Can\'t undo: the profile changed since',
      name: 'edBUndoConflict',
      desc: '',
      args: [],
    );
  }

  /// `Can't delete: the profile would be left without nodes or groups`
  String get edBBlockedLast {
    return Intl.message(
      'Can\'t delete: the profile would be left without nodes or groups',
      name: 'edBBlockedLast',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 rule deleted} other{{count} rules deleted}}`
  String edBRulesDeleted(num count) {
    return Intl.plural(
      count,
      one: '1 rule deleted',
      other: '$count rules deleted',
      name: 'edBRulesDeleted',
      desc: '',
      args: [count],
    );
  }

  /// `Rule moved`
  String get edBRuleMoved {
    return Intl.message('Rule moved', name: 'edBRuleMoved', desc: '', args: []);
  }

  /// `Select`
  String get edBSelect {
    return Intl.message('Select', name: 'edBSelect', desc: '', args: []);
  }

  /// `Delete ({count})`
  String edBDeleteSelected(Object count) {
    return Intl.message(
      'Delete ($count)',
      name: 'edBDeleteSelected',
      desc: '',
      args: [count],
    );
  }

  /// `Can't rename: rule {number} names the list in a way only YAML can change`
  String edBListRenameBlockedRule(Object number) {
    return Intl.message(
      'Can\'t rename: rule $number names the list in a way only YAML can change',
      name: 'edBListRenameBlockedRule',
      desc: '',
      args: [number],
    );
  }

  /// `Can't rename: scenario {scenario} names the list in a way only YAML can change`
  String edBListRenameBlockedScenario(Object scenario) {
    return Intl.message(
      'Can\'t rename: scenario $scenario names the list in a way only YAML can change',
      name: 'edBListRenameBlockedScenario',
      desc: '',
      args: [scenario],
    );
  }

  /// `File next to the profile`
  String get edBListLocalFile {
    return Intl.message(
      'File next to the profile',
      name: 'edBListLocalFile',
      desc: '',
      args: [],
    );
  }

  /// `Its entries live in the file; here only what is inside can change`
  String get edBListLocalFileHint {
    return Intl.message(
      'Its entries live in the file; here only what is inside can change',
      name: 'edBListLocalFileHint',
      desc: '',
      args: [],
    );
  }

  /// `The profile changed while saving. Open it again and repeat the edit`
  String get edBProfileChangedMeanwhile {
    return Intl.message(
      'The profile changed while saving. Open it again and repeat the edit',
      name: 'edBProfileChangedMeanwhile',
      desc: '',
      args: [],
    );
  }

  /// `the profile did not start with this change; the previous one keeps running`
  String get edBApplyRefused {
    return Intl.message(
      'the profile did not start with this change; the previous one keeps running',
      name: 'edBApplyRefused',
      desc: '',
      args: [],
    );
  }

  /// `Not saved`
  String get edBNotSavedTitle {
    return Intl.message(
      'Not saved',
      name: 'edBNotSavedTitle',
      desc: '',
      args: [],
    );
  }

  /// `The node changed since it was opened (a subscription update?). Open it again`
  String get edBNodeChangedMeanwhile {
    return Intl.message(
      'The node changed since it was opened (a subscription update?). Open it again',
      name: 'edBNodeChangedMeanwhile',
      desc: '',
      args: [],
    );
  }

  /// `The group changed since it was opened (a subscription update?). Open it again`
  String get edBGroupChangedMeanwhile {
    return Intl.message(
      'The group changed since it was opened (a subscription update?). Open it again',
      name: 'edBGroupChangedMeanwhile',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get edBSelectAll {
    return Intl.message('All', name: 'edBSelectAll', desc: '', args: []);
  }

  /// `The list changed since it was opened (a subscription update?). Open it again`
  String get edBListChangedMeanwhile {
    return Intl.message(
      'The list changed since it was opened (a subscription update?). Open it again',
      name: 'edBListChangedMeanwhile',
      desc: '',
      args: [],
    );
  }

  /// `Step back`
  String get edBUndoStep {
    return Intl.message('Step back', name: 'edBUndoStep', desc: '', args: []);
  }

  /// `Redo`
  String get edBRedoStep {
    return Intl.message('Redo', name: 'edBRedoStep', desc: '', args: []);
  }

  /// `Can't delete: group {group} would be left empty, and rules point to it`
  String edBBlockedCascade(Object group) {
    return Intl.message(
      'Can\'t delete: group $group would be left empty, and rules point to it',
      name: 'edBBlockedCascade',
      desc: '',
      args: [group],
    );
  }

  /// `Also nodes`
  String get edBAlsoNodes {
    return Intl.message('Also nodes', name: 'edBAlsoNodes', desc: '', args: []);
  }

  /// `Can't delete: “Via VPN” rules in Override go through group {group}`
  String edBBlockedVpnRules(Object group) {
    return Intl.message(
      'Can\'t delete: “Via VPN” rules in Override go through group $group',
      name: 'edBBlockedVpnRules',
      desc: '',
      args: [group],
    );
  }

  /// `nothing in the profile is called “{name}”`
  String edBMissingReference(Object name) {
    return Intl.message(
      'nothing in the profile is called “$name”',
      name: 'edBMissingReference',
      desc: '',
      args: [name],
    );
  }

  /// `Can't delete: rule {number} uses the list`
  String edBListUsedByRule(Object number) {
    return Intl.message(
      'Can\'t delete: rule $number uses the list',
      name: 'edBListUsedByRule',
      desc: '',
      args: [number],
    );
  }

  /// `Can't delete: scenario {scenario} uses the list`
  String edBListUsedByScenario(Object scenario) {
    return Intl.message(
      'Can\'t delete: scenario $scenario uses the list',
      name: 'edBListUsedByScenario',
      desc: '',
      args: [scenario],
    );
  }

  /// `the rule “{line}” has no target`
  String edBBadRule(Object line) {
    return Intl.message(
      'the rule “$line” has no target',
      name: 'edBBadRule',
      desc: '',
      args: [line],
    );
  }

  /// `Can't delete: the profile's {section} settings use it`
  String edBBlockedSection(Object section) {
    return Intl.message(
      'Can\'t delete: the profile\'s $section settings use it',
      name: 'edBBlockedSection',
      desc: '',
      args: [section],
    );
  }

  /// `Rule {number}`
  String edBUsedInRule(Object number) {
    return Intl.message(
      'Rule $number',
      name: 'edBUsedInRule',
      desc: '',
      args: [number],
    );
  }

  /// `Needed for this protocol`
  String get edBErrRequired {
    return Intl.message(
      'Needed for this protocol',
      name: 'edBErrRequired',
      desc: '',
      args: [],
    );
  }

  /// `This type doesn't fit: the profile's {section} settings use the list`
  String edBListKindBlocked(Object section) {
    return Intl.message(
      'This type doesn\'t fit: the profile\'s $section settings use the list',
      name: 'edBListKindBlocked',
      desc: '',
      args: [section],
    );
  }

  /// `The core does not know this value`
  String get edBErrUnsupported {
    return Intl.message(
      'The core does not know this value',
      name: 'edBErrUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `The key does not fit this cipher`
  String get edBErrSsKey {
    return Intl.message(
      'The key does not fit this cipher',
      name: 'edBErrSsKey',
      desc: '',
      args: [],
    );
  }

  /// `node “{name}”, {key}: {reason}`
  String edBBadNode(Object key, Object name, Object reason) {
    return Intl.message(
      'node “$name”, $key: $reason',
      name: 'edBBadNode',
      desc: '',
      args: [key, name, reason],
    );
  }

  /// `the list “{name}” has a type the {section} settings do not take`
  String edBBadListKind(Object name, Object section) {
    return Intl.message(
      'the list “$name” has a type the $section settings do not take',
      name: 'edBBadListKind',
      desc: '',
      args: [name, section],
    );
  }

  /// `A Reality key is 43 base64url characters`
  String get edBErrRealityKey {
    return Intl.message(
      'A Reality key is 43 base64url characters',
      name: 'edBErrRealityKey',
      desc: '',
      args: [],
    );
  }

  /// `A short-id is up to 16 hex digits, an even number`
  String get edBErrShortId {
    return Intl.message(
      'A short-id is up to 16 hex digits, an even number',
      name: 'edBErrShortId',
      desc: '',
      args: [],
    );
  }

  /// `these refer to each other in a circle: {names}`
  String edBCycle(Object names) {
    return Intl.message(
      'these refer to each other in a circle: $names',
      name: 'edBCycle',
      desc: '',
      args: [names],
    );
  }

  /// `The chosen script does not work, so the mode is not on yet. Pick another one`
  String get edBScriptPickAnother {
    return Intl.message(
      'The chosen script does not work, so the mode is not on yet. Pick another one',
      name: 'edBScriptPickAnother',
      desc: '',
      args: [],
    );
  }

  /// `“{name}”, {key}: the regular expression has an error`
  String edBBadFilter(Object key, Object name) {
    return Intl.message(
      '“$name”, $key: the regular expression has an error',
      name: 'edBBadFilter',
      desc: '',
      args: [key, name],
    );
  }

  /// `The regular expression has an error`
  String get edBErrFilter {
    return Intl.message(
      'The regular expression has an error',
      name: 'edBErrFilter',
      desc: '',
      args: [],
    );
  }

  /// `“{name}”, {key}: the core did not answer, so the regular expression was not checked`
  String edBFilterUnchecked(Object key, Object name) {
    return Intl.message(
      '“$name”, $key: the core did not answer, so the regular expression was not checked',
      name: 'edBFilterUnchecked',
      desc: '',
      args: [key, name],
    );
  }

  /// `The core did not answer, so the regular expression was not checked. Try again`
  String get edBErrFilterUnchecked {
    return Intl.message(
      'The core did not answer, so the regular expression was not checked. Try again',
      name: 'edBErrFilterUnchecked',
      desc: '',
      args: [],
    );
  }

  /// `An .mrs file holds only domains or only IPs. Pick which`
  String get edBListMixedMrs {
    return Intl.message(
      'An .mrs file holds only domains or only IPs. Pick which',
      name: 'edBListMixedMrs',
      desc: '',
      args: [],
    );
  }

  /// `“Via VPN” has nowhere to go in profiles without groups: {names}. Pick “Bypass VPN” or “Block” for a rule of every profile.`
  String setGlobalVpnNoGroups(String names) {
    return Intl.message(
      '“Via VPN” has nowhere to go in profiles without groups: $names. Pick “Bypass VPN” or “Block” for a rule of every profile.',
      name: 'setGlobalVpnNoGroups',
      desc: '',
      args: [names],
    );
  }

  /// `IPv6 range`
  String get edATypeIp6 {
    return Intl.message('IPv6 range', name: 'edATypeIp6', desc: '', args: []);
  }

  /// `“{name}” is in the groups {groups}. Delete it and take it out of them?`
  String edBGroupInGroups(String name, String groups) {
    return Intl.message(
      '“$name” is in the groups $groups. Delete it and take it out of them?',
      name: 'edBGroupInGroups',
      desc: '',
      args: [name, groups],
    );
  }

  /// `The subscription did not download`
  String get homeErrNetworkTitle {
    return Intl.message(
      'The subscription did not download',
      name: 'homeErrNetworkTitle',
      desc: '',
      args: [],
    );
  }

  /// `not downloaded`
  String get homeStepLinkNetwork {
    return Intl.message(
      'not downloaded',
      name: 'homeStepLinkNetwork',
      desc: '',
      args: [],
    );
  }

  /// `This is the core's own connection (DNS, lists, subscriptions): a rule for its address would only cut the core off.`
  String get diagCoreOwnConnection {
    return Intl.message(
      'This is the core\'s own connection (DNS, lists, subscriptions): a rule for its address would only cut the core off.',
      name: 'diagCoreOwnConnection',
      desc: '',
      args: [],
    );
  }

  /// `The core's process stopped`
  String get coreServiceDisconnected {
    return Intl.message(
      'The core\'s process stopped',
      name: 'coreServiceDisconnected',
      desc: '',
      args: [],
    );
  }

  /// `The tunnel did not start: {error}`
  String tunnelStartFailed(Object error) {
    return Intl.message(
      'The tunnel did not start: $error',
      name: 'tunnelStartFailed',
      desc: '',
      args: [error],
    );
  }

  /// `This GeoSite file lacks categories the profile uses: {names}`
  String setGeoImportLacks(Object names) {
    return Intl.message(
      'This GeoSite file lacks categories the profile uses: $names',
      name: 'setGeoImportLacks',
      desc: '',
      args: [names],
    );
  }

  /// `The imported {name} did not work ({reason}); the previous one is back`
  String setGeoImportRefused(Object name, Object reason) {
    return Intl.message(
      'The imported $name did not work ($reason); the previous one is back',
      name: 'setGeoImportRefused',
      desc: '',
      args: [name, reason],
    );
  }

  /// `Help make Flint better`
  String get telemetryConsentTitle {
    return Intl.message(
      'Help make Flint better',
      name: 'telemetryConsentTitle',
      desc: '',
      args: [],
    );
  }

  /// `Flint can send crash reports and anonymous usage statistics to its developers. They show what breaks on which phones, networks and setups, so it gets fixed.\n\nCrash reports: the error and where in the app it happened, the app and Android versions, the phone model. Statistics: whether connections succeed, the mode, the protocol type, the network type.\n\nNever sent: your servers, addresses, links, keys, the sites you visit, or any identifier of you or your phone. You can change this at any time in Settings › Reports and statistics.`
  String get telemetryConsentDesc {
    return Intl.message(
      'Flint can send crash reports and anonymous usage statistics to its developers. They show what breaks on which phones, networks and setups, so it gets fixed.\n\nCrash reports: the error and where in the app it happened, the app and Android versions, the phone model. Statistics: whether connections succeed, the mode, the protocol type, the network type.\n\nNever sent: your servers, addresses, links, keys, the sites you visit, or any identifier of you or your phone. You can change this at any time in Settings › Reports and statistics.',
      name: 'telemetryConsentDesc',
      desc: '',
      args: [],
    );
  }

  /// `Send both`
  String get telemetryConsentAll {
    return Intl.message(
      'Send both',
      name: 'telemetryConsentAll',
      desc: '',
      args: [],
    );
  }

  /// `Crash reports only`
  String get telemetryConsentCrashes {
    return Intl.message(
      'Crash reports only',
      name: 'telemetryConsentCrashes',
      desc: '',
      args: [],
    );
  }

  /// `Don't send`
  String get telemetryConsentNone {
    return Intl.message(
      'Don\'t send',
      name: 'telemetryConsentNone',
      desc: '',
      args: [],
    );
  }

  /// `Reports and statistics`
  String get setTelemetry {
    return Intl.message(
      'Reports and statistics',
      name: 'setTelemetry',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get setTelemetryAll {
    return Intl.message('All', name: 'setTelemetryAll', desc: '', args: []);
  }

  /// `Crashes`
  String get setTelemetryCrashesOnly {
    return Intl.message(
      'Crashes',
      name: 'setTelemetryCrashesOnly',
      desc: '',
      args: [],
    );
  }

  /// `Statistics`
  String get setTelemetryStatsOnly {
    return Intl.message(
      'Statistics',
      name: 'setTelemetryStatsOnly',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get setTelemetryOff {
    return Intl.message('Off', name: 'setTelemetryOff', desc: '', args: []);
  }

  /// `Send to the developers`
  String get setTelemetrySend {
    return Intl.message(
      'Send to the developers',
      name: 'setTelemetrySend',
      desc: '',
      args: [],
    );
  }

  /// `Crash reports`
  String get setTelemetryCrashes {
    return Intl.message(
      'Crash reports',
      name: 'setTelemetryCrashes',
      desc: '',
      args: [],
    );
  }

  /// `When Flint fails: the error, the app and Android versions, the phone model`
  String get setTelemetryCrashesDesc {
    return Intl.message(
      'When Flint fails: the error, the app and Android versions, the phone model',
      name: 'setTelemetryCrashesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Usage statistics`
  String get setTelemetryStats {
    return Intl.message(
      'Usage statistics',
      name: 'setTelemetryStats',
      desc: '',
      args: [],
    );
  }

  /// `Whether connections succeed: mode, protocol type, network type`
  String get setTelemetryStatsDesc {
    return Intl.message(
      'Whether connections succeed: mode, protocol type, network type',
      name: 'setTelemetryStatsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Never sent: servers, addresses, links, keys, visited sites, any identifier of you or your phone. Reports go only to the developers' own server and are kept there for up to six months.`
  String get setTelemetryNever {
    return Intl.message(
      'Never sent: servers, addresses, links, keys, visited sites, any identifier of you or your phone. Reports go only to the developers\' own server and are kept there for up to six months.',
      name: 'setTelemetryNever',
      desc: '',
      args: [],
    );
  }

  /// `Waiting to be sent`
  String get setTelemetryQueue {
    return Intl.message(
      'Waiting to be sent',
      name: 'setTelemetryQueue',
      desc: '',
      args: [],
    );
  }

  /// `Delete unsent`
  String get setTelemetryClear {
    return Intl.message(
      'Delete unsent',
      name: 'setTelemetryClear',
      desc: '',
      args: [],
    );
  }

  /// `Reports and events still on this phone`
  String get setTelemetryClearDesc {
    return Intl.message(
      'Reports and events still on this phone',
      name: 'setTelemetryClearDesc',
      desc: '',
      args: [],
    );
  }

  /// `Deleted`
  String get setTelemetryCleared {
    return Intl.message(
      'Deleted',
      name: 'setTelemetryCleared',
      desc: '',
      args: [],
    );
  }

  /// `What is sent, in full`
  String get setTelemetryPrivacy {
    return Intl.message(
      'What is sent, in full',
      name: 'setTelemetryPrivacy',
      desc: '',
      args: [],
    );
  }

  /// `Report a problem`
  String get reportProblem {
    return Intl.message(
      'Report a problem',
      name: 'reportProblem',
      desc: '',
      args: [],
    );
  }

  /// `Goes straight to the developers`
  String get reportProblemDesc {
    return Intl.message(
      'Goes straight to the developers',
      name: 'reportProblemDesc',
      desc: '',
      args: [],
    );
  }

  /// `What happened`
  String get reportProblemLabel {
    return Intl.message(
      'What happened',
      name: 'reportProblemLabel',
      desc: '',
      args: [],
    );
  }

  /// `What did you do, what did you expect, what happened instead`
  String get reportProblemHint {
    return Intl.message(
      'What did you do, what did you expect, what happened instead',
      name: 'reportProblemHint',
      desc: '',
      args: [],
    );
  }

  /// `Attach the log`
  String get reportAttachLog {
    return Intl.message(
      'Attach the log',
      name: 'reportAttachLog',
      desc: '',
      args: [],
    );
  }

  /// `Off by default. It may name your servers and groups; addresses, links and keys are removed`
  String get reportAttachLogDesc {
    return Intl.message(
      'Off by default. It may name your servers and groups; addresses, links and keys are removed',
      name: 'reportAttachLogDesc',
      desc: '',
      args: [],
    );
  }

  /// `Send`
  String get reportSend {
    return Intl.message('Send', name: 'reportSend', desc: '', args: []);
  }

  /// `Sent. Thank you!`
  String get reportSent {
    return Intl.message(
      'Sent. Thank you!',
      name: 'reportSent',
      desc: '',
      args: [],
    );
  }

  /// `Could not send. Check the connection and try again`
  String get reportFailed {
    return Intl.message(
      'Could not send. Check the connection and try again',
      name: 'reportFailed',
      desc: '',
      args: [],
    );
  }

  /// `Flint stopped unexpectedly`
  String get crashCardTitle {
    return Intl.message(
      'Flint stopped unexpectedly',
      name: 'crashCardTitle',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{A report is saved on this phone. Send it so the cause gets fixed? It has no addresses or keys.} other{{count} reports are saved on this phone. Send them so the cause gets fixed? They have no addresses or keys.}}`
  String crashCardText(int count) {
    return Intl.plural(
      count,
      one:
          'A report is saved on this phone. Send it so the cause gets fixed? It has no addresses or keys.',
      other:
          '$count reports are saved on this phone. Send them so the cause gets fixed? They have no addresses or keys.',
      name: 'crashCardText',
      desc: '',
      args: [count],
    );
  }

  /// `Send`
  String get crashCardSend {
    return Intl.message('Send', name: 'crashCardSend', desc: '', args: []);
  }

  /// `Don't send`
  String get crashCardDismiss {
    return Intl.message(
      'Don\'t send',
      name: 'crashCardDismiss',
      desc: '',
      args: [],
    );
  }

  /// `Imported without routing groups or rules; traffic may not route as expected`
  String get profileNoRoutingWarning {
    return Intl.message(
      'Imported without routing groups or rules; traffic may not route as expected',
      name: 'profileNoRoutingWarning',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ja'),
      Locale.fromSubtags(languageCode: 'ru'),
      Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
