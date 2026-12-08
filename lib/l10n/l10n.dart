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

  /// `Routing rules`
  String get routingRules {
    return Intl.message(
      'Routing rules',
      name: 'routingRules',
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

  /// `Override`
  String get override {
    return Intl.message('Override', name: 'override', desc: '', args: []);
  }

  /// `AllowLan`
  String get allowLan {
    return Intl.message('AllowLan', name: 'allowLan', desc: '', args: []);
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

  /// `Connect on app open`
  String get autoRun {
    return Intl.message(
      'Connect on app open',
      name: 'autoRun',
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

  /// `Application`
  String get application {
    return Intl.message('Application', name: 'application', desc: '', args: []);
  }

  /// `Advanced`
  String get advanced {
    return Intl.message('Advanced', name: 'advanced', desc: '', args: []);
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

  /// `Backup`
  String get backup {
    return Intl.message('Backup', name: 'backup', desc: '', args: []);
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

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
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

  /// `Geo Low Memory Mode`
  String get geodataLoader {
    return Intl.message(
      'Geo Low Memory Mode',
      name: 'geodataLoader',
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

  /// `Key`
  String get key {
    return Intl.message('Key', name: 'key', desc: '', args: []);
  }

  /// `Value`
  String get value {
    return Intl.message('Value', name: 'value', desc: '', args: []);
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

  /// `Status`
  String get status {
    return Intl.message('Status', name: 'status', desc: '', args: []);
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

  /// `DNS mode`
  String get dnsMode {
    return Intl.message('DNS mode', name: 'dnsMode', desc: '', args: []);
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

  /// `Nameserver`
  String get nameserver {
    return Intl.message('Nameserver', name: 'nameserver', desc: '', args: []);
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

  /// `Edit rule`
  String get editRule {
    return Intl.message('Edit rule', name: 'editRule', desc: '', args: []);
  }

  /// `Override mode`
  String get overrideMode {
    return Intl.message(
      'Override mode',
      name: 'overrideMode',
      desc: '',
      args: [],
    );
  }

  /// `Standard mode, override basic configuration, provide simple rule addition capability`
  String get standardModeDesc {
    return Intl.message(
      'Standard mode, override basic configuration, provide simple rule addition capability',
      name: 'standardModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Script mode, use external extension scripts, provide one-click override configuration capability`
  String get scriptModeDesc {
    return Intl.message(
      'Script mode, use external extension scripts, provide one-click override configuration capability',
      name: 'scriptModeDesc',
      desc: '',
      args: [],
    );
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

  /// `Go to configure script`
  String get goToConfigureScript {
    return Intl.message(
      'Go to configure script',
      name: 'goToConfigureScript',
      desc: '',
      args: [],
    );
  }

  /// `Edit global rules`
  String get editGlobalRules {
    return Intl.message(
      'Edit global rules',
      name: 'editGlobalRules',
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

  /// `Restore`
  String get restore {
    return Intl.message('Restore', name: 'restore', desc: '', args: []);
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

  /// `Add server`
  String get routingAddServer {
    return Intl.message(
      'Add server',
      name: 'routingAddServer',
      desc: '',
      args: [],
    );
  }

  /// `Paste a link or subscription URL`
  String get routingServerHint {
    return Intl.message(
      'Paste a link or subscription URL',
      name: 'routingServerHint',
      desc: '',
      args: [],
    );
  }

  /// `No servers yet`
  String get routingNoServers {
    return Intl.message(
      'No servers yet',
      name: 'routingNoServers',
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

  /// `Server added`
  String get routingServerAdded {
    return Intl.message(
      'Server added',
      name: 'routingServerAdded',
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

  /// `Subscription`
  String get routingSubscription {
    return Intl.message(
      'Subscription',
      name: 'routingSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Create group`
  String get routingCreateGroup {
    return Intl.message(
      'Create group',
      name: 'routingCreateGroup',
      desc: '',
      args: [],
    );
  }

  /// `Auto (fastest)`
  String get routingGroupAuto {
    return Intl.message(
      'Auto (fastest)',
      name: 'routingGroupAuto',
      desc: '',
      args: [],
    );
  }

  /// `Failover`
  String get routingGroupFailover {
    return Intl.message(
      'Failover',
      name: 'routingGroupFailover',
      desc: '',
      args: [],
    );
  }

  /// `Manual pick`
  String get routingGroupManual {
    return Intl.message(
      'Manual pick',
      name: 'routingGroupManual',
      desc: '',
      args: [],
    );
  }

  /// `Group name`
  String get routingGroupNameHint {
    return Intl.message(
      'Group name',
      name: 'routingGroupNameHint',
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

  /// `This group is advanced; edit it in raw YAML`
  String get routingRawGroupHint {
    return Intl.message(
      'This group is advanced; edit it in raw YAML',
      name: 'routingRawGroupHint',
      desc: '',
      args: [],
    );
  }

  /// `No groups yet`
  String get routingNoGroups {
    return Intl.message(
      'No groups yet',
      name: 'routingNoGroups',
      desc: '',
      args: [],
    );
  }

  /// `via {source}`
  String routingGroupVia(Object source) {
    return Intl.message(
      'via $source',
      name: 'routingGroupVia',
      desc: '',
      args: [source],
    );
  }

  /// `Edit group`
  String get routingEditGroup {
    return Intl.message(
      'Edit group',
      name: 'routingEditGroup',
      desc: '',
      args: [],
    );
  }

  /// `Source`
  String get routingGroupSource {
    return Intl.message(
      'Source',
      name: 'routingGroupSource',
      desc: '',
      args: [],
    );
  }

  /// `Mode`
  String get routingGroupBehavior {
    return Intl.message(
      'Mode',
      name: 'routingGroupBehavior',
      desc: '',
      args: [],
    );
  }

  /// `Pick servers`
  String get routingGroupSourceServers {
    return Intl.message(
      'Pick servers',
      name: 'routingGroupSourceServers',
      desc: '',
      args: [],
    );
  }

  /// `From a subscription`
  String get routingGroupSourceSubscription {
    return Intl.message(
      'From a subscription',
      name: 'routingGroupSourceSubscription',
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

  /// `Match type`
  String get routingListBehavior {
    return Intl.message(
      'Match type',
      name: 'routingListBehavior',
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

  /// `Edit server`
  String get routingEditProxy {
    return Intl.message(
      'Edit server',
      name: 'routingEditProxy',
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

  /// `All phone traffic goes through Flint. In «Port only» mode only apps set up to use 127.0.0.1:{port} do.`
  String setWorkModeVpnHint(Object port) {
    return Intl.message(
      'All phone traffic goes through Flint. In «Port only» mode only apps set up to use 127.0.0.1:$port do.',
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

  /// `The rules stay. The master switch and «If nothing matches» go back to their defaults.`
  String get setNetRulesResetText {
    return Intl.message(
      'The rules stay. The master switch and «If nothing matches» go back to their defaults.',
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

  /// `An exact network wins; when equal, top to bottom.`
  String get setNetOrderHint {
    return Intl.message(
      'An exact network wins; when equal, top to bottom.',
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

  /// `Colour {hex}`
  String setAccentColor(Object hex) {
    return Intl.message(
      'Colour $hex',
      name: 'setAccentColor',
      desc: '',
      args: [hex],
    );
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

  /// `Merge adds the backup's profiles, scripts and rules to the current ones. Replace deletes the current ones. When restoring «Everything», settings come from the backup either way.`
  String get setRestoreHint {
    return Intl.message(
      'Merge adds the backup\'s profiles, scripts and rules to the current ones. Replace deletes the current ones. When restoring «Everything», settings come from the backup either way.',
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

  /// `Node switch, «Back»`
  String get setBehaviorDesc {
    return Intl.message(
      'Node switch, «Back»',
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

  /// `Developer mode turns off and this row leaves «Advanced».`
  String get setDeveloperResetText {
    return Intl.message(
      'Developer mode turns off and this row leaves «Advanced».',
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

  /// `Not used while «Bypass private networks» is chosen`
  String get setRouteAddressOff {
    return Intl.message(
      'Not used while «Bypass private networks» is chosen',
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

  /// `Answer from «Core › Own addresses»`
  String get setDnsUseHostsDesc {
    return Intl.message(
      'Answer from «Core › Own addresses»',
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

  /// `«Always» costs battery. A mode set in the profile wins.`
  String get setFindHint {
    return Intl.message(
      '«Always» costs battery. A mode set in the profile wins.',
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

  /// `Domain → address. Works while «Own hosts» is on in DNS.`
  String get setHostsHint {
    return Intl.message(
      'Domain → address. Works while «Own hosts» is on in DNS.',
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

  /// `Not downloaded yet`
  String get setGeoMissing {
    return Intl.message(
      'Not downloaded yet',
      name: 'setGeoMissing',
      desc: '',
      args: [],
    );
  }

  /// `Update {name}`
  String setGeoUpdate(Object name) {
    return Intl.message(
      'Update $name',
      name: 'setGeoUpdate',
      desc: '',
      args: [name],
    );
  }

  /// `Update all`
  String get setGeoUpdateAll {
    return Intl.message(
      'Update all',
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

  /// `A script changes a profile on every load: it adds rules, groups or nodes. It comes from a file or a link and is turned on in the profile editor, under «Override».`
  String get setScriptsEmptyText {
    return Intl.message(
      'A script changes a profile on every load: it adds rules, groups or nodes. It comes from a file or a link and is turned on in the profile editor, under «Override».',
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

  /// `Turned on in the profile editor, under «Override».`
  String get setScriptsHint {
    return Intl.message(
      'Turned on in the profile editor, under «Override».',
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

  /// `Delete the script «{name}»?`
  String setScriptDeleteConfirm(Object name) {
    return Intl.message(
      'Delete the script «$name»?',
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

  /// `Closing connections, «Back» and hiding from recents go back to their defaults.`
  String get setBehaviorResetText {
    return Intl.message(
      'Closing connections, «Back» and hiding from recents go back to their defaults.',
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

  /// `«Back» minimises Flint`
  String get setMinimizeOnBack {
    return Intl.message(
      '«Back» minimises Flint',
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

  /// `Recent events show in Diagnostics, the «Logs» tab`
  String get setLogInAppDesc {
    return Intl.message(
      'Recent events show in Diagnostics, the «Logs» tab',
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

  /// `The core writes no more than «How much to log» allows.`
  String get setLogCap {
    return Intl.message(
      'The core writes no more than «How much to log» allows.',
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

  /// `Drag to reorder`
  String get setReorder {
    return Intl.message(
      'Drag to reorder',
      name: 'setReorder',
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

  /// `A server list is empty, so the profile's or the default servers are used instead. Add a server here or under «More».`
  String get setDnsServersEmptyWarning {
    return Intl.message(
      'A server list is empty, so the profile\'s or the default servers are used instead. Add a server here or under «More».',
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

  /// `The core does not support the «{mode}» mode, so fakeIp runs. Pick a mode.`
  String setDnsModeUnsupported(Object mode) {
    return Intl.message(
      'The core does not support the «$mode» mode, so fakeIp runs. Pick a mode.',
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

  /// `Redir port`
  String get setRedirPort {
    return Intl.message('Redir port', name: 'setRedirPort', desc: '', args: []);
  }

  /// `TProxy port`
  String get setTproxyPort {
    return Intl.message(
      'TProxy port',
      name: 'setTproxyPort',
      desc: '',
      args: [],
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
