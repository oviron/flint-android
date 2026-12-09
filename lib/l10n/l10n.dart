// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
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

  /// `IPv6`
  String get ipv6 {
    return Intl.message('IPv6', name: 'ipv6', desc: '', args: []);
  }

  /// `Appearance`
  String get appearance {
    return Intl.message('Appearance', name: 'appearance', desc: '', args: []);
  }

  /// `Engine`
  String get engine {
    return Intl.message('Engine', name: 'engine', desc: '', args: []);
  }

  /// `VPN settings`
  String get vpnSettings {
    return Intl.message(
      'VPN settings',
      name: 'vpnSettings',
      desc: '',
      args: [],
    );
  }

  /// `Routing rules`
  String get routingRules {
    return Intl.message(
      'Routing rules',
      name: 'routingRules',
      desc: '',
      args: [],
    );
  }

  /// `Ports, IPv6, hosts, find-process, geodata loader, test URL`
  String get coreDesc {
    return Intl.message(
      'Ports, IPv6, hosts, find-process, geodata loader, test URL',
      name: 'coreDesc',
      desc: '',
      args: [],
    );
  }

  /// `Behavior`
  String get dnsBehaviorSection {
    return Intl.message(
      'Behavior',
      name: 'dnsBehaviorSection',
      desc: '',
      args: [],
    );
  }

  /// `Launch & background`
  String get launchAndBackground {
    return Intl.message(
      'Launch & background',
      name: 'launchAndBackground',
      desc: '',
      args: [],
    );
  }

  /// `User interface`
  String get userInterface {
    return Intl.message(
      'User interface',
      name: 'userInterface',
      desc: '',
      args: [],
    );
  }

  /// `Reset`
  String get resetSection {
    return Intl.message('Reset', name: 'resetSection', desc: '', args: []);
  }

  /// `Privacy & Security`
  String get privacyAndSecurity {
    return Intl.message(
      'Privacy & Security',
      name: 'privacyAndSecurity',
      desc: '',
      args: [],
    );
  }

  /// `Adds a Developer screen with diagnostic actions.`
  String get developerModeDesc {
    return Intl.message(
      'Adds a Developer screen with diagnostic actions.',
      name: 'developerModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Crash reporting`
  String get crashReporting {
    return Intl.message(
      'Crash reporting',
      name: 'crashReporting',
      desc: '',
      args: [],
    );
  }

  /// `Coming soon`
  String get comingSoon {
    return Intl.message('Coming soon', name: 'comingSoon', desc: '', args: []);
  }

  /// `Not used in Bypass private mode`
  String get routeAddressBypassPrivateHint {
    return Intl.message(
      'Not used in Bypass private mode',
      name: 'routeAddressBypassPrivateHint',
      desc: '',
      args: [],
    );
  }

  /// `Delete WebDAV configuration?`
  String get confirmDeleteWebDAV {
    return Intl.message(
      'Delete WebDAV configuration?',
      name: 'confirmDeleteWebDAV',
      desc: '',
      args: [],
    );
  }

  /// `Prefer H3`
  String get preferH3 {
    return Intl.message('Prefer H3', name: 'preferH3', desc: '', args: []);
  }

  /// `VPN`
  String get vpn {
    return Intl.message('VPN', name: 'vpn', desc: '', args: []);
  }

  /// `Hosts`
  String get hosts {
    return Intl.message('Hosts', name: 'hosts', desc: '', args: []);
  }

  /// `Rule`
  String get rule {
    return Intl.message('Rule', name: 'rule', desc: '', args: []);
  }

  /// `Dashboard`
  String get dashboard {
    return Intl.message('Dashboard', name: 'dashboard', desc: '', args: []);
  }

  /// `Proxies`
  String get proxies {
    return Intl.message('Proxies', name: 'proxies', desc: '', args: []);
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `Profiles`
  String get profiles {
    return Intl.message('Profiles', name: 'profiles', desc: '', args: []);
  }

  /// `Tools`
  String get tools {
    return Intl.message('Tools', name: 'tools', desc: '', args: []);
  }

  /// `Logs`
  String get logs {
    return Intl.message('Logs', name: 'logs', desc: '', args: []);
  }

  /// `Resources`
  String get resources {
    return Intl.message('Resources', name: 'resources', desc: '', args: []);
  }

  /// `Traffic usage`
  String get trafficUsage {
    return Intl.message(
      'Traffic usage',
      name: 'trafficUsage',
      desc: '',
      args: [],
    );
  }

  /// `Network speed`
  String get networkSpeed {
    return Intl.message(
      'Network speed',
      name: 'networkSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Outbound mode`
  String get outboundMode {
    return Intl.message(
      'Outbound mode',
      name: 'outboundMode',
      desc: '',
      args: [],
    );
  }

  /// `Network detection`
  String get networkDetection {
    return Intl.message(
      'Network detection',
      name: 'networkDetection',
      desc: '',
      args: [],
    );
  }

  /// `Upload`
  String get upload {
    return Intl.message('Upload', name: 'upload', desc: '', args: []);
  }

  /// `Download`
  String get download {
    return Intl.message('Download', name: 'download', desc: '', args: []);
  }

  /// `No profile, Please add a profile`
  String get nullProfileDesc {
    return Intl.message(
      'No profile, Please add a profile',
      name: 'nullProfileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `Default`
  String get defaultText {
    return Intl.message('Default', name: 'defaultText', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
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

  /// `Theme`
  String get theme {
    return Intl.message('Theme', name: 'theme', desc: '', args: []);
  }

  /// `Set dark mode,adjust the color`
  String get themeDesc {
    return Intl.message(
      'Set dark mode,adjust the color',
      name: 'themeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override`
  String get override {
    return Intl.message('Override', name: 'override', desc: '', args: []);
  }

  /// `AllowLan`
  String get allowLan {
    return Intl.message('AllowLan', name: 'allowLan', desc: '', args: []);
  }

  /// `Allow access proxy through the LAN`
  String get allowLanDesc {
    return Intl.message(
      'Allow access proxy through the LAN',
      name: 'allowLanDesc',
      desc: '',
      args: [],
    );
  }

  /// `Minimize instead of exit`
  String get minimizeOnExit {
    return Intl.message(
      'Minimize instead of exit',
      name: 'minimizeOnExit',
      desc: '',
      args: [],
    );
  }

  /// `Back button sends the app to background instead of closing it`
  String get minimizeOnExitDesc {
    return Intl.message(
      'Back button sends the app to background instead of closing it',
      name: 'minimizeOnExitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Connect on app open`
  String get autoRun {
    return Intl.message(
      'Connect on app open',
      name: 'autoRun',
      desc: '',
      args: [],
    );
  }

  /// `Tunnel comes up immediately when the app is launched`
  String get autoRunDesc {
    return Intl.message(
      'Tunnel comes up immediately when the app is launched',
      name: 'autoRunDesc',
      desc: '',
      args: [],
    );
  }

  /// `In-app log buffer`
  String get inAppLogBuffer {
    return Intl.message(
      'In-app log buffer',
      name: 'inAppLogBuffer',
      desc: '',
      args: [],
    );
  }

  /// `Keep recent events in the Logs view (internal buffer, separate from adb logcat)`
  String get inAppLogBufferDesc {
    return Intl.message(
      'Keep recent events in the Logs view (internal buffer, separate from adb logcat)',
      name: 'inAppLogBufferDesc',
      desc: '',
      args: [],
    );
  }

  /// `Logging`
  String get loggingTitle {
    return Intl.message('Logging', name: 'loggingTitle', desc: '', args: []);
  }

  /// `Logcat verbosity, file sink, in-app buffer`
  String get loggingDesc {
    return Intl.message(
      'Logcat verbosity, file sink, in-app buffer',
      name: 'loggingDesc',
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

  /// `CPU, wake lock and traffic this app actually used`
  String get resourceUsageDesc {
    return Intl.message(
      'CPU, wake lock and traffic this app actually used',
      name: 'resourceUsageDesc',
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

  /// `Held only while the screen is on, released in Doze`
  String get resourceUsageWakeLockDesc {
    return Intl.message(
      'Held only while the screen is on, released in Doze',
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

  /// `Android's battery screen shows little for a VPN: tunnelled traffic is billed to the app that originated it, not to the tunnel, and this app releases its wake lock once the screen goes off. The numbers here come from the system's own per-app counters.`
  String get resourceUsageExplainer {
    return Intl.message(
      'Android\'s battery screen shows little for a VPN: tunnelled traffic is billed to the app that originated it, not to the tunnel, and this app releases its wake lock once the screen goes off. The numbers here come from the system\'s own per-app counters.',
      name: 'resourceUsageExplainer',
      desc: '',
      args: [],
    );
  }

  /// `Source`
  String get loggingSourceSection {
    return Intl.message(
      'Source',
      name: 'loggingSourceSection',
      desc: '',
      args: [],
    );
  }

  /// `Source log level`
  String get loggingSourceLevel {
    return Intl.message(
      'Source log level',
      name: 'loggingSourceLevel',
      desc: '',
      args: [],
    );
  }

  /// `Maximum verbosity mihomo emits. Per-sink filters below cannot raise above this.`
  String get loggingSourceLevelDesc {
    return Intl.message(
      'Maximum verbosity mihomo emits. Per-sink filters below cannot raise above this.',
      name: 'loggingSourceLevelDesc',
      desc: '',
      args: [],
    );
  }

  /// `Android logcat (adb)`
  String get loggingLogcatSection {
    return Intl.message(
      'Android logcat (adb)',
      name: 'loggingLogcatSection',
      desc: '',
      args: [],
    );
  }

  /// `Logcat level`
  String get loggingLogcatLevel {
    return Intl.message(
      'Logcat level',
      name: 'loggingLogcatLevel',
      desc: '',
      args: [],
    );
  }

  /// `Filter for the always-on logcat sink. View via: adb logcat -s libclash:V libclash-stderr:V proxy:V Flint:V flutter:V`
  String get loggingLogcatLevelDesc {
    return Intl.message(
      'Filter for the always-on logcat sink. View via: adb logcat -s libclash:V libclash-stderr:V proxy:V Flint:V flutter:V',
      name: 'loggingLogcatLevelDesc',
      desc: '',
      args: [],
    );
  }

  /// `Persistent file`
  String get loggingFileSection {
    return Intl.message(
      'Persistent file',
      name: 'loggingFileSection',
      desc: '',
      args: [],
    );
  }

  /// `Write log file`
  String get loggingFileEnabled {
    return Intl.message(
      'Write log file',
      name: 'loggingFileEnabled',
      desc: '',
      args: [],
    );
  }

  /// `Append events to a rotated file under the app's external dir`
  String get loggingFileEnabledDesc {
    return Intl.message(
      'Append events to a rotated file under the app\'s external dir',
      name: 'loggingFileEnabledDesc',
      desc: '',
      args: [],
    );
  }

  /// `File level`
  String get loggingFileLevel {
    return Intl.message(
      'File level',
      name: 'loggingFileLevel',
      desc: '',
      args: [],
    );
  }

  /// `Filter for the persistent file sink`
  String get loggingFileLevelDesc {
    return Intl.message(
      'Filter for the persistent file sink',
      name: 'loggingFileLevelDesc',
      desc: '',
      args: [],
    );
  }

  /// `File path`
  String get loggingFilePathLabel {
    return Intl.message(
      'File path',
      name: 'loggingFilePathLabel',
      desc: '',
      args: [],
    );
  }

  /// `Rotates at 5 MB, keeps 5 files (.log + .1 .. .4)`
  String get loggingFileRotationHint {
    return Intl.message(
      'Rotates at 5 MB, keeps 5 files (.log + .1 .. .4)',
      name: 'loggingFileRotationHint',
      desc: '',
      args: [],
    );
  }

  /// `In-app viewer`
  String get loggingInAppSection {
    return Intl.message(
      'In-app viewer',
      name: 'loggingInAppSection',
      desc: '',
      args: [],
    );
  }

  /// `Open log viewer`
  String get loggingOpenViewer {
    return Intl.message(
      'Open log viewer',
      name: 'loggingOpenViewer',
      desc: '',
      args: [],
    );
  }

  /// `ADB tip: adb pull <file path> to fetch the log to your machine without root`
  String get loggingHintAdb {
    return Intl.message(
      'ADB tip: adb pull <file path> to fetch the log to your machine without root',
      name: 'loggingHintAdb',
      desc: '',
      args: [],
    );
  }

  /// `Application`
  String get application {
    return Intl.message('Application', name: 'application', desc: '', args: []);
  }

  /// `Modify application related settings`
  String get applicationDesc {
    return Intl.message(
      'Modify application related settings',
      name: 'applicationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Advanced`
  String get advanced {
    return Intl.message('Advanced', name: 'advanced', desc: '', args: []);
  }

  /// `Details`
  String get detailsSection {
    return Intl.message('Details', name: 'detailsSection', desc: '', args: []);
  }

  /// `Diagnostics`
  String get diagnostics {
    return Intl.message('Diagnostics', name: 'diagnostics', desc: '', args: []);
  }

  /// `Core`
  String get dnsCoreSection {
    return Intl.message('Core', name: 'dnsCoreSection', desc: '', args: []);
  }

  /// `Servers`
  String get dnsServersSection {
    return Intl.message(
      'Servers',
      name: 'dnsServersSection',
      desc: '',
      args: [],
    );
  }

  /// `Fake-IP`
  String get dnsFakeIpSection {
    return Intl.message(
      'Fake-IP',
      name: 'dnsFakeIpSection',
      desc: '',
      args: [],
    );
  }

  /// `Geo databases`
  String get geoDatabases {
    return Intl.message(
      'Geo databases',
      name: 'geoDatabases',
      desc: '',
      args: [],
    );
  }

  /// `GeoIP, GeoSite, MMDB, ASN updaters`
  String get geoDatabasesDesc {
    return Intl.message(
      'GeoIP, GeoSite, MMDB, ASN updaters',
      name: 'geoDatabasesDesc',
      desc: '',
      args: [],
    );
  }

  /// `General settings`
  String get generalSettings {
    return Intl.message(
      'General settings',
      name: 'generalSettings',
      desc: '',
      args: [],
    );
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

  /// `Edit`
  String get edit {
    return Intl.message('Edit', name: 'edit', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `QR code`
  String get qrcode {
    return Intl.message('QR code', name: 'qrcode', desc: '', args: []);
  }

  /// `Scan QR code to obtain profile`
  String get qrcodeDesc {
    return Intl.message(
      'Scan QR code to obtain profile',
      name: 'qrcodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `URL`
  String get url {
    return Intl.message('URL', name: 'url', desc: '', args: []);
  }

  /// `Obtain profile through URL`
  String get urlDesc {
    return Intl.message(
      'Obtain profile through URL',
      name: 'urlDesc',
      desc: '',
      args: [],
    );
  }

  /// `File`
  String get file {
    return Intl.message('File', name: 'file', desc: '', args: []);
  }

  /// `Directly upload profile`
  String get fileDesc {
    return Intl.message(
      'Directly upload profile',
      name: 'fileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get name {
    return Intl.message('Name', name: 'name', desc: '', args: []);
  }

  /// `Please input the profile name`
  String get profileNameNullValidationDesc {
    return Intl.message(
      'Please input the profile name',
      name: 'profileNameNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please input the profile URL`
  String get profileUrlNullValidationDesc {
    return Intl.message(
      'Please input the profile URL',
      name: 'profileUrlNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please input a valid profile URL`
  String get profileUrlInvalidValidationDesc {
    return Intl.message(
      'Please input a valid profile URL',
      name: 'profileUrlInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto update`
  String get autoUpdate {
    return Intl.message('Auto update', name: 'autoUpdate', desc: '', args: []);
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

  /// `Script updated`
  String get scriptUpdated {
    return Intl.message(
      'Script updated',
      name: 'scriptUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Auto update interval (minutes)`
  String get autoUpdateInterval {
    return Intl.message(
      'Auto update interval (minutes)',
      name: 'autoUpdateInterval',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the auto update interval time`
  String get profileAutoUpdateIntervalNullValidationDesc {
    return Intl.message(
      'Please enter the auto update interval time',
      name: 'profileAutoUpdateIntervalNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please input a valid interval time format`
  String get profileAutoUpdateIntervalInvalidValidationDesc {
    return Intl.message(
      'Please input a valid interval time format',
      name: 'profileAutoUpdateIntervalInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Theme mode`
  String get themeMode {
    return Intl.message('Theme mode', name: 'themeMode', desc: '', args: []);
  }

  /// `Theme color`
  String get themeColor {
    return Intl.message('Theme color', name: 'themeColor', desc: '', args: []);
  }

  /// `Preview`
  String get preview {
    return Intl.message('Preview', name: 'preview', desc: '', args: []);
  }

  /// `Auto`
  String get auto {
    return Intl.message('Auto', name: 'auto', desc: '', args: []);
  }

  /// `Pinned`
  String get pinned {
    return Intl.message('Pinned', name: 'pinned', desc: '', args: []);
  }

  /// `In use`
  String get inUse {
    return Intl.message('In use', name: 'inUse', desc: '', args: []);
  }

  /// `Light`
  String get light {
    return Intl.message('Light', name: 'light', desc: '', args: []);
  }

  /// `Dark`
  String get dark {
    return Intl.message('Dark', name: 'dark', desc: '', args: []);
  }

  /// `Import from URL`
  String get importFromURL {
    return Intl.message(
      'Import from URL',
      name: 'importFromURL',
      desc: '',
      args: [],
    );
  }

  /// `Submit`
  String get submit {
    return Intl.message('Submit', name: 'submit', desc: '', args: []);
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

  /// `Select all`
  String get selectAll {
    return Intl.message('Select all', name: 'selectAll', desc: '', args: []);
  }

  /// `Port`
  String get port {
    return Intl.message('Port', name: 'port', desc: '', args: []);
  }

  /// `Exit`
  String get exit {
    return Intl.message('Exit', name: 'exit', desc: '', args: []);
  }

  /// `System proxy`
  String get systemProxy {
    return Intl.message(
      'System proxy',
      name: 'systemProxy',
      desc: '',
      args: [],
    );
  }

  /// `Project`
  String get project {
    return Intl.message('Project', name: 'project', desc: '', args: []);
  }

  /// `Core`
  String get core {
    return Intl.message('Core', name: 'core', desc: '', args: []);
  }

  /// `Tab animation`
  String get tabAnimation {
    return Intl.message(
      'Tab animation',
      name: 'tabAnimation',
      desc: '',
      args: [],
    );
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

  /// `Starting VPN...`
  String get startVpn {
    return Intl.message(
      'Starting VPN...',
      name: 'startVpn',
      desc: '',
      args: [],
    );
  }

  /// `Stopping VPN...`
  String get stopVpn {
    return Intl.message('Stopping VPN...', name: 'stopVpn', desc: '', args: []);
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

  /// `Account`
  String get account {
    return Intl.message('Account', name: 'account', desc: '', args: []);
  }

  /// `Backup`
  String get backup {
    return Intl.message('Backup', name: 'backup', desc: '', args: []);
  }

  /// `Backup success`
  String get backupSuccess {
    return Intl.message(
      'Backup success',
      name: 'backupSuccess',
      desc: '',
      args: [],
    );
  }

  /// `No info`
  String get noInfo {
    return Intl.message('No info', name: 'noInfo', desc: '', args: []);
  }

  /// `Please bind WebDAV`
  String get pleaseBindWebDAV {
    return Intl.message(
      'Please bind WebDAV',
      name: 'pleaseBindWebDAV',
      desc: '',
      args: [],
    );
  }

  /// `Bind`
  String get bind {
    return Intl.message('Bind', name: 'bind', desc: '', args: []);
  }

  /// `Connectivity：`
  String get connectivity {
    return Intl.message(
      'Connectivity：',
      name: 'connectivity',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV configuration`
  String get webDAVConfiguration {
    return Intl.message(
      'WebDAV configuration',
      name: 'webDAVConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
  }

  /// `WebDAV server address`
  String get addressHelp {
    return Intl.message(
      'WebDAV server address',
      name: 'addressHelp',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid WebDAV address`
  String get addressTip {
    return Intl.message(
      'Please enter a valid WebDAV address',
      name: 'addressTip',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Search`
  String get search {
    return Intl.message('Search', name: 'search', desc: '', args: []);
  }

  /// `Allow applications to bypass VPN`
  String get allowBypass {
    return Intl.message(
      'Allow applications to bypass VPN',
      name: 'allowBypass',
      desc: '',
      args: [],
    );
  }

  /// `Some apps can bypass VPN when turned on`
  String get allowBypassDesc {
    return Intl.message(
      'Some apps can bypass VPN when turned on',
      name: 'allowBypassDesc',
      desc: '',
      args: [],
    );
  }

  /// `When turned on it will be able to receive IPv6 traffic`
  String get ipv6Desc {
    return Intl.message(
      'When turned on it will be able to receive IPv6 traffic',
      name: 'ipv6Desc',
      desc: '',
      args: [],
    );
  }

  /// `Attach HTTP proxy to VpnService`
  String get systemProxyDesc {
    return Intl.message(
      'Attach HTTP proxy to VpnService',
      name: 'systemProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `TCP concurrent`
  String get tcpConcurrent {
    return Intl.message(
      'TCP concurrent',
      name: 'tcpConcurrent',
      desc: '',
      args: [],
    );
  }

  /// `Enabling it will allow TCP concurrency`
  String get tcpConcurrentDesc {
    return Intl.message(
      'Enabling it will allow TCP concurrency',
      name: 'tcpConcurrentDesc',
      desc: '',
      args: [],
    );
  }

  /// `Geo Low Memory Mode`
  String get geodataLoader {
    return Intl.message(
      'Geo Low Memory Mode',
      name: 'geodataLoader',
      desc: '',
      args: [],
    );
  }

  /// `Enabling will use the Geo low memory loader`
  String get geodataLoaderDesc {
    return Intl.message(
      'Enabling will use the Geo low memory loader',
      name: 'geodataLoaderDesc',
      desc: '',
      args: [],
    );
  }

  /// `Requests`
  String get requests {
    return Intl.message('Requests', name: 'requests', desc: '', args: []);
  }

  /// `Find process`
  String get findProcessMode {
    return Intl.message(
      'Find process',
      name: 'findProcessMode',
      desc: '',
      args: [],
    );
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

  /// `Intranet IP`
  String get intranetIP {
    return Intl.message('Intranet IP', name: 'intranetIP', desc: '', args: []);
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

  /// `Test url`
  String get testUrl {
    return Intl.message('Test url', name: 'testUrl', desc: '', args: []);
  }

  /// `Sync`
  String get sync {
    return Intl.message('Sync', name: 'sync', desc: '', args: []);
  }

  /// `Hide from recents`
  String get hideFromRecents {
    return Intl.message(
      'Hide from recents',
      name: 'hideFromRecents',
      desc: '',
      args: [],
    );
  }

  /// `App icon does not appear in the recent apps list while the app is in background`
  String get hideFromRecentsDesc {
    return Intl.message(
      'App icon does not appear in the recent apps list while the app is in background',
      name: 'hideFromRecentsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Delay`
  String get delay {
    return Intl.message('Delay', name: 'delay', desc: '', args: []);
  }

  /// `Style`
  String get style {
    return Intl.message('Style', name: 'style', desc: '', args: []);
  }

  /// `Size`
  String get size {
    return Intl.message('Size', name: 'size', desc: '', args: []);
  }

  /// `Sort`
  String get sort {
    return Intl.message('Sort', name: 'sort', desc: '', args: []);
  }

  /// `Traffic`
  String get traffic {
    return Intl.message('Traffic', name: 'traffic', desc: '', args: []);
  }

  /// `Speed`
  String get speed {
    return Intl.message('Speed', name: 'speed', desc: '', args: []);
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

  /// `Proxy group`
  String get proxyGroup {
    return Intl.message('Proxy group', name: 'proxyGroup', desc: '', args: []);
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

  /// `Drop connections on node switch`
  String get autoCloseConnections {
    return Intl.message(
      'Drop connections on node switch',
      name: 'autoCloseConnections',
      desc: '',
      args: [],
    );
  }

  /// `When the proxy node changes, active connections are closed so new ones use the new node`
  String get autoCloseConnectionsDesc {
    return Intl.message(
      'When the proxy node changes, active connections are closed so new ones use the new node',
      name: 'autoCloseConnectionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Pure black mode`
  String get pureBlackMode {
    return Intl.message(
      'Pure black mode',
      name: 'pureBlackMode',
      desc: '',
      args: [],
    );
  }

  /// ` entries`
  String get entries {
    return Intl.message(' entries', name: 'entries', desc: '', args: []);
  }

  /// `Local`
  String get local {
    return Intl.message('Local', name: 'local', desc: '', args: []);
  }

  /// `Remote`
  String get remote {
    return Intl.message('Remote', name: 'remote', desc: '', args: []);
  }

  /// `Backup local data to WebDAV`
  String get remoteBackupDesc {
    return Intl.message(
      'Backup local data to WebDAV',
      name: 'remoteBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Backup local data to local`
  String get localBackupDesc {
    return Intl.message(
      'Backup local data to local',
      name: 'localBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Source`
  String get source {
    return Intl.message('Source', name: 'source', desc: '', args: []);
  }

  /// `Layout`
  String get layout {
    return Intl.message('Layout', name: 'layout', desc: '', args: []);
  }

  /// `Tight`
  String get tight {
    return Intl.message('Tight', name: 'tight', desc: '', args: []);
  }

  /// `Standard`
  String get standard {
    return Intl.message('Standard', name: 'standard', desc: '', args: []);
  }

  /// `Loose`
  String get loose {
    return Intl.message('Loose', name: 'loose', desc: '', args: []);
  }

  /// `Profiles sort`
  String get profilesSort {
    return Intl.message(
      'Profiles sort',
      name: 'profilesSort',
      desc: '',
      args: [],
    );
  }

  /// `Stop`
  String get stop {
    return Intl.message('Stop', name: 'stop', desc: '', args: []);
  }

  /// `Update DNS related settings`
  String get dnsDesc {
    return Intl.message(
      'Update DNS related settings',
      name: 'dnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Key`
  String get key {
    return Intl.message('Key', name: 'key', desc: '', args: []);
  }

  /// `Value`
  String get value {
    return Intl.message('Value', name: 'value', desc: '', args: []);
  }

  /// `Add Hosts`
  String get hostsDesc {
    return Intl.message('Add Hosts', name: 'hostsDesc', desc: '', args: []);
  }

  /// `Auto routes all system traffic through VpnService`
  String get vpnEnableDesc {
    return Intl.message(
      'Auto routes all system traffic through VpnService',
      name: 'vpnEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Options`
  String get options {
    return Intl.message('Options', name: 'options', desc: '', args: []);
  }

  /// `Providers`
  String get providers {
    return Intl.message('Providers', name: 'providers', desc: '', args: []);
  }

  /// `Proxy providers`
  String get proxyProviders {
    return Intl.message(
      'Proxy providers',
      name: 'proxyProviders',
      desc: '',
      args: [],
    );
  }

  /// `Rule providers`
  String get ruleProviders {
    return Intl.message(
      'Rule providers',
      name: 'ruleProviders',
      desc: '',
      args: [],
    );
  }

  /// `Override Dns`
  String get overrideDns {
    return Intl.message(
      'Override Dns',
      name: 'overrideDns',
      desc: '',
      args: [],
    );
  }

  /// `Controls whose DNS the core uses: the profile's or the app's`
  String get overrideDnsDesc {
    return Intl.message(
      'Controls whose DNS the core uses: the profile\'s or the app\'s',
      name: 'overrideDnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `The DNS keys picked below override the profile's`
  String get dnsSourceAppOverride {
    return Intl.message(
      'The DNS keys picked below override the profile\'s',
      name: 'dnsSourceAppOverride',
      desc: '',
      args: [],
    );
  }

  /// `The profile has no DNS of its own, so the settings below apply`
  String get dnsSourceAppFallback {
    return Intl.message(
      'The profile has no DNS of its own, so the settings below apply',
      name: 'dnsSourceAppFallback',
      desc: '',
      args: [],
    );
  }

  /// `The profile defines its own DNS. Turn this on to apply the keys picked below`
  String get dnsSourceProfile {
    return Intl.message(
      'The profile defines its own DNS. Turn this on to apply the keys picked below',
      name: 'dnsSourceProfile',
      desc: '',
      args: [],
    );
  }

  /// `Keys to override`
  String get dnsOverrideKeys {
    return Intl.message(
      'Keys to override',
      name: 'dnsOverrideKeys',
      desc: '',
      args: [],
    );
  }

  /// `None yet: the profile's DNS stays as is`
  String get dnsOverrideKeysNone {
    return Intl.message(
      'None yet: the profile\'s DNS stays as is',
      name: 'dnsOverrideKeysNone',
      desc: '',
      args: [],
    );
  }

  /// `All: the app's DNS block replaces the profile's`
  String get dnsOverrideKeysAll {
    return Intl.message(
      'All: the app\'s DNS block replaces the profile\'s',
      name: 'dnsOverrideKeysAll',
      desc: '',
      args: [],
    );
  }

  /// `Only checked keys replace the profile's values. Editing a setting checks its key.`
  String get dnsOverrideKeysTip {
    return Intl.message(
      'Only checked keys replace the profile\'s values. Editing a setting checks its key.',
      name: 'dnsOverrideKeysTip',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get status {
    return Intl.message('Status', name: 'status', desc: '', args: []);
  }

  /// `System DNS will be used when turned off`
  String get statusDesc {
    return Intl.message(
      'System DNS will be used when turned off',
      name: 'statusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Prioritize the use of DOH's http/3`
  String get preferH3Desc {
    return Intl.message(
      'Prioritize the use of DOH\'s http/3',
      name: 'preferH3Desc',
      desc: '',
      args: [],
    );
  }

  /// `Respect rules`
  String get respectRules {
    return Intl.message(
      'Respect rules',
      name: 'respectRules',
      desc: '',
      args: [],
    );
  }

  /// `DNS connection following rules, need to configure proxy-server-nameserver`
  String get respectRulesDesc {
    return Intl.message(
      'DNS connection following rules, need to configure proxy-server-nameserver',
      name: 'respectRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS mode`
  String get dnsMode {
    return Intl.message('DNS mode', name: 'dnsMode', desc: '', args: []);
  }

  /// `Fakeip range`
  String get fakeipRange {
    return Intl.message(
      'Fakeip range',
      name: 'fakeipRange',
      desc: '',
      args: [],
    );
  }

  /// `Fakeip filter`
  String get fakeipFilter {
    return Intl.message(
      'Fakeip filter',
      name: 'fakeipFilter',
      desc: '',
      args: [],
    );
  }

  /// `Default nameserver`
  String get defaultNameserver {
    return Intl.message(
      'Default nameserver',
      name: 'defaultNameserver',
      desc: '',
      args: [],
    );
  }

  /// `For resolving DNS server`
  String get defaultNameserverDesc {
    return Intl.message(
      'For resolving DNS server',
      name: 'defaultNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Nameserver`
  String get nameserver {
    return Intl.message('Nameserver', name: 'nameserver', desc: '', args: []);
  }

  /// `For resolving domain`
  String get nameserverDesc {
    return Intl.message(
      'For resolving domain',
      name: 'nameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Use hosts`
  String get useHosts {
    return Intl.message('Use hosts', name: 'useHosts', desc: '', args: []);
  }

  /// `Use system hosts`
  String get useSystemHosts {
    return Intl.message(
      'Use system hosts',
      name: 'useSystemHosts',
      desc: '',
      args: [],
    );
  }

  /// `Nameserver policy`
  String get nameserverPolicy {
    return Intl.message(
      'Nameserver policy',
      name: 'nameserverPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Nameservers per domain; separate several with commas`
  String get nameserverPolicyDesc {
    return Intl.message(
      'Nameservers per domain; separate several with commas',
      name: 'nameserverPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy nameserver`
  String get proxyNameserver {
    return Intl.message(
      'Proxy nameserver',
      name: 'proxyNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Domain for resolving proxy nodes`
  String get proxyNameserverDesc {
    return Intl.message(
      'Domain for resolving proxy nodes',
      name: 'proxyNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Nameserver Policy`
  String get proxyNameserverPolicy {
    return Intl.message(
      'Proxy Nameserver Policy',
      name: 'proxyNameserverPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Nameservers per domain for resolving proxy servers; separate several with commas`
  String get proxyNameserverPolicyDesc {
    return Intl.message(
      'Nameservers per domain for resolving proxy servers; separate several with commas',
      name: 'proxyNameserverPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Reset`
  String get reset {
    return Intl.message('Reset', name: 'reset', desc: '', args: []);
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

  /// `Export logs`
  String get exportLogs {
    return Intl.message('Export logs', name: 'exportLogs', desc: '', args: []);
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

  /// `Icon style`
  String get iconStyle {
    return Intl.message('Icon style', name: 'iconStyle', desc: '', args: []);
  }

  /// `Icon`
  String get onlyIcon {
    return Intl.message('Icon', name: 'onlyIcon', desc: '', args: []);
  }

  /// `Stack mode`
  String get stackMode {
    return Intl.message('Stack mode', name: 'stackMode', desc: '', args: []);
  }

  /// `MTU`
  String get mtu {
    return Intl.message('MTU', name: 'mtu', desc: '', args: []);
  }

  /// `Modify network-related settings`
  String get networkDesc {
    return Intl.message(
      'Modify network-related settings',
      name: 'networkDesc',
      desc: '',
      args: [],
    );
  }

  /// `Bypass domain`
  String get bypassDomain {
    return Intl.message(
      'Bypass domain',
      name: 'bypassDomain',
      desc: '',
      args: [],
    );
  }

  /// `Make sure to reset`
  String get resetTip {
    return Intl.message(
      'Make sure to reset',
      name: 'resetTip',
      desc: '',
      args: [],
    );
  }

  /// `No data`
  String get noData {
    return Intl.message('No data', name: 'noData', desc: '', args: []);
  }

  /// `Toggle`
  String get toggle {
    return Intl.message('Toggle', name: 'toggle', desc: '', args: []);
  }

  /// `Route mode`
  String get routeMode {
    return Intl.message('Route mode', name: 'routeMode', desc: '', args: []);
  }

  /// `Route address`
  String get routeAddress {
    return Intl.message(
      'Route address',
      name: 'routeAddress',
      desc: '',
      args: [],
    );
  }

  /// `Config listen route address`
  String get routeAddressDesc {
    return Intl.message(
      'Config listen route address',
      name: 'routeAddressDesc',
      desc: '',
      args: [],
    );
  }

  /// `Memory info`
  String get memoryInfo {
    return Intl.message('Memory info', name: 'memoryInfo', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `The file has been modified. Do you want to save the changes?`
  String get fileIsUpdate {
    return Intl.message(
      'The file has been modified. Do you want to save the changes?',
      name: 'fileIsUpdate',
      desc: '',
      args: [],
    );
  }

  /// `The profile has been modified. Do you want to disable auto update?`
  String get profileHasUpdate {
    return Intl.message(
      'The profile has been modified. Do you want to disable auto update?',
      name: 'profileHasUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Do you want to cache the changes?`
  String get hasCacheChange {
    return Intl.message(
      'Do you want to cache the changes?',
      name: 'hasCacheChange',
      desc: '',
      args: [],
    );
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

  /// `Copy link`
  String get copyLink {
    return Intl.message('Copy link', name: 'copyLink', desc: '', args: []);
  }

  /// `Export file`
  String get exportFile {
    return Intl.message('Export file', name: 'exportFile', desc: '', args: []);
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

  /// `Relying on third-party api is for reference only`
  String get detectionTip {
    return Intl.message(
      'Relying on third-party api is for reference only',
      name: 'detectionTip',
      desc: '',
      args: [],
    );
  }

  /// `Listen`
  String get listen {
    return Intl.message('Listen', name: 'listen', desc: '', args: []);
  }

  /// `undo`
  String get undo {
    return Intl.message('undo', name: 'undo', desc: '', args: []);
  }

  /// `redo`
  String get redo {
    return Intl.message('redo', name: 'redo', desc: '', args: []);
  }

  /// `none`
  String get none {
    return Intl.message('none', name: 'none', desc: '', args: []);
  }

  /// `{count} items have been selected`
  String selectedCountTitle(Object count) {
    return Intl.message(
      '$count items have been selected',
      name: 'selectedCountTitle',
      desc: '',
      args: [count],
    );
  }

  /// `Add rule`
  String get addRule {
    return Intl.message('Add rule', name: 'addRule', desc: '', args: []);
  }

  /// `Rule name`
  String get ruleName {
    return Intl.message('Rule name', name: 'ruleName', desc: '', args: []);
  }

  /// `Content`
  String get content {
    return Intl.message('Content', name: 'content', desc: '', args: []);
  }

  /// `Rule target`
  String get ruleTarget {
    return Intl.message('Rule target', name: 'ruleTarget', desc: '', args: []);
  }

  /// `Source IP`
  String get sourceIp {
    return Intl.message('Source IP', name: 'sourceIp', desc: '', args: []);
  }

  /// `No resolve IP`
  String get noResolve {
    return Intl.message('No resolve IP', name: 'noResolve', desc: '', args: []);
  }

  /// `Do you want to save the changes?`
  String get saveChanges {
    return Intl.message(
      'Do you want to save the changes?',
      name: 'saveChanges',
      desc: '',
      args: [],
    );
  }

  /// `Used only when the profile YAML omits find-process-mode. Looking up the app of every connection costs battery.`
  String get findProcessModeDesc {
    return Intl.message(
      'Used only when the profile YAML omits find-process-mode. Looking up the app of every connection costs battery.',
      name: 'findProcessModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Every connection`
  String get findProcessModeAlways {
    return Intl.message(
      'Every connection',
      name: 'findProcessModeAlways',
      desc: '',
      args: [],
    );
  }

  /// `Only when rules need it`
  String get findProcessModeStrict {
    return Intl.message(
      'Only when rules need it',
      name: 'findProcessModeStrict',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get findProcessModeOff {
    return Intl.message('Off', name: 'findProcessModeOff', desc: '', args: []);
  }

  /// `Smooth slide between tabs (mobile layout only)`
  String get tabAnimationDesc {
    return Intl.message(
      'Smooth slide between tabs (mobile layout only)',
      name: 'tabAnimationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Color schemes`
  String get colorSchemes {
    return Intl.message(
      'Color schemes',
      name: 'colorSchemes',
      desc: '',
      args: [],
    );
  }

  /// `Palette`
  String get palette {
    return Intl.message('Palette', name: 'palette', desc: '', args: []);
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

  /// `Clear Data`
  String get clearData {
    return Intl.message('Clear Data', name: 'clearData', desc: '', args: []);
  }

  /// `Text Scaling`
  String get textScale {
    return Intl.message('Text Scaling', name: 'textScale', desc: '', args: []);
  }

  /// `Restore strategy`
  String get restoreStrategy {
    return Intl.message(
      'Restore strategy',
      name: 'restoreStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Logs test`
  String get logsTest {
    return Intl.message('Logs test', name: 'logsTest', desc: '', args: []);
  }

  /// `{label} cannot be empty`
  String emptyTip(Object label) {
    return Intl.message(
      '$label cannot be empty',
      name: 'emptyTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be a url`
  String urlTip(Object label) {
    return Intl.message(
      '$label must be a url',
      name: 'urlTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be a number`
  String numberTip(Object label) {
    return Intl.message(
      '$label must be a number',
      name: 'numberTip',
      desc: '',
      args: [label],
    );
  }

  /// `Current {label} already exists`
  String existsTip(Object label) {
    return Intl.message(
      'Current $label already exists',
      name: 'existsTip',
      desc: '',
      args: [label],
    );
  }

  /// `Are you sure you want to delete the current {label}?`
  String deleteTip(Object label) {
    return Intl.message(
      'Are you sure you want to delete the current $label?',
      name: 'deleteTip',
      desc: '',
      args: [label],
    );
  }

  /// `Are you sure you want to delete the selected {label}?`
  String deleteMultipTip(Object label) {
    return Intl.message(
      'Are you sure you want to delete the selected $label?',
      name: 'deleteMultipTip',
      desc: '',
      args: [label],
    );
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

  /// `Script`
  String get script {
    return Intl.message('Script', name: 'script', desc: '', args: []);
  }

  /// `Unnamed`
  String get unnamed {
    return Intl.message('Unnamed', name: 'unnamed', desc: '', args: []);
  }

  /// `Please enter a script name`
  String get pleaseEnterScriptName {
    return Intl.message(
      'Please enter a script name',
      name: 'pleaseEnterScriptName',
      desc: '',
      args: [],
    );
  }

  /// `Mixed Port`
  String get mixedPort {
    return Intl.message('Mixed Port', name: 'mixedPort', desc: '', args: []);
  }

  /// `Socks Port`
  String get socksPort {
    return Intl.message('Socks Port', name: 'socksPort', desc: '', args: []);
  }

  /// `Redir Port`
  String get redirPort {
    return Intl.message('Redir Port', name: 'redirPort', desc: '', args: []);
  }

  /// `Tproxy Port`
  String get tproxyPort {
    return Intl.message('Tproxy Port', name: 'tproxyPort', desc: '', args: []);
  }

  /// `{label} must be between 1024 and 49151`
  String portTip(Object label) {
    return Intl.message(
      '$label must be between 1024 and 49151',
      name: 'portTip',
      desc: '',
      args: [label],
    );
  }

  /// `Please enter a different port`
  String get portConflictTip {
    return Intl.message(
      'Please enter a different port',
      name: 'portConflictTip',
      desc: '',
      args: [],
    );
  }

  /// `Import`
  String get import {
    return Intl.message('Import', name: 'import', desc: '', args: []);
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

  /// `{label} details`
  String details(Object label) {
    return Intl.message(
      '$label details',
      name: 'details',
      desc: '',
      args: [label],
    );
  }

  /// `Creation time`
  String get creationTime {
    return Intl.message(
      'Creation time',
      name: 'creationTime',
      desc: '',
      args: [],
    );
  }

  /// `Process`
  String get process {
    return Intl.message('Process', name: 'process', desc: '', args: []);
  }

  /// `Host`
  String get host {
    return Intl.message('Host', name: 'host', desc: '', args: []);
  }

  /// `Destination`
  String get destination {
    return Intl.message('Destination', name: 'destination', desc: '', args: []);
  }

  /// `Destination GeoIP`
  String get destinationGeoIP {
    return Intl.message(
      'Destination GeoIP',
      name: 'destinationGeoIP',
      desc: '',
      args: [],
    );
  }

  /// `Destination IPASN`
  String get destinationIPASN {
    return Intl.message(
      'Destination IPASN',
      name: 'destinationIPASN',
      desc: '',
      args: [],
    );
  }

  /// `Special proxy`
  String get specialProxy {
    return Intl.message(
      'Special proxy',
      name: 'specialProxy',
      desc: '',
      args: [],
    );
  }

  /// `special rules`
  String get specialRules {
    return Intl.message(
      'special rules',
      name: 'specialRules',
      desc: '',
      args: [],
    );
  }

  /// `Remote destination`
  String get remoteDestination {
    return Intl.message(
      'Remote destination',
      name: 'remoteDestination',
      desc: '',
      args: [],
    );
  }

  /// `Network type`
  String get networkType {
    return Intl.message(
      'Network type',
      name: 'networkType',
      desc: '',
      args: [],
    );
  }

  /// `Proxy chains`
  String get proxyChains {
    return Intl.message(
      'Proxy chains',
      name: 'proxyChains',
      desc: '',
      args: [],
    );
  }

  /// `Connection`
  String get connection {
    return Intl.message('Connection', name: 'connection', desc: '', args: []);
  }

  /// `Request`
  String get request {
    return Intl.message('Request', name: 'request', desc: '', args: []);
  }

  /// `Connected`
  String get connected {
    return Intl.message('Connected', name: 'connected', desc: '', args: []);
  }

  /// `Disconnected`
  String get disconnected {
    return Intl.message(
      'Disconnected',
      name: 'disconnected',
      desc: '',
      args: [],
    );
  }

  /// `Connecting...`
  String get connecting {
    return Intl.message(
      'Connecting...',
      name: 'connecting',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to restart the core?`
  String get restartCoreTip {
    return Intl.message(
      'Are you sure you want to restart the core?',
      name: 'restartCoreTip',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to force restart the core?`
  String get forceRestartCoreTip {
    return Intl.message(
      'Are you sure you want to force restart the core?',
      name: 'forceRestartCoreTip',
      desc: '',
      args: [],
    );
  }

  /// `DNS hijacking`
  String get dnsHijacking {
    return Intl.message(
      'DNS hijacking',
      name: 'dnsHijacking',
      desc: '',
      args: [],
    );
  }

  /// `Core status`
  String get coreStatus {
    return Intl.message('Core status', name: 'coreStatus', desc: '', args: []);
  }

  /// `Append System DNS`
  String get appendSystemDns {
    return Intl.message(
      'Append System DNS',
      name: 'appendSystemDns',
      desc: '',
      args: [],
    );
  }

  /// `Forcefully append system DNS to the configuration`
  String get appendSystemDnsTip {
    return Intl.message(
      'Forcefully append system DNS to the configuration',
      name: 'appendSystemDnsTip',
      desc: '',
      args: [],
    );
  }

  /// `Edit rule`
  String get editRule {
    return Intl.message('Edit rule', name: 'editRule', desc: '', args: []);
  }

  /// `Added rules`
  String get addedRules {
    return Intl.message('Added rules', name: 'addedRules', desc: '', args: []);
  }

  /// `Control global added rules`
  String get controlGlobalAddedRules {
    return Intl.message(
      'Control global added rules',
      name: 'controlGlobalAddedRules',
      desc: '',
      args: [],
    );
  }

  /// `Override script`
  String get overrideScript {
    return Intl.message(
      'Override script',
      name: 'overrideScript',
      desc: '',
      args: [],
    );
  }

  /// `External fetch`
  String get externalFetch {
    return Intl.message(
      'External fetch',
      name: 'externalFetch',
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

  /// `Are you sure you want to clear all data?`
  String get confirmClearAllData {
    return Intl.message(
      'Are you sure you want to clear all data?',
      name: 'confirmClearAllData',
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

  /// `Just now`
  String get justNow {
    return Intl.message('Just now', name: 'justNow', desc: '', args: []);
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

  /// `Unknown network error`
  String get unknownNetworkError {
    return Intl.message(
      'Unknown network error',
      name: 'unknownNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `Recovery exception`
  String get restoreException {
    return Intl.message(
      'Recovery exception',
      name: 'restoreException',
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

  /// `Backup and Restore`
  String get backupAndRestore {
    return Intl.message(
      'Backup and Restore',
      name: 'backupAndRestore',
      desc: '',
      args: [],
    );
  }

  /// `Sync data via WebDAV or files`
  String get backupAndRestoreDesc {
    return Intl.message(
      'Sync data via WebDAV or files',
      name: 'backupAndRestoreDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restore`
  String get restore {
    return Intl.message('Restore', name: 'restore', desc: '', args: []);
  }

  /// `Restore success`
  String get restoreSuccess {
    return Intl.message(
      'Restore success',
      name: 'restoreSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Restore data via WebDAV`
  String get restoreFromWebDAVDesc {
    return Intl.message(
      'Restore data via WebDAV',
      name: 'restoreFromWebDAVDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restore data via file`
  String get restoreFromFileDesc {
    return Intl.message(
      'Restore data via file',
      name: 'restoreFromFileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restore profiles only`
  String get restoreOnlyProfiles {
    return Intl.message(
      'Restore profiles only',
      name: 'restoreOnlyProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Restore all data`
  String get restoreAllData {
    return Intl.message(
      'Restore all data',
      name: 'restoreAllData',
      desc: '',
      args: [],
    );
  }

  /// `Add Profile`
  String get addProfile {
    return Intl.message('Add Profile', name: 'addProfile', desc: '', args: []);
  }

  /// `Delay Test`
  String get delayTest {
    return Intl.message('Delay Test', name: 'delayTest', desc: '', args: []);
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

  /// `Network rules need Wi-Fi permission to match SSIDs`
  String get networkRulesPermissionBanner {
    return Intl.message(
      'Network rules need Wi-Fi permission to match SSIDs',
      name: 'networkRulesPermissionBanner',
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

  /// `Enable network rules`
  String get networkRulesEnable {
    return Intl.message(
      'Enable network rules',
      name: 'networkRulesEnable',
      desc: '',
      args: [],
    );
  }

  /// `Add your first rule`
  String get networkRulesEmpty {
    return Intl.message(
      'Add your first rule',
      name: 'networkRulesEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Add rule`
  String get networkRulesAdd {
    return Intl.message(
      'Add rule',
      name: 'networkRulesAdd',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get networkRulesEdit {
    return Intl.message('Edit', name: 'networkRulesEdit', desc: '', args: []);
  }

  /// `Delete`
  String get networkRulesDelete {
    return Intl.message(
      'Delete',
      name: 'networkRulesDelete',
      desc: '',
      args: [],
    );
  }

  /// `Disable`
  String get networkRulesDisable {
    return Intl.message(
      'Disable',
      name: 'networkRulesDisable',
      desc: '',
      args: [],
    );
  }

  /// `Enable`
  String get networkRulesEnableShort {
    return Intl.message(
      'Enable',
      name: 'networkRulesEnableShort',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get networkRulesActionProfile {
    return Intl.message(
      'Profile',
      name: 'networkRulesActionProfile',
      desc: '',
      args: [],
    );
  }

  /// `Don't switch`
  String get networkRulesActionNoProfile {
    return Intl.message(
      'Don\'t switch',
      name: 'networkRulesActionNoProfile',
      desc: '',
      args: [],
    );
  }

  /// `ON`
  String get networkRulesActionShortOn {
    return Intl.message(
      'ON',
      name: 'networkRulesActionShortOn',
      desc: '',
      args: [],
    );
  }

  /// `OFF`
  String get networkRulesActionShortOff {
    return Intl.message(
      'OFF',
      name: 'networkRulesActionShortOff',
      desc: '',
      args: [],
    );
  }

  /// `KEEP`
  String get networkRulesActionShortLeave {
    return Intl.message(
      'KEEP',
      name: 'networkRulesActionShortLeave',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi named`
  String get networkRulesConditionWifiNamed {
    return Intl.message(
      'Wi-Fi named',
      name: 'networkRulesConditionWifiNamed',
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

  /// `Profile: `
  String get networkRulesConditionProfileIs {
    return Intl.message(
      'Profile: ',
      name: 'networkRulesConditionProfileIs',
      desc: '',
      args: [],
    );
  }

  /// `Add condition`
  String get networkRulesAddCondition {
    return Intl.message(
      'Add condition',
      name: 'networkRulesAddCondition',
      desc: '',
      args: [],
    );
  }

  /// `Edit condition`
  String get networkRulesConditionEdit {
    return Intl.message(
      'Edit condition',
      name: 'networkRulesConditionEdit',
      desc: '',
      args: [],
    );
  }

  /// `Not (invert)`
  String get networkRulesConditionNegate {
    return Intl.message(
      'Not (invert)',
      name: 'networkRulesConditionNegate',
      desc: '',
      args: [],
    );
  }

  /// `Exact`
  String get networkRulesWifiMatchExact {
    return Intl.message(
      'Exact',
      name: 'networkRulesWifiMatchExact',
      desc: '',
      args: [],
    );
  }

  /// `Starts with`
  String get networkRulesWifiMatchPrefix {
    return Intl.message(
      'Starts with',
      name: 'networkRulesWifiMatchPrefix',
      desc: '',
      args: [],
    );
  }

  /// `Contains`
  String get networkRulesWifiMatchContains {
    return Intl.message(
      'Contains',
      name: 'networkRulesWifiMatchContains',
      desc: '',
      args: [],
    );
  }

  /// `Match all`
  String get networkRulesMatchAll {
    return Intl.message(
      'Match all',
      name: 'networkRulesMatchAll',
      desc: '',
      args: [],
    );
  }

  /// `Match any`
  String get networkRulesMatchAny {
    return Intl.message(
      'Match any',
      name: 'networkRulesMatchAny',
      desc: '',
      args: [],
    );
  }

  /// `AND`
  String get networkRulesJoinAnd {
    return Intl.message('AND', name: 'networkRulesJoinAnd', desc: '', args: []);
  }

  /// `OR`
  String get networkRulesJoinOr {
    return Intl.message('OR', name: 'networkRulesJoinOr', desc: '', args: []);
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

  /// `When no rule matches`
  String get networkRulesDefaultActionTitle {
    return Intl.message(
      'When no rule matches',
      name: 'networkRulesDefaultActionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Leave unchanged`
  String get networkRulesDefaultLeave {
    return Intl.message(
      'Leave unchanged',
      name: 'networkRulesDefaultLeave',
      desc: '',
      args: [],
    );
  }

  /// `Turn VPN on`
  String get networkRulesDefaultTurnOn {
    return Intl.message(
      'Turn VPN on',
      name: 'networkRulesDefaultTurnOn',
      desc: '',
      args: [],
    );
  }

  /// `Turn VPN off`
  String get networkRulesDefaultTurnOff {
    return Intl.message(
      'Turn VPN off',
      name: 'networkRulesDefaultTurnOff',
      desc: '',
      args: [],
    );
  }

  /// `Current decision`
  String get networkRulesStatusLabel {
    return Intl.message(
      'Current decision',
      name: 'networkRulesStatusLabel',
      desc: '',
      args: [],
    );
  }

  /// `Manual choice kept until the network changes`
  String get networkRulesOverrideActive {
    return Intl.message(
      'Manual choice kept until the network changes',
      name: 'networkRulesOverrideActive',
      desc: '',
      args: [],
    );
  }

  /// `Unsupported condition, update the app`
  String get networkRulesInvalidRule {
    return Intl.message(
      'Unsupported condition, update the app',
      name: 'networkRulesInvalidRule',
      desc: '',
      args: [],
    );
  }

  /// `Name (optional)`
  String get ruleNameOptional {
    return Intl.message(
      'Name (optional)',
      name: 'ruleNameOptional',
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

  /// `Include WebDAV credentials in backup`
  String get includeDavCredsInBackup {
    return Intl.message(
      'Include WebDAV credentials in backup',
      name: 'includeDavCredsInBackup',
      desc: '',
      args: [],
    );
  }

  /// `REJECT`
  String get detectionRejected {
    return Intl.message(
      'REJECT',
      name: 'detectionRejected',
      desc: '',
      args: [],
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

  /// `Off by default. Turn on only if you trust the storage where the backup will live.`
  String get includeDavCredsInBackupDesc {
    return Intl.message(
      'Off by default. Turn on only if you trust the storage where the backup will live.',
      name: 'includeDavCredsInBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Resources up to date`
  String get resourcesUpToDate {
    return Intl.message(
      'Resources up to date',
      name: 'resourcesUpToDate',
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

  /// `Search apps`
  String get appRoutingSearchHint {
    return Intl.message(
      'Search apps',
      name: 'appRoutingSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `{count} groups`
  String profileGroupCount(Object count) {
    return Intl.message(
      '$count groups',
      name: 'profileGroupCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} nodes`
  String profileNodeCount(Object count) {
    return Intl.message(
      '$count nodes',
      name: 'profileNodeCount',
      desc: '',
      args: [count],
    );
  }

  /// `On`
  String get networkRulesVpnOn {
    return Intl.message('On', name: 'networkRulesVpnOn', desc: '', args: []);
  }

  /// `Off`
  String get networkRulesVpnOff {
    return Intl.message('Off', name: 'networkRulesVpnOff', desc: '', args: []);
  }

  /// `Keep`
  String get networkRulesVpnKeep {
    return Intl.message(
      'Keep',
      name: 'networkRulesVpnKeep',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi «{ssid}»`
  String networkRulesNetWifiNamed(Object ssid) {
    return Intl.message(
      'Wi-Fi «$ssid»',
      name: 'networkRulesNetWifiNamed',
      desc: '',
      args: [ssid],
    );
  }

  /// `Wi-Fi`
  String get networkRulesNetWifi {
    return Intl.message(
      'Wi-Fi',
      name: 'networkRulesNetWifi',
      desc: '',
      args: [],
    );
  }

  /// `No network`
  String get networkRulesNetNone {
    return Intl.message(
      'No network',
      name: 'networkRulesNetNone',
      desc: '',
      args: [],
    );
  }

  /// `Conditions`
  String get networkRulesConditionsLabel {
    return Intl.message(
      'Conditions',
      name: 'networkRulesConditionsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Library version`
  String get libraryVersion {
    return Intl.message(
      'Library version',
      name: 'libraryVersion',
      desc: '',
      args: [],
    );
  }

  /// `Download and switch the mihomo core version`
  String get libraryVersionDesc {
    return Intl.message(
      'Download and switch the mihomo core version',
      name: 'libraryVersionDesc',
      desc: '',
      args: [],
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
  String get libInstalled {
    return Intl.message('Installed', name: 'libInstalled', desc: '', args: []);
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

  /// `Available`
  String get libAvailable {
    return Intl.message('Available', name: 'libAvailable', desc: '', args: []);
  }

  /// `Active`
  String get libActive {
    return Intl.message('Active', name: 'libActive', desc: '', args: []);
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

  /// `Refresh`
  String get libRefresh {
    return Intl.message('Refresh', name: 'libRefresh', desc: '', args: []);
  }

  /// `Reset to bundled`
  String get libReset {
    return Intl.message(
      'Reset to bundled',
      name: 'libReset',
      desc: '',
      args: [],
    );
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

  /// `Paste your key`
  String get quickStartPasteKey {
    return Intl.message(
      'Paste your key',
      name: 'quickStartPasteKey',
      desc: '',
      args: [],
    );
  }

  /// `Paste the link, QR, or code your provider sent you`
  String get quickStartPasteHint {
    return Intl.message(
      'Paste the link, QR, or code your provider sent you',
      name: 'quickStartPasteHint',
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

  /// `Checking your connection...`
  String get quickStartVerifying {
    return Intl.message(
      'Checking your connection...',
      name: 'quickStartVerifying',
      desc: '',
      args: [],
    );
  }

  /// `verified`
  String get quickStartVerified {
    return Intl.message(
      'verified',
      name: 'quickStartVerified',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't reach the internet through this key`
  String get quickStartFailedTitle {
    return Intl.message(
      'Couldn\'t reach the internet through this key',
      name: 'quickStartFailedTitle',
      desc: '',
      args: [],
    );
  }

  /// `The key connected, but no page would load.`
  String get quickStartFailedBody {
    return Intl.message(
      'The key connected, but no page would load.',
      name: 'quickStartFailedBody',
      desc: '',
      args: [],
    );
  }

  /// `Try again`
  String get quickStartTryAgain {
    return Intl.message(
      'Try again',
      name: 'quickStartTryAgain',
      desc: '',
      args: [],
    );
  }

  /// `Use a different key`
  String get quickStartUseDifferent {
    return Intl.message(
      'Use a different key',
      name: 'quickStartUseDifferent',
      desc: '',
      args: [],
    );
  }

  /// `Lists`
  String get routingLists {
    return Intl.message('Lists', name: 'routingLists', desc: '', args: []);
  }

  /// `Scenarios`
  String get routingScenarios {
    return Intl.message(
      'Scenarios',
      name: 'routingScenarios',
      desc: '',
      args: [],
    );
  }

  /// `Apps`
  String get routingApps {
    return Intl.message('Apps', name: 'routingApps', desc: '', args: []);
  }

  /// `Hide system apps`
  String get routingHideSystemApps {
    return Intl.message(
      'Hide system apps',
      name: 'routingHideSystemApps',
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

  /// `Which apps use the VPN and how`
  String get routingAppsSubtitle {
    return Intl.message(
      'Which apps use the VPN and how',
      name: 'routingAppsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Changed`
  String get routingAppsSectionChanged {
    return Intl.message(
      'Changed',
      name: 'routingAppsSectionChanged',
      desc: '',
      args: [],
    );
  }

  /// `Others · default`
  String get routingAppsSectionRest {
    return Intl.message(
      'Others · default',
      name: 'routingAppsSectionRest',
      desc: '',
      args: [],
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

  /// `Couldn't apply the change`
  String get routingApplyFailed {
    return Intl.message(
      'Couldn\'t apply the change',
      name: 'routingApplyFailed',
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

  /// `Advanced`
  String get routingAdvanced {
    return Intl.message(
      'Advanced',
      name: 'routingAdvanced',
      desc: '',
      args: [],
    );
  }

  /// `Via VPN`
  String get routingViaVpn {
    return Intl.message('Via VPN', name: 'routingViaVpn', desc: '', args: []);
  }

  /// `Block`
  String get routingBlock {
    return Intl.message('Block', name: 'routingBlock', desc: '', args: []);
  }

  /// `{count} lists`
  String routingListCount(Object count) {
    return Intl.message(
      '$count lists',
      name: 'routingListCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} scenarios`
  String routingScenarioCount(Object count) {
    return Intl.message(
      '$count scenarios',
      name: 'routingScenarioCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} rules`
  String routingScenarioRuleCount(Object count) {
    return Intl.message(
      '$count rules',
      name: 'routingScenarioRuleCount',
      desc: '',
      args: [count],
    );
  }

  /// `Add list`
  String get routingAddList {
    return Intl.message('Add list', name: 'routingAddList', desc: '', args: []);
  }

  /// `No lists yet`
  String get routingNoLists {
    return Intl.message(
      'No lists yet',
      name: 'routingNoLists',
      desc: '',
      args: [],
    );
  }

  /// `By link`
  String get routingSourceLink {
    return Intl.message(
      'By link',
      name: 'routingSourceLink',
      desc: '',
      args: [],
    );
  }

  /// `Paste domains`
  String get routingSourcePaste {
    return Intl.message(
      'Paste domains',
      name: 'routingSourcePaste',
      desc: '',
      args: [],
    );
  }

  /// `By country`
  String get routingSourceCountry {
    return Intl.message(
      'By country',
      name: 'routingSourceCountry',
      desc: '',
      args: [],
    );
  }

  /// `List name`
  String get routingListName {
    return Intl.message(
      'List name',
      name: 'routingListName',
      desc: '',
      args: [],
    );
  }

  /// `One domain per line`
  String get routingPasteHint {
    return Intl.message(
      'One domain per line',
      name: 'routingPasteHint',
      desc: '',
      args: [],
    );
  }

  /// `Custom link`
  String get routingListFromLink {
    return Intl.message(
      'Custom link',
      name: 'routingListFromLink',
      desc: '',
      args: [],
    );
  }

  /// `Pasted domains`
  String get routingListPasted {
    return Intl.message(
      'Pasted domains',
      name: 'routingListPasted',
      desc: '',
      args: [],
    );
  }

  /// `By country`
  String get routingListByCountry {
    return Intl.message(
      'By country',
      name: 'routingListByCountry',
      desc: '',
      args: [],
    );
  }

  /// `New scenario`
  String get routingNewScenario {
    return Intl.message(
      'New scenario',
      name: 'routingNewScenario',
      desc: '',
      args: [],
    );
  }

  /// `No scenarios yet`
  String get routingNoScenarios {
    return Intl.message(
      'No scenarios yet',
      name: 'routingNoScenarios',
      desc: '',
      args: [],
    );
  }

  /// `Scenario name`
  String get routingScenarioName {
    return Intl.message(
      'Scenario name',
      name: 'routingScenarioName',
      desc: '',
      args: [],
    );
  }

  /// `Add rule`
  String get routingAddRule {
    return Intl.message('Add rule', name: 'routingAddRule', desc: '', args: []);
  }

  /// `Choose a list`
  String get routingPickList {
    return Intl.message(
      'Choose a list',
      name: 'routingPickList',
      desc: '',
      args: [],
    );
  }

  /// `Send to`
  String get routingSendTo {
    return Intl.message('Send to', name: 'routingSendTo', desc: '', args: []);
  }

  /// `Everything else`
  String get routingEverythingElse {
    return Intl.message(
      'Everything else',
      name: 'routingEverythingElse',
      desc: '',
      args: [],
    );
  }

  /// `Checked top to bottom`
  String get routingCheckedTopToBottom {
    return Intl.message(
      'Checked top to bottom',
      name: 'routingCheckedTopToBottom',
      desc: '',
      args: [],
    );
  }

  /// `Bypass VPN`
  String get routingAppBypass {
    return Intl.message(
      'Bypass VPN',
      name: 'routingAppBypass',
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

  /// `Connection`
  String get routingConnection {
    return Intl.message(
      'Connection',
      name: 'routingConnection',
      desc: '',
      args: [],
    );
  }

  /// `Global rules`
  String get routingGlobalRules {
    return Intl.message(
      'Global rules',
      name: 'routingGlobalRules',
      desc: '',
      args: [],
    );
  }

  /// `{count} rules`
  String routingGlobalRulesCount(Object count) {
    return Intl.message(
      '$count rules',
      name: 'routingGlobalRulesCount',
      desc: '',
      args: [count],
    );
  }

  /// `Add preset`
  String get routingAddPreset {
    return Intl.message(
      'Add preset',
      name: 'routingAddPreset',
      desc: '',
      args: [],
    );
  }

  /// `Rule presets`
  String get routingPresetPickerTitle {
    return Intl.message(
      'Rule presets',
      name: 'routingPresetPickerTitle',
      desc: '',
      args: [],
    );
  }

  /// `Block QUIC / STUN / DoT`
  String get routingPresetBlockQuicStunDot {
    return Intl.message(
      'Block QUIC / STUN / DoT',
      name: 'routingPresetBlockQuicStunDot',
      desc: '',
      args: [],
    );
  }

  /// `LAN direct`
  String get routingPresetLanDirect {
    return Intl.message(
      'LAN direct',
      name: 'routingPresetLanDirect',
      desc: '',
      args: [],
    );
  }

  /// `System services direct`
  String get routingPresetSystemServicesDirect {
    return Intl.message(
      'System services direct',
      name: 'routingPresetSystemServicesDirect',
      desc: '',
      args: [],
    );
  }

  /// `BitTorrent direct`
  String get routingPresetBittorrentDirect {
    return Intl.message(
      'BitTorrent direct',
      name: 'routingPresetBittorrentDirect',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get routingMatcherDomain {
    return Intl.message(
      'Domain',
      name: 'routingMatcherDomain',
      desc: '',
      args: [],
    );
  }

  /// `Domain suffix`
  String get routingMatcherDomainSuffix {
    return Intl.message(
      'Domain suffix',
      name: 'routingMatcherDomainSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Domain keyword`
  String get routingMatcherDomainKeyword {
    return Intl.message(
      'Domain keyword',
      name: 'routingMatcherDomainKeyword',
      desc: '',
      args: [],
    );
  }

  /// `IP range`
  String get routingMatcherIp {
    return Intl.message(
      'IP range',
      name: 'routingMatcherIp',
      desc: '',
      args: [],
    );
  }

  /// `App`
  String get routingMatcherApp {
    return Intl.message('App', name: 'routingMatcherApp', desc: '', args: []);
  }

  /// `Proxies`
  String get routingProxies {
    return Intl.message('Proxies', name: 'routingProxies', desc: '', args: []);
  }

  /// `Servers and subscriptions`
  String get routingProxiesSubtitle {
    return Intl.message(
      'Servers and subscriptions',
      name: 'routingProxiesSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Groups`
  String get routingGroups {
    return Intl.message('Groups', name: 'routingGroups', desc: '', args: []);
  }

  /// `How servers are chosen`
  String get routingGroupsSubtitle {
    return Intl.message(
      'How servers are chosen',
      name: 'routingGroupsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `{count} servers`
  String routingServerCount(Object count) {
    return Intl.message(
      '$count servers',
      name: 'routingServerCount',
      desc: '',
      args: [count],
    );
  }

  /// `Rename`
  String get routingRename {
    return Intl.message('Rename', name: 'routingRename', desc: '', args: []);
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

  /// `Domains`
  String get routingBehaviorDomain {
    return Intl.message(
      'Domains',
      name: 'routingBehaviorDomain',
      desc: '',
      args: [],
    );
  }

  /// `IP ranges`
  String get routingBehaviorIpcidr {
    return Intl.message(
      'IP ranges',
      name: 'routingBehaviorIpcidr',
      desc: '',
      args: [],
    );
  }

  /// `Mixed rules`
  String get routingBehaviorClassical {
    return Intl.message(
      'Mixed rules',
      name: 'routingBehaviorClassical',
      desc: '',
      args: [],
    );
  }

  /// `By list`
  String get routingRuleByList {
    return Intl.message(
      'By list',
      name: 'routingRuleByList',
      desc: '',
      args: [],
    );
  }

  /// `By matcher`
  String get routingRuleByMatcher {
    return Intl.message(
      'By matcher',
      name: 'routingRuleByMatcher',
      desc: '',
      args: [],
    );
  }

  /// `Combined condition`
  String get routingRuleCombined {
    return Intl.message(
      'Combined condition',
      name: 'routingRuleCombined',
      desc: '',
      args: [],
    );
  }

  /// `Match by`
  String get routingMatcherType {
    return Intl.message(
      'Match by',
      name: 'routingMatcherType',
      desc: '',
      args: [],
    );
  }

  /// `domain, IP range, country or app`
  String get routingMatchValueHint {
    return Intl.message(
      'domain, IP range, country or app',
      name: 'routingMatchValueHint',
      desc: '',
      args: [],
    );
  }

  /// `Network (tcp/udp)`
  String get routingMatcherNetwork {
    return Intl.message(
      'Network (tcp/udp)',
      name: 'routingMatcherNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Geo category`
  String get routingMatcherGeosite {
    return Intl.message(
      'Geo category',
      name: 'routingMatcherGeosite',
      desc: '',
      args: [],
    );
  }

  /// `Domain wildcard`
  String get routingMatcherDomainWildcard {
    return Intl.message(
      'Domain wildcard',
      name: 'routingMatcherDomainWildcard',
      desc: '',
      args: [],
    );
  }

  /// `Domain regex`
  String get routingMatcherDomainRegex {
    return Intl.message(
      'Domain regex',
      name: 'routingMatcherDomainRegex',
      desc: '',
      args: [],
    );
  }

  /// `IP range (IPv6)`
  String get routingMatcherIpV6 {
    return Intl.message(
      'IP range (IPv6)',
      name: 'routingMatcherIpV6',
      desc: '',
      args: [],
    );
  }

  /// `IP suffix`
  String get routingMatcherIpSuffix {
    return Intl.message(
      'IP suffix',
      name: 'routingMatcherIpSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Network operator (ASN)`
  String get routingMatcherAsn {
    return Intl.message(
      'Network operator (ASN)',
      name: 'routingMatcherAsn',
      desc: '',
      args: [],
    );
  }

  /// `Country (GeoIP)`
  String get routingMatcherGeoip {
    return Intl.message(
      'Country (GeoIP)',
      name: 'routingMatcherGeoip',
      desc: '',
      args: [],
    );
  }

  /// `Destination port`
  String get routingMatcherDstPort {
    return Intl.message(
      'Destination port',
      name: 'routingMatcherDstPort',
      desc: '',
      args: [],
    );
  }

  /// `Source IP range`
  String get routingMatcherSrcIp {
    return Intl.message(
      'Source IP range',
      name: 'routingMatcherSrcIp',
      desc: '',
      args: [],
    );
  }

  /// `Source IP suffix`
  String get routingMatcherSrcIpSuffix {
    return Intl.message(
      'Source IP suffix',
      name: 'routingMatcherSrcIpSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Source ASN`
  String get routingMatcherSrcAsn {
    return Intl.message(
      'Source ASN',
      name: 'routingMatcherSrcAsn',
      desc: '',
      args: [],
    );
  }

  /// `Source country`
  String get routingMatcherSrcGeoip {
    return Intl.message(
      'Source country',
      name: 'routingMatcherSrcGeoip',
      desc: '',
      args: [],
    );
  }

  /// `Source port`
  String get routingMatcherSrcPort {
    return Intl.message(
      'Source port',
      name: 'routingMatcherSrcPort',
      desc: '',
      args: [],
    );
  }

  /// `App name wildcard`
  String get routingMatcherAppWildcard {
    return Intl.message(
      'App name wildcard',
      name: 'routingMatcherAppWildcard',
      desc: '',
      args: [],
    );
  }

  /// `App name regex`
  String get routingMatcherAppRegex {
    return Intl.message(
      'App name regex',
      name: 'routingMatcherAppRegex',
      desc: '',
      args: [],
    );
  }

  /// `App path`
  String get routingMatcherAppPath {
    return Intl.message(
      'App path',
      name: 'routingMatcherAppPath',
      desc: '',
      args: [],
    );
  }

  /// `App path wildcard`
  String get routingMatcherAppPathWildcard {
    return Intl.message(
      'App path wildcard',
      name: 'routingMatcherAppPathWildcard',
      desc: '',
      args: [],
    );
  }

  /// `App path regex`
  String get routingMatcherAppPathRegex {
    return Intl.message(
      'App path regex',
      name: 'routingMatcherAppPathRegex',
      desc: '',
      args: [],
    );
  }

  /// `User ID (UID)`
  String get routingMatcherUid {
    return Intl.message(
      'User ID (UID)',
      name: 'routingMatcherUid',
      desc: '',
      args: [],
    );
  }

  /// `Domain / website`
  String get routingMatcherCatDomain {
    return Intl.message(
      'Domain / website',
      name: 'routingMatcherCatDomain',
      desc: '',
      args: [],
    );
  }

  /// `Destination IP`
  String get routingMatcherCatDestIp {
    return Intl.message(
      'Destination IP',
      name: 'routingMatcherCatDestIp',
      desc: '',
      args: [],
    );
  }

  /// `Source`
  String get routingMatcherCatSource {
    return Intl.message(
      'Source',
      name: 'routingMatcherCatSource',
      desc: '',
      args: [],
    );
  }

  /// `App / process`
  String get routingMatcherCatApp {
    return Intl.message(
      'App / process',
      name: 'routingMatcherCatApp',
      desc: '',
      args: [],
    );
  }

  /// `Connection`
  String get routingMatcherCatConnection {
    return Intl.message(
      'Connection',
      name: 'routingMatcherCatConnection',
      desc: '',
      args: [],
    );
  }

  /// `Search`
  String get routingSearchHint {
    return Intl.message(
      'Search',
      name: 'routingSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Other code`
  String get routingCountryOther {
    return Intl.message(
      'Other code',
      name: 'routingCountryOther',
      desc: '',
      args: [],
    );
  }

  /// `ISO code or geo tag (e.g. private)`
  String get routingCountryOtherHint {
    return Intl.message(
      'ISO code or geo tag (e.g. private)',
      name: 'routingCountryOtherHint',
      desc: '',
      args: [],
    );
  }

  /// `DNS resolution`
  String get routingNoResolveTitle {
    return Intl.message(
      'DNS resolution',
      name: 'routingNoResolveTitle',
      desc: '',
      args: [],
    );
  }

  /// `Match IP only`
  String get routingNoResolveOn {
    return Intl.message(
      'Match IP only',
      name: 'routingNoResolveOn',
      desc: '',
      args: [],
    );
  }

  /// `Do not resolve domains (no-resolve)`
  String get routingNoResolveOnDesc {
    return Intl.message(
      'Do not resolve domains (no-resolve)',
      name: 'routingNoResolveOnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Resolve domains first`
  String get routingNoResolveOff {
    return Intl.message(
      'Resolve domains first',
      name: 'routingNoResolveOff',
      desc: '',
      args: [],
    );
  }

  /// `Look up the IP before matching`
  String get routingNoResolveOffDesc {
    return Intl.message(
      'Look up the IP before matching',
      name: 'routingNoResolveOffDesc',
      desc: '',
      args: [],
    );
  }

  /// `All of`
  String get routingLogicAll {
    return Intl.message('All of', name: 'routingLogicAll', desc: '', args: []);
  }

  /// `Any of`
  String get routingLogicAny {
    return Intl.message('Any of', name: 'routingLogicAny', desc: '', args: []);
  }

  /// `None of`
  String get routingLogicNone {
    return Intl.message(
      'None of',
      name: 'routingLogicNone',
      desc: '',
      args: [],
    );
  }

  /// `Match when`
  String get routingLogicOperator {
    return Intl.message(
      'Match when',
      name: 'routingLogicOperator',
      desc: '',
      args: [],
    );
  }

  /// `Conditions`
  String get routingConditions {
    return Intl.message(
      'Conditions',
      name: 'routingConditions',
      desc: '',
      args: [],
    );
  }

  /// `Add condition`
  String get routingAddCondition {
    return Intl.message(
      'Add condition',
      name: 'routingAddCondition',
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

  /// `All`
  String get routingModeAll {
    return Intl.message('All', name: 'routingModeAll', desc: '', args: []);
  }

  /// `Every app goes through the VPN. No per-app exceptions.`
  String get routingModeAllDesc {
    return Intl.message(
      'Every app goes through the VPN. No per-app exceptions.',
      name: 'routingModeAllDesc',
      desc: '',
      args: [],
    );
  }

  /// `Selected`
  String get routingModeOnlySelected {
    return Intl.message(
      'Selected',
      name: 'routingModeOnlySelected',
      desc: '',
      args: [],
    );
  }

  /// `Only the apps you pick use the VPN. The rest stay off it.`
  String get routingModeOnlySelectedDesc {
    return Intl.message(
      'Only the apps you pick use the VPN. The rest stay off it.',
      name: 'routingModeOnlySelectedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Except`
  String get routingModeAllExcept {
    return Intl.message(
      'Except',
      name: 'routingModeAllExcept',
      desc: '',
      args: [],
    );
  }

  /// `Every app uses the VPN except the ones you pick.`
  String get routingModeAllExceptDesc {
    return Intl.message(
      'Every app uses the VPN except the ones you pick.',
      name: 'routingModeAllExceptDesc',
      desc: '',
      args: [],
    );
  }

  /// `This profile sets both an include and an exclude list. It runs as a whitelist of include minus exclude. Normalize to edit.`
  String get routingBothBannerBody {
    return Intl.message(
      'This profile sets both an include and an exclude list. It runs as a whitelist of include minus exclude. Normalize to edit.',
      name: 'routingBothBannerBody',
      desc: '',
      args: [],
    );
  }

  /// `Your phone hides some installed apps from Flint. Allow "Get installed apps" in the app's permissions to see them all.`
  String get appListRestrictedBody {
    return Intl.message(
      'Your phone hides some installed apps from Flint. Allow "Get installed apps" in the app\'s permissions to see them all.',
      name: 'appListRestrictedBody',
      desc: '',
      args: [],
    );
  }

  /// `Normalize`
  String get routingBothNormalize {
    return Intl.message(
      'Normalize',
      name: 'routingBothNormalize',
      desc: '',
      args: [],
    );
  }

  /// `Auto-update`
  String get geoAutoUpdate {
    return Intl.message(
      'Auto-update',
      name: 'geoAutoUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get geoUpdateOff {
    return Intl.message('Off', name: 'geoUpdateOff', desc: '', args: []);
  }

  /// `Daily`
  String get geoUpdateDaily {
    return Intl.message('Daily', name: 'geoUpdateDaily', desc: '', args: []);
  }

  /// `Every 3 days`
  String get geoUpdateEvery3Days {
    return Intl.message(
      'Every 3 days',
      name: 'geoUpdateEvery3Days',
      desc: '',
      args: [],
    );
  }

  /// `Weekly`
  String get geoUpdateWeekly {
    return Intl.message('Weekly', name: 'geoUpdateWeekly', desc: '', args: []);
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

  /// `{value} left`
  String subRemaining(Object value) {
    return Intl.message(
      '$value left',
      name: 'subRemaining',
      desc: '',
      args: [value],
    );
  }

  /// `Tab`
  String get tab {
    return Intl.message('Tab', name: 'tab', desc: '', args: []);
  }

  /// `List`
  String get list {
    return Intl.message('List', name: 'list', desc: '', args: []);
  }

  /// `Standard`
  String get expand {
    return Intl.message('Standard', name: 'expand', desc: '', args: []);
  }

  /// `Shrink`
  String get shrink {
    return Intl.message('Shrink', name: 'shrink', desc: '', args: []);
  }

  /// `Min`
  String get min {
    return Intl.message('Min', name: 'min', desc: '', args: []);
  }

  /// `Global`
  String get global {
    return Intl.message('Global', name: 'global', desc: '', args: []);
  }

  /// `Direct`
  String get direct {
    return Intl.message('Direct', name: 'direct', desc: '', args: []);
  }

  /// `Override`
  String get restoreStrategy_override {
    return Intl.message(
      'Override',
      name: 'restoreStrategy_override',
      desc: '',
      args: [],
    );
  }

  /// `Compatible`
  String get restoreStrategy_compatible {
    return Intl.message(
      'Compatible',
      name: 'restoreStrategy_compatible',
      desc: '',
      args: [],
    );
  }

  /// `Bypass private route address`
  String get routeMode_bypassPrivate {
    return Intl.message(
      'Bypass private route address',
      name: 'routeMode_bypassPrivate',
      desc: '',
      args: [],
    );
  }

  /// `Use config`
  String get routeMode_config {
    return Intl.message(
      'Use config',
      name: 'routeMode_config',
      desc: '',
      args: [],
    );
  }

  /// `TonalSpot`
  String get tonalSpotScheme {
    return Intl.message(
      'TonalSpot',
      name: 'tonalSpotScheme',
      desc: '',
      args: [],
    );
  }

  /// `Fidelity`
  String get fidelityScheme {
    return Intl.message('Fidelity', name: 'fidelityScheme', desc: '', args: []);
  }

  /// `Monochrome`
  String get monochromeScheme {
    return Intl.message(
      'Monochrome',
      name: 'monochromeScheme',
      desc: '',
      args: [],
    );
  }

  /// `Neutral`
  String get neutralScheme {
    return Intl.message('Neutral', name: 'neutralScheme', desc: '', args: []);
  }

  /// `Vibrant`
  String get vibrantScheme {
    return Intl.message('Vibrant', name: 'vibrantScheme', desc: '', args: []);
  }

  /// `Expressive`
  String get expressiveScheme {
    return Intl.message(
      'Expressive',
      name: 'expressiveScheme',
      desc: '',
      args: [],
    );
  }

  /// `Content`
  String get contentScheme {
    return Intl.message('Content', name: 'contentScheme', desc: '', args: []);
  }

  /// `Rainbow`
  String get rainbowScheme {
    return Intl.message('Rainbow', name: 'rainbowScheme', desc: '', args: []);
  }

  /// `FruitSalad`
  String get fruitSaladScheme {
    return Intl.message(
      'FruitSalad',
      name: 'fruitSaladScheme',
      desc: '',
      args: [],
    );
  }

  /// `View recently request records`
  String get requestsDesc {
    return Intl.message(
      'View recently request records',
      name: 'requestsDesc',
      desc: '',
      args: [],
    );
  }

  /// `View current connections data`
  String get connectionsDesc {
    return Intl.message(
      'View current connections data',
      name: 'connectionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS queries`
  String get dnsQueries {
    return Intl.message('DNS queries', name: 'dnsQueries', desc: '', args: []);
  }

  /// `Recent DNS lookups handled by the core`
  String get dnsQueriesDesc {
    return Intl.message(
      'Recent DNS lookups handled by the core',
      name: 'dnsQueriesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Log capture records`
  String get logsDesc {
    return Intl.message(
      'Log capture records',
      name: 'logsDesc',
      desc: '',
      args: [],
    );
  }

  /// `External resource related info`
  String get resourcesDesc {
    return Intl.message(
      'External resource related info',
      name: 'resourcesDesc',
      desc: '',
      args: [],
    );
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

  /// `Sent when updating subscriptions and providers`
  String get userAgentDesc {
    return Intl.message(
      'Sent when updating subscriptions and providers',
      name: 'userAgentDesc',
      desc: '',
      args: [],
    );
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

  /// `Other build`
  String get otherBuild {
    return Intl.message('Other build', name: 'otherBuild', desc: '', args: []);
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

  /// `All profiles and settings here are replaced with the ones from there`
  String get transferFromDesc {
    return Intl.message(
      'All profiles and settings here are replaced with the ones from there',
      name: 'transferFromDesc',
      desc: '',
      args: [],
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

  /// `Core {version}`
  String libCore(Object version) {
    return Intl.message(
      'Core $version',
      name: 'libCore',
      desc: '',
      args: [version],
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

  /// `Captain Flint icon`
  String get pirateIcon {
    return Intl.message(
      'Captain Flint icon',
      name: 'pirateIcon',
      desc: '',
      args: [],
    );
  }

  /// `Use the pirate icon across launcher, splash, tile, and notifications where supported by the OS`
  String get pirateIconDesc {
    return Intl.message(
      'Use the pirate icon across launcher, splash, tile, and notifications where supported by the OS',
      name: 'pirateIconDesc',
      desc: '',
      args: [],
    );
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

  /// `Can't delete: «Everything else» points to the group`
  String get edBBlockedGroupFallback {
    return Intl.message(
      'Can\'t delete: «Everything else» points to the group',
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

  /// `Can't delete: {name} is used in «Everything else»`
  String edBBlockedServerFallback(Object name) {
    return Intl.message(
      'Can\'t delete: $name is used in «Everything else»',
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

  /// `Can't delete: «Via VPN» rules in Override go through group {group}`
  String edBBlockedVpnRules(Object group) {
    return Intl.message(
      'Can\'t delete: «Via VPN» rules in Override go through group $group',
      name: 'edBBlockedVpnRules',
      desc: '',
      args: [group],
    );
  }

  /// `the profile did not start with this change, and the file was updated meanwhile: the newer file stays`
  String get edBApplyRefusedKeptNewer {
    return Intl.message(
      'the profile did not start with this change, and the file was updated meanwhile: the newer file stays',
      name: 'edBApplyRefusedKeptNewer',
      desc: '',
      args: [],
    );
  }

  /// `nothing in the profile is called «{name}»`
  String edBMissingReference(Object name) {
    return Intl.message(
      'nothing in the profile is called «$name»',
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

  /// `the rule «{line}» has no target`
  String edBBadRule(Object line) {
    return Intl.message(
      'the rule «$line» has no target',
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

  /// `node «{name}», {key}: {reason}`
  String edBBadNode(Object key, Object name, Object reason) {
    return Intl.message(
      'node «$name», $key: $reason',
      name: 'edBBadNode',
      desc: '',
      args: [key, name, reason],
    );
  }

  /// `the list «{name}» has a type the {section} settings do not take`
  String edBBadListKind(Object name, Object section) {
    return Intl.message(
      'the list «$name» has a type the $section settings do not take',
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

  /// `«{name}», {key}: the regular expression has an error`
  String edBBadFilter(Object key, Object name) {
    return Intl.message(
      '«$name», $key: the regular expression has an error',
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

  /// `An .mrs file holds only domains or only IPs. Pick which`
  String get edBListMixedMrs {
    return Intl.message(
      'An .mrs file holds only domains or only IPs. Pick which',
      name: 'edBListMixedMrs',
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
