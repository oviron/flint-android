// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(count) =>
      "${count} routing target(s) no longer exist after the update";

  static String m1(overlaid, conflicts) =>
      "Per-app routing updated: ${overlaid} re-added, ${conflicts} kept yours";

  static String m2(count) =>
      "${Intl.plural(count, one: '1 day ago', other: '${count} days ago')}";

  static String m3(label) =>
      "Are you sure you want to delete the selected ${label}?";

  static String m4(label) =>
      "Are you sure you want to delete the current ${label}?";

  static String m5(label) => "${label} details";

  static String m6(label) => "${label} cannot be empty";

  static String m7(upstream) =>
      "Based on ${upstream} (GPL-3.0), modified since 2026 · No warranty";

  static String m8(name) => "Open group ${name}";

  static String m9(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m10(ip) =>
      "Checking will send ${ip} to each service below over HTTPS, so it can look up its ownership, risk and network type.";

  static String m11(version) => "Core ${version}";

  static String m12(version) => "Selected ${version} failed to load";

  static String m13(version) => "Selected ${version} did not attach";

  static String m14(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m15(count) =>
      "${Intl.plural(count, one: '1 month ago', other: '${count} months ago')}";

  static String m16(label) => "No ${label} yet";

  static String m17(name) => "now via ${name}";

  static String m18(name) => "Pinned ${name}";

  static String m19(count) => "${count} groups";

  static String m20(count) => "${count} nodes";

  static String m21(count) => "${count} rules";

  static String m22(source) => "via ${source}";

  static String m23(count) => "${count} lists";

  static String m24(count) => "${count} scenarios";

  static String m25(count) => "${count} rules";

  static String m26(count) => "${count} servers";

  static String m27(count) => "${count} items have been selected";

  static String m28(code) => "Server responded with HTTP ${code}";

  static String m29(hex) => "Colour ${hex}";

  static String m30(version) => "Version ${version}";

  static String m31(mode, count) => "${mode} · ${count} changed";

  static String m32(host) => "WebDAV: ${host}";

  static String m33(version) => "${version} · running";

  static String m34(count) =>
      "${Intl.plural(count, one: 'The 1 key', other: 'All ${count} keys')}";

  static String m35(count, total) => "DNS · ${count} of ${total} ticked";

  static String m36(count, total) => "${count} of ${total}";

  static String m37(mode) =>
      "The core does not support the «${mode}» mode, so fakeIp runs. Pick a mode.";

  static String m38(mode) => "Own · ${mode}";

  static String m39(source) =>
      "Source: ${source}. Tap a database to change its address.";

  static String m40(name) => "Update ${name}";

  static String m41(count) =>
      "${Intl.plural(count, one: '1 address', other: '${count} addresses')}";

  static String m42(address) => "Other devices can connect to ${address}";

  static String m43(level) => "${level}, but no more than chosen above";

  static String m44(level) => "Core: ${level}";

  static String m45(mtu) => "Custom · ${mtu}";

  static String m46(min, max) => "From ${min} to ${max}";

  static String m47(condition) => "not ${condition}";

  static String m48(network) => "Now: ${network}";

  static String m49(action) => "Nothing matched: ${action}";

  static String m50(number, action) => "Rule ${number}: ${action}";

  static String m51(name) => "Profile ${name}";

  static String m52(number) => "Edit rule ${number}";

  static String m53(number) => "Rule ${number}";

  static String m54(state) => "On · now: ${state}";

  static String m55(network) => "This network: ${network}";

  static String m56(number) =>
      "As specific as rule ${number}: that one is above and checked first";

  static String m57(number) =>
      "As specific as rule ${number}: this one is above and checked first";

  static String m58(ssid) => "Wi-Fi ${ssid}";

  static String m59(port) =>
      "Flint sets a password itself so other apps cannot use the port unasked. Enter these in the app you set up to use 127.0.0.1:${port}.";

  static String m60(count) => "Selected: ${count}";

  static String m61(time) => "Updated ${time}";

  static String m62(count) =>
      "${Intl.plural(count, one: '1 rule', other: '${count} rules')}";

  static String m63(count) =>
      "${Intl.plural(count, one: 'Delete 1 rule?', other: 'Delete ${count} rules?')}";

  static String m64(count) =>
      "${Intl.plural(count, one: '1 rule deleted', other: '${count} rules deleted')}";

  static String m65(name) => "Delete the script «${name}»?";

  static String m66(names) =>
      "The config lacks groups or proxies the rules point to: ${names}";

  static String m67(error) =>
      "The new version of the script failed the check, so the old one stays: ${error}";

  static String m68(count) =>
      "${Intl.plural(count, one: '1 script', other: '${count} scripts')}";

  static String m69(profile) =>
      "The YAML of ${profile} sets no site detection, so Flint\'s setting runs";

  static String m70(profile) =>
      "The YAML of ${profile} sets its own site detection, and it runs";

  static String m71(count) => "exceptions: ${count}";

  static String m72(profile) =>
      "Site detection is off: the YAML of ${profile} has none either";

  static String m73(profile) =>
      "The YAML of ${profile} sets its own site detection; Flint replaces it";

  static String m74(ports) => "Ports ${ports}";

  static String m75(protocol) => "${protocol}: edit ports";

  static String m76(protocol) => "${protocol} ports";

  static String m77(profile) =>
      "The YAML of ${profile} turns site detection off, and Flint leaves it off";

  static String m78(percent) => "Now ${percent}%";

  static String m79(app) => "From ${app} on this phone";

  static String m80(stack, mtu) => "Stack ${stack} · MTU ${mtu}";

  static String m81(value) => "Custom: ${value}";

  static String m82(verge, cfw) =>
      "Sent when updating subscriptions and providers. Verge is ${verge}, CFW is ${cfw}.";

  static String m83(time) => "Last backup: ${time}";

  static String m84(port) =>
      "Only apps set up to use 127.0.0.1:${port} go through Flint. Everything else goes direct.";

  static String m85(port) =>
      "All phone traffic goes through Flint. In «Port only» mode only apps set up to use 127.0.0.1:${port} do.";

  static String m86(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m87(count) =>
      "${Intl.plural(count, one: '1 hour left', other: '${count} hours left')}";

  static String m88(value) => "${value} left";

  static String m89(app) =>
      "Replace all data here with the data from ${app}? Android permissions are granted per app and will be asked again.";

  static String m90(app) => "Transfer from ${app}";

  static String m91(version) => "Flint ${version} available";

  static String m92(version) => "Update to ${version}";

  static String m93(label) => "${label} must be a url";

  static String m94(count) =>
      "${Intl.plural(count, one: '1 year ago', other: '${count} years ago')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "actionApply": MessageLookupByLibrary.simpleMessage("Apply"),
    "actionBack": MessageLookupByLibrary.simpleMessage("Back"),
    "actionCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "actionClear": MessageLookupByLibrary.simpleMessage("Clear"),
    "actionClose": MessageLookupByLibrary.simpleMessage("Close"),
    "actionDiscard": MessageLookupByLibrary.simpleMessage("Don\'t save"),
    "actionDone": MessageLookupByLibrary.simpleMessage("Done"),
    "actionMore": MessageLookupByLibrary.simpleMessage("More"),
    "actionReset": MessageLookupByLibrary.simpleMessage("Reset"),
    "actionSave": MessageLookupByLibrary.simpleMessage("Save"),
    "actionUndo": MessageLookupByLibrary.simpleMessage("Undo"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addProfile": MessageLookupByLibrary.simpleMessage("Add Profile"),
    "addRule": MessageLookupByLibrary.simpleMessage("Add rule"),
    "addedRules": MessageLookupByLibrary.simpleMessage("Added rules"),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "advanced": MessageLookupByLibrary.simpleMessage("Advanced"),
    "agree": MessageLookupByLibrary.simpleMessage("Agree"),
    "allApplications": MessageLookupByLibrary.simpleMessage("All applications"),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Allow applications to bypass VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("AllowLan"),
    "appListRestrictedBody": MessageLookupByLibrary.simpleMessage(
      "Your phone hides some installed apps from Flint. Allow \"Get installed apps\" in the app\'s permissions to see them all.",
    ),
    "appRoutingDanglingTargets": m0,
    "appRoutingRulesReapplied": m1,
    "appRoutingSearchHint": MessageLookupByLibrary.simpleMessage("Search apps"),
    "appearance": MessageLookupByLibrary.simpleMessage("Appearance"),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage(
      "Append System DNS",
    ),
    "application": MessageLookupByLibrary.simpleMessage("Application"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoCheckUpdates": MessageLookupByLibrary.simpleMessage(
      "Check automatically",
    ),
    "autoCheckUpdatesDesc": MessageLookupByLibrary.simpleMessage(
      "Check GitHub releases once a day",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Connect on app open"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Auto update"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Auto update interval (minutes)",
    ),
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "To switch automatically while the app is in the background, allow location access all the time.",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Backup"),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "The backup comes from a newer version of the app; update this one first",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("Bind"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Bypass domain"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "The cache is corrupt. Do you want to clear it?",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "checkForUpdates": MessageLookupByLibrary.simpleMessage(
      "Check for updates",
    ),
    "checkingForUpdates": MessageLookupByLibrary.simpleMessage(
      "Checking for updates…",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to force crash the core?",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Connected"),
    "connecting": MessageLookupByLibrary.simpleMessage("Connecting..."),
    "connection": MessageLookupByLibrary.simpleMessage("Connection"),
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "View current connections data",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("Connectivity："),
    "content": MessageLookupByLibrary.simpleMessage("Content"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("Content"),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "Control global added rules",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copy"),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copy link"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copy success"),
    "core": MessageLookupByLibrary.simpleMessage("Core"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Core status"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Crash test"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "creationTime": MessageLookupByLibrary.simpleMessage("Creation time"),
    "cut": MessageLookupByLibrary.simpleMessage("Cut"),
    "dark": MessageLookupByLibrary.simpleMessage("Dark"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Dashboard"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Default nameserver",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("Default"),
    "delay": MessageLookupByLibrary.simpleMessage("Delay"),
    "delayTest": MessageLookupByLibrary.simpleMessage("Delay Test"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Android mihomo proxy client. Open source, no ads, no telemetry.",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Destination"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "Destination GeoIP",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "Destination IPASN",
    ),
    "details": m5,
    "detectionRejected": MessageLookupByLibrary.simpleMessage("REJECT"),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("timeout"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Relying on third-party api is for reference only",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Developer mode"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Developer mode is enabled.",
    ),
    "diagnostics": MessageLookupByLibrary.simpleMessage("Diagnostics"),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Disclaimer"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Flint is free and open-source software licensed under GNU GPL-3.0 and is provided as-is without any warranty. You are responsible for complying with applicable laws.",
    ),
    "disconnected": MessageLookupByLibrary.simpleMessage("Disconnected"),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS hijacking"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS mode"),
    "dnsOverrideKeys": MessageLookupByLibrary.simpleMessage("Keys to override"),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS queries"),
    "dnsQueriesDesc": MessageLookupByLibrary.simpleMessage(
      "Recent DNS lookups handled by the core",
    ),
    "dnsSourceAppFallback": MessageLookupByLibrary.simpleMessage(
      "The profile has no DNS of its own, so the settings below apply",
    ),
    "dnsSourceAppOverride": MessageLookupByLibrary.simpleMessage(
      "The DNS keys picked below override the profile\'s",
    ),
    "dnsSourceProfile": MessageLookupByLibrary.simpleMessage(
      "The profile defines its own DNS. Turn this on to apply the keys picked below",
    ),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage(
      "Do you want to pass",
    ),
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Edit global rules",
    ),
    "editRule": MessageLookupByLibrary.simpleMessage("Edit rule"),
    "emptyTip": m6,
    "en": MessageLookupByLibrary.simpleMessage("English"),
    "engine": MessageLookupByLibrary.simpleMessage("Engine"),
    "entries": MessageLookupByLibrary.simpleMessage(" entries"),
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "expand": MessageLookupByLibrary.simpleMessage("Standard"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Export file"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Export logs"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export Success"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Expressive"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("External fetch"),
    "externalLink": MessageLookupByLibrary.simpleMessage("External link"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Fidelity"),
    "file": MessageLookupByLibrary.simpleMessage("File"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("Directly upload profile"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "The file has been modified. Do you want to save the changes?",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("Find process"),
    "findProcessModeAlways": MessageLookupByLibrary.simpleMessage(
      "Every connection",
    ),
    "findProcessModeOff": MessageLookupByLibrary.simpleMessage("Off"),
    "findProcessModeStrict": MessageLookupByLibrary.simpleMessage(
      "Only when rules need it",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to force restart the core?",
    ),
    "forkOf": m7,
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("FruitSalad"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Geo Low Memory Mode",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "go": MessageLookupByLibrary.simpleMessage("Go"),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Go to configure script",
    ),
    "groupNow": MessageLookupByLibrary.simpleMessage("now"),
    "groupOpen": m8,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Do you want to cache the changes?",
    ),
    "host": MessageLookupByLibrary.simpleMessage("Host"),
    "hosts": MessageLookupByLibrary.simpleMessage("Hosts"),
    "hoursAgo": m9,
    "iconStyle": MessageLookupByLibrary.simpleMessage("Icon style"),
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importFile": MessageLookupByLibrary.simpleMessage("Import from file"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "inUse": MessageLookupByLibrary.simpleMessage("In use"),
    "includeDavCredsInBackup": MessageLookupByLibrary.simpleMessage(
      "Include WebDAV credentials in backup",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Long term effective"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Intranet IP"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage(
      "Invalid backup file",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP address"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("Abuse reports"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("Flags"),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("Organization"),
    "ipQualityCheck": MessageLookupByLibrary.simpleMessage("IP quality check"),
    "ipQualityCheckAction": MessageLookupByLibrary.simpleMessage("Check"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "Every service failed to answer",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("Good"),
    "ipQualityIntro": m10,
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("Quality"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("Normal"),
    "ipQualityResult": MessageLookupByLibrary.simpleMessage("Result"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage("Retry"),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("Risky"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("Services"),
    "ipSourceFailed": MessageLookupByLibrary.simpleMessage("Failed"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage("IP mismatch"),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("No type reported"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage("Rate limited"),
    "ipType": MessageLookupByLibrary.simpleMessage("Type"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("Business"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("Hosting"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("Mobile"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("Residential"),
    "ipv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "ja": MessageLookupByLibrary.simpleMessage("Japanese"),
    "justNow": MessageLookupByLibrary.simpleMessage("Just now"),
    "key": MessageLookupByLibrary.simpleMessage("Key"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "latencyMeasuring": MessageLookupByLibrary.simpleMessage("measuring"),
    "latencyTest": MessageLookupByLibrary.simpleMessage("Test latency"),
    "latencyTimeout": MessageLookupByLibrary.simpleMessage("timeout"),
    "latencyUnit": MessageLookupByLibrary.simpleMessage("ms"),
    "latencyUntested": MessageLookupByLibrary.simpleMessage(
      "Latency not measured",
    ),
    "layout": MessageLookupByLibrary.simpleMessage("Layout"),
    "legalAndDisclaimer": MessageLookupByLibrary.simpleMessage(
      "Legal & disclaimer",
    ),
    "libBundled": MessageLookupByLibrary.simpleMessage("Bundled (default)"),
    "libBundledShort": MessageLookupByLibrary.simpleMessage("Bundled"),
    "libBundledTag": MessageLookupByLibrary.simpleMessage("Bundled"),
    "libCore": m11,
    "libDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "libInUse": MessageLookupByLibrary.simpleMessage("In use"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage(
      "Incompatible (older core)",
    ),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("Installed"),
    "libLoadError": MessageLookupByLibrary.simpleMessage(
      "Failed to load releases",
    ),
    "libLoadFailed": m12,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage(
      "Requires app update",
    ),
    "libNotAttached": m13,
    "libRunning": MessageLookupByLibrary.simpleMessage("Running"),
    "libRunningUnknown": MessageLookupByLibrary.simpleMessage("Cannot tell"),
    "libSwitchBody": MessageLookupByLibrary.simpleMessage(
      "Switching reloads the engine and drops your current connection. Continue?",
    ),
    "libSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "Switch core version",
    ),
    "libUse": MessageLookupByLibrary.simpleMessage("Use"),
    "license": MessageLookupByLibrary.simpleMessage("License"),
    "light": MessageLookupByLibrary.simpleMessage("Light"),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "listen": MessageLookupByLibrary.simpleMessage("Listen"),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "locationPermissionExplanation": MessageLookupByLibrary.simpleMessage(
      "To detect the name of your Wi-Fi network, Android requires location permission. We use it only to read the SSID and do not store any coordinates.",
    ),
    "locationPermissionTitle": MessageLookupByLibrary.simpleMessage(
      "Location permission",
    ),
    "locationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "Permission is granted, but Location is turned off on the device. Turn on Location in system settings so the Wi-Fi network name can be read.",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("Logs"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("Log capture records"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Logs test"),
    "loose": MessageLookupByLibrary.simpleMessage("Loose"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Memory info"),
    "messageTest": MessageLookupByLibrary.simpleMessage("Message test"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "This is a message.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("Min"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Minimize instead of exit",
    ),
    "minutesAgo": m14,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed Port"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "monthsAgo": m15,
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "mtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Nameserver"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Nameserver policy",
    ),
    "networkDetection": MessageLookupByLibrary.simpleMessage(
      "Network detection",
    ),
    "networkException": MessageLookupByLibrary.simpleMessage(
      "Network exception, please check your connection and try again",
    ),
    "networkRulesConditionAnyCellular": MessageLookupByLibrary.simpleMessage(
      "Cellular",
    ),
    "networkRulesConditionAnyEthernet": MessageLookupByLibrary.simpleMessage(
      "Ethernet",
    ),
    "networkRulesConditionAnyWifi": MessageLookupByLibrary.simpleMessage(
      "Any Wi-Fi",
    ),
    "networkRulesConfirmDelete": MessageLookupByLibrary.simpleMessage(
      "Delete this rule?",
    ),
    "networkRulesTitle": MessageLookupByLibrary.simpleMessage("Network rules"),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Network speed"),
    "networkType": MessageLookupByLibrary.simpleMessage("Network type"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Neutral"),
    "noData": MessageLookupByLibrary.simpleMessage("No data"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("No network"),
    "noProxy": MessageLookupByLibrary.simpleMessage("No available proxies"),
    "noResolve": MessageLookupByLibrary.simpleMessage("No resolve IP"),
    "none": MessageLookupByLibrary.simpleMessage("none"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "The current proxy group cannot be selected.",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "No profile, Please add a profile",
    ),
    "nullTip": m16,
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Icon"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Open settings"),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Outbound mode"),
    "override": MessageLookupByLibrary.simpleMessage("Override"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Override Dns"),
    "overrideMode": MessageLookupByLibrary.simpleMessage("Override mode"),
    "overrideScript": MessageLookupByLibrary.simpleMessage("Override script"),
    "palette": MessageLookupByLibrary.simpleMessage("Palette"),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "paste": MessageLookupByLibrary.simpleMessage("Paste"),
    "pendingChanges": MessageLookupByLibrary.simpleMessage("Unsaved changes"),
    "permissionAllow": MessageLookupByLibrary.simpleMessage("Allow"),
    "permissionNotNow": MessageLookupByLibrary.simpleMessage("Not now"),
    "permissionRequiredHint": MessageLookupByLibrary.simpleMessage(
      "Permission required",
    ),
    "pinAction": MessageLookupByLibrary.simpleMessage("Pin"),
    "pinNowVia": m17,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("Back to auto"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "pinnedNode": m18,
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "powerConnect": MessageLookupByLibrary.simpleMessage("Connect"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "preferH3": MessageLookupByLibrary.simpleMessage("Prefer H3"),
    "preview": MessageLookupByLibrary.simpleMessage("Preview"),
    "process": MessageLookupByLibrary.simpleMessage("Process"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Please input a valid interval time format",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Please enter the auto update interval time",
        ),
    "profileGroupCount": m19,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "The profile has been modified. Do you want to disable auto update?",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input the profile name",
    ),
    "profileNodeCount": m20,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input a valid profile URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input the profile URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Profiles sort"),
    "providers": MessageLookupByLibrary.simpleMessage("Providers"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("Proxy chains"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Proxy group"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Proxy providers"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Prune cache"),
    "qrNotImportable": MessageLookupByLibrary.simpleMessage(
      "QR code read, but it is not a subscription, link or config",
    ),
    "qrNotRecognized": MessageLookupByLibrary.simpleMessage(
      "No QR code found in that image",
    ),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR code"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scan QR code to obtain profile",
    ),
    "quickStartFailedBody": MessageLookupByLibrary.simpleMessage(
      "The key connected, but no page would load.",
    ),
    "quickStartFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t reach the internet through this key",
    ),
    "quickStartImported": MessageLookupByLibrary.simpleMessage("Imported"),
    "quickStartNoServers": MessageLookupByLibrary.simpleMessage(
      "No servers found in what you pasted",
    ),
    "quickStartPasteHint": MessageLookupByLibrary.simpleMessage(
      "Paste the link, QR, or code your provider sent you",
    ),
    "quickStartPasteKey": MessageLookupByLibrary.simpleMessage(
      "Paste your key",
    ),
    "quickStartTryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "quickStartUseDifferent": MessageLookupByLibrary.simpleMessage(
      "Use a different key",
    ),
    "quickStartVerified": MessageLookupByLibrary.simpleMessage("verified"),
    "quickStartVerifying": MessageLookupByLibrary.simpleMessage(
      "Checking your connection...",
    ),
    "quickTileAdded": MessageLookupByLibrary.simpleMessage(
      "Tile is in Quick Settings",
    ),
    "quickTileCollapsePanel": MessageLookupByLibrary.simpleMessage(
      "Collapse Quick Settings after tap",
    ),
    "quickTileCollapsePanelDesc": MessageLookupByLibrary.simpleMessage(
      "Turn off to toggle the tile without closing the panel",
    ),
    "quickTileDesc": MessageLookupByLibrary.simpleMessage(
      "Add a Flint toggle next to the flashlight",
    ),
    "quickTileManual": MessageLookupByLibrary.simpleMessage(
      "Add it from the Quick Settings editor: pull the shade down fully, tap the pencil, drag Flint in",
    ),
    "quickTileNotAdded": MessageLookupByLibrary.simpleMessage(
      "Tile was not added",
    ),
    "quickTileTitle": MessageLookupByLibrary.simpleMessage(
      "Quick Settings tile",
    ),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("Rainbow"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir Port"),
    "redo": MessageLookupByLibrary.simpleMessage("redo"),
    "refresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "releases": MessageLookupByLibrary.simpleMessage("Releases"),
    "remote": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Remote destination",
    ),
    "request": MessageLookupByLibrary.simpleMessage("Request"),
    "requests": MessageLookupByLibrary.simpleMessage("Requests"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage(
      "View recently request records",
    ),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Reset to defaults?",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("Make sure to reset"),
    "resourceUsageCpu": MessageLookupByLibrary.simpleMessage("CPU time"),
    "resourceUsageDesc": MessageLookupByLibrary.simpleMessage(
      "CPU, wake lock and traffic this app actually used",
    ),
    "resourceUsageExplainer": MessageLookupByLibrary.simpleMessage(
      "Android\'s battery screen shows little for a VPN: tunnelled traffic is billed to the app that originated it, not to the tunnel, and this app releases its wake lock once the screen goes off. The numbers here come from the system\'s own per-app counters.",
    ),
    "resourceUsageSinceBoot": MessageLookupByLibrary.simpleMessage(
      "Since device boot",
    ),
    "resourceUsageSinceConnect": MessageLookupByLibrary.simpleMessage(
      "Since this connection",
    ),
    "resourceUsageTitle": MessageLookupByLibrary.simpleMessage(
      "Resource usage",
    ),
    "resourceUsageTraffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "resourceUsageTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi and mobile, as billed to this app",
    ),
    "resourceUsageUnavailable": MessageLookupByLibrary.simpleMessage(
      "The system did not return usage data for this app.",
    ),
    "resourceUsageWakeLock": MessageLookupByLibrary.simpleMessage("Wake lock"),
    "resourceUsageWakeLockDesc": MessageLookupByLibrary.simpleMessage(
      "Held only while the screen is on, released in Doze",
    ),
    "resourceUsageWindow": MessageLookupByLibrary.simpleMessage(
      "Measured window",
    ),
    "resourceUsageWindowDesc": MessageLookupByLibrary.simpleMessage(
      "Time on battery this report covers",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Resources"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "External resource related info",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Respect rules"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to restart the core?",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Restore"),
    "restoreException": MessageLookupByLibrary.simpleMessage(
      "Recovery exception",
    ),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage("Restore strategy"),
    "restoreStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "Compatible",
    ),
    "restoreStrategy_override": MessageLookupByLibrary.simpleMessage(
      "Override",
    ),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Route address"),
    "routeBlock": MessageLookupByLibrary.simpleMessage("Block"),
    "routeDirect": MessageLookupByLibrary.simpleMessage("Bypass VPN"),
    "routeMode": MessageLookupByLibrary.simpleMessage("Route mode"),
    "routeMode_bypassPrivate": MessageLookupByLibrary.simpleMessage(
      "Bypass private route address",
    ),
    "routeMode_config": MessageLookupByLibrary.simpleMessage("Use config"),
    "routeViaVpn": MessageLookupByLibrary.simpleMessage("Via VPN"),
    "routingAddCondition": MessageLookupByLibrary.simpleMessage(
      "Add condition",
    ),
    "routingAddList": MessageLookupByLibrary.simpleMessage("Add list"),
    "routingAddPreset": MessageLookupByLibrary.simpleMessage("Add preset"),
    "routingAddRule": MessageLookupByLibrary.simpleMessage("Add rule"),
    "routingAddServer": MessageLookupByLibrary.simpleMessage("Add server"),
    "routingAdvanced": MessageLookupByLibrary.simpleMessage("Advanced"),
    "routingAppBypass": MessageLookupByLibrary.simpleMessage("Bypass VPN"),
    "routingApplyFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t apply the change",
    ),
    "routingApps": MessageLookupByLibrary.simpleMessage("Apps"),
    "routingAppsSectionChanged": MessageLookupByLibrary.simpleMessage(
      "Changed",
    ),
    "routingAppsSectionRest": MessageLookupByLibrary.simpleMessage(
      "Others · default",
    ),
    "routingAppsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Which apps use the VPN and how",
    ),
    "routingBehaviorClassical": MessageLookupByLibrary.simpleMessage(
      "Mixed rules",
    ),
    "routingBehaviorDomain": MessageLookupByLibrary.simpleMessage("Domains"),
    "routingBehaviorIpcidr": MessageLookupByLibrary.simpleMessage("IP ranges"),
    "routingBlock": MessageLookupByLibrary.simpleMessage("Block"),
    "routingBothBannerBody": MessageLookupByLibrary.simpleMessage(
      "This profile sets both an include and an exclude list. It runs as a whitelist of include minus exclude. Normalize to edit.",
    ),
    "routingBothNormalize": MessageLookupByLibrary.simpleMessage("Normalize"),
    "routingCheckedTopToBottom": MessageLookupByLibrary.simpleMessage(
      "Checked top to bottom",
    ),
    "routingConditions": MessageLookupByLibrary.simpleMessage("Conditions"),
    "routingConnection": MessageLookupByLibrary.simpleMessage("Connection"),
    "routingCountryOther": MessageLookupByLibrary.simpleMessage("Other code"),
    "routingCountryOtherHint": MessageLookupByLibrary.simpleMessage(
      "ISO code or geo tag (e.g. private)",
    ),
    "routingCreateGroup": MessageLookupByLibrary.simpleMessage("Create group"),
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "Can\'t delete: it\'s still in use. Remove the reference first.",
    ),
    "routingEditGroup": MessageLookupByLibrary.simpleMessage("Edit group"),
    "routingEditProxy": MessageLookupByLibrary.simpleMessage("Edit server"),
    "routingEverythingElse": MessageLookupByLibrary.simpleMessage(
      "Everything else",
    ),
    "routingGlobalRules": MessageLookupByLibrary.simpleMessage("Global rules"),
    "routingGlobalRulesCount": m21,
    "routingGroupAuto": MessageLookupByLibrary.simpleMessage("Auto (fastest)"),
    "routingGroupBehavior": MessageLookupByLibrary.simpleMessage("Mode"),
    "routingGroupFailover": MessageLookupByLibrary.simpleMessage("Failover"),
    "routingGroupFilter": MessageLookupByLibrary.simpleMessage(
      "Filter (regex)",
    ),
    "routingGroupFilterHint": MessageLookupByLibrary.simpleMessage(
      "e.g. main|premium",
    ),
    "routingGroupHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "routingGroupInterval": MessageLookupByLibrary.simpleMessage(
      "Test interval (seconds)",
    ),
    "routingGroupLazy": MessageLookupByLibrary.simpleMessage("Lazy testing"),
    "routingGroupManual": MessageLookupByLibrary.simpleMessage("Manual pick"),
    "routingGroupNameHint": MessageLookupByLibrary.simpleMessage("Group name"),
    "routingGroupSource": MessageLookupByLibrary.simpleMessage("Source"),
    "routingGroupSourceServers": MessageLookupByLibrary.simpleMessage(
      "Pick servers",
    ),
    "routingGroupSourceSubscription": MessageLookupByLibrary.simpleMessage(
      "From a subscription",
    ),
    "routingGroupTestUrl": MessageLookupByLibrary.simpleMessage(
      "Health-check URL",
    ),
    "routingGroupTolerance": MessageLookupByLibrary.simpleMessage(
      "Tolerance (ms)",
    ),
    "routingGroupVia": m22,
    "routingGroups": MessageLookupByLibrary.simpleMessage("Groups"),
    "routingGroupsSubtitle": MessageLookupByLibrary.simpleMessage(
      "How servers are chosen",
    ),
    "routingHideSystemApps": MessageLookupByLibrary.simpleMessage(
      "Hide system apps",
    ),
    "routingImportFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t read that link",
    ),
    "routingListBehavior": MessageLookupByLibrary.simpleMessage("Match type"),
    "routingListByCountry": MessageLookupByLibrary.simpleMessage("By country"),
    "routingListCount": m23,
    "routingListFromLink": MessageLookupByLibrary.simpleMessage("Custom link"),
    "routingListName": MessageLookupByLibrary.simpleMessage("List name"),
    "routingListPasted": MessageLookupByLibrary.simpleMessage("Pasted domains"),
    "routingLists": MessageLookupByLibrary.simpleMessage("Lists"),
    "routingLogicAll": MessageLookupByLibrary.simpleMessage("All of"),
    "routingLogicAny": MessageLookupByLibrary.simpleMessage("Any of"),
    "routingLogicNone": MessageLookupByLibrary.simpleMessage("None of"),
    "routingLogicOperator": MessageLookupByLibrary.simpleMessage("Match when"),
    "routingMatchValueHint": MessageLookupByLibrary.simpleMessage(
      "domain, IP range, country or app",
    ),
    "routingMatcherApp": MessageLookupByLibrary.simpleMessage("App"),
    "routingMatcherAppPath": MessageLookupByLibrary.simpleMessage("App path"),
    "routingMatcherAppPathRegex": MessageLookupByLibrary.simpleMessage(
      "App path regex",
    ),
    "routingMatcherAppPathWildcard": MessageLookupByLibrary.simpleMessage(
      "App path wildcard",
    ),
    "routingMatcherAppRegex": MessageLookupByLibrary.simpleMessage(
      "App name regex",
    ),
    "routingMatcherAppWildcard": MessageLookupByLibrary.simpleMessage(
      "App name wildcard",
    ),
    "routingMatcherAsn": MessageLookupByLibrary.simpleMessage(
      "Network operator (ASN)",
    ),
    "routingMatcherCatApp": MessageLookupByLibrary.simpleMessage(
      "App / process",
    ),
    "routingMatcherCatConnection": MessageLookupByLibrary.simpleMessage(
      "Connection",
    ),
    "routingMatcherCatDestIp": MessageLookupByLibrary.simpleMessage(
      "Destination IP",
    ),
    "routingMatcherCatDomain": MessageLookupByLibrary.simpleMessage(
      "Domain / website",
    ),
    "routingMatcherCatSource": MessageLookupByLibrary.simpleMessage("Source"),
    "routingMatcherDomain": MessageLookupByLibrary.simpleMessage("Domain"),
    "routingMatcherDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "Domain keyword",
    ),
    "routingMatcherDomainRegex": MessageLookupByLibrary.simpleMessage(
      "Domain regex",
    ),
    "routingMatcherDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "Domain suffix",
    ),
    "routingMatcherDomainWildcard": MessageLookupByLibrary.simpleMessage(
      "Domain wildcard",
    ),
    "routingMatcherDstPort": MessageLookupByLibrary.simpleMessage(
      "Destination port",
    ),
    "routingMatcherGeoip": MessageLookupByLibrary.simpleMessage(
      "Country (GeoIP)",
    ),
    "routingMatcherGeosite": MessageLookupByLibrary.simpleMessage(
      "Geo category",
    ),
    "routingMatcherIp": MessageLookupByLibrary.simpleMessage("IP range"),
    "routingMatcherIpSuffix": MessageLookupByLibrary.simpleMessage("IP suffix"),
    "routingMatcherIpV6": MessageLookupByLibrary.simpleMessage(
      "IP range (IPv6)",
    ),
    "routingMatcherNetwork": MessageLookupByLibrary.simpleMessage(
      "Network (tcp/udp)",
    ),
    "routingMatcherSrcAsn": MessageLookupByLibrary.simpleMessage("Source ASN"),
    "routingMatcherSrcGeoip": MessageLookupByLibrary.simpleMessage(
      "Source country",
    ),
    "routingMatcherSrcIp": MessageLookupByLibrary.simpleMessage(
      "Source IP range",
    ),
    "routingMatcherSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "Source IP suffix",
    ),
    "routingMatcherSrcPort": MessageLookupByLibrary.simpleMessage(
      "Source port",
    ),
    "routingMatcherType": MessageLookupByLibrary.simpleMessage("Match by"),
    "routingMatcherUid": MessageLookupByLibrary.simpleMessage("User ID (UID)"),
    "routingModeAll": MessageLookupByLibrary.simpleMessage("All"),
    "routingModeAllDesc": MessageLookupByLibrary.simpleMessage(
      "Every app goes through the VPN. No per-app exceptions.",
    ),
    "routingModeAllExcept": MessageLookupByLibrary.simpleMessage("Except"),
    "routingModeAllExceptDesc": MessageLookupByLibrary.simpleMessage(
      "Every app uses the VPN except the ones you pick.",
    ),
    "routingModeOnlySelected": MessageLookupByLibrary.simpleMessage("Selected"),
    "routingModeOnlySelectedDesc": MessageLookupByLibrary.simpleMessage(
      "Only the apps you pick use the VPN. The rest stay off it.",
    ),
    "routingModeSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "Switch mode?",
    ),
    "routingNewScenario": MessageLookupByLibrary.simpleMessage("New scenario"),
    "routingNoGroups": MessageLookupByLibrary.simpleMessage("No groups yet"),
    "routingNoLists": MessageLookupByLibrary.simpleMessage("No lists yet"),
    "routingNoResolveOff": MessageLookupByLibrary.simpleMessage(
      "Resolve domains first",
    ),
    "routingNoResolveOffDesc": MessageLookupByLibrary.simpleMessage(
      "Look up the IP before matching",
    ),
    "routingNoResolveOn": MessageLookupByLibrary.simpleMessage("Match IP only"),
    "routingNoResolveOnDesc": MessageLookupByLibrary.simpleMessage(
      "Do not resolve domains (no-resolve)",
    ),
    "routingNoResolveTitle": MessageLookupByLibrary.simpleMessage(
      "DNS resolution",
    ),
    "routingNoScenarios": MessageLookupByLibrary.simpleMessage(
      "No scenarios yet",
    ),
    "routingNoServers": MessageLookupByLibrary.simpleMessage("No servers yet"),
    "routingPasteHint": MessageLookupByLibrary.simpleMessage(
      "One domain per line",
    ),
    "routingPickList": MessageLookupByLibrary.simpleMessage("Choose a list"),
    "routingPresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent direct",
    ),
    "routingPresetBlockQuicStunDot": MessageLookupByLibrary.simpleMessage(
      "Block QUIC / STUN / DoT",
    ),
    "routingPresetLanDirect": MessageLookupByLibrary.simpleMessage(
      "LAN direct",
    ),
    "routingPresetPickerTitle": MessageLookupByLibrary.simpleMessage(
      "Rule presets",
    ),
    "routingPresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "System services direct",
    ),
    "routingProxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "routingProxiesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Servers and subscriptions",
    ),
    "routingRawGroupHint": MessageLookupByLibrary.simpleMessage(
      "This group is advanced; edit it in raw YAML",
    ),
    "routingRename": MessageLookupByLibrary.simpleMessage("Rename"),
    "routingRuleByList": MessageLookupByLibrary.simpleMessage("By list"),
    "routingRuleByMatcher": MessageLookupByLibrary.simpleMessage("By matcher"),
    "routingRuleCombined": MessageLookupByLibrary.simpleMessage(
      "Combined condition",
    ),
    "routingRules": MessageLookupByLibrary.simpleMessage("Routing rules"),
    "routingScenarioCount": m24,
    "routingScenarioName": MessageLookupByLibrary.simpleMessage(
      "Scenario name",
    ),
    "routingScenarioRuleCount": m25,
    "routingScenarios": MessageLookupByLibrary.simpleMessage("Scenarios"),
    "routingSearchHint": MessageLookupByLibrary.simpleMessage("Search"),
    "routingSendTo": MessageLookupByLibrary.simpleMessage("Send to"),
    "routingServerAdded": MessageLookupByLibrary.simpleMessage("Server added"),
    "routingServerCount": m26,
    "routingServerHint": MessageLookupByLibrary.simpleMessage(
      "Paste a link or subscription URL",
    ),
    "routingSkippedNodes": MessageLookupByLibrary.simpleMessage(
      "Some nodes of an unsupported type were skipped",
    ),
    "routingSourceCountry": MessageLookupByLibrary.simpleMessage("By country"),
    "routingSourceLink": MessageLookupByLibrary.simpleMessage("By link"),
    "routingSourcePaste": MessageLookupByLibrary.simpleMessage("Paste domains"),
    "routingSubscription": MessageLookupByLibrary.simpleMessage("Subscription"),
    "routingSubscriptionAdded": MessageLookupByLibrary.simpleMessage(
      "Subscription added",
    ),
    "routingSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "Subscription URL",
    ),
    "routingSwitchBodyAll": MessageLookupByLibrary.simpleMessage(
      "All apps will use the VPN, with no exceptions. The connection drops for a second.",
    ),
    "routingSwitchBodyAllExcept": MessageLookupByLibrary.simpleMessage(
      "All apps will use the VPN except the ones you pick. The connection drops for a second.",
    ),
    "routingSwitchBodyOnlySelected": MessageLookupByLibrary.simpleMessage(
      "Only the apps you pick will use the VPN; the rest go direct. The connection drops for a second.",
    ),
    "routingViaVpn": MessageLookupByLibrary.simpleMessage("Via VPN"),
    "ru": MessageLookupByLibrary.simpleMessage("Russian"),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleName": MessageLookupByLibrary.simpleMessage("Rule name"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Rule providers"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Rule target"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage("Save changes?"),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "Script mode, use external extension scripts, provide one-click override configuration capability",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "selectedCountTitle": m27,
    "serverHttpError": m28,
    "setAbout": MessageLookupByLibrary.simpleMessage("About"),
    "setAboutResetText": MessageLookupByLibrary.simpleMessage(
      "Automatic update checks and developer mode go back to their defaults.",
    ),
    "setAccentColor": m29,
    "setAccentCustom": MessageLookupByLibrary.simpleMessage("Custom colour"),
    "setAccentRemove": MessageLookupByLibrary.simpleMessage(
      "Remove this colour",
    ),
    "setAccentWallpaper": MessageLookupByLibrary.simpleMessage(
      "From wallpaper",
    ),
    "setAccentWallpaperDesc": MessageLookupByLibrary.simpleMessage(
      "Material You: the colour comes from the wallpaper",
    ),
    "setAccentWallpaperShort": MessageLookupByLibrary.simpleMessage(
      "from wallpaper",
    ),
    "setAdd": MessageLookupByLibrary.simpleMessage("Add"),
    "setAdvanced": MessageLookupByLibrary.simpleMessage("Advanced"),
    "setAdvancedDesc": MessageLookupByLibrary.simpleMessage(
      "Tunnel, DNS, core, geo databases, logs",
    ),
    "setAdvancedResetText": MessageLookupByLibrary.simpleMessage(
      "The tunnel, DNS, site detection, core, geo databases, behaviour and logging go back to their defaults. Rules, scripts and profiles stay.",
    ),
    "setAllowBypass": MessageLookupByLibrary.simpleMessage(
      "Apps may bypass the VPN",
    ),
    "setAllowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Apps can go around the VPN on their own",
    ),
    "setAppVersion": m30,
    "setAppearance": MessageLookupByLibrary.simpleMessage("Appearance"),
    "setAppearanceResetText": MessageLookupByLibrary.simpleMessage(
      "The theme, accent, background, text size and language go back to their defaults.",
    ),
    "setApps": MessageLookupByLibrary.simpleMessage("Apps"),
    "setAppsAll": MessageLookupByLibrary.simpleMessage("All apps"),
    "setAppsExcept": MessageLookupByLibrary.simpleMessage("All except"),
    "setAppsSelected": MessageLookupByLibrary.simpleMessage("Selected"),
    "setAppsSummary": m31,
    "setAsnDesc": MessageLookupByLibrary.simpleMessage("Provider networks"),
    "setAutoRun": MessageLookupByLibrary.simpleMessage(
      "Connect when Flint opens",
    ),
    "setAutoStart": MessageLookupByLibrary.simpleMessage(
      "Connect when the phone starts",
    ),
    "setAutoStartDesc": MessageLookupByLibrary.simpleMessage(
      "And after Flint updates",
    ),
    "setBackup": MessageLookupByLibrary.simpleMessage("Backups"),
    "setBackupBound": m32,
    "setBackupDone": MessageLookupByLibrary.simpleMessage("Backup saved"),
    "setBackupMake": MessageLookupByLibrary.simpleMessage("Make a backup"),
    "setBackupNotBound": MessageLookupByLibrary.simpleMessage(
      "WebDAV not linked",
    ),
    "setBackupResetText": MessageLookupByLibrary.simpleMessage(
      "The restore strategy and WebDAV data in backups go back to their defaults. The WebDAV link stays.",
    ),
    "setBackupRestoreFile": MessageLookupByLibrary.simpleMessage(
      "Restore from a file",
    ),
    "setBatteryText": MessageLookupByLibrary.simpleMessage(
      "Otherwise Android may stop the VPN",
    ),
    "setBatteryTitle": MessageLookupByLibrary.simpleMessage(
      "Allow running in the background",
    ),
    "setBehavior": MessageLookupByLibrary.simpleMessage("Behaviour"),
    "setBehaviorDesc": MessageLookupByLibrary.simpleMessage(
      "Node switch, «Back»",
    ),
    "setBehaviorResetText": MessageLookupByLibrary.simpleMessage(
      "Closing connections, «Back» and hiding from recents go back to their defaults.",
    ),
    "setBypass": MessageLookupByLibrary.simpleMessage("Proxy exceptions"),
    "setBypassAdd": MessageLookupByLibrary.simpleMessage("Add an address"),
    "setBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Addresses that bypass the proxy",
    ),
    "setBypassField": MessageLookupByLibrary.simpleMessage(
      "Address or pattern",
    ),
    "setBypassHint": MessageLookupByLibrary.simpleMessage(
      "Works while the system proxy is on.",
    ),
    "setChangeRefused": MessageLookupByLibrary.simpleMessage(
      "The core refused the settings change, so the previous value is back",
    ),
    "setClearData": MessageLookupByLibrary.simpleMessage("Reset all data"),
    "setClearDataConfirm": MessageLookupByLibrary.simpleMessage(
      "Reset all data?",
    ),
    "setClearDataText": MessageLookupByLibrary.simpleMessage(
      "Profiles, rules and settings are deleted for good. Flint starts from scratch.",
    ),
    "setCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Close connections when the node changes",
    ),
    "setCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Open connections drop so new ones go through the new node at once",
    ),
    "setCopied": MessageLookupByLibrary.simpleMessage("Copied"),
    "setCopy": MessageLookupByLibrary.simpleMessage("Copy"),
    "setCore": MessageLookupByLibrary.simpleMessage("Core"),
    "setCoreAlreadyBundled": MessageLookupByLibrary.simpleMessage(
      "The bundled core is already chosen",
    ),
    "setCoreCheckVersions": MessageLookupByLibrary.simpleMessage(
      "Check available versions",
    ),
    "setCoreDownload": MessageLookupByLibrary.simpleMessage("Download"),
    "setCoreMatch": MessageLookupByLibrary.simpleMessage(
      "The chosen and the running core are the same.",
    ),
    "setCoreNoReleases": MessageLookupByLibrary.simpleMessage(
      "No other versions for this phone yet.",
    ),
    "setCoreProblem": MessageLookupByLibrary.simpleMessage("Wrong core"),
    "setCoreResetText": MessageLookupByLibrary.simpleMessage(
      "The test address, User-Agent, process lookup, TCP concurrency, geo loading and hosts go back to their defaults.",
    ),
    "setCoreRestoreBundled": MessageLookupByLibrary.simpleMessage(
      "Back to the bundled core",
    ),
    "setCoreRestoreBundledDesc": MessageLookupByLibrary.simpleMessage(
      "Flint runs the core that came with the app and reconnects",
    ),
    "setCoreRunningSummary": m33,
    "setCoreSearching": MessageLookupByLibrary.simpleMessage(
      "Looking for versions…",
    ),
    "setCoreStopped": MessageLookupByLibrary.simpleMessage("Not running"),
    "setCoreStoppedHint": MessageLookupByLibrary.simpleMessage(
      "The core starts with the connection.",
    ),
    "setCoreVersion": MessageLookupByLibrary.simpleMessage("Core version"),
    "setDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "setDeletePicked": MessageLookupByLibrary.simpleMessage("Delete selected"),
    "setDeveloper": MessageLookupByLibrary.simpleMessage("Developer"),
    "setDeveloperResetText": MessageLookupByLibrary.simpleMessage(
      "Developer mode turns off and this row leaves «Advanced».",
    ),
    "setDiagnostics": MessageLookupByLibrary.simpleMessage("Diagnostics"),
    "setDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "setDnsAddServer": MessageLookupByLibrary.simpleMessage("Add a server"),
    "setDnsAppendSystem": MessageLookupByLibrary.simpleMessage(
      "Add the system DNS",
    ),
    "setDnsAppendSystemDesc": MessageLookupByLibrary.simpleMessage(
      "The system server goes to the end of the name servers",
    ),
    "setDnsBootstrapInvalid": MessageLookupByLibrary.simpleMessage(
      "A bootstrap server must be an IP address",
    ),
    "setDnsDefaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Bootstrap servers",
    ),
    "setDnsDefaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve the addresses of other name servers; IPs only",
    ),
    "setDnsDomainField": MessageLookupByLibrary.simpleMessage("Domain"),
    "setDnsEnable": MessageLookupByLibrary.simpleMessage("Core DNS"),
    "setDnsEnableDesc": MessageLookupByLibrary.simpleMessage(
      "mihomo\'s built-in name server",
    ),
    "setDnsFakeIpFilter": MessageLookupByLibrary.simpleMessage(
      "fake-ip exceptions",
    ),
    "setDnsFakeIpFilterAdd": MessageLookupByLibrary.simpleMessage(
      "Add a domain",
    ),
    "setDnsFakeIpFilterDesc": MessageLookupByLibrary.simpleMessage(
      "These domains get real addresses",
    ),
    "setDnsFakeIpRange": MessageLookupByLibrary.simpleMessage("fake-ip range"),
    "setDnsHijack": MessageLookupByLibrary.simpleMessage("DNS hijacking"),
    "setDnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Answer apps\' DNS queries itself",
    ),
    "setDnsKeyDefaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Bootstrap DNS",
    ),
    "setDnsKeyEnable": MessageLookupByLibrary.simpleMessage("Core DNS on"),
    "setDnsKeyEnhancedMode": MessageLookupByLibrary.simpleMessage("DNS mode"),
    "setDnsKeyFakeIpFilter": MessageLookupByLibrary.simpleMessage(
      "fake-ip exceptions",
    ),
    "setDnsKeyFakeIpRange": MessageLookupByLibrary.simpleMessage(
      "fake-ip range",
    ),
    "setDnsKeyIpv6": MessageLookupByLibrary.simpleMessage("IPv6 answers"),
    "setDnsKeyListen": MessageLookupByLibrary.simpleMessage(
      "DNS server address",
    ),
    "setDnsKeyNameserver": MessageLookupByLibrary.simpleMessage("Name servers"),
    "setDnsKeyNameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Server policy",
    ),
    "setDnsKeyPreferH3": MessageLookupByLibrary.simpleMessage("HTTP/3 for DoH"),
    "setDnsKeyProxyNameserver": MessageLookupByLibrary.simpleMessage(
      "DNS for nodes",
    ),
    "setDnsKeyProxyPolicy": MessageLookupByLibrary.simpleMessage(
      "Policy for nodes",
    ),
    "setDnsKeyRespectRules": MessageLookupByLibrary.simpleMessage(
      "DNS by the rules",
    ),
    "setDnsKeyUseHosts": MessageLookupByLibrary.simpleMessage("Own hosts"),
    "setDnsKeyUseSystemHosts": MessageLookupByLibrary.simpleMessage(
      "System hosts",
    ),
    "setDnsKeys": MessageLookupByLibrary.simpleMessage("What to override"),
    "setDnsKeysAll": m34,
    "setDnsKeysCounter": m35,
    "setDnsKeysHint": MessageLookupByLibrary.simpleMessage(
      "Flint replaces only the ticked keys in the profile\'s DNS and takes the rest from the profile. A setting you change is ticked by itself.",
    ),
    "setDnsKeysNone": MessageLookupByLibrary.simpleMessage("Nothing"),
    "setDnsKeysResetText": MessageLookupByLibrary.simpleMessage(
      "Flint stops overriding the profile\'s DNS keys.",
    ),
    "setDnsKeysSome": m36,
    "setDnsListen": MessageLookupByLibrary.simpleMessage("DNS server address"),
    "setDnsListenInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter an address like 0.0.0.0:1053",
    ),
    "setDnsModeFakeIp": MessageLookupByLibrary.simpleMessage(
      "fakeIp — fastest: the app gets a stand-in address at once, and the server resolves the name.",
    ),
    "setDnsModeNormal": MessageLookupByLibrary.simpleMessage(
      "normal — plain DNS answers, no stand-in addresses.",
    ),
    "setDnsModeRedirHost": MessageLookupByLibrary.simpleMessage(
      "redirHost — real addresses, with the name checked against the rules.",
    ),
    "setDnsModeUnsupported": m37,
    "setDnsMore": MessageLookupByLibrary.simpleMessage("More"),
    "setDnsMoreDesc": MessageLookupByLibrary.simpleMessage(
      "Default and proxy servers, policies, the fake-ip filter, rules, system DNS",
    ),
    "setDnsOverride": MessageLookupByLibrary.simpleMessage(
      "Own DNS over the profile\'s",
    ),
    "setDnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Turn off to use the profile\'s DNS",
    ),
    "setDnsOwn": m38,
    "setDnsPlain": MessageLookupByLibrary.simpleMessage("Plain DNS"),
    "setDnsPolicy": MessageLookupByLibrary.simpleMessage("Name server policy"),
    "setDnsPolicyAdd": MessageLookupByLibrary.simpleMessage("Add an entry"),
    "setDnsPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "A server of its own for some domains",
    ),
    "setDnsPolicyKey": MessageLookupByLibrary.simpleMessage(
      "Domain or set (geosite:…)",
    ),
    "setDnsPolicyValue": MessageLookupByLibrary.simpleMessage(
      "Servers, comma-separated",
    ),
    "setDnsPreferH3": MessageLookupByLibrary.simpleMessage("HTTP/3 for DoH"),
    "setDnsProfile": MessageLookupByLibrary.simpleMessage("From the profile"),
    "setDnsProxyNameserver": MessageLookupByLibrary.simpleMessage(
      "Servers for node addresses",
    ),
    "setDnsProxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resolve the domains of proxy servers",
    ),
    "setDnsProxyPolicy": MessageLookupByLibrary.simpleMessage(
      "Policy for node addresses",
    ),
    "setDnsProxyPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "A server of its own for node domains",
    ),
    "setDnsResetText": MessageLookupByLibrary.simpleMessage(
      "All DNS settings go back to their defaults, and Flint overrides nothing in the profile\'s DNS.",
    ),
    "setDnsRespectRules": MessageLookupByLibrary.simpleMessage(
      "DNS by the rules",
    ),
    "setDnsRespectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Queries to name servers follow the profile\'s rules",
    ),
    "setDnsServerField": MessageLookupByLibrary.simpleMessage("Server address"),
    "setDnsServerInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a server: an IP, a name or https://, tls://, quic://…",
    ),
    "setDnsServersEmpty": MessageLookupByLibrary.simpleMessage(
      "At least one server is needed: while the list is empty, the profile\'s or the default servers are used.",
    ),
    "setDnsServersEmptyWarning": MessageLookupByLibrary.simpleMessage(
      "A server list is empty, so the profile\'s or the default servers are used instead. Add a server here or under «More».",
    ),
    "setDnsSystem": MessageLookupByLibrary.simpleMessage("System"),
    "setDnsUseHosts": MessageLookupByLibrary.simpleMessage("Own hosts"),
    "setDnsUseHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Answer from «Core › Own addresses»",
    ),
    "setDnsUseSystemHosts": MessageLookupByLibrary.simpleMessage(
      "System hosts",
    ),
    "setDnsUsingFlint": MessageLookupByLibrary.simpleMessage(
      "The profile sets no DNS, so Flint\'s DNS runs.",
    ),
    "setDnsUsingProfile": MessageLookupByLibrary.simpleMessage(
      "The profile\'s DNS is used.",
    ),
    "setDnsUsingProfileWithSystem": MessageLookupByLibrary.simpleMessage(
      "The profile\'s DNS is used, with the system DNS added at the end.",
    ),
    "setEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "setErrorDuplicate": MessageLookupByLibrary.simpleMessage(
      "This value is already there",
    ),
    "setErrorEmpty": MessageLookupByLibrary.simpleMessage("Enter a value"),
    "setErrorNumber": MessageLookupByLibrary.simpleMessage("Enter a number"),
    "setErrorPassphraseMismatch": MessageLookupByLibrary.simpleMessage(
      "The passwords do not match",
    ),
    "setErrorPortConflict": MessageLookupByLibrary.simpleMessage(
      "Another inbound already uses this port",
    ),
    "setErrorPortRange": MessageLookupByLibrary.simpleMessage(
      "A port from 1024 to 49151",
    ),
    "setErrorUrl": MessageLookupByLibrary.simpleMessage(
      "Enter an address like https://…",
    ),
    "setFindAlways": MessageLookupByLibrary.simpleMessage("Always"),
    "setFindHint": MessageLookupByLibrary.simpleMessage(
      "«Always» costs battery. A mode set in the profile wins.",
    ),
    "setFindStrict": MessageLookupByLibrary.simpleMessage("For rules"),
    "setGeoDaily": MessageLookupByLibrary.simpleMessage("Daily"),
    "setGeoEvery3Days": MessageLookupByLibrary.simpleMessage("Every 3 days"),
    "setGeoLoader": MessageLookupByLibrary.simpleMessage(
      "Light geo database loading",
    ),
    "setGeoLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Less memory, slower loading",
    ),
    "setGeoMissing": MessageLookupByLibrary.simpleMessage("Not downloaded yet"),
    "setGeoSource": m39,
    "setGeoSourceMixed": MessageLookupByLibrary.simpleMessage(
      "Each database has its own source. Tap a database to change its address.",
    ),
    "setGeoSummaryDaily": MessageLookupByLibrary.simpleMessage("Updated daily"),
    "setGeoSummaryEvery3Days": MessageLookupByLibrary.simpleMessage(
      "Updated every 3 days",
    ),
    "setGeoSummaryOff": MessageLookupByLibrary.simpleMessage(
      "Not updated automatically",
    ),
    "setGeoSummaryWeekly": MessageLookupByLibrary.simpleMessage(
      "Updated weekly",
    ),
    "setGeoUpdate": m40,
    "setGeoUpdateAll": MessageLookupByLibrary.simpleMessage("Update all"),
    "setGeoUpdated": MessageLookupByLibrary.simpleMessage("Databases updated"),
    "setGeoUrl": MessageLookupByLibrary.simpleMessage("Database address"),
    "setGeoWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "setGeodata": MessageLookupByLibrary.simpleMessage("Geo databases"),
    "setGeodataHint": MessageLookupByLibrary.simpleMessage(
      "Rules use these databases to tell a country, a site or a provider\'s network.",
    ),
    "setGeodataResetText": MessageLookupByLibrary.simpleMessage(
      "Database addresses and auto-update go back to their defaults.",
    ),
    "setGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Country by IP address",
    ),
    "setGeositeDesc": MessageLookupByLibrary.simpleMessage("Site categories"),
    "setGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Rules for all profiles",
    ),
    "setGlobalRulesAdd": MessageLookupByLibrary.simpleMessage("Add a rule"),
    "setGlobalRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "No rules of your own",
    ),
    "setGlobalRulesEmptyText": MessageLookupByLibrary.simpleMessage(
      "These rules apply over any profile and survive subscription updates. For example: the bank\'s site goes around the VPN.",
    ),
    "setGlobalRulesHint": MessageLookupByLibrary.simpleMessage(
      "They apply over any profile and are checked before its rules, top to bottom.",
    ),
    "setGlobalRulesResetText": MessageLookupByLibrary.simpleMessage(
      "All rules for all profiles are deleted.",
    ),
    "setHide": MessageLookupByLibrary.simpleMessage("Hide"),
    "setHideFromRecents": MessageLookupByLibrary.simpleMessage(
      "Hide from recents",
    ),
    "setHideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "Flint is not shown in recent apps while it runs in the background",
    ),
    "setHosts": MessageLookupByLibrary.simpleMessage("Own addresses (hosts)"),
    "setHostsAdd": MessageLookupByLibrary.simpleMessage("Add an address"),
    "setHostsCount": m41,
    "setHostsHint": MessageLookupByLibrary.simpleMessage(
      "Domain → address. Works while «Own hosts» is on in DNS.",
    ),
    "setHostsNone": MessageLookupByLibrary.simpleMessage("None set"),
    "setHostsValue": MessageLookupByLibrary.simpleMessage(
      "IP addresses, comma-separated",
    ),
    "setHttpPort": MessageLookupByLibrary.simpleMessage("HTTP port"),
    "setIncludeDav": MessageLookupByLibrary.simpleMessage(
      "Include WebDAV details in backups",
    ),
    "setIncludeDavWarn": MessageLookupByLibrary.simpleMessage(
      "The WebDAV password ends up in the backup file",
    ),
    "setIpv6": MessageLookupByLibrary.simpleMessage("IPv6"),
    "setIpv6Desc": MessageLookupByLibrary.simpleMessage(
      "Pass IPv6 traffic through the tunnel",
    ),
    "setLan": MessageLookupByLibrary.simpleMessage(
      "Access from the local network",
    ),
    "setLanDesc": m42,
    "setLanguage": MessageLookupByLibrary.simpleMessage("Language"),
    "setLanguageSystem": MessageLookupByLibrary.simpleMessage("System"),
    "setLogCap": MessageLookupByLibrary.simpleMessage(
      "The core writes no more than «How much to log» allows.",
    ),
    "setLogDebug": MessageLookupByLibrary.simpleMessage("Everything"),
    "setLogDebugDesc": MessageLookupByLibrary.simpleMessage(
      "in detail, for finding problems; costs battery",
    ),
    "setLogError": MessageLookupByLibrary.simpleMessage("Errors"),
    "setLogErrorDesc": MessageLookupByLibrary.simpleMessage("failures only"),
    "setLogFile": MessageLookupByLibrary.simpleMessage("The debug.log file"),
    "setLogFileDesc": MessageLookupByLibrary.simpleMessage(
      "Old entries are removed on their own. Export the file from Diagnostics",
    ),
    "setLogInApp": MessageLookupByLibrary.simpleMessage("In-app log"),
    "setLogInAppDesc": MessageLookupByLibrary.simpleMessage(
      "Recent events show in Diagnostics, the «Logs» tab",
    ),
    "setLogInfo": MessageLookupByLibrary.simpleMessage("Normal"),
    "setLogInfoDesc": MessageLookupByLibrary.simpleMessage(
      "every connection too",
    ),
    "setLogOpen": MessageLookupByLibrary.simpleMessage("Open the logs"),
    "setLogOpenDesc": MessageLookupByLibrary.simpleMessage(
      "Diagnostics › Logs",
    ),
    "setLogRotation": MessageLookupByLibrary.simpleMessage(
      "The file has a size cap: old entries are removed.",
    ),
    "setLogSilent": MessageLookupByLibrary.simpleMessage("Nothing"),
    "setLogSilentDesc": MessageLookupByLibrary.simpleMessage(
      "The core stays silent, even about errors",
    ),
    "setLogSilentSwitch": MessageLookupByLibrary.simpleMessage("Log nothing"),
    "setLogSinks": MessageLookupByLibrary.simpleMessage(
      "File and logcat level",
    ),
    "setLogSinksDesc": m43,
    "setLogWarning": MessageLookupByLibrary.simpleMessage("Important"),
    "setLogWarningDesc": MessageLookupByLibrary.simpleMessage("warnings too"),
    "setLogging": MessageLookupByLibrary.simpleMessage("Logging"),
    "setLoggingResetText": MessageLookupByLibrary.simpleMessage(
      "Log levels and destinations go back to their defaults.",
    ),
    "setLoggingSummary": m44,
    "setLogin": MessageLookupByLibrary.simpleMessage("Login"),
    "setMinimizeOnBack": MessageLookupByLibrary.simpleMessage(
      "«Back» minimises Flint",
    ),
    "setMinimizeOnBackDesc": MessageLookupByLibrary.simpleMessage(
      "The app goes to the background instead of closing",
    ),
    "setMixedPort": MessageLookupByLibrary.simpleMessage("Mixed port"),
    "setMixedPortDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP and SOCKS on one port",
    ),
    "setMmdbDesc": MessageLookupByLibrary.simpleMessage(
      "Country by IP, MaxMind format",
    ),
    "setMtuCustom": MessageLookupByLibrary.simpleMessage("Custom"),
    "setMtuCustomValue": m45,
    "setMtuEdit": MessageLookupByLibrary.simpleMessage("Edit the custom MTU"),
    "setMtuHint": MessageLookupByLibrary.simpleMessage(
      "Smaller is safer on mobile networks and tunnels, bigger is faster at home.",
    ),
    "setMtuRange": m46,
    "setMtuTitle": MessageLookupByLibrary.simpleMessage("Custom MTU"),
    "setNetActionLeave": MessageLookupByLibrary.simpleMessage(
      "leave the VPN as is",
    ),
    "setNetActionOff": MessageLookupByLibrary.simpleMessage("turn the VPN off"),
    "setNetActionOn": MessageLookupByLibrary.simpleMessage("turn the VPN on"),
    "setNetAddCondition": MessageLookupByLibrary.simpleMessage("Condition"),
    "setNetAnd": MessageLookupByLibrary.simpleMessage("AND"),
    "setNetConditionTitle": MessageLookupByLibrary.simpleMessage("Condition"),
    "setNetDefaultSection": MessageLookupByLibrary.simpleMessage(
      "If nothing matches",
    ),
    "setNetIf": MessageLookupByLibrary.simpleMessage("If"),
    "setNetJoinAnd": MessageLookupByLibrary.simpleMessage("and"),
    "setNetJoinOr": MessageLookupByLibrary.simpleMessage("or"),
    "setNetKindProfile": MessageLookupByLibrary.simpleMessage("Active profile"),
    "setNetKindWifiNamed": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi by name",
    ),
    "setNetLeave": MessageLookupByLibrary.simpleMessage("Leave as is"),
    "setNetLocationNeeded": MessageLookupByLibrary.simpleMessage(
      "Location access is needed to see the Wi-Fi name",
    ),
    "setNetLocationOff": MessageLookupByLibrary.simpleMessage(
      "Turn on location to see the Wi-Fi name",
    ),
    "setNetManualProfile": MessageLookupByLibrary.simpleMessage(
      "The profile was picked by hand",
    ),
    "setNetManualTitle": MessageLookupByLibrary.simpleMessage(
      "Manual until the network changes",
    ),
    "setNetManualVpnOff": MessageLookupByLibrary.simpleMessage(
      "The VPN was turned off by hand",
    ),
    "setNetManualVpnOn": MessageLookupByLibrary.simpleMessage(
      "The VPN was turned on by hand",
    ),
    "setNetMatchContains": MessageLookupByLibrary.simpleMessage("Contains"),
    "setNetMatchExact": MessageLookupByLibrary.simpleMessage("Exact"),
    "setNetMatchHint": MessageLookupByLibrary.simpleMessage(
      "OR — any condition is enough, AND — all are needed.",
    ),
    "setNetMatchPrefix": MessageLookupByLibrary.simpleMessage("Starts with"),
    "setNetMoveEarlier": MessageLookupByLibrary.simpleMessage("Check earlier"),
    "setNetMoveLater": MessageLookupByLibrary.simpleMessage("Check later"),
    "setNetNegate": MessageLookupByLibrary.simpleMessage("Inverted"),
    "setNetNegateDesc": MessageLookupByLibrary.simpleMessage(
      "Matches when the condition is not met",
    ),
    "setNetNone": MessageLookupByLibrary.simpleMessage("No network"),
    "setNetNot": m47,
    "setNetNow": m48,
    "setNetNowDefault": m49,
    "setNetNowRule": m50,
    "setNetOr": MessageLookupByLibrary.simpleMessage("OR"),
    "setNetOrderHint": MessageLookupByLibrary.simpleMessage(
      "An exact network wins; when equal, top to bottom.",
    ),
    "setNetProblemNoConditions": MessageLookupByLibrary.simpleMessage(
      "Add at least one condition.",
    ),
    "setNetProblemNoop": MessageLookupByLibrary.simpleMessage(
      "The rule changes nothing: pick a VPN action or a profile.",
    ),
    "setNetProfile": MessageLookupByLibrary.simpleMessage("Profile"),
    "setNetProfileIs": m51,
    "setNetProfileKeep": MessageLookupByLibrary.simpleMessage("Do not switch"),
    "setNetResume": MessageLookupByLibrary.simpleMessage("Resume automation"),
    "setNetRuleEdit": m52,
    "setNetRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "Rule not recognised",
    ),
    "setNetRuleMatched": MessageLookupByLibrary.simpleMessage("matched"),
    "setNetRuleN": m53,
    "setNetRuleName": MessageLookupByLibrary.simpleMessage("Name"),
    "setNetRuleNameHint": MessageLookupByLibrary.simpleMessage("Optional"),
    "setNetRuleNew": MessageLookupByLibrary.simpleMessage("New rule"),
    "setNetRulesEmpty": MessageLookupByLibrary.simpleMessage("No rules yet"),
    "setNetRulesEmptyText": MessageLookupByLibrary.simpleMessage(
      "For example: turn the VPN off on home Wi-Fi and on in mobile data.",
    ),
    "setNetRulesManualSummary": MessageLookupByLibrary.simpleMessage(
      "On · manual until the network changes",
    ),
    "setNetRulesOnSummary": m54,
    "setNetRulesResetText": MessageLookupByLibrary.simpleMessage(
      "The rules stay. The master switch and «If nothing matches» go back to their defaults.",
    ),
    "setNetRulesWantLeave": MessageLookupByLibrary.simpleMessage(
      "VPN left as is",
    ),
    "setNetRulesWantOff": MessageLookupByLibrary.simpleMessage("VPN off"),
    "setNetRulesWantOn": MessageLookupByLibrary.simpleMessage("VPN on"),
    "setNetSsid": MessageLookupByLibrary.simpleMessage("Network name (SSID)"),
    "setNetThisNetwork": m55,
    "setNetTieAfter": m56,
    "setNetTieBefore": m57,
    "setNetTurnOff": MessageLookupByLibrary.simpleMessage("Turn off"),
    "setNetTurnOn": MessageLookupByLibrary.simpleMessage("Turn on"),
    "setNetVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "setNetVpnLeave": MessageLookupByLibrary.simpleMessage("VPN as is"),
    "setNetVpnOff": MessageLookupByLibrary.simpleMessage("VPN off"),
    "setNetVpnOn": MessageLookupByLibrary.simpleMessage("VPN on"),
    "setNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "setNetWifiNamed": m58,
    "setOff": MessageLookupByLibrary.simpleMessage("Off"),
    "setOn": MessageLookupByLibrary.simpleMessage("On"),
    "setPassphrase": MessageLookupByLibrary.simpleMessage("Password"),
    "setPassphraseBackupText": MessageLookupByLibrary.simpleMessage(
      "The WebDAV backup is encrypted. It cannot be restored without this password.",
    ),
    "setPassphraseBackupTitle": MessageLookupByLibrary.simpleMessage(
      "Backup password",
    ),
    "setPassphraseRepeat": MessageLookupByLibrary.simpleMessage(
      "Repeat the password",
    ),
    "setPassphraseRestoreTitle": MessageLookupByLibrary.simpleMessage(
      "Backup password",
    ),
    "setPassword": MessageLookupByLibrary.simpleMessage("Password"),
    "setPasswordAuto": MessageLookupByLibrary.simpleMessage("Set"),
    "setPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "Ask connections for a login and password",
    ),
    "setPasswordNone": MessageLookupByLibrary.simpleMessage("Not needed"),
    "setPasswordOffText": MessageLookupByLibrary.simpleMessage(
      "The core lets anyone onto the port without a password now.",
    ),
    "setPasswordPending": MessageLookupByLibrary.simpleMessage(
      "Appears after the first connection",
    ),
    "setPasswordProfile": MessageLookupByLibrary.simpleMessage(
      "From the profile",
    ),
    "setPasswordProfileText": MessageLookupByLibrary.simpleMessage(
      "The profile or its script sets its own logins for the port, and the core uses them instead of Flint\'s password.",
    ),
    "setPasswordText": m59,
    "setPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Port login and password",
    ),
    "setPasswordUnknown": MessageLookupByLibrary.simpleMessage(
      "After connecting",
    ),
    "setPasswordUnknownText": MessageLookupByLibrary.simpleMessage(
      "The port\'s login and password are known after the first connection: the profile, its script or Flint sets them.",
    ),
    "setPick": MessageLookupByLibrary.simpleMessage("Select"),
    "setPicked": m60,
    "setPirateIcon": MessageLookupByLibrary.simpleMessage("Pirate icon"),
    "setPirateIconDesc": MessageLookupByLibrary.simpleMessage(
      "Captain Flint on the home screen",
    ),
    "setPortZeroHint": MessageLookupByLibrary.simpleMessage(
      "0 turns the port off.",
    ),
    "setProfileAdd": MessageLookupByLibrary.simpleMessage("Add a profile"),
    "setProfileNone": MessageLookupByLibrary.simpleMessage(
      "No profile selected",
    ),
    "setProfileUpdated": m61,
    "setPureBlack": MessageLookupByLibrary.simpleMessage("Black background"),
    "setPureBlackDesc": MessageLookupByLibrary.simpleMessage(
      "For OLED screens",
    ),
    "setRedirPort": MessageLookupByLibrary.simpleMessage("Redir port"),
    "setRemove": MessageLookupByLibrary.simpleMessage("Remove"),
    "setReorder": MessageLookupByLibrary.simpleMessage("Drag to reorder"),
    "setRestoreAll": MessageLookupByLibrary.simpleMessage("Everything"),
    "setRestoreAllDesc": MessageLookupByLibrary.simpleMessage(
      "Profiles and rules; settings are replaced by the backup\'s",
    ),
    "setRestoreDone": MessageLookupByLibrary.simpleMessage("Data restored"),
    "setRestoreHint": MessageLookupByLibrary.simpleMessage(
      "Merge adds the backup\'s profiles, scripts and rules to the current ones. Replace deletes the current ones. When restoring «Everything», settings come from the backup either way.",
    ),
    "setRestoreMerge": MessageLookupByLibrary.simpleMessage("Merge"),
    "setRestoreProfiles": MessageLookupByLibrary.simpleMessage("Profiles only"),
    "setRestoreProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "Settings stay as they are",
    ),
    "setRestoreReplace": MessageLookupByLibrary.simpleMessage("Replace"),
    "setRestoreWhatTitle": MessageLookupByLibrary.simpleMessage(
      "What to restore",
    ),
    "setRouteAddress": MessageLookupByLibrary.simpleMessage("Route addresses"),
    "setRouteAddressAdd": MessageLookupByLibrary.simpleMessage("Add a subnet"),
    "setRouteAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Which addresses to send into the tunnel",
    ),
    "setRouteAddressField": MessageLookupByLibrary.simpleMessage(
      "Subnet (CIDR)",
    ),
    "setRouteAddressHint": MessageLookupByLibrary.simpleMessage(
      "An empty list sends all traffic into the tunnel.",
    ),
    "setRouteAddressOff": MessageLookupByLibrary.simpleMessage(
      "Not used while «Bypass private networks» is chosen",
    ),
    "setRouteBypassHint": MessageLookupByLibrary.simpleMessage(
      "Local networks (192.168.*, 10.* and others) go around the tunnel.",
    ),
    "setRouteBypassPrivate": MessageLookupByLibrary.simpleMessage(
      "Bypass private networks",
    ),
    "setRouteConfig": MessageLookupByLibrary.simpleMessage("From the profile"),
    "setRouteConfigHint": MessageLookupByLibrary.simpleMessage(
      "The addresses in the list below go into the tunnel; an empty list sends all traffic.",
    ),
    "setRuleContentInvalid": MessageLookupByLibrary.simpleMessage(
      "This value does not fit this kind of rule",
    ),
    "setRuleDeleted": MessageLookupByLibrary.simpleMessage("Rule deleted"),
    "setRules": MessageLookupByLibrary.simpleMessage("Rules"),
    "setRulesCount": m62,
    "setRulesDeleteConfirm": m63,
    "setRulesDeleted": m64,
    "setRulesNone": MessageLookupByLibrary.simpleMessage("No rules"),
    "setScriptDeleteConfirm": m65,
    "setScriptEmptyDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing came from the link",
    ),
    "setScriptMissingTargets": m66,
    "setScriptName": MessageLookupByLibrary.simpleMessage("Script name"),
    "setScriptNameTaken": MessageLookupByLibrary.simpleMessage(
      "A script with this name exists",
    ),
    "setScriptNoProxies": MessageLookupByLibrary.simpleMessage(
      "No servers are left in the config after the script",
    ),
    "setScriptNoUrl": MessageLookupByLibrary.simpleMessage(
      "The script has no link",
    ),
    "setScriptRefused": m67,
    "setScriptSync": MessageLookupByLibrary.simpleMessage(
      "Update from the link",
    ),
    "setScriptUpToDate": MessageLookupByLibrary.simpleMessage(
      "The script has not changed",
    ),
    "setScriptUpdated": MessageLookupByLibrary.simpleMessage("Script updated"),
    "setScripts": MessageLookupByLibrary.simpleMessage("Scripts"),
    "setScriptsAdd": MessageLookupByLibrary.simpleMessage("Add a script"),
    "setScriptsCount": m68,
    "setScriptsEmpty": MessageLookupByLibrary.simpleMessage("No scripts"),
    "setScriptsEmptyText": MessageLookupByLibrary.simpleMessage(
      "A script changes a profile on every load: it adds rules, groups or nodes. It comes from a file or a link and is turned on in the profile editor, under «Override».",
    ),
    "setScriptsHint": MessageLookupByLibrary.simpleMessage(
      "Turned on in the profile editor, under «Override».",
    ),
    "setScriptsNone": MessageLookupByLibrary.simpleMessage("No scripts"),
    "setScriptsResetText": MessageLookupByLibrary.simpleMessage(
      "All scripts are deleted.",
    ),
    "setSectionAccent": MessageLookupByLibrary.simpleMessage("Accent"),
    "setSectionApp": MessageLookupByLibrary.simpleMessage("App"),
    "setSectionAvailable": MessageLookupByLibrary.simpleMessage(
      "Available to download",
    ),
    "setSectionBehavior": MessageLookupByLibrary.simpleMessage("Behaviour"),
    "setSectionConnection": MessageLookupByLibrary.simpleMessage("Connection"),
    "setSectionConnections": MessageLookupByLibrary.simpleMessage(
      "Connections",
    ),
    "setSectionCoreTrouble": MessageLookupByLibrary.simpleMessage(
      "If the core does not start",
    ),
    "setSectionData": MessageLookupByLibrary.simpleMessage("Data"),
    "setSectionDevTools": MessageLookupByLibrary.simpleMessage("Checks"),
    "setSectionDnsMode": MessageLookupByLibrary.simpleMessage("Mode"),
    "setSectionFakeIp": MessageLookupByLibrary.simpleMessage("fake-ip"),
    "setSectionFindProcess": MessageLookupByLibrary.simpleMessage(
      "Find the app of a connection",
    ),
    "setSectionGeoAuto": MessageLookupByLibrary.simpleMessage(
      "Update automatically",
    ),
    "setSectionGeoBases": MessageLookupByLibrary.simpleMessage("Databases"),
    "setSectionHelp": MessageLookupByLibrary.simpleMessage("Help"),
    "setSectionInstalled": MessageLookupByLibrary.simpleMessage(
      "Installed on the phone",
    ),
    "setSectionLinks": MessageLookupByLibrary.simpleMessage("Links"),
    "setSectionLogLevel": MessageLookupByLibrary.simpleMessage(
      "How much to log",
    ),
    "setSectionLogSinks": MessageLookupByLibrary.simpleMessage("Where to log"),
    "setSectionMtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "setSectionNameservers": MessageLookupByLibrary.simpleMessage(
      "Name servers",
    ),
    "setSectionNetCore": MessageLookupByLibrary.simpleMessage(
      "Network and core",
    ),
    "setSectionPhone": MessageLookupByLibrary.simpleMessage("On the phone"),
    "setSectionPorts": MessageLookupByLibrary.simpleMessage("Ports"),
    "setSectionProtocols": MessageLookupByLibrary.simpleMessage("Protocols"),
    "setSectionRestore": MessageLookupByLibrary.simpleMessage("When restoring"),
    "setSectionRouting": MessageLookupByLibrary.simpleMessage("Routing"),
    "setSectionScreen": MessageLookupByLibrary.simpleMessage("Screen"),
    "setSectionServers": MessageLookupByLibrary.simpleMessage("Servers"),
    "setSectionSnifferPolicy": MessageLookupByLibrary.simpleMessage(
      "If the profile sets its own",
    ),
    "setSectionSnifferSkips": MessageLookupByLibrary.simpleMessage(
      "Exceptions",
    ),
    "setSectionStack": MessageLookupByLibrary.simpleMessage("Stack"),
    "setSectionSystemProxy": MessageLookupByLibrary.simpleMessage(
      "System proxy",
    ),
    "setSectionTheme": MessageLookupByLibrary.simpleMessage("Theme"),
    "setSectionUpdates": MessageLookupByLibrary.simpleMessage("Updates"),
    "setSectionUserAgent": MessageLookupByLibrary.simpleMessage(
      "Subscription User-Agent",
    ),
    "setSectionView": MessageLookupByLibrary.simpleMessage("Look"),
    "setSectionWebdav": MessageLookupByLibrary.simpleMessage("WebDAV"),
    "setSelectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "setShow": MessageLookupByLibrary.simpleMessage("Show"),
    "setSniffer": MessageLookupByLibrary.simpleMessage("Site detection"),
    "setSnifferDnsMapping": MessageLookupByLibrary.simpleMessage(
      "DNS matching",
    ),
    "setSnifferDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Take domains from DNS answers",
    ),
    "setSnifferEnable": MessageLookupByLibrary.simpleMessage(
      "Detect the site from the traffic",
    ),
    "setSnifferEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Domain rules work even when an app connects by IP: Chrome\'s own DNS, QUIC, HTTP/3",
    ),
    "setSnifferFromFlint": m69,
    "setSnifferFromProfile": m70,
    "setSnifferKeep": MessageLookupByLibrary.simpleMessage(
      "Keep the profile\'s",
    ),
    "setSnifferMore": MessageLookupByLibrary.simpleMessage("Fine-tuning"),
    "setSnifferMoreDnsMapping": MessageLookupByLibrary.simpleMessage(
      "DNS matching",
    ),
    "setSnifferMoreNoSkips": MessageLookupByLibrary.simpleMessage(
      "no exceptions",
    ),
    "setSnifferMoreOverride": MessageLookupByLibrary.simpleMessage(
      "substitute the address",
    ),
    "setSnifferMorePureIp": MessageLookupByLibrary.simpleMessage("bare IP"),
    "setSnifferMoreSkips": m71,
    "setSnifferNone": m72,
    "setSnifferOverProfile": m73,
    "setSnifferOverrideDest": MessageLookupByLibrary.simpleMessage(
      "rewrite the address",
    ),
    "setSnifferOverrideDestDesc": MessageLookupByLibrary.simpleMessage(
      "The connection goes to the detected domain instead of the IP",
    ),
    "setSnifferOverrideDestTitle": MessageLookupByLibrary.simpleMessage(
      "Substitute the address",
    ),
    "setSnifferPolicyHint": MessageLookupByLibrary.simpleMessage(
      "Flint leaves the YAML settings alone until you choose to replace them.",
    ),
    "setSnifferPorts": m74,
    "setSnifferPortsEdit": m75,
    "setSnifferPortsError": MessageLookupByLibrary.simpleMessage(
      "Use ports from 1 to 65535 or ranges like 8080-8880",
    ),
    "setSnifferPortsField": MessageLookupByLibrary.simpleMessage(
      "Ports and ranges",
    ),
    "setSnifferPortsHelp": MessageLookupByLibrary.simpleMessage(
      "Comma-separated, for example 80, 8080-8880",
    ),
    "setSnifferPortsTitle": m76,
    "setSnifferProfileOff": m77,
    "setSnifferPureIp": MessageLookupByLibrary.simpleMessage(
      "Detect on bare IP",
    ),
    "setSnifferPureIpDesc": MessageLookupByLibrary.simpleMessage(
      "Even when the app made no DNS query",
    ),
    "setSnifferReplace": MessageLookupByLibrary.simpleMessage(
      "Replace with this",
    ),
    "setSnifferResetText": MessageLookupByLibrary.simpleMessage(
      "Site detection goes back to its defaults: on, and the profile keeps its own.",
    ),
    "setSnifferScriptNote": MessageLookupByLibrary.simpleMessage(
      "The profile\'s override script may change this.",
    ),
    "setSnifferSkipDomain": MessageLookupByLibrary.simpleMessage(
      "Domains to skip",
    ),
    "setSnifferSkipDomainAdd": MessageLookupByLibrary.simpleMessage(
      "Add a domain",
    ),
    "setSnifferSkipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "The address is not swapped for these domains",
    ),
    "setSnifferSkipDst": MessageLookupByLibrary.simpleMessage(
      "Addresses to skip",
    ),
    "setSnifferSkipDstAdd": MessageLookupByLibrary.simpleMessage(
      "Add a subnet",
    ),
    "setSnifferSkipDstDesc": MessageLookupByLibrary.simpleMessage(
      "IPs and subnets site detection does not touch",
    ),
    "setSocksPort": MessageLookupByLibrary.simpleMessage("SOCKS port"),
    "setSourceCode": MessageLookupByLibrary.simpleMessage("Source code"),
    "setStackGvisor": MessageLookupByLibrary.simpleMessage(
      "gvisor — its own network stack: more compatible, but slower.",
    ),
    "setStackMixed": MessageLookupByLibrary.simpleMessage(
      "mixed — TCP through system, UDP through gvisor.",
    ),
    "setStackSystem": MessageLookupByLibrary.simpleMessage(
      "system — the system\'s stack: faster, but fails on some firmware.",
    ),
    "setSystemProxy": MessageLookupByLibrary.simpleMessage("System proxy"),
    "setSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Tell apps the port address; works together with the VPN",
    ),
    "setTcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP concurrency"),
    "setTcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Use the fastest server address",
    ),
    "setTestUrl": MessageLookupByLibrary.simpleMessage("Latency test address"),
    "setTextScale": MessageLookupByLibrary.simpleMessage("Custom text size"),
    "setTextScaleSystem": MessageLookupByLibrary.simpleMessage(
      "Now as in the system",
    ),
    "setTextScaleValue": m78,
    "setThemeDark": MessageLookupByLibrary.simpleMessage("Dark"),
    "setThemeLight": MessageLookupByLibrary.simpleMessage("Light"),
    "setThemeSystem": MessageLookupByLibrary.simpleMessage("System"),
    "setTile": MessageLookupByLibrary.simpleMessage("Quick Settings tile"),
    "setTileResetText": MessageLookupByLibrary.simpleMessage(
      "The shade will collapse after a tap on the tile again.",
    ),
    "setTitle": MessageLookupByLibrary.simpleMessage("Settings"),
    "setTproxyPort": MessageLookupByLibrary.simpleMessage("TProxy port"),
    "setTransfer": MessageLookupByLibrary.simpleMessage(
      "Move over from another Flint build",
    ),
    "setTransferAction": MessageLookupByLibrary.simpleMessage("Move over"),
    "setTransferDesc": m79,
    "setTunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "setTunnelResetText": MessageLookupByLibrary.simpleMessage(
      "IPv6, DNS hijacking, VPN bypass, stack, MTU and routing go back to their defaults.",
    ),
    "setTunnelSummary": m80,
    "setUaCustomHint": m81,
    "setUaCustomTitle": MessageLookupByLibrary.simpleMessage(
      "Custom User-Agent",
    ),
    "setUaEdit": MessageLookupByLibrary.simpleMessage(
      "Edit the custom User-Agent",
    ),
    "setUaHint": m82,
    "setUaStandard": MessageLookupByLibrary.simpleMessage("Default"),
    "setUpdatesNeverChecked": MessageLookupByLibrary.simpleMessage(
      "Not checked yet",
    ),
    "setWebdavAddress": MessageLookupByLibrary.simpleMessage("Address"),
    "setWebdavAddressHelp": MessageLookupByLibrary.simpleMessage(
      "For example, https://dav.example.com/remote.php/dav",
    ),
    "setWebdavBackup": MessageLookupByLibrary.simpleMessage(
      "Back up to WebDAV",
    ),
    "setWebdavBind": MessageLookupByLibrary.simpleMessage("Link"),
    "setWebdavChecking": MessageLookupByLibrary.simpleMessage(
      "Checking the connection…",
    ),
    "setWebdavEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "setWebdavFile": MessageLookupByLibrary.simpleMessage("File name"),
    "setWebdavHint": MessageLookupByLibrary.simpleMessage(
      "The backup is kept on your WebDAV server: address, login, password",
    ),
    "setWebdavLastBackup": m83,
    "setWebdavNotBound": MessageLookupByLibrary.simpleMessage("Not linked"),
    "setWebdavOffline": MessageLookupByLibrary.simpleMessage("No connection"),
    "setWebdavOnline": MessageLookupByLibrary.simpleMessage("Connected"),
    "setWebdavPassword": MessageLookupByLibrary.simpleMessage("Password"),
    "setWebdavRestore": MessageLookupByLibrary.simpleMessage(
      "Restore from WebDAV",
    ),
    "setWebdavTitle": MessageLookupByLibrary.simpleMessage("WebDAV server"),
    "setWebdavUnbind": MessageLookupByLibrary.simpleMessage("Unlink"),
    "setWebdavUnbindConfirm": MessageLookupByLibrary.simpleMessage(
      "Unlink WebDAV?",
    ),
    "setWebdavUnbindText": MessageLookupByLibrary.simpleMessage(
      "The backups on the server stay.",
    ),
    "setWebdavUser": MessageLookupByLibrary.simpleMessage("Login"),
    "setWorkMode": MessageLookupByLibrary.simpleMessage("Work mode"),
    "setWorkModePort": MessageLookupByLibrary.simpleMessage("Port only"),
    "setWorkModePortHint": m84,
    "setWorkModePortShort": MessageLookupByLibrary.simpleMessage("Port only"),
    "setWorkModeResetText": MessageLookupByLibrary.simpleMessage(
      "The mode, ports, LAN access and system proxy go back to their defaults.",
    ),
    "setWorkModeVpn": MessageLookupByLibrary.simpleMessage("VPN — whole phone"),
    "setWorkModeVpnHint": m85,
    "setWorkModeVpnShort": MessageLookupByLibrary.simpleMessage("VPN"),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "shrink": MessageLookupByLibrary.simpleMessage("Shrink"),
    "size": MessageLookupByLibrary.simpleMessage("Size"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks Port"),
    "sort": MessageLookupByLibrary.simpleMessage("Sort"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Source IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Special proxy"),
    "specialRules": MessageLookupByLibrary.simpleMessage("special rules"),
    "speed": MessageLookupByLibrary.simpleMessage("Speed"),
    "stackMode": MessageLookupByLibrary.simpleMessage("Stack mode"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "Standard mode, override basic configuration, provide simple rule addition capability",
    ),
    "startVpn": MessageLookupByLibrary.simpleMessage("Starting VPN..."),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Stopping VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "subDaysLeft": m86,
    "subExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "subHoursLeft": m87,
    "subRemaining": m88,
    "submit": MessageLookupByLibrary.simpleMessage("Submit"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("System proxy"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Attach HTTP proxy to VpnService",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Tab"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabServers": MessageLookupByLibrary.simpleMessage("Servers"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP concurrent"),
    "testUrl": MessageLookupByLibrary.simpleMessage("Test url"),
    "textScale": MessageLookupByLibrary.simpleMessage("Text Scaling"),
    "theme": MessageLookupByLibrary.simpleMessage("Theme"),
    "themeMode": MessageLookupByLibrary.simpleMessage("Theme mode"),
    "tight": MessageLookupByLibrary.simpleMessage("Tight"),
    "tip": MessageLookupByLibrary.simpleMessage("tip"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("TonalSpot"),
    "tools": MessageLookupByLibrary.simpleMessage("Tools"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy Port"),
    "traffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Traffic usage"),
    "transferConfirm": m89,
    "transferFrom": m90,
    "transferSuccess": MessageLookupByLibrary.simpleMessage("Data transferred"),
    "undo": MessageLookupByLibrary.simpleMessage("undo"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Unknown network error",
    ),
    "unnamed": MessageLookupByLibrary.simpleMessage("Unnamed"),
    "upToDate": MessageLookupByLibrary.simpleMessage("Up to date"),
    "updateAvailable": m91,
    "updateCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Could not check for updates",
    ),
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "Downloading update…",
    ),
    "updateInstall": MessageLookupByLibrary.simpleMessage("Install"),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "Could not install update",
    ),
    "updateInstalling": MessageLookupByLibrary.simpleMessage(
      "Installing update…",
    ),
    "updateLater": MessageLookupByLibrary.simpleMessage("Later"),
    "updateOpenSettings": MessageLookupByLibrary.simpleMessage("Open settings"),
    "updatePermissionBody": MessageLookupByLibrary.simpleMessage(
      "Android requires permission to install updates from Flint. Allow it in Settings, then return here.",
    ),
    "updatePermissionTitle": MessageLookupByLibrary.simpleMessage(
      "Allow app installs",
    ),
    "updateReleaseBuildsOnly": MessageLookupByLibrary.simpleMessage(
      "Updates are delivered to release builds",
    ),
    "updateTapToInstall": MessageLookupByLibrary.simpleMessage(
      "Tap to view and install",
    ),
    "updateToVersion": m92,
    "updates": MessageLookupByLibrary.simpleMessage("Updates"),
    "upload": MessageLookupByLibrary.simpleMessage("Upload"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage(
      "Obtain profile through URL",
    ),
    "urlTip": m93,
    "useHosts": MessageLookupByLibrary.simpleMessage("Use hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("Use system hosts"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "userAgentCustom": MessageLookupByLibrary.simpleMessage("Custom"),
    "userAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "Printable ASCII only, on one line",
    ),
    "value": MessageLookupByLibrary.simpleMessage("Value"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Vibrant"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Auto routes all system traffic through VpnService",
    ),
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "Reconnecting to apply the change. Active connections briefly drop.",
    ),
    "yearsAgo": m94,
    "zh_CN": MessageLookupByLibrary.simpleMessage("Simplified Chinese"),
  };
}
