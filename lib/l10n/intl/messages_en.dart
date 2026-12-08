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

  static String m5(count) =>
      "${Intl.plural(count, one: '1 active', other: '${count} active')}";

  static String m6(rule, profile) =>
      "Adds the rule «${rule}» to ${profile} and applies it at once. You can undo it.";

  static String m7(rule, profile) =>
      "Adds the rule «${rule}» to the Override of ${profile}, so it survives subscription updates, and applies it at once. You can undo it.";

  static String m8(rule, profile) =>
      "Adds the rule «${rule}» to the file of ${profile} and applies it at once. Its override script builds the config, so the rule lasts until the next subscription update. You can undo it.";

  static String m9(rcode) => "no address (${rcode})";

  static String m10(hours, minutes) => "${hours} h ${minutes} min";

  static String m11(minutes, seconds) => "${minutes} min ${seconds} s";

  static String m12(seconds) => "${seconds} s";

  static String m13(count) => "${count} in history";

  static String m14(level) => "Level: ${level}";

  static String m15(memory, ip) => "Memory ${memory} · Local IP ${ip}";

  static String m16(rule) => "Rule added: ${rule}";

  static String m17(rule) =>
      "Rule added until the next subscription update: ${rule}";

  static String m18(error) => "The core did not accept the rule: ${error}";

  static String m19(address) => "Rule for ${address}";

  static String m20(rule) =>
      "Rule saved, but «${rule}» comes first and may catch this address.";

  static String m21(rule) =>
      "It would not take effect: «${rule}» comes first. Change or remove that rule in the profile or in Override.";

  static String m22(order) => "Sort: ${order}";

  static String m23(date) => "started ${date}";

  static String m24(time) => "started today at ${time}";

  static String m25(error) => "Could not undo: ${error}";

  static String m26(label) => "${label} cannot be empty";

  static String m27(label) => "Current ${label} already exists";

  static String m28(upstream) =>
      "Based on ${upstream} (GPL-3.0), modified since 2026 · No warranty";

  static String m29(name) => "Open group ${name}";

  static String m30(count) => "${count} d ago";

  static String m31(count) => "${count} h ago";

  static String m32(count) => "${count} min ago";

  static String m33(name) => "Server ${name} didn\'t answer.";

  static String m34(version) => "Running core ${version} (downloaded).";

  static String m35(next) =>
      "This is the active profile. ${next} becomes active.";

  static String m36(name) => "Delete ${name}?";

  static String m37(name) =>
      "The tunnel came up, but ${name} didn\'t answer. The profile is saved; you can retry later.";

  static String m38(name) =>
      "The proxy port is working, but ${name} didn\'t answer. The profile is saved; you can retry later.";

  static String m39(name) => "First connection to ${name}";

  static String m40(name) => "Group ${name}";

  static String m41(count) =>
      "${Intl.plural(count, one: '${count} group', other: '${count} groups')}";

  static String m42(name) => "Wi‑Fi ${name}";

  static String m43(count) =>
      "${Intl.plural(count, one: '${count} node', other: '${count} nodes')}";

  static String m44(port) => "Port ${port} is working";

  static String m45(name) => "Actions for ${name}";

  static String m46(reason, kept) =>
      "The core didn\'t accept the profile: ${reason} · ${kept} stays";

  static String m47(used, total) => "${used} of ${total}";

  static String m48(date) => "until ${date}";

  static String m49(time) => "Tunnel on · ${time}";

  static String m50(reason) => "Not updated: ${reason}";

  static String m51(when) => "updated ${when}";

  static String m52(when) => "Updated ${when}";

  static String m53(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m54(ip) =>
      "Checking will send ${ip} to each service below over HTTPS, so it can look up its ownership, risk and network type.";

  static String m55(version) => "Selected ${version} failed to load";

  static String m56(version) => "Selected ${version} did not attach";

  static String m57(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m58(count) =>
      "${Intl.plural(count, one: '1 month ago', other: '${count} months ago')}";

  static String m59(ssid) => "Wi-Fi «${ssid}»";

  static String m60(label) => "No ${label} yet";

  static String m61(label) => "${label} must be a number";

  static String m62(name) => "now via ${name}";

  static String m63(name) => "Pinned ${name}";

  static String m64(label) => "${label} must be between 1024 and 49151";

  static String m65(count) => "${count} groups";

  static String m66(count) => "${count} nodes";

  static String m67(count) => "${count} rules";

  static String m68(source) => "via ${source}";

  static String m69(count) => "${count} lists";

  static String m70(count) => "${count} scenarios";

  static String m71(count) => "${count} rules";

  static String m72(count) => "${count} servers";

  static String m73(count) => "${count} items have been selected";

  static String m74(code) => "Server responded with HTTP ${code}";

  static String m75(mode) => "Routing mode: ${mode}";

  static String m76(count) =>
      "${Intl.plural(count, one: '1 node', other: '${count} nodes')}";

  static String m77(name) => "Pin ${name}";

  static String m78(pin) => "pinned ${pin}";

  static String m79(pin, now) => "pinned ${pin} · going via ${now}";

  static String m80(name) => "${name} updated";

  static String m81(name) => "${name} loaded from file";

  static String m82(count, n) =>
      "${Intl.plural(count, one: '1 node', other: '${n} nodes')}";

  static String m83(used, total, left) => "${used} of ${total} · ${left} left";

  static String m84(count, n) =>
      "${Intl.plural(count, one: '1 rule', other: '${n} rules')}";

  static String m85(ago) => "updated ${ago}";

  static String m86(held, total) =>
      "The core took ${held} of ${total} rules, so the file was not loaded and the previous one is back";

  static String m87(count) =>
      "${Intl.plural(count, one: 'in 1 group', other: 'in ${count} groups')}";

  static String m88(order) => "Sort: ${order}";

  static String m89(name) => "Unpin ${name}";

  static String m90(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m91(count) =>
      "${Intl.plural(count, one: '1 hour left', other: '${count} hours left')}";

  static String m92(value) => "${value} left";

  static String m93(app) =>
      "Replace all data here with the data from ${app}? Android permissions are granted per app and will be asked again.";

  static String m94(app) => "Transfer from ${app}";

  static String m95(version) => "Flint ${version} available";

  static String m96(version) => "Update to ${version}";

  static String m97(label) => "${label} must be a url";

  static String m98(count) =>
      "${Intl.plural(count, one: '1 year ago', other: '${count} years ago')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "account": MessageLookupByLibrary.simpleMessage("Account"),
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
    "addressHelp": MessageLookupByLibrary.simpleMessage(
      "WebDAV server address",
    ),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid WebDAV address",
    ),
    "advanced": MessageLookupByLibrary.simpleMessage("Advanced"),
    "agree": MessageLookupByLibrary.simpleMessage("Agree"),
    "allApplications": MessageLookupByLibrary.simpleMessage("All applications"),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Allow applications to bypass VPN",
    ),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Some apps can bypass VPN when turned on",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("AllowLan"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Allow access proxy through the LAN",
    ),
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
    "appendSystemDnsTip": MessageLookupByLibrary.simpleMessage(
      "Forcefully append system DNS to the configuration",
    ),
    "application": MessageLookupByLibrary.simpleMessage("Application"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "Modify application related settings",
    ),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoCheckUpdates": MessageLookupByLibrary.simpleMessage(
      "Check automatically",
    ),
    "autoCheckUpdatesDesc": MessageLookupByLibrary.simpleMessage(
      "Check GitHub releases once a day",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Drop connections on node switch",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "When the proxy node changes, active connections are closed so new ones use the new node",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Connect on app open"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Tunnel comes up immediately when the app is launched",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Auto update"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Auto update interval (minutes)",
    ),
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "To switch automatically while the app is in the background, allow location access all the time.",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Backup"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage(
      "Backup and Restore",
    ),
    "backupAndRestoreDesc": MessageLookupByLibrary.simpleMessage(
      "Sync data via WebDAV or files",
    ),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "The backup comes from a newer version of the app; update this one first",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("Backup success"),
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
    "clearData": MessageLookupByLibrary.simpleMessage("Clear Data"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("Color schemes"),
    "comingSoon": MessageLookupByLibrary.simpleMessage("Coming soon"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to clear all data?",
    ),
    "confirmDeleteWebDAV": MessageLookupByLibrary.simpleMessage(
      "Delete WebDAV configuration?",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to force crash the core?",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Connected"),
    "connecting": MessageLookupByLibrary.simpleMessage("Connecting..."),
    "connection": MessageLookupByLibrary.simpleMessage("Connection"),
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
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
    "coreDesc": MessageLookupByLibrary.simpleMessage(
      "Ports, IPv6, hosts, find-process, geodata loader, test URL",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Core status"),
    "crashReporting": MessageLookupByLibrary.simpleMessage("Crash reporting"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Crash test"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "cut": MessageLookupByLibrary.simpleMessage("Cut"),
    "dark": MessageLookupByLibrary.simpleMessage("Dark"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Dashboard"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Default nameserver",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "For resolving DNS server",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("Default"),
    "delay": MessageLookupByLibrary.simpleMessage("Delay"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Android mihomo proxy client. Open source, no ads, no telemetry.",
    ),
    "detailsSection": MessageLookupByLibrary.simpleMessage("Details"),
    "detectionRejected": MessageLookupByLibrary.simpleMessage("REJECT"),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("timeout"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Relying on third-party api is for reference only",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Developer mode"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "Adds a Developer screen with diagnostic actions.",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Developer mode is enabled.",
    ),
    "diagActiveCount": m5,
    "diagAddRuleHint": m6,
    "diagAddRuleHintOverride": m7,
    "diagAddRuleHintUntilUpdate": m8,
    "diagAllLevels": MessageLookupByLibrary.simpleMessage("all levels"),
    "diagApp": MessageLookupByLibrary.simpleMessage("App"),
    "diagAppRoute": MessageLookupByLibrary.simpleMessage("App route"),
    "diagAppUnknown": MessageLookupByLibrary.simpleMessage("unknown"),
    "diagAppUnknownAlways": MessageLookupByLibrary.simpleMessage(
      "App unknown: the core found no process",
    ),
    "diagAppUnknownOff": MessageLookupByLibrary.simpleMessage(
      "App unknown: process lookup is off",
    ),
    "diagAppUnknownStrict": MessageLookupByLibrary.simpleMessage(
      "App unknown: process lookup is on only when rules need it",
    ),
    "diagApplyFailed": MessageLookupByLibrary.simpleMessage(
      "The core did not apply the profile with this rule; the profile is back as it was. Open connections may have dropped.",
    ),
    "diagAutoScroll": MessageLookupByLibrary.simpleMessage("Auto-scroll"),
    "diagBatteryText": MessageLookupByLibrary.simpleMessage(
      "The system bills tunnelled traffic to the app it came from, and Flint releases its wake lock as soon as the screen goes off. The numbers here come from the system\'s own counters.",
    ),
    "diagBatteryTitle": MessageLookupByLibrary.simpleMessage(
      "Why the VPN barely shows in battery use",
    ),
    "diagBlocked": MessageLookupByLibrary.simpleMessage("blocked (REJECT)"),
    "diagChain": MessageLookupByLibrary.simpleMessage("Chain"),
    "diagCheckRun": MessageLookupByLibrary.simpleMessage("Check"),
    "diagCheckTitle": MessageLookupByLibrary.simpleMessage("Check"),
    "diagChecking": MessageLookupByLibrary.simpleMessage("checking…"),
    "diagCloseAll": MessageLookupByLibrary.simpleMessage("Close all"),
    "diagCloseConnection": MessageLookupByLibrary.simpleMessage(
      "Close connection",
    ),
    "diagConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "Connection closed",
    ),
    "diagDnsClear": MessageLookupByLibrary.simpleMessage("Clear the DNS log"),
    "diagDnsEmptyText": MessageLookupByLibrary.simpleMessage(
      "Queries show up once the core resolves names.",
    ),
    "diagDnsEmptyTitle": MessageLookupByLibrary.simpleMessage("No DNS queries"),
    "diagDnsFail": MessageLookupByLibrary.simpleMessage("no response"),
    "diagDnsMode": MessageLookupByLibrary.simpleMessage("DNS mode"),
    "diagDnsNoAddress": m9,
    "diagDnsOk": MessageLookupByLibrary.simpleMessage("responds"),
    "diagDnsTitle": MessageLookupByLibrary.simpleMessage("DNS"),
    "diagDurationHours": m10,
    "diagDurationMinutes": m11,
    "diagDurationSeconds": m12,
    "diagExportDebugLog": MessageLookupByLibrary.simpleMessage(
      "Export debug.log",
    ),
    "diagExportMissing": MessageLookupByLibrary.simpleMessage(
      "There is no debug.log: writing to a file is off in Logging.",
    ),
    "diagExportShown": MessageLookupByLibrary.simpleMessage(
      "Export the lines shown",
    ),
    "diagExternalIp": MessageLookupByLibrary.simpleMessage("External IP"),
    "diagFakeIp": MessageLookupByLibrary.simpleMessage("fake-ip"),
    "diagFakeIpHint": MessageLookupByLibrary.simpleMessage(
      "198.18.x.x are stand-in addresses of fake-ip mode; the server learns the real address.",
    ),
    "diagFilterApp": MessageLookupByLibrary.simpleMessage("Filter: app"),
    "diagHistory": MessageLookupByLibrary.simpleMessage("History"),
    "diagHistoryCount": m13,
    "diagHistoryEmptyText": MessageLookupByLibrary.simpleMessage(
      "Connections the core handles while it runs show up here.",
    ),
    "diagHistoryEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "History is empty",
    ),
    "diagInternet": MessageLookupByLibrary.simpleMessage(
      "Internet through VPN",
    ),
    "diagInternetDirect": MessageLookupByLibrary.simpleMessage(
      "Internet without proxy",
    ),
    "diagInternetUnknown": MessageLookupByLibrary.simpleMessage(
      "Internet, route unknown",
    ),
    "diagIpQuality": MessageLookupByLibrary.simpleMessage("IP quality"),
    "diagIpQualityOpen": MessageLookupByLibrary.simpleMessage("open"),
    "diagJustNow": MessageLookupByLibrary.simpleMessage("just now"),
    "diagLogLevel": m14,
    "diagLogsEmpty": MessageLookupByLibrary.simpleMessage("No log lines yet"),
    "diagLogsEnable": MessageLookupByLibrary.simpleMessage("Turn on"),
    "diagLogsOffText": MessageLookupByLibrary.simpleMessage(
      "Turn it on to see what the core is doing. The level of detail and writing to a file are in Logging.",
    ),
    "diagLogsOffTitle": MessageLookupByLibrary.simpleMessage("Logging is off"),
    "diagMemoryAndIp": m15,
    "diagModeDirect": MessageLookupByLibrary.simpleMessage(
      "In «No proxy» mode the profile\'s rules do not apply. Add a rule for this address in «By rules» mode.",
    ),
    "diagModeGlobal": MessageLookupByLibrary.simpleMessage(
      "In «All through proxy» mode the profile\'s rules do not apply. Add a rule for this address in «By rules» mode.",
    ),
    "diagNoActiveOffText": MessageLookupByLibrary.simpleMessage(
      "VPN is off. Closed connections are kept in History.",
    ),
    "diagNoActiveOnText": MessageLookupByLibrary.simpleMessage(
      "Closed connections are kept in History.",
    ),
    "diagNoActiveTitle": MessageLookupByLibrary.simpleMessage(
      "No active connections",
    ),
    "diagNoAnswer": MessageLookupByLibrary.simpleMessage("no answer"),
    "diagNoProfile": MessageLookupByLibrary.simpleMessage(
      "No active profile to add a rule to.",
    ),
    "diagNotChecked": MessageLookupByLibrary.simpleMessage("not checked yet"),
    "diagNothingFound": MessageLookupByLibrary.simpleMessage("Nothing found"),
    "diagOpenHistory": MessageLookupByLibrary.simpleMessage("Open history"),
    "diagProfileChanged": MessageLookupByLibrary.simpleMessage(
      "The profile changed while the rule was being checked; nothing was saved. Try again.",
    ),
    "diagResourcesSub": MessageLookupByLibrary.simpleMessage(
      "CPU, wake lock, traffic",
    ),
    "diagRestartConfirm": MessageLookupByLibrary.simpleMessage("Restart"),
    "diagRestartCore": MessageLookupByLibrary.simpleMessage("Restart core"),
    "diagRestartCoreSub": MessageLookupByLibrary.simpleMessage(
      "Connections drop, Flint connects again",
    ),
    "diagRestartText": MessageLookupByLibrary.simpleMessage(
      "Connections drop, Flint connects again.",
    ),
    "diagRestartTitle": MessageLookupByLibrary.simpleMessage(
      "Restart the core?",
    ),
    "diagRoute": MessageLookupByLibrary.simpleMessage("Goes"),
    "diagRule": MessageLookupByLibrary.simpleMessage("Rule"),
    "diagRuleAdded": m16,
    "diagRuleAddedUntilUpdate": m17,
    "diagRuleFailed": m18,
    "diagRuleFor": m19,
    "diagRuleMaybe": m20,
    "diagRuleMissing": MessageLookupByLibrary.simpleMessage(
      "The rule did not reach the core\'s config: the profile\'s override script leaves it out.",
    ),
    "diagRuleShadowed": m21,
    "diagSearchConnections": MessageLookupByLibrary.simpleMessage(
      "Address or app",
    ),
    "diagSearchDns": MessageLookupByLibrary.simpleMessage("Domain"),
    "diagSearchLogs": MessageLookupByLibrary.simpleMessage("Text in the log"),
    "diagServerAddress": MessageLookupByLibrary.simpleMessage(
      "This is the address of a VPN server: such a rule would cut the connection.",
    ),
    "diagSortSpeed": MessageLookupByLibrary.simpleMessage("By speed"),
    "diagSortTime": MessageLookupByLibrary.simpleMessage("By time"),
    "diagSortTooltip": m22,
    "diagSortTraffic": MessageLookupByLibrary.simpleMessage("By traffic"),
    "diagStartedOn": m23,
    "diagStartedToday": m24,
    "diagThisAddress": MessageLookupByLibrary.simpleMessage("This address"),
    "diagToNewest": MessageLookupByLibrary.simpleMessage("To new entries"),
    "diagTraffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "diagUndoFailed": m25,
    "diagVpnOff": MessageLookupByLibrary.simpleMessage("VPN is off"),
    "diagnostics": MessageLookupByLibrary.simpleMessage("Diagnostics"),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Disclaimer"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Flint is free and open-source software licensed under GNU GPL-3.0 and is provided as-is without any warranty. You are responsible for complying with applicable laws.",
    ),
    "disconnected": MessageLookupByLibrary.simpleMessage("Disconnected"),
    "dnsBehaviorSection": MessageLookupByLibrary.simpleMessage("Behavior"),
    "dnsCoreSection": MessageLookupByLibrary.simpleMessage("Core"),
    "dnsDesc": MessageLookupByLibrary.simpleMessage(
      "Update DNS related settings",
    ),
    "dnsFakeIpSection": MessageLookupByLibrary.simpleMessage("Fake-IP"),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS hijacking"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS mode"),
    "dnsOverrideKeys": MessageLookupByLibrary.simpleMessage("Keys to override"),
    "dnsOverrideKeysAll": MessageLookupByLibrary.simpleMessage(
      "All: the app\'s DNS block replaces the profile\'s",
    ),
    "dnsOverrideKeysNone": MessageLookupByLibrary.simpleMessage(
      "None yet: the profile\'s DNS stays as is",
    ),
    "dnsOverrideKeysTip": MessageLookupByLibrary.simpleMessage(
      "Only checked keys replace the profile\'s values. Editing a setting checks its key.",
    ),
    "dnsServersSection": MessageLookupByLibrary.simpleMessage("Servers"),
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
    "emptyTip": m26,
    "en": MessageLookupByLibrary.simpleMessage("English"),
    "engine": MessageLookupByLibrary.simpleMessage("Engine"),
    "existsTip": m27,
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Export file"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export Success"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Expressive"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("External fetch"),
    "externalLink": MessageLookupByLibrary.simpleMessage("External link"),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fakeip filter"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fakeip range"),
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
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "Used only when the profile YAML omits find-process-mode. Looking up the app of every connection costs battery.",
    ),
    "findProcessModeOff": MessageLookupByLibrary.simpleMessage("Off"),
    "findProcessModeStrict": MessageLookupByLibrary.simpleMessage(
      "Only when rules need it",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to force restart the core?",
    ),
    "forkOf": m28,
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("FruitSalad"),
    "generalSettings": MessageLookupByLibrary.simpleMessage("General settings"),
    "geoAutoUpdate": MessageLookupByLibrary.simpleMessage("Auto-update"),
    "geoDatabases": MessageLookupByLibrary.simpleMessage("Geo databases"),
    "geoDatabasesDesc": MessageLookupByLibrary.simpleMessage(
      "GeoIP, GeoSite, MMDB, ASN updaters",
    ),
    "geoUpdateDaily": MessageLookupByLibrary.simpleMessage("Daily"),
    "geoUpdateEvery3Days": MessageLookupByLibrary.simpleMessage("Every 3 days"),
    "geoUpdateOff": MessageLookupByLibrary.simpleMessage("Off"),
    "geoUpdateWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Geo Low Memory Mode",
    ),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Enabling will use the Geo low memory loader",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "go": MessageLookupByLibrary.simpleMessage("Go"),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Go to configure script",
    ),
    "groupNow": MessageLookupByLibrary.simpleMessage("now"),
    "groupOpen": m29,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Do you want to cache the changes?",
    ),
    "hideFromRecents": MessageLookupByLibrary.simpleMessage(
      "Hide from recents",
    ),
    "hideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "App icon does not appear in the recent apps list while the app is in background",
    ),
    "homeActive": MessageLookupByLibrary.simpleMessage("Active"),
    "homeAdd": MessageLookupByLibrary.simpleMessage("Add"),
    "homeAddByLink": MessageLookupByLibrary.simpleMessage("Add by link"),
    "homeAddProfile": MessageLookupByLibrary.simpleMessage("Add profile"),
    "homeAdding": MessageLookupByLibrary.simpleMessage("adding a profile…"),
    "homeAgoDays": m30,
    "homeAgoHours": m31,
    "homeAgoJustNow": MessageLookupByLibrary.simpleMessage("just now"),
    "homeAgoMinutes": m32,
    "homeAllServers": MessageLookupByLibrary.simpleMessage("All servers"),
    "homeAllow": MessageLookupByLibrary.simpleMessage("Allow"),
    "homeAppTitle": MessageLookupByLibrary.simpleMessage("Flint"),
    "homeApplyTimeout": MessageLookupByLibrary.simpleMessage(
      "The profile didn\'t apply in time",
    ),
    "homeApplying": MessageLookupByLibrary.simpleMessage("applying…"),
    "homeApplyingTitle": MessageLookupByLibrary.simpleMessage("Applying…"),
    "homeCancelConnect": MessageLookupByLibrary.simpleMessage(
      "Cancel connecting",
    ),
    "homeCheckFailedText": m33,
    "homeCheckFailedTitle": MessageLookupByLibrary.simpleMessage(
      "The internet doesn\'t work through the VPN",
    ),
    "homeCheckingFirst": MessageLookupByLibrary.simpleMessage("Checking…"),
    "homeCheckingInternet": MessageLookupByLibrary.simpleMessage(
      "Checking the internet…",
    ),
    "homeClipboardHasLink": MessageLookupByLibrary.simpleMessage(
      "There is a link on the clipboard",
    ),
    "homeClipboardNote": MessageLookupByLibrary.simpleMessage(
      "The clipboard is read only while this window is open.",
    ),
    "homeClipboardText": MessageLookupByLibrary.simpleMessage("Profile text"),
    "homeConnectManual": MessageLookupByLibrary.simpleMessage(
      "Turn on by hand until the network changes",
    ),
    "homeConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "homeConnecting": MessageLookupByLibrary.simpleMessage("Connecting…"),
    "homeCopyLink": MessageLookupByLibrary.simpleMessage("Copy link"),
    "homeCoreDownloaded": m34,
    "homeCoreFailedTitle": MessageLookupByLibrary.simpleMessage(
      "The core didn\'t start",
    ),
    "homeCoreOpen": MessageLookupByLibrary.simpleMessage("Core"),
    "homeCoreResetBundled": MessageLookupByLibrary.simpleMessage(
      "Back to built-in",
    ),
    "homeCoreRestart": MessageLookupByLibrary.simpleMessage("Restart"),
    "homeDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "homeDeleteActiveText": m35,
    "homeDeleteLastText": MessageLookupByLibrary.simpleMessage(
      "This is the last profile: the VPN turns off.",
    ),
    "homeDeleteText": MessageLookupByLibrary.simpleMessage(
      "The profile and its file are deleted for good.",
    ),
    "homeDeleteTitle": m36,
    "homeDiagnostics": MessageLookupByLibrary.simpleMessage("Diagnostics"),
    "homeDrag": MessageLookupByLibrary.simpleMessage("Drag"),
    "homeEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "homeEmptyProfile": MessageLookupByLibrary.simpleMessage("Empty profile"),
    "homeEmptyProfileHint": MessageLookupByLibrary.simpleMessage(
      "Build nodes and rules yourself",
    ),
    "homeEmptyProfileName": MessageLookupByLibrary.simpleMessage("New profile"),
    "homeErrCheckText": m37,
    "homeErrCheckTextPort": m38,
    "homeErrCheckTitle": MessageLookupByLibrary.simpleMessage(
      "The server isn\'t answering",
    ),
    "homeErrLinkTitle": MessageLookupByLibrary.simpleMessage(
      "The link isn\'t recognised",
    ),
    "homeErrNoReplyText": MessageLookupByLibrary.simpleMessage(
      "Retry once the core answers again.",
    ),
    "homeErrNoReplyTitle": MessageLookupByLibrary.simpleMessage(
      "The core didn\'t answer — the profile is saved",
    ),
    "homeErrPermText": MessageLookupByLibrary.simpleMessage(
      "The profile is saved. Allow Flint to create a VPN connection.",
    ),
    "homeErrPermTitle": MessageLookupByLibrary.simpleMessage(
      "Android didn\'t allow the VPN",
    ),
    "homeExport": MessageLookupByLibrary.simpleMessage("Export"),
    "homeExported": MessageLookupByLibrary.simpleMessage("Profile saved"),
    "homeFile": MessageLookupByLibrary.simpleMessage("File"),
    "homeFileHint": MessageLookupByLibrary.simpleMessage(
      "A YAML profile from the phone",
    ),
    "homeFirstConnect": m39,
    "homeGroupAuto": MessageLookupByLibrary.simpleMessage("Auto"),
    "homeGroupBalance": MessageLookupByLibrary.simpleMessage("Load balance"),
    "homeGroupFallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "homeGroupManual": MessageLookupByLibrary.simpleMessage("Manual"),
    "homeGroupRelay": MessageLookupByLibrary.simpleMessage("Chain"),
    "homeGroupSection": m40,
    "homeGroups": m41,
    "homeLater": MessageLookupByLibrary.simpleMessage("Later"),
    "homeLink": MessageLookupByLibrary.simpleMessage("Link"),
    "homeLinkCopied": MessageLookupByLibrary.simpleMessage("Link copied"),
    "homeLinkField": MessageLookupByLibrary.simpleMessage(
      "Link or subscription address",
    ),
    "homeLinkFieldHint": MessageLookupByLibrary.simpleMessage(
      "vless://, https://…",
    ),
    "homeLinkHint": MessageLookupByLibrary.simpleMessage(
      "Type a subscription address",
    ),
    "homeLinkInvalid": MessageLookupByLibrary.simpleMessage(
      "Flint found no link or profile here",
    ),
    "homeManualProfile": MessageLookupByLibrary.simpleMessage(
      "Profile picked by hand for ",
    ),
    "homeManualTitle": MessageLookupByLibrary.simpleMessage(
      "Manual until the network changes",
    ),
    "homeManualVpnOff": MessageLookupByLibrary.simpleMessage(
      "VPN off against the rule for ",
    ),
    "homeManualVpnOn": MessageLookupByLibrary.simpleMessage(
      "VPN on against the rule for ",
    ),
    "homeModeDirect": MessageLookupByLibrary.simpleMessage("No proxy"),
    "homeModeDirectHint": MessageLookupByLibrary.simpleMessage(
      "Direct; the tunnel stays up",
    ),
    "homeModeGlobal": MessageLookupByLibrary.simpleMessage(
      "Everything through the proxy",
    ),
    "homeModeGlobalHint": MessageLookupByLibrary.simpleMessage(
      "Through the chosen node",
    ),
    "homeModeRule": MessageLookupByLibrary.simpleMessage("By rules"),
    "homeModeRuleHint": MessageLookupByLibrary.simpleMessage(
      "As the profile says",
    ),
    "homeMoveDown": MessageLookupByLibrary.simpleMessage("Move down"),
    "homeMoveUp": MessageLookupByLibrary.simpleMessage("Move up"),
    "homeNetworkCellular": MessageLookupByLibrary.simpleMessage("mobile data"),
    "homeNetworkEthernet": MessageLookupByLibrary.simpleMessage("Ethernet"),
    "homeNetworkNone": MessageLookupByLibrary.simpleMessage("no network"),
    "homeNetworkWifi": m42,
    "homeNetworkWifiUnnamed": MessageLookupByLibrary.simpleMessage("Wi‑Fi"),
    "homeNoGroups": MessageLookupByLibrary.simpleMessage(
      "Groups show up once the profile loads",
    ),
    "homeNoGroupsToPick": MessageLookupByLibrary.simpleMessage(
      "no groups to pick from",
    ),
    "homeNoInternet": MessageLookupByLibrary.simpleMessage("No internet"),
    "homeNoServersNotice": MessageLookupByLibrary.simpleMessage(
      "The profile has no servers — traffic follows its rules directly",
    ),
    "homeNodes": m43,
    "homeOff": MessageLookupByLibrary.simpleMessage("Disconnected"),
    "homeOnboardText": MessageLookupByLibrary.simpleMessage(
      "A subscription or server link. Flint works out the format.",
    ),
    "homeOnboardTitle": MessageLookupByLibrary.simpleMessage("Add a profile"),
    "homeOpenDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Open diagnostics",
    ),
    "homeOtherLink": MessageLookupByLibrary.simpleMessage("Another link"),
    "homeOtherWays": MessageLookupByLibrary.simpleMessage("Or another way"),
    "homePasteAndConnect": MessageLookupByLibrary.simpleMessage(
      "Paste and connect",
    ),
    "homePasteClipboard": MessageLookupByLibrary.simpleMessage(
      "Paste from clipboard",
    ),
    "homePortOnlyLink": MessageLookupByLibrary.simpleMessage(
      "VPN off · “Port only” mode",
    ),
    "homePortWorks": m44,
    "homeProfileActions": m45,
    "homeProfileRefused": m46,
    "homeProfiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "homeQr": MessageLookupByLibrary.simpleMessage("QR code"),
    "homeQrHint": MessageLookupByLibrary.simpleMessage("Scan with the camera"),
    "homeQuota": m47,
    "homeQuotaUntil": m48,
    "homeRestoring": MessageLookupByLibrary.simpleMessage("Restoring…"),
    "homeRestoringHint": MessageLookupByLibrary.simpleMessage(
      "The tunnel dropped; bringing it back",
    ),
    "homeResumeAutomation": MessageLookupByLibrary.simpleMessage(
      "Resume automation",
    ),
    "homeRetry": MessageLookupByLibrary.simpleMessage("Retry"),
    "homeRouteSection": MessageLookupByLibrary.simpleMessage("Route"),
    "homeRuleOff": MessageLookupByLibrary.simpleMessage(
      "Turned off by a network rule: ",
    ),
    "homeServer": MessageLookupByLibrary.simpleMessage("Server"),
    "homeStepDone": MessageLookupByLibrary.simpleMessage("done"),
    "homeStepFailed": MessageLookupByLibrary.simpleMessage("failed"),
    "homeStepGranted": MessageLookupByLibrary.simpleMessage("granted"),
    "homeStepInternet": MessageLookupByLibrary.simpleMessage(
      "Internet through VPN",
    ),
    "homeStepInternetProxy": MessageLookupByLibrary.simpleMessage(
      "Internet through the proxy",
    ),
    "homeStepLink": MessageLookupByLibrary.simpleMessage("Link recognised"),
    "homeStepLinkFailed": MessageLookupByLibrary.simpleMessage(
      "not recognised",
    ),
    "homeStepNoAnswer": MessageLookupByLibrary.simpleMessage("no answer"),
    "homeStepNoServers": MessageLookupByLibrary.simpleMessage("no servers"),
    "homeStepNotApplied": MessageLookupByLibrary.simpleMessage("not applied"),
    "homeStepNotGranted": MessageLookupByLibrary.simpleMessage("not granted"),
    "homeStepNotNeeded": MessageLookupByLibrary.simpleMessage("not needed"),
    "homeStepPermission": MessageLookupByLibrary.simpleMessage(
      "Android permission",
    ),
    "homeStepPortOnly": MessageLookupByLibrary.simpleMessage("port only"),
    "homeStepRunning": MessageLookupByLibrary.simpleMessage("in progress"),
    "homeStepTunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "homeStepTunnelUp": MessageLookupByLibrary.simpleMessage("up"),
    "homeStepWaiting": MessageLookupByLibrary.simpleMessage("waiting"),
    "homeStopPort": MessageLookupByLibrary.simpleMessage("Stop the proxy port"),
    "homeTapManual": MessageLookupByLibrary.simpleMessage(
      "Tap to turn it on until the network changes",
    ),
    "homeTapToConnect": MessageLookupByLibrary.simpleMessage("Tap to connect"),
    "homeTunnelOnFor": m49,
    "homeUpdate": MessageLookupByLibrary.simpleMessage("Update"),
    "homeUpdateAll": MessageLookupByLibrary.simpleMessage("Update all"),
    "homeUpdateFailed": m50,
    "homeUpdatedAgo": m51,
    "homeUpdatedAgoTitle": m52,
    "homeVerified": MessageLookupByLibrary.simpleMessage(
      "Verified through VPN",
    ),
    "homeWaitingConsent": MessageLookupByLibrary.simpleMessage(
      "Waiting for Android\'s permission",
    ),
    "homeWaitingConsentHint": MessageLookupByLibrary.simpleMessage(
      "Confirm the VPN connection in the Android window",
    ),
    "homeYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "host": MessageLookupByLibrary.simpleMessage("Host"),
    "hosts": MessageLookupByLibrary.simpleMessage("Hosts"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("Add Hosts"),
    "hoursAgo": m53,
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importFile": MessageLookupByLibrary.simpleMessage("Import from file"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "inAppLogBuffer": MessageLookupByLibrary.simpleMessage("In-app log buffer"),
    "inAppLogBufferDesc": MessageLookupByLibrary.simpleMessage(
      "Keep recent events in the Logs view (internal buffer, separate from adb logcat)",
    ),
    "includeDavCredsInBackup": MessageLookupByLibrary.simpleMessage(
      "Include WebDAV credentials in backup",
    ),
    "includeDavCredsInBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Off by default. Turn on only if you trust the storage where the backup will live.",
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
    "ipQualityIntro": m54,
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
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "When turned on it will be able to receive IPv6 traffic",
    ),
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
    "launchAndBackground": MessageLookupByLibrary.simpleMessage(
      "Launch & background",
    ),
    "layout": MessageLookupByLibrary.simpleMessage("Layout"),
    "legalAndDisclaimer": MessageLookupByLibrary.simpleMessage(
      "Legal & disclaimer",
    ),
    "libActive": MessageLookupByLibrary.simpleMessage("Active"),
    "libAvailable": MessageLookupByLibrary.simpleMessage("Available"),
    "libBundled": MessageLookupByLibrary.simpleMessage("Bundled (default)"),
    "libBundledShort": MessageLookupByLibrary.simpleMessage("Bundled"),
    "libBundledTag": MessageLookupByLibrary.simpleMessage("Bundled"),
    "libDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "libInUse": MessageLookupByLibrary.simpleMessage("In use"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage(
      "Incompatible (older core)",
    ),
    "libInstalled": MessageLookupByLibrary.simpleMessage("Installed"),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("Installed"),
    "libLoadError": MessageLookupByLibrary.simpleMessage(
      "Failed to load releases",
    ),
    "libLoadFailed": m55,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage(
      "Requires app update",
    ),
    "libNotAttached": m56,
    "libRefresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "libReset": MessageLookupByLibrary.simpleMessage("Reset to bundled"),
    "libRunning": MessageLookupByLibrary.simpleMessage("Running"),
    "libRunningUnknown": MessageLookupByLibrary.simpleMessage("Cannot tell"),
    "libSwitchBody": MessageLookupByLibrary.simpleMessage(
      "Switching reloads the engine and drops your current connection. Continue?",
    ),
    "libSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "Switch core version",
    ),
    "libUse": MessageLookupByLibrary.simpleMessage("Use"),
    "libraryVersion": MessageLookupByLibrary.simpleMessage("Library version"),
    "libraryVersionDesc": MessageLookupByLibrary.simpleMessage(
      "Download and switch the mihomo core version",
    ),
    "license": MessageLookupByLibrary.simpleMessage("License"),
    "light": MessageLookupByLibrary.simpleMessage("Light"),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "listen": MessageLookupByLibrary.simpleMessage("Listen"),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup local data to local",
    ),
    "locationPermissionExplanation": MessageLookupByLibrary.simpleMessage(
      "To detect the name of your Wi-Fi network, Android requires location permission. We use it only to read the SSID and do not store any coordinates.",
    ),
    "locationPermissionTitle": MessageLookupByLibrary.simpleMessage(
      "Location permission",
    ),
    "locationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "Permission is granted, but Location is turned off on the device. Turn on Location in system settings so the Wi-Fi network name can be read.",
    ),
    "loggingDesc": MessageLookupByLibrary.simpleMessage(
      "Logcat verbosity, file sink, in-app buffer",
    ),
    "loggingFileEnabled": MessageLookupByLibrary.simpleMessage(
      "Write log file",
    ),
    "loggingFileEnabledDesc": MessageLookupByLibrary.simpleMessage(
      "Append events to a rotated file under the app\'s external dir",
    ),
    "loggingFileLevel": MessageLookupByLibrary.simpleMessage("File level"),
    "loggingFileLevelDesc": MessageLookupByLibrary.simpleMessage(
      "Filter for the persistent file sink",
    ),
    "loggingFilePathLabel": MessageLookupByLibrary.simpleMessage("File path"),
    "loggingFileRotationHint": MessageLookupByLibrary.simpleMessage(
      "Rotates at 5 MB, keeps 5 files (.log + .1 .. .4)",
    ),
    "loggingFileSection": MessageLookupByLibrary.simpleMessage(
      "Persistent file",
    ),
    "loggingHintAdb": MessageLookupByLibrary.simpleMessage(
      "ADB tip: adb pull <file path> to fetch the log to your machine without root",
    ),
    "loggingInAppSection": MessageLookupByLibrary.simpleMessage(
      "In-app viewer",
    ),
    "loggingLogcatLevel": MessageLookupByLibrary.simpleMessage("Logcat level"),
    "loggingLogcatLevelDesc": MessageLookupByLibrary.simpleMessage(
      "Filter for the always-on logcat sink. View via: adb logcat -s libclash:V libclash-stderr:V proxy:V Flint:V flutter:V",
    ),
    "loggingLogcatSection": MessageLookupByLibrary.simpleMessage(
      "Android logcat (adb)",
    ),
    "loggingOpenViewer": MessageLookupByLibrary.simpleMessage(
      "Open log viewer",
    ),
    "loggingSourceLevel": MessageLookupByLibrary.simpleMessage(
      "Source log level",
    ),
    "loggingSourceLevelDesc": MessageLookupByLibrary.simpleMessage(
      "Maximum verbosity mihomo emits. Per-sink filters below cannot raise above this.",
    ),
    "loggingSourceSection": MessageLookupByLibrary.simpleMessage("Source"),
    "loggingTitle": MessageLookupByLibrary.simpleMessage("Logging"),
    "logs": MessageLookupByLibrary.simpleMessage("Logs"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Logs test"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Memory info"),
    "messageTest": MessageLookupByLibrary.simpleMessage("Message test"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "This is a message.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("Min"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Minimize instead of exit",
    ),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "Back button sends the app to background instead of closing it",
    ),
    "minutesAgo": m57,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed Port"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "monthsAgo": m58,
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "mtu": MessageLookupByLibrary.simpleMessage("MTU"),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Nameserver"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "For resolving domain",
    ),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Nameserver policy",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Nameservers per domain; separate several with commas",
    ),
    "networkDesc": MessageLookupByLibrary.simpleMessage(
      "Modify network-related settings",
    ),
    "networkDetection": MessageLookupByLibrary.simpleMessage(
      "Network detection",
    ),
    "networkException": MessageLookupByLibrary.simpleMessage(
      "Network exception, please check your connection and try again",
    ),
    "networkRulesActionNoProfile": MessageLookupByLibrary.simpleMessage(
      "Don\'t switch",
    ),
    "networkRulesActionProfile": MessageLookupByLibrary.simpleMessage(
      "Profile",
    ),
    "networkRulesActionShortLeave": MessageLookupByLibrary.simpleMessage(
      "KEEP",
    ),
    "networkRulesActionShortOff": MessageLookupByLibrary.simpleMessage("OFF"),
    "networkRulesActionShortOn": MessageLookupByLibrary.simpleMessage("ON"),
    "networkRulesAdd": MessageLookupByLibrary.simpleMessage("Add rule"),
    "networkRulesAddCondition": MessageLookupByLibrary.simpleMessage(
      "Add condition",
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
    "networkRulesConditionEdit": MessageLookupByLibrary.simpleMessage(
      "Edit condition",
    ),
    "networkRulesConditionNegate": MessageLookupByLibrary.simpleMessage(
      "Not (invert)",
    ),
    "networkRulesConditionProfileIs": MessageLookupByLibrary.simpleMessage(
      "Profile: ",
    ),
    "networkRulesConditionWifiNamed": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi named",
    ),
    "networkRulesConditionsLabel": MessageLookupByLibrary.simpleMessage(
      "Conditions",
    ),
    "networkRulesConfirmDelete": MessageLookupByLibrary.simpleMessage(
      "Delete this rule?",
    ),
    "networkRulesDefaultActionTitle": MessageLookupByLibrary.simpleMessage(
      "When no rule matches",
    ),
    "networkRulesDefaultLeave": MessageLookupByLibrary.simpleMessage(
      "Leave unchanged",
    ),
    "networkRulesDefaultTurnOff": MessageLookupByLibrary.simpleMessage(
      "Turn VPN off",
    ),
    "networkRulesDefaultTurnOn": MessageLookupByLibrary.simpleMessage(
      "Turn VPN on",
    ),
    "networkRulesDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "networkRulesDisable": MessageLookupByLibrary.simpleMessage("Disable"),
    "networkRulesEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "networkRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "Add your first rule",
    ),
    "networkRulesEnable": MessageLookupByLibrary.simpleMessage(
      "Enable network rules",
    ),
    "networkRulesEnableShort": MessageLookupByLibrary.simpleMessage("Enable"),
    "networkRulesInvalidRule": MessageLookupByLibrary.simpleMessage(
      "Unsupported condition, update the app",
    ),
    "networkRulesJoinAnd": MessageLookupByLibrary.simpleMessage("AND"),
    "networkRulesJoinOr": MessageLookupByLibrary.simpleMessage("OR"),
    "networkRulesMatchAll": MessageLookupByLibrary.simpleMessage("Match all"),
    "networkRulesMatchAny": MessageLookupByLibrary.simpleMessage("Match any"),
    "networkRulesNetNone": MessageLookupByLibrary.simpleMessage("No network"),
    "networkRulesNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "networkRulesNetWifiNamed": m59,
    "networkRulesOverrideActive": MessageLookupByLibrary.simpleMessage(
      "Manual choice kept until the network changes",
    ),
    "networkRulesPermissionBanner": MessageLookupByLibrary.simpleMessage(
      "Network rules need Wi-Fi permission to match SSIDs",
    ),
    "networkRulesStatusLabel": MessageLookupByLibrary.simpleMessage(
      "Current decision",
    ),
    "networkRulesTitle": MessageLookupByLibrary.simpleMessage("Network rules"),
    "networkRulesVpnKeep": MessageLookupByLibrary.simpleMessage("Keep"),
    "networkRulesVpnOff": MessageLookupByLibrary.simpleMessage("Off"),
    "networkRulesVpnOn": MessageLookupByLibrary.simpleMessage("On"),
    "networkRulesWifiMatchContains": MessageLookupByLibrary.simpleMessage(
      "Contains",
    ),
    "networkRulesWifiMatchExact": MessageLookupByLibrary.simpleMessage("Exact"),
    "networkRulesWifiMatchPrefix": MessageLookupByLibrary.simpleMessage(
      "Starts with",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Network speed"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Neutral"),
    "noData": MessageLookupByLibrary.simpleMessage("No data"),
    "noInfo": MessageLookupByLibrary.simpleMessage("No info"),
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
    "nullTip": m60,
    "numberTip": m61,
    "openSettings": MessageLookupByLibrary.simpleMessage("Open settings"),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "otherBuild": MessageLookupByLibrary.simpleMessage("Other build"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Outbound mode"),
    "override": MessageLookupByLibrary.simpleMessage("Override"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Override Dns"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Controls whose DNS the core uses: the profile\'s or the app\'s",
    ),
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
    "pinNowVia": m62,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("Back to auto"),
    "pinnedNode": m63,
    "pirateIcon": MessageLookupByLibrary.simpleMessage("Captain Flint icon"),
    "pirateIconDesc": MessageLookupByLibrary.simpleMessage(
      "Use the pirate icon across launcher, splash, tile, and notifications where supported by the OS",
    ),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Please bind WebDAV",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Please enter a script name",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a different port",
    ),
    "portTip": m64,
    "powerConnect": MessageLookupByLibrary.simpleMessage("Connect"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "preferH3": MessageLookupByLibrary.simpleMessage("Prefer H3"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "Prioritize the use of DOH\'s http/3",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Preview"),
    "privacyAndSecurity": MessageLookupByLibrary.simpleMessage(
      "Privacy & Security",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Please input a valid interval time format",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Please enter the auto update interval time",
        ),
    "profileGroupCount": m65,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "The profile has been modified. Do you want to disable auto update?",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input the profile name",
    ),
    "profileNodeCount": m66,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input a valid profile URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input the profile URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Profiles sort"),
    "project": MessageLookupByLibrary.simpleMessage("Project"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Proxy group"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("Proxy nameserver"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Domain for resolving proxy nodes",
    ),
    "proxyNameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Proxy Nameserver Policy",
    ),
    "proxyNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Nameservers per domain for resolving proxy servers; separate several with commas",
    ),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Prune cache"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Pure black mode"),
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
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup local data to WebDAV",
    ),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Reset to defaults?",
    ),
    "resetSection": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetTip": MessageLookupByLibrary.simpleMessage("Make sure to reset"),
    "resourceUsageCpu": MessageLookupByLibrary.simpleMessage("CPU time"),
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
    "resourcesUpToDate": MessageLookupByLibrary.simpleMessage(
      "Resources up to date",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Respect rules"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS connection following rules, need to configure proxy-server-nameserver",
    ),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to restart the core?",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Restore"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage("Restore all data"),
    "restoreException": MessageLookupByLibrary.simpleMessage(
      "Recovery exception",
    ),
    "restoreFromFileDesc": MessageLookupByLibrary.simpleMessage(
      "Restore data via file",
    ),
    "restoreFromWebDAVDesc": MessageLookupByLibrary.simpleMessage(
      "Restore data via WebDAV",
    ),
    "restoreOnlyProfiles": MessageLookupByLibrary.simpleMessage(
      "Restore profiles only",
    ),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage("Restore strategy"),
    "restoreStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "Compatible",
    ),
    "restoreStrategy_override": MessageLookupByLibrary.simpleMessage(
      "Override",
    ),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage("Restore success"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Route address"),
    "routeAddressBypassPrivateHint": MessageLookupByLibrary.simpleMessage(
      "Not used in Bypass private mode",
    ),
    "routeAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Config listen route address",
    ),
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
    "routingGlobalRulesCount": m67,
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
    "routingGroupVia": m68,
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
    "routingListCount": m69,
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
    "routingScenarioCount": m70,
    "routingScenarioName": MessageLookupByLibrary.simpleMessage(
      "Scenario name",
    ),
    "routingScenarioRuleCount": m71,
    "routingScenarios": MessageLookupByLibrary.simpleMessage("Scenarios"),
    "routingSearchHint": MessageLookupByLibrary.simpleMessage("Search"),
    "routingSendTo": MessageLookupByLibrary.simpleMessage("Send to"),
    "routingServerAdded": MessageLookupByLibrary.simpleMessage("Server added"),
    "routingServerCount": m72,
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
    "ruleNameOptional": MessageLookupByLibrary.simpleMessage("Name (optional)"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Rule target"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveChanges": MessageLookupByLibrary.simpleMessage(
      "Do you want to save the changes?",
    ),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage("Save changes?"),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "Script mode, use external extension scripts, provide one-click override configuration capability",
    ),
    "scriptUpdated": MessageLookupByLibrary.simpleMessage("Script updated"),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "selectedCountTitle": m73,
    "serverHttpError": m74,
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "size": MessageLookupByLibrary.simpleMessage("Size"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks Port"),
    "sort": MessageLookupByLibrary.simpleMessage("Sort"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Source IP"),
    "srvAllServers": MessageLookupByLibrary.simpleMessage("All servers"),
    "srvCollapseAll": MessageLookupByLibrary.simpleMessage(
      "Collapse all groups",
    ),
    "srvDirectText": MessageLookupByLibrary.simpleMessage(
      "Traffic goes direct, without servers. Groups are not used until the mode changes.",
    ),
    "srvEmptyText": MessageLookupByLibrary.simpleMessage(
      "Add a profile on Home, and its groups and nodes will show up here.",
    ),
    "srvEmptyTitle": MessageLookupByLibrary.simpleMessage("No servers yet"),
    "srvGroupsJump": MessageLookupByLibrary.simpleMessage("Groups"),
    "srvLatencyHint": MessageLookupByLibrary.simpleMessage(
      "Tap a latency to test that node alone.",
    ),
    "srvModeChip": m75,
    "srvModeDirect": MessageLookupByLibrary.simpleMessage("No proxy"),
    "srvModeGlobal": MessageLookupByLibrary.simpleMessage(
      "Everything via proxy",
    ),
    "srvModeRule": MessageLookupByLibrary.simpleMessage("By rules"),
    "srvNodeCount": m76,
    "srvPinNode": m77,
    "srvPinnedLine": m78,
    "srvPinnedVia": m79,
    "srvProviderBusy": MessageLookupByLibrary.simpleMessage(
      "The provider is already updating",
    ),
    "srvProviderDone": m80,
    "srvProviderFromFile": MessageLookupByLibrary.simpleMessage("From file"),
    "srvProviderInline": MessageLookupByLibrary.simpleMessage(
      "built in, nothing to update",
    ),
    "srvProviderLoaded": m81,
    "srvProviderLocal": MessageLookupByLibrary.simpleMessage(
      "local file, nothing to update",
    ),
    "srvProviderNoAnswer": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm the load, so the file was not loaded",
    ),
    "srvProviderNodeCount": m82,
    "srvProviderProfileChanged": MessageLookupByLibrary.simpleMessage(
      "The profile changed, so the file was not loaded",
    ),
    "srvProviderQuota": m83,
    "srvProviderRuleCount": m84,
    "srvProviderUpdate": MessageLookupByLibrary.simpleMessage("Update"),
    "srvProviderUpdateNoAnswer": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm the update",
    ),
    "srvProviderUpdated": m85,
    "srvProviders": MessageLookupByLibrary.simpleMessage("Providers"),
    "srvProvidersDone": MessageLookupByLibrary.simpleMessage(
      "Providers updated",
    ),
    "srvProvidersEmpty": MessageLookupByLibrary.simpleMessage(
      "This profile has no providers",
    ),
    "srvProvidersEmptyText": MessageLookupByLibrary.simpleMessage(
      "Node subscriptions and rule lists show up here when the profile sets them.",
    ),
    "srvProvidersFailed": MessageLookupByLibrary.simpleMessage(
      "Some providers did not update",
    ),
    "srvProvidersHint": MessageLookupByLibrary.simpleMessage(
      "Providers come from the profile. Remaining traffic shows when a provider reports it.",
    ),
    "srvProvidersNodes": MessageLookupByLibrary.simpleMessage("Nodes"),
    "srvProvidersRules": MessageLookupByLibrary.simpleMessage("Rules"),
    "srvProvidersUpdateAll": MessageLookupByLibrary.simpleMessage("Update all"),
    "srvRoute": MessageLookupByLibrary.simpleMessage("Current route"),
    "srvRuleFileEmpty": MessageLookupByLibrary.simpleMessage(
      "The file has no rules for this list",
    ),
    "srvRuleFileNotList": MessageLookupByLibrary.simpleMessage(
      "This is not a rule list in the provider’s format",
    ),
    "srvRuleFilePartial": m86,
    "srvRuleFileRefused": MessageLookupByLibrary.simpleMessage(
      "The core did not take the file; the previous one is back",
    ),
    "srvRuleFileUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm it took the new list, so the previous one is back",
    ),
    "srvRuleFileUnverifiable": MessageLookupByLibrary.simpleMessage(
      "There is no way to check the core would take this list, so the file was not loaded",
    ),
    "srvSearch": MessageLookupByLibrary.simpleMessage("Search"),
    "srvSearchClose": MessageLookupByLibrary.simpleMessage("Close search"),
    "srvSearchEmpty": MessageLookupByLibrary.simpleMessage("Nothing found"),
    "srvSearchEmptyText": MessageLookupByLibrary.simpleMessage(
      "Search looks through node names in every group.",
    ),
    "srvSearchHint": MessageLookupByLibrary.simpleMessage("Node name"),
    "srvSearchInGroups": m87,
    "srvShowSelected": MessageLookupByLibrary.simpleMessage(
      "Show the selected node",
    ),
    "srvSort": m88,
    "srvSortDelay": MessageLookupByLibrary.simpleMessage("Latency"),
    "srvSortName": MessageLookupByLibrary.simpleMessage("Name"),
    "srvSortProfile": MessageLookupByLibrary.simpleMessage("As in profile"),
    "srvTestAll": MessageLookupByLibrary.simpleMessage("All groups"),
    "srvTestAllTooltip": MessageLookupByLibrary.simpleMessage(
      "Test all groups",
    ),
    "srvTypeFallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "srvTypeLoadBalance": MessageLookupByLibrary.simpleMessage("Load balance"),
    "srvTypeRelay": MessageLookupByLibrary.simpleMessage("Relay"),
    "srvTypeSelect": MessageLookupByLibrary.simpleMessage("Manual"),
    "srvTypeUrlTest": MessageLookupByLibrary.simpleMessage("Auto"),
    "srvUnpinNode": m89,
    "stackMode": MessageLookupByLibrary.simpleMessage("Stack mode"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "Standard mode, override basic configuration, provide simple rule addition capability",
    ),
    "startVpn": MessageLookupByLibrary.simpleMessage("Starting VPN..."),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "System DNS will be used when turned off",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Stopping VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "subDaysLeft": m90,
    "subExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "subHoursLeft": m91,
    "subRemaining": m92,
    "submit": MessageLookupByLibrary.simpleMessage("Submit"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("System proxy"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Attach HTTP proxy to VpnService",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Tab"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage("Tab animation"),
    "tabAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "Smooth slide between tabs (mobile layout only)",
    ),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabServers": MessageLookupByLibrary.simpleMessage("Servers"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP concurrent"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Enabling it will allow TCP concurrency",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("Test url"),
    "textScale": MessageLookupByLibrary.simpleMessage("Text Scaling"),
    "theme": MessageLookupByLibrary.simpleMessage("Theme"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Theme color"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "Set dark mode,adjust the color",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("Theme mode"),
    "tip": MessageLookupByLibrary.simpleMessage("tip"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("TonalSpot"),
    "tools": MessageLookupByLibrary.simpleMessage("Tools"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy Port"),
    "traffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Traffic usage"),
    "transferConfirm": m93,
    "transferFrom": m94,
    "transferFromDesc": MessageLookupByLibrary.simpleMessage(
      "All profiles and settings here are replaced with the ones from there",
    ),
    "transferSuccess": MessageLookupByLibrary.simpleMessage("Data transferred"),
    "undo": MessageLookupByLibrary.simpleMessage("undo"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Unknown network error",
    ),
    "unnamed": MessageLookupByLibrary.simpleMessage("Unnamed"),
    "upToDate": MessageLookupByLibrary.simpleMessage("Up to date"),
    "updateAvailable": m95,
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
    "updateToVersion": m96,
    "updates": MessageLookupByLibrary.simpleMessage("Updates"),
    "upload": MessageLookupByLibrary.simpleMessage("Upload"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage(
      "Obtain profile through URL",
    ),
    "urlTip": m97,
    "useHosts": MessageLookupByLibrary.simpleMessage("Use hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("Use system hosts"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "userAgentCustom": MessageLookupByLibrary.simpleMessage("Custom"),
    "userAgentDesc": MessageLookupByLibrary.simpleMessage(
      "Sent when updating subscriptions and providers",
    ),
    "userAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "Printable ASCII only, on one line",
    ),
    "userInterface": MessageLookupByLibrary.simpleMessage("User interface"),
    "value": MessageLookupByLibrary.simpleMessage("Value"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Vibrant"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Auto routes all system traffic through VpnService",
    ),
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "Reconnecting to apply the change. Active connections briefly drop.",
    ),
    "vpnSettings": MessageLookupByLibrary.simpleMessage("VPN settings"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "WebDAV configuration",
    ),
    "yearsAgo": m98,
    "zh_CN": MessageLookupByLibrary.simpleMessage("Simplified Chinese"),
  };
}
