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

  static String m26(app, route) => "${app} → ${route}";

  static String m27(count, group) =>
      "${Intl.plural(count, one: '1 app now goes', other: '${count} apps now go')} through «${group}»: the scenario or group is gone from the subscription";

  static String m28(mode, count) => "${mode} · ${count} changed";

  static String m29(name) => "«${name}» and its rules will be deleted.";

  static String m30(count) => "Every ${count} min";

  static String m31(time) => "Changed ${time}";

  static String m32(count) =>
      "${Intl.plural(count, one: '1 group', other: '${count} groups')}";

  static String m33(word) => "Any address with «${word}»";

  static String m34(names) => "With subdomains: ${names}";

  static String m35(names) => "used in ${names}";

  static String m36(count) =>
      "${Intl.plural(count, one: '1 list', other: '${count} lists')}";

  static String m37(error) => "Couldn\'t read the profile: ${error}";

  static String m38(mode) => "Mode: ${mode}";

  static String m39(names, count) => "${names} and ${count} more";

  static String m40(first, second) => "${first} and ${second}";

  static String m41(count) =>
      "${Intl.plural(count, one: '1 node', other: '${count} nodes')}";

  static String m42(name) => "Added: ${name}";

  static String m43(mode) =>
      "Past the server, but still inside the VPN tunnel. The «${mode}» mode takes an app out of it.";

  static String m44(rule, route) => "${rule} → ${route}";

  static String m45(count) =>
      "${Intl.plural(count, one: '1 rule', other: '${count} rules')}";

  static String m46(error) => "The core didn\'t accept it: ${error}";

  static String m47(names) => "used by ${names}";

  static String m48(names) => "Can\'t delete: it is used by ${names}";

  static String m49(count) =>
      "${Intl.plural(count, one: 'Scenario: 1 rule', other: 'Scenario: ${count} rules')}";

  static String m50(count) =>
      "${Intl.plural(count, one: 'Scenario · 1 rule', other: 'Scenario · ${count} rules')}";

  static String m51(count) =>
      "${Intl.plural(count, one: '1 scenario', other: '${count} scenarios')}";

  static String m52(target) => "there is a spare MATCH: ${target}";

  static String m53(target) =>
      "Spare MATCH: ${target}. It takes the UDP traffic the main one cannot carry; change it in the YAML.";

  static String m54(count) =>
      "${Intl.plural(count, one: '1 subscription', other: '${count} subscriptions')}";

  static String m55(error) => "Couldn\'t update: ${error}";

  static String m56(time) => "Updated ${time}";

  static String m57(names) => "used by ${names}";

  static String m58(names) => "Used by: ${names}";

  static String m59(type) => "Doesn\'t fit «${type}»";

  static String m60(label) => "${label} cannot be empty";

  static String m61(upstream) =>
      "Based on ${upstream} (GPL-3.0), modified since 2026 · No warranty";

  static String m62(name) => "Open group ${name}";

  static String m63(count) => "${count} d ago";

  static String m64(count) => "${count} h ago";

  static String m65(count) => "${count} min ago";

  static String m66(name) => "Server ${name} didn\'t answer.";

  static String m67(version) => "Running core ${version} (downloaded).";

  static String m68(next) =>
      "This is the active profile. ${next} becomes active.";

  static String m69(name) => "Delete ${name}?";

  static String m70(name) =>
      "The tunnel came up, but ${name} didn\'t answer. The profile is saved; you can retry later.";

  static String m71(name) =>
      "The proxy port is working, but ${name} didn\'t answer. The profile is saved; you can retry later.";

  static String m72(name) => "First connection to ${name}";

  static String m73(name) => "Group ${name}";

  static String m74(count) =>
      "${Intl.plural(count, one: '${count} group', other: '${count} groups')}";

  static String m75(name) => "Wi‑Fi ${name}";

  static String m76(count) =>
      "${Intl.plural(count, one: '${count} node', other: '${count} nodes')}";

  static String m77(port) => "Port ${port} is working";

  static String m78(name) => "Actions for ${name}";

  static String m79(reason, kept) =>
      "The core didn\'t accept the profile: ${reason} · ${kept} stays";

  static String m80(used, total) => "${used} of ${total}";

  static String m81(date) => "until ${date}";

  static String m82(time) => "Tunnel on · ${time}";

  static String m83(reason) => "Not updated: ${reason}";

  static String m84(when) => "updated ${when}";

  static String m85(when) => "Updated ${when}";

  static String m86(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m87(ip) =>
      "Checking will send ${ip} to each service below over HTTPS, so it can look up its ownership, risk and network type.";

  static String m88(version) => "Selected ${version} failed to load";

  static String m89(version) => "Selected ${version} did not attach";

  static String m90(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m91(count) =>
      "${Intl.plural(count, one: '1 month ago', other: '${count} months ago')}";

  static String m92(label) => "No ${label} yet";

  static String m93(name) => "now via ${name}";

  static String m94(name) => "Pinned ${name}";

  static String m95(count) => "${count} groups";

  static String m96(count) => "${count} nodes";

  static String m97(source) => "via ${source}";

  static String m98(count) => "${count} servers";

  static String m99(count) => "${count} items have been selected";

  static String m100(code) => "Server responded with HTTP ${code}";

  static String m101(hex) => "Colour ${hex}";

  static String m102(version) => "Version ${version}";

  static String m103(mode, count) => "${mode} · ${count} changed";

  static String m104(host) => "WebDAV: ${host}";

  static String m105(version) => "${version} · running";

  static String m106(count) =>
      "${Intl.plural(count, one: 'The 1 key', other: 'All ${count} keys')}";

  static String m107(count, total) => "DNS · ${count} of ${total} ticked";

  static String m108(count, total) => "${count} of ${total}";

  static String m109(mode) =>
      "The core does not support the «${mode}» mode, so fakeIp runs. Pick a mode.";

  static String m110(mode) => "Own · ${mode}";

  static String m111(source) =>
      "Source: ${source}. Tap a database to change its address.";

  static String m112(name) => "Update ${name}";

  static String m113(count) =>
      "${Intl.plural(count, one: '1 address', other: '${count} addresses')}";

  static String m114(address) => "Other devices can connect to ${address}";

  static String m115(level) => "${level}, but no more than chosen above";

  static String m116(level) => "Core: ${level}";

  static String m117(mtu) => "Custom · ${mtu}";

  static String m118(min, max) => "From ${min} to ${max}";

  static String m119(condition) => "not ${condition}";

  static String m120(network) => "Now: ${network}";

  static String m121(action) => "Nothing matched: ${action}";

  static String m122(number, action) => "Rule ${number}: ${action}";

  static String m123(name) => "Profile ${name}";

  static String m124(number) => "Edit rule ${number}";

  static String m125(number) => "Rule ${number}";

  static String m126(state) => "On · now: ${state}";

  static String m127(network) => "This network: ${network}";

  static String m128(number) =>
      "As specific as rule ${number}: that one is above and checked first";

  static String m129(number) =>
      "As specific as rule ${number}: this one is above and checked first";

  static String m130(ssid) => "Wi-Fi ${ssid}";

  static String m131(port) =>
      "Flint sets a password itself so other apps cannot use the port unasked. Enter these in the app you set up to use 127.0.0.1:${port}.";

  static String m132(count) => "Selected: ${count}";

  static String m133(time) => "Updated ${time}";

  static String m134(count) =>
      "${Intl.plural(count, one: '1 rule', other: '${count} rules')}";

  static String m135(count) =>
      "${Intl.plural(count, one: 'Delete 1 rule?', other: 'Delete ${count} rules?')}";

  static String m136(count) =>
      "${Intl.plural(count, one: '1 rule deleted', other: '${count} rules deleted')}";

  static String m137(name) => "Delete the script «${name}»?";

  static String m138(names) =>
      "The config lacks groups or proxies the rules point to: ${names}";

  static String m139(error) =>
      "The new version of the script failed the check, so the old one stays: ${error}";

  static String m140(count) =>
      "${Intl.plural(count, one: '1 script', other: '${count} scripts')}";

  static String m141(profile) =>
      "The YAML of ${profile} sets no site detection, so Flint\'s setting runs";

  static String m142(profile) =>
      "The YAML of ${profile} sets its own site detection, and it runs";

  static String m143(count) => "exceptions: ${count}";

  static String m144(profile) =>
      "Site detection is off: the YAML of ${profile} has none either";

  static String m145(profile) =>
      "The YAML of ${profile} sets its own site detection; Flint replaces it";

  static String m146(ports) => "Ports ${ports}";

  static String m147(protocol) => "${protocol}: edit ports";

  static String m148(protocol) => "${protocol} ports";

  static String m149(profile) =>
      "The YAML of ${profile} turns site detection off, and Flint leaves it off";

  static String m150(percent) => "Now ${percent}%";

  static String m151(app) => "From ${app} on this phone";

  static String m152(stack, mtu) => "Stack ${stack} · MTU ${mtu}";

  static String m153(value) => "Custom: ${value}";

  static String m154(verge, cfw) =>
      "Sent when updating subscriptions and providers. Verge is ${verge}, CFW is ${cfw}.";

  static String m155(time) => "Last backup: ${time}";

  static String m156(port) =>
      "Only apps set up to use 127.0.0.1:${port} go through Flint. Everything else goes direct.";

  static String m157(port) =>
      "All phone traffic goes through Flint. In «Port only» mode only apps set up to use 127.0.0.1:${port} do.";

  static String m158(mode) => "Routing mode: ${mode}";

  static String m159(count) =>
      "${Intl.plural(count, one: '1 node', other: '${count} nodes')}";

  static String m160(name) => "Pin ${name}";

  static String m161(pin) => "pinned ${pin}";

  static String m162(pin, now) => "pinned ${pin} · going via ${now}";

  static String m163(name) => "${name} updated";

  static String m164(name) => "${name} loaded from file";

  static String m165(count, n) =>
      "${Intl.plural(count, one: '1 node', other: '${n} nodes')}";

  static String m166(used, total, left) => "${used} of ${total} · ${left} left";

  static String m167(count, n) =>
      "${Intl.plural(count, one: '1 rule', other: '${n} rules')}";

  static String m168(ago) => "updated ${ago}";

  static String m169(held, total) =>
      "The core took ${held} of ${total} rules, so the file was not loaded and the previous one is back";

  static String m170(count) =>
      "${Intl.plural(count, one: 'in 1 group', other: 'in ${count} groups')}";

  static String m171(order) => "Sort: ${order}";

  static String m172(name) => "Unpin ${name}";

  static String m173(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m174(count) =>
      "${Intl.plural(count, one: '1 hour left', other: '${count} hours left')}";

  static String m175(value) => "${value} left";

  static String m176(app) =>
      "Replace all data here with the data from ${app}? Android permissions are granted per app and will be asked again.";

  static String m177(app) => "Transfer from ${app}";

  static String m178(version) => "Flint ${version} available";

  static String m179(version) => "Update to ${version}";

  static String m180(label) => "${label} must be a url";

  static String m181(count) =>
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
    "cut": MessageLookupByLibrary.simpleMessage("Cut"),
    "dark": MessageLookupByLibrary.simpleMessage("Dark"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Dashboard"),
    "daysAgo": m2,
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Default nameserver",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("Default"),
    "delay": MessageLookupByLibrary.simpleMessage("Delay"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Android mihomo proxy client. Open source, no ads, no telemetry.",
    ),
    "detectionRejected": MessageLookupByLibrary.simpleMessage("REJECT"),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("timeout"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Relying on third-party api is for reference only",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Developer mode"),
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
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS hijacking"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS mode"),
    "dnsOverrideKeys": MessageLookupByLibrary.simpleMessage("Keys to override"),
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
    "edAAboveApps": MessageLookupByLibrary.simpleMessage("above app routes"),
    "edAAddCondition": MessageLookupByLibrary.simpleMessage("Add condition"),
    "edAAllApps": MessageLookupByLibrary.simpleMessage("All apps"),
    "edAAllTypes": MessageLookupByLibrary.simpleMessage("What to compare"),
    "edAAllow": MessageLookupByLibrary.simpleMessage("Allow"),
    "edAAppLabel": MessageLookupByLibrary.simpleMessage("App name or package"),
    "edAAppRouted": m26,
    "edAAppliesAtOnce": MessageLookupByLibrary.simpleMessage(
      "Applies at once; undo it in the hint below.",
    ),
    "edAApps": MessageLookupByLibrary.simpleMessage("Apps"),
    "edAAppsHiddenText": MessageLookupByLibrary.simpleMessage(
      "The phone hides some apps from Flint. Allow the list of installed apps to see them all.",
    ),
    "edAAppsHiddenTitle": MessageLookupByLibrary.simpleMessage(
      "Some apps are hidden",
    ),
    "edAAppsMenu": MessageLookupByLibrary.simpleMessage(
      "More: system apps, reset",
    ),
    "edAAppsRerouted": m27,
    "edAAppsSummary": m28,
    "edAAutoUpdate": MessageLookupByLibrary.simpleMessage("Update by itself"),
    "edAAutoUpdateOff": MessageLookupByLibrary.simpleMessage("Off"),
    "edABothText": MessageLookupByLibrary.simpleMessage(
      "The profile has both «only these» and «except these» apps. It works as «only these» without the excluded ones. Fix it to edit.",
    ),
    "edABothTitle": MessageLookupByLibrary.simpleMessage(
      "Both app lists are set",
    ),
    "edAChangeInApps": MessageLookupByLibrary.simpleMessage("Change in «Apps»"),
    "edAChanged": MessageLookupByLibrary.simpleMessage("Changed"),
    "edACmpDomain": MessageLookupByLibrary.simpleMessage("Only this domain"),
    "edACmpKeyword": MessageLookupByLibrary.simpleMessage("Contains the word"),
    "edACmpRegex": MessageLookupByLibrary.simpleMessage("Regex"),
    "edACmpSuffix": MessageLookupByLibrary.simpleMessage("With subdomains"),
    "edACompareAs": MessageLookupByLibrary.simpleMessage(
      "How to compare the address",
    ),
    "edACreate": MessageLookupByLibrary.simpleMessage("Create"),
    "edACustomInterval": MessageLookupByLibrary.simpleMessage(
      "Another interval…",
    ),
    "edADeleteRule": MessageLookupByLibrary.simpleMessage("Delete rule"),
    "edADeleteScenario": MessageLookupByLibrary.simpleMessage(
      "Delete scenario",
    ),
    "edADeleteScenarioText": m29,
    "edADiscardText": MessageLookupByLibrary.simpleMessage(
      "The rule is not complete, so it cannot be saved.",
    ),
    "edADiscardTitle": MessageLookupByLibrary.simpleMessage(
      "Leave without saving?",
    ),
    "edADropConditions": MessageLookupByLibrary.simpleMessage(
      "Drop port and network",
    ),
    "edAEditorSubtitleFile": MessageLookupByLibrary.simpleMessage(
      "Profile · local file",
    ),
    "edAEditorSubtitleUrl": MessageLookupByLibrary.simpleMessage(
      "Profile · subscription link",
    ),
    "edAEvery6Hours": MessageLookupByLibrary.simpleMessage("Every 6 hours"),
    "edAEveryDay": MessageLookupByLibrary.simpleMessage("Once a day"),
    "edAEveryHour": MessageLookupByLibrary.simpleMessage("Every hour"),
    "edAEveryMinutes": m30,
    "edAEveryWeek": MessageLookupByLibrary.simpleMessage("Once a week"),
    "edAEverythingElse": MessageLookupByLibrary.simpleMessage(
      "Everything else",
    ),
    "edAFallThrough": MessageLookupByLibrary.simpleMessage(
      "On to the main rules",
    ),
    "edAFile": MessageLookupByLibrary.simpleMessage("File"),
    "edAFileChanged": m31,
    "edAFix": MessageLookupByLibrary.simpleMessage("Fix"),
    "edAGeoRefused": MessageLookupByLibrary.simpleMessage(
      "the geo database does not know a category or country of the rules",
    ),
    "edAGotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "edAGroups": MessageLookupByLibrary.simpleMessage("Groups"),
    "edAGroupsCount": m32,
    "edAHelpDomain": MessageLookupByLibrary.simpleMessage("Only this domain"),
    "edAHelpKeyword": m33,
    "edAHelpSuffix": MessageLookupByLibrary.simpleMessage("With subdomains"),
    "edAHelpSuffixKnown": m34,
    "edAIfNothingMatched": MessageLookupByLibrary.simpleMessage(
      "If nothing matched",
    ),
    "edAKeepFileText": MessageLookupByLibrary.simpleMessage(
      "Otherwise the next subscription update replaces this file.",
    ),
    "edAKeepFileTitle": MessageLookupByLibrary.simpleMessage(
      "Turn off auto update?",
    ),
    "edAListDomains": MessageLookupByLibrary.simpleMessage("Domains"),
    "edAListInRules": MessageLookupByLibrary.simpleMessage("rules"),
    "edAListIps": MessageLookupByLibrary.simpleMessage("IPs"),
    "edAListMixed": MessageLookupByLibrary.simpleMessage("Mixed"),
    "edAListOwnLink": MessageLookupByLibrary.simpleMessage("Own link"),
    "edAListPasted": MessageLookupByLibrary.simpleMessage("Pasted"),
    "edAListUsedIn": m35,
    "edAListsCount": m36,
    "edAListsHint": MessageLookupByLibrary.simpleMessage(
      "A list is a set of domains or IPs from a link. Rules use it through «From a list».",
    ),
    "edALoadFailed": m37,
    "edAMatchWhen": MessageLookupByLibrary.simpleMessage("Match when"),
    "edAMinutes": MessageLookupByLibrary.simpleMessage("Minutes"),
    "edAModeAll": MessageLookupByLibrary.simpleMessage("All"),
    "edAModeAllHint": MessageLookupByLibrary.simpleMessage(
      "Every app goes through the VPN.",
    ),
    "edAModeExcept": MessageLookupByLibrary.simpleMessage("Except"),
    "edAModeExceptHint": MessageLookupByLibrary.simpleMessage(
      "Every app goes through the VPN except the selected ones.",
    ),
    "edAModeSelected": MessageLookupByLibrary.simpleMessage("Selected"),
    "edAModeSelectedHint": MessageLookupByLibrary.simpleMessage(
      "Only the selected apps go through the VPN, the rest bypass it.",
    ),
    "edAModeSwitched": m38,
    "edAMore": MessageLookupByLibrary.simpleMessage("More"),
    "edAMoreExact": MessageLookupByLibrary.simpleMessage("More precisely"),
    "edAMoreExactHint": MessageLookupByLibrary.simpleMessage(
      "Port, network, how to compare",
    ),
    "edAMoreSubtitle": MessageLookupByLibrary.simpleMessage(
      "Override, YAML, export",
    ),
    "edANamesMore": m39,
    "edANamesTwo": m40,
    "edANetAny": MessageLookupByLibrary.simpleMessage("Any"),
    "edANeverUpdated": MessageLookupByLibrary.simpleMessage("Not updated yet"),
    "edANewList": MessageLookupByLibrary.simpleMessage("New list"),
    "edANewRule": MessageLookupByLibrary.simpleMessage("New rule"),
    "edANewScenario": MessageLookupByLibrary.simpleMessage("New scenario"),
    "edANoApps": MessageLookupByLibrary.simpleMessage("No apps found"),
    "edANoLists": MessageLookupByLibrary.simpleMessage(
      "The profile has no lists. Add one on the Lists tab.",
    ),
    "edANoLists2": MessageLookupByLibrary.simpleMessage("No lists yet"),
    "edANoResolve": MessageLookupByLibrary.simpleMessage("Match by IP only"),
    "edANoResolveHint": MessageLookupByLibrary.simpleMessage(
      "Don\'t look up the domain\'s IP",
    ),
    "edANoRules": MessageLookupByLibrary.simpleMessage("No rules yet"),
    "edANoRulesText": MessageLookupByLibrary.simpleMessage(
      "Everything goes where «Everything else» says.",
    ),
    "edANoScenarioForCombined": MessageLookupByLibrary.simpleMessage(
      "A combined rule can\'t go to a scenario",
    ),
    "edANoScenarios": MessageLookupByLibrary.simpleMessage("No scenarios yet"),
    "edANobodyUses": MessageLookupByLibrary.simpleMessage("No app uses it"),
    "edANodes": MessageLookupByLibrary.simpleMessage("Nodes"),
    "edANodesCount": m41,
    "edANotFound": MessageLookupByLibrary.simpleMessage(
      "This profile no longer exists",
    ),
    "edANotUsed": MessageLookupByLibrary.simpleMessage("not used"),
    "edANothingFound": MessageLookupByLibrary.simpleMessage("Nothing found"),
    "edAOpAnd": MessageLookupByLibrary.simpleMessage("All conditions"),
    "edAOpNot": MessageLookupByLibrary.simpleMessage("None"),
    "edAOpOr": MessageLookupByLibrary.simpleMessage("Any condition"),
    "edAOtherType": MessageLookupByLibrary.simpleMessage("Another type…"),
    "edAOverride": MessageLookupByLibrary.simpleMessage("Override"),
    "edAPickApp": MessageLookupByLibrary.simpleMessage("Choose an app"),
    "edAPickCategory": MessageLookupByLibrary.simpleMessage(
      "Choose a category",
    ),
    "edAPickCountry": MessageLookupByLibrary.simpleMessage("Choose a country"),
    "edAPortAny": MessageLookupByLibrary.simpleMessage("Any"),
    "edAPortInvalid": MessageLookupByLibrary.simpleMessage("1 to 65535"),
    "edAPresetAdded": m42,
    "edAPresetLan": MessageLookupByLibrary.simpleMessage("Local network"),
    "edAPresetQuic": MessageLookupByLibrary.simpleMessage("QUIC, STUN, DoT"),
    "edAPresetSystem": MessageLookupByLibrary.simpleMessage("System services"),
    "edAPresetTorrent": MessageLookupByLibrary.simpleMessage("BitTorrent"),
    "edAPresets": MessageLookupByLibrary.simpleMessage("Ready-made"),
    "edAProfileName": MessageLookupByLibrary.simpleMessage("Profile name"),
    "edARename": MessageLookupByLibrary.simpleMessage("Rename"),
    "edAReplaceFile": MessageLookupByLibrary.simpleMessage("Replace file"),
    "edAResetApps": MessageLookupByLibrary.simpleMessage("Reset"),
    "edAResetAppsConfirm": MessageLookupByLibrary.simpleMessage(
      "Every app goes back to what the mode sets.",
    ),
    "edARouteBlock": MessageLookupByLibrary.simpleMessage("Block"),
    "edARouteBlockHint": MessageLookupByLibrary.simpleMessage(
      "The app won\'t reach the network",
    ),
    "edARouteByRules": MessageLookupByLibrary.simpleMessage("By the rules"),
    "edARouteByRulesHint": MessageLookupByLibrary.simpleMessage(
      "As the rules and «Everything else» decide",
    ),
    "edARouteDirectHint": MessageLookupByLibrary.simpleMessage(
      "Directly, without the tunnel",
    ),
    "edARouteDirectly": MessageLookupByLibrary.simpleMessage("Directly"),
    "edARouteDirectlyHint": m43,
    "edARouteGroupHint": MessageLookupByLibrary.simpleMessage(
      "Through this group of the profile",
    ),
    "edARouteSheetCrumb": MessageLookupByLibrary.simpleMessage(
      "Where the app\'s traffic goes",
    ),
    "edARouteVpnHint": MessageLookupByLibrary.simpleMessage(
      "All of the app\'s traffic through the server",
    ),
    "edARuleAdded": MessageLookupByLibrary.simpleMessage("Rule added"),
    "edARuleDeleted": MessageLookupByLibrary.simpleMessage("Rule deleted"),
    "edARuleMoved": MessageLookupByLibrary.simpleMessage("Rule moved"),
    "edARuleRouted": m44,
    "edARules": MessageLookupByLibrary.simpleMessage("Rules"),
    "edARulesCount": m45,
    "edARulesHint": MessageLookupByLibrary.simpleMessage(
      "Checked top to bottom until the first match.",
    ),
    "edASaveFailed": m46,
    "edAScenarioGoes": m47,
    "edAScenarioInUse": m48,
    "edAScenarioMenu": MessageLookupByLibrary.simpleMessage(
      "More: rename, delete",
    ),
    "edAScenarioName": MessageLookupByLibrary.simpleMessage("Scenario name"),
    "edAScenarioRulesHint": m49,
    "edAScenarioSubtitle": m50,
    "edAScenariosCount": m51,
    "edAScenariosHint": MessageLookupByLibrary.simpleMessage(
      "A scenario is a set of rules of its own. It is given to an app or a rule as «Where to».",
    ),
    "edASearch": MessageLookupByLibrary.simpleMessage("Search"),
    "edASearchApps": MessageLookupByLibrary.simpleMessage("Search apps"),
    "edASearchRules": MessageLookupByLibrary.simpleMessage("Search rules"),
    "edASegLists": MessageLookupByLibrary.simpleMessage("Lists"),
    "edASegScenarios": MessageLookupByLibrary.simpleMessage("Scenarios"),
    "edAShowSystem": MessageLookupByLibrary.simpleMessage("Show system apps"),
    "edASpareMatch": m52,
    "edASpareMatchHint": m53,
    "edASrcAddress": MessageLookupByLibrary.simpleMessage("Address"),
    "edASrcList": MessageLookupByLibrary.simpleMessage("From a list"),
    "edASubscription": MessageLookupByLibrary.simpleMessage("Subscription"),
    "edASubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "Subscription link",
    ),
    "edASubscriptionsCount": m54,
    "edASwitch": MessageLookupByLibrary.simpleMessage("Switch"),
    "edATurnOff": MessageLookupByLibrary.simpleMessage("Turn off"),
    "edATypeApp": MessageLookupByLibrary.simpleMessage("App"),
    "edATypeAppPath": MessageLookupByLibrary.simpleMessage("App path"),
    "edATypeAppPathRegex": MessageLookupByLibrary.simpleMessage(
      "App path by regex",
    ),
    "edATypeAppPathWildcard": MessageLookupByLibrary.simpleMessage(
      "App path by mask",
    ),
    "edATypeAppRegex": MessageLookupByLibrary.simpleMessage("App by regex"),
    "edATypeAppWildcard": MessageLookupByLibrary.simpleMessage("App by mask"),
    "edATypeAsn": MessageLookupByLibrary.simpleMessage(
      "Network operator (ASN)",
    ),
    "edATypeChip": MessageLookupByLibrary.simpleMessage("Type"),
    "edATypeComposite": MessageLookupByLibrary.simpleMessage("Combined"),
    "edATypeCountry": MessageLookupByLibrary.simpleMessage("Country"),
    "edATypeDomain": MessageLookupByLibrary.simpleMessage("Domain"),
    "edATypeGeosite": MessageLookupByLibrary.simpleMessage("Geo category"),
    "edATypeIp": MessageLookupByLibrary.simpleMessage("IP range"),
    "edATypeIpSuffix": MessageLookupByLibrary.simpleMessage("IP suffix"),
    "edATypeKeyword": MessageLookupByLibrary.simpleMessage(
      "Word in the address",
    ),
    "edATypeList": MessageLookupByLibrary.simpleMessage("List"),
    "edATypeNetwork": MessageLookupByLibrary.simpleMessage("Network"),
    "edATypeOther": MessageLookupByLibrary.simpleMessage("Rule"),
    "edATypePort": MessageLookupByLibrary.simpleMessage("Port"),
    "edATypeRegex": MessageLookupByLibrary.simpleMessage("Address by regex"),
    "edATypeSrcAsn": MessageLookupByLibrary.simpleMessage(
      "Source operator (ASN)",
    ),
    "edATypeSrcCountry": MessageLookupByLibrary.simpleMessage("Source country"),
    "edATypeSrcIp": MessageLookupByLibrary.simpleMessage("Source IP"),
    "edATypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "Source IP suffix",
    ),
    "edATypeSrcPort": MessageLookupByLibrary.simpleMessage("Source port"),
    "edATypeSuffix": MessageLookupByLibrary.simpleMessage(
      "Domain and subdomains",
    ),
    "edATypeUid": MessageLookupByLibrary.simpleMessage("App user ID (UID)"),
    "edATypeWildcard": MessageLookupByLibrary.simpleMessage("Domain by mask"),
    "edAUpdateFailed": m55,
    "edAUpdateNow": MessageLookupByLibrary.simpleMessage("Update now"),
    "edAUpdatedAgo": m56,
    "edAUrlInvalid": MessageLookupByLibrary.simpleMessage("This isn\'t a link"),
    "edAUrlWarnText": MessageLookupByLibrary.simpleMessage(
      "When it updates, its scenarios, lists and groups are replaced; app routes stay. Add rules that must survive this in More → Override.",
    ),
    "edAUrlWarnTitle": MessageLookupByLibrary.simpleMessage(
      "The subscription replaces some edits",
    ),
    "edAUsedBy": m57,
    "edAUsedByTitle": m58,
    "edAValueInvalid": MessageLookupByLibrary.simpleMessage(
      "Not an address, IP, country or app",
    ),
    "edAValueLabel": MessageLookupByLibrary.simpleMessage(
      "Address, IP, country or app",
    ),
    "edAValueNotType": m59,
    "edAWhat": MessageLookupByLibrary.simpleMessage("What"),
    "edAWhatHint": MessageLookupByLibrary.simpleMessage(
      " · understood from the input, can be changed",
    ),
    "edAWhere": MessageLookupByLibrary.simpleMessage("Where to"),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Edit global rules",
    ),
    "editRule": MessageLookupByLibrary.simpleMessage("Edit rule"),
    "emptyTip": m60,
    "en": MessageLookupByLibrary.simpleMessage("English"),
    "engine": MessageLookupByLibrary.simpleMessage("Engine"),
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Export file"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export Success"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Expressive"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("External fetch"),
    "externalLink": MessageLookupByLibrary.simpleMessage("External link"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Fidelity"),
    "file": MessageLookupByLibrary.simpleMessage("File"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("Directly upload profile"),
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
    "forkOf": m61,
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
    "groupOpen": m62,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Do you want to cache the changes?",
    ),
    "homeActive": MessageLookupByLibrary.simpleMessage("Active"),
    "homeAdd": MessageLookupByLibrary.simpleMessage("Add"),
    "homeAddByLink": MessageLookupByLibrary.simpleMessage("Add by link"),
    "homeAddProfile": MessageLookupByLibrary.simpleMessage("Add profile"),
    "homeAdding": MessageLookupByLibrary.simpleMessage("adding a profile…"),
    "homeAgoDays": m63,
    "homeAgoHours": m64,
    "homeAgoJustNow": MessageLookupByLibrary.simpleMessage("just now"),
    "homeAgoMinutes": m65,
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
    "homeCheckFailedText": m66,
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
    "homeCoreDownloaded": m67,
    "homeCoreFailedTitle": MessageLookupByLibrary.simpleMessage(
      "The core didn\'t start",
    ),
    "homeCoreOpen": MessageLookupByLibrary.simpleMessage("Core"),
    "homeCoreResetBundled": MessageLookupByLibrary.simpleMessage(
      "Back to built-in",
    ),
    "homeCoreRestart": MessageLookupByLibrary.simpleMessage("Restart"),
    "homeDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "homeDeleteActiveText": m68,
    "homeDeleteLastText": MessageLookupByLibrary.simpleMessage(
      "This is the last profile: the VPN turns off.",
    ),
    "homeDeleteText": MessageLookupByLibrary.simpleMessage(
      "The profile and its file are deleted for good.",
    ),
    "homeDeleteTitle": m69,
    "homeDiagnostics": MessageLookupByLibrary.simpleMessage("Diagnostics"),
    "homeDrag": MessageLookupByLibrary.simpleMessage("Drag"),
    "homeEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "homeEmptyProfile": MessageLookupByLibrary.simpleMessage("Empty profile"),
    "homeEmptyProfileHint": MessageLookupByLibrary.simpleMessage(
      "Build nodes and rules yourself",
    ),
    "homeEmptyProfileName": MessageLookupByLibrary.simpleMessage("New profile"),
    "homeErrCheckText": m70,
    "homeErrCheckTextPort": m71,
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
    "homeFirstConnect": m72,
    "homeGroupAuto": MessageLookupByLibrary.simpleMessage("Auto"),
    "homeGroupBalance": MessageLookupByLibrary.simpleMessage("Load balance"),
    "homeGroupFallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "homeGroupManual": MessageLookupByLibrary.simpleMessage("Manual"),
    "homeGroupRelay": MessageLookupByLibrary.simpleMessage("Chain"),
    "homeGroupSection": m73,
    "homeGroups": m74,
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
    "homeNetworkWifi": m75,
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
    "homeNodes": m76,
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
    "homePortWorks": m77,
    "homeProfileActions": m78,
    "homeProfileRefused": m79,
    "homeProfiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "homeQr": MessageLookupByLibrary.simpleMessage("QR code"),
    "homeQrHint": MessageLookupByLibrary.simpleMessage("Scan with the camera"),
    "homeQuota": m80,
    "homeQuotaUntil": m81,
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
    "homeTunnelOnFor": m82,
    "homeUpdate": MessageLookupByLibrary.simpleMessage("Update"),
    "homeUpdateAll": MessageLookupByLibrary.simpleMessage("Update all"),
    "homeUpdateFailed": m83,
    "homeUpdatedAgo": m84,
    "homeUpdatedAgoTitle": m85,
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
    "hoursAgo": m86,
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importFile": MessageLookupByLibrary.simpleMessage("Import from file"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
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
    "ipQualityIntro": m87,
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
    "libDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "libInUse": MessageLookupByLibrary.simpleMessage("In use"),
    "libIncompatibleOld": MessageLookupByLibrary.simpleMessage(
      "Incompatible (older core)",
    ),
    "libInstalledTag": MessageLookupByLibrary.simpleMessage("Installed"),
    "libLoadError": MessageLookupByLibrary.simpleMessage(
      "Failed to load releases",
    ),
    "libLoadFailed": m88,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage(
      "Requires app update",
    ),
    "libNotAttached": m89,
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
    "minutesAgo": m90,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed Port"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "monthsAgo": m91,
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
    "nullTip": m92,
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
    "pinNowVia": m93,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("Back to auto"),
    "pinnedNode": m94,
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "powerConnect": MessageLookupByLibrary.simpleMessage("Connect"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "preferH3": MessageLookupByLibrary.simpleMessage("Prefer H3"),
    "preview": MessageLookupByLibrary.simpleMessage("Preview"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileGroupCount": m95,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "The profile has been modified. Do you want to disable auto update?",
    ),
    "profileNodeCount": m96,
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Profiles sort"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Proxy group"),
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
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Reset to defaults?",
    ),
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
    "routingAddList": MessageLookupByLibrary.simpleMessage("Add list"),
    "routingAddServer": MessageLookupByLibrary.simpleMessage("Add server"),
    "routingAdvanced": MessageLookupByLibrary.simpleMessage("Advanced"),
    "routingApplyFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t apply the change",
    ),
    "routingBehaviorClassical": MessageLookupByLibrary.simpleMessage(
      "Mixed rules",
    ),
    "routingBehaviorDomain": MessageLookupByLibrary.simpleMessage("Domains"),
    "routingBehaviorIpcidr": MessageLookupByLibrary.simpleMessage("IP ranges"),
    "routingCreateGroup": MessageLookupByLibrary.simpleMessage("Create group"),
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "Can\'t delete: it\'s still in use. Remove the reference first.",
    ),
    "routingEditGroup": MessageLookupByLibrary.simpleMessage("Edit group"),
    "routingEditProxy": MessageLookupByLibrary.simpleMessage("Edit server"),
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
    "routingGroupVia": m97,
    "routingGroups": MessageLookupByLibrary.simpleMessage("Groups"),
    "routingImportFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t read that link",
    ),
    "routingListName": MessageLookupByLibrary.simpleMessage("List name"),
    "routingModeSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "Switch mode?",
    ),
    "routingNoGroups": MessageLookupByLibrary.simpleMessage("No groups yet"),
    "routingNoServers": MessageLookupByLibrary.simpleMessage("No servers yet"),
    "routingPasteHint": MessageLookupByLibrary.simpleMessage(
      "One domain per line",
    ),
    "routingProxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "routingRawGroupHint": MessageLookupByLibrary.simpleMessage(
      "This group is advanced; edit it in raw YAML",
    ),
    "routingRules": MessageLookupByLibrary.simpleMessage("Routing rules"),
    "routingServerAdded": MessageLookupByLibrary.simpleMessage("Server added"),
    "routingServerCount": m98,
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
    "ru": MessageLookupByLibrary.simpleMessage("Russian"),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleName": MessageLookupByLibrary.simpleMessage("Rule name"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Rule target"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage("Save changes?"),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "Script mode, use external extension scripts, provide one-click override configuration capability",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "selectedCountTitle": m99,
    "serverHttpError": m100,
    "setAbout": MessageLookupByLibrary.simpleMessage("About"),
    "setAboutResetText": MessageLookupByLibrary.simpleMessage(
      "Automatic update checks and developer mode go back to their defaults.",
    ),
    "setAccentColor": m101,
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
    "setAppVersion": m102,
    "setAppearance": MessageLookupByLibrary.simpleMessage("Appearance"),
    "setAppearanceResetText": MessageLookupByLibrary.simpleMessage(
      "The theme, accent, background, text size and language go back to their defaults.",
    ),
    "setApps": MessageLookupByLibrary.simpleMessage("Apps"),
    "setAppsAll": MessageLookupByLibrary.simpleMessage("All apps"),
    "setAppsExcept": MessageLookupByLibrary.simpleMessage("All except"),
    "setAppsSelected": MessageLookupByLibrary.simpleMessage("Selected"),
    "setAppsSummary": m103,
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
    "setBackupBound": m104,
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
    "setCoreRunningSummary": m105,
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
    "setDnsKeysAll": m106,
    "setDnsKeysCounter": m107,
    "setDnsKeysHint": MessageLookupByLibrary.simpleMessage(
      "Flint replaces only the ticked keys in the profile\'s DNS and takes the rest from the profile. A setting you change is ticked by itself.",
    ),
    "setDnsKeysNone": MessageLookupByLibrary.simpleMessage("Nothing"),
    "setDnsKeysResetText": MessageLookupByLibrary.simpleMessage(
      "Flint stops overriding the profile\'s DNS keys.",
    ),
    "setDnsKeysSome": m108,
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
    "setDnsModeUnsupported": m109,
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
    "setDnsOwn": m110,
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
    "setGeoSource": m111,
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
    "setGeoUpdate": m112,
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
    "setHostsCount": m113,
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
    "setLanDesc": m114,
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
    "setLogSinksDesc": m115,
    "setLogWarning": MessageLookupByLibrary.simpleMessage("Important"),
    "setLogWarningDesc": MessageLookupByLibrary.simpleMessage("warnings too"),
    "setLogging": MessageLookupByLibrary.simpleMessage("Logging"),
    "setLoggingResetText": MessageLookupByLibrary.simpleMessage(
      "Log levels and destinations go back to their defaults.",
    ),
    "setLoggingSummary": m116,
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
    "setMtuCustomValue": m117,
    "setMtuEdit": MessageLookupByLibrary.simpleMessage("Edit the custom MTU"),
    "setMtuHint": MessageLookupByLibrary.simpleMessage(
      "Smaller is safer on mobile networks and tunnels, bigger is faster at home.",
    ),
    "setMtuRange": m118,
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
    "setNetNot": m119,
    "setNetNow": m120,
    "setNetNowDefault": m121,
    "setNetNowRule": m122,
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
    "setNetProfileIs": m123,
    "setNetProfileKeep": MessageLookupByLibrary.simpleMessage("Do not switch"),
    "setNetResume": MessageLookupByLibrary.simpleMessage("Resume automation"),
    "setNetRuleEdit": m124,
    "setNetRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "Rule not recognised",
    ),
    "setNetRuleMatched": MessageLookupByLibrary.simpleMessage("matched"),
    "setNetRuleN": m125,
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
    "setNetRulesOnSummary": m126,
    "setNetRulesResetText": MessageLookupByLibrary.simpleMessage(
      "The rules stay. The master switch and «If nothing matches» go back to their defaults.",
    ),
    "setNetRulesWantLeave": MessageLookupByLibrary.simpleMessage(
      "VPN left as is",
    ),
    "setNetRulesWantOff": MessageLookupByLibrary.simpleMessage("VPN off"),
    "setNetRulesWantOn": MessageLookupByLibrary.simpleMessage("VPN on"),
    "setNetSsid": MessageLookupByLibrary.simpleMessage("Network name (SSID)"),
    "setNetThisNetwork": m127,
    "setNetTieAfter": m128,
    "setNetTieBefore": m129,
    "setNetTurnOff": MessageLookupByLibrary.simpleMessage("Turn off"),
    "setNetTurnOn": MessageLookupByLibrary.simpleMessage("Turn on"),
    "setNetVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "setNetVpnLeave": MessageLookupByLibrary.simpleMessage("VPN as is"),
    "setNetVpnOff": MessageLookupByLibrary.simpleMessage("VPN off"),
    "setNetVpnOn": MessageLookupByLibrary.simpleMessage("VPN on"),
    "setNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "setNetWifiNamed": m130,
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
    "setPasswordText": m131,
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
    "setPicked": m132,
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
    "setProfileUpdated": m133,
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
    "setRulesCount": m134,
    "setRulesDeleteConfirm": m135,
    "setRulesDeleted": m136,
    "setRulesNone": MessageLookupByLibrary.simpleMessage("No rules"),
    "setScriptDeleteConfirm": m137,
    "setScriptEmptyDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing came from the link",
    ),
    "setScriptMissingTargets": m138,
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
    "setScriptRefused": m139,
    "setScriptSync": MessageLookupByLibrary.simpleMessage(
      "Update from the link",
    ),
    "setScriptUpToDate": MessageLookupByLibrary.simpleMessage(
      "The script has not changed",
    ),
    "setScriptUpdated": MessageLookupByLibrary.simpleMessage("Script updated"),
    "setScripts": MessageLookupByLibrary.simpleMessage("Scripts"),
    "setScriptsAdd": MessageLookupByLibrary.simpleMessage("Add a script"),
    "setScriptsCount": m140,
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
    "setSnifferFromFlint": m141,
    "setSnifferFromProfile": m142,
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
    "setSnifferMoreSkips": m143,
    "setSnifferNone": m144,
    "setSnifferOverProfile": m145,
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
    "setSnifferPorts": m146,
    "setSnifferPortsEdit": m147,
    "setSnifferPortsError": MessageLookupByLibrary.simpleMessage(
      "Use ports from 1 to 65535 or ranges like 8080-8880",
    ),
    "setSnifferPortsField": MessageLookupByLibrary.simpleMessage(
      "Ports and ranges",
    ),
    "setSnifferPortsHelp": MessageLookupByLibrary.simpleMessage(
      "Comma-separated, for example 80, 8080-8880",
    ),
    "setSnifferPortsTitle": m148,
    "setSnifferProfileOff": m149,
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
    "setTextScaleValue": m150,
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
    "setTransferDesc": m151,
    "setTunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "setTunnelResetText": MessageLookupByLibrary.simpleMessage(
      "IPv6, DNS hijacking, VPN bypass, stack, MTU and routing go back to their defaults.",
    ),
    "setTunnelSummary": m152,
    "setUaCustomHint": m153,
    "setUaCustomTitle": MessageLookupByLibrary.simpleMessage(
      "Custom User-Agent",
    ),
    "setUaEdit": MessageLookupByLibrary.simpleMessage(
      "Edit the custom User-Agent",
    ),
    "setUaHint": m154,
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
    "setWebdavLastBackup": m155,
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
    "setWorkModePortHint": m156,
    "setWorkModePortShort": MessageLookupByLibrary.simpleMessage("Port only"),
    "setWorkModeResetText": MessageLookupByLibrary.simpleMessage(
      "The mode, ports, LAN access and system proxy go back to their defaults.",
    ),
    "setWorkModeVpn": MessageLookupByLibrary.simpleMessage("VPN — whole phone"),
    "setWorkModeVpnHint": m157,
    "setWorkModeVpnShort": MessageLookupByLibrary.simpleMessage("VPN"),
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
    "srvModeChip": m158,
    "srvModeDirect": MessageLookupByLibrary.simpleMessage("No proxy"),
    "srvModeGlobal": MessageLookupByLibrary.simpleMessage(
      "Everything via proxy",
    ),
    "srvModeRule": MessageLookupByLibrary.simpleMessage("By rules"),
    "srvNodeCount": m159,
    "srvPinNode": m160,
    "srvPinnedLine": m161,
    "srvPinnedVia": m162,
    "srvProviderBusy": MessageLookupByLibrary.simpleMessage(
      "The provider is already updating",
    ),
    "srvProviderDone": m163,
    "srvProviderFromFile": MessageLookupByLibrary.simpleMessage("From file"),
    "srvProviderInline": MessageLookupByLibrary.simpleMessage(
      "built in, nothing to update",
    ),
    "srvProviderLoaded": m164,
    "srvProviderLocal": MessageLookupByLibrary.simpleMessage(
      "local file, nothing to update",
    ),
    "srvProviderNoAnswer": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm the load, so the file was not loaded",
    ),
    "srvProviderNodeCount": m165,
    "srvProviderProfileChanged": MessageLookupByLibrary.simpleMessage(
      "The profile changed, so the file was not loaded",
    ),
    "srvProviderQuota": m166,
    "srvProviderRuleCount": m167,
    "srvProviderUpdate": MessageLookupByLibrary.simpleMessage("Update"),
    "srvProviderUpdateNoAnswer": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm the update",
    ),
    "srvProviderUpdated": m168,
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
    "srvRuleFilePartial": m169,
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
    "srvSearchInGroups": m170,
    "srvShowSelected": MessageLookupByLibrary.simpleMessage(
      "Show the selected node",
    ),
    "srvSort": m171,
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
    "srvUnpinNode": m172,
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
    "subDaysLeft": m173,
    "subExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "subHoursLeft": m174,
    "subRemaining": m175,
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
    "tip": MessageLookupByLibrary.simpleMessage("tip"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("TonalSpot"),
    "tools": MessageLookupByLibrary.simpleMessage("Tools"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy Port"),
    "traffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Traffic usage"),
    "transferConfirm": m176,
    "transferFrom": m177,
    "transferSuccess": MessageLookupByLibrary.simpleMessage("Data transferred"),
    "undo": MessageLookupByLibrary.simpleMessage("undo"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Unknown network error",
    ),
    "unnamed": MessageLookupByLibrary.simpleMessage("Unnamed"),
    "upToDate": MessageLookupByLibrary.simpleMessage("Up to date"),
    "updateAvailable": m178,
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
    "updateToVersion": m179,
    "updates": MessageLookupByLibrary.simpleMessage("Updates"),
    "upload": MessageLookupByLibrary.simpleMessage("Upload"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage(
      "Obtain profile through URL",
    ),
    "urlTip": m180,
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
    "yearsAgo": m181,
    "zh_CN": MessageLookupByLibrary.simpleMessage("Simplified Chinese"),
  };
}
