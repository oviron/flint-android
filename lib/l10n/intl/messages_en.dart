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

  static String m6(app, route) => "${app} → ${route}";

  static String m7(count, group) =>
      "${Intl.plural(count, one: '1 app now goes', other: '${count} apps now go')} through «${group}»: the scenario or group is gone from the subscription";

  static String m8(mode, count) => "${mode} · ${count} changed";

  static String m9(name) => "«${name}» and its rules will be deleted.";

  static String m10(count) => "Every ${count} min";

  static String m11(time) => "Changed ${time}";

  static String m12(count) =>
      "${Intl.plural(count, one: '1 group', other: '${count} groups')}";

  static String m13(word) => "Any address with «${word}»";

  static String m14(names) => "With subdomains: ${names}";

  static String m15(names) => "used in ${names}";

  static String m16(count) =>
      "${Intl.plural(count, one: '1 list', other: '${count} lists')}";

  static String m17(error) => "Couldn\'t read the profile: ${error}";

  static String m18(mode) => "Mode: ${mode}";

  static String m19(names, count) => "${names} and ${count} more";

  static String m20(first, second) => "${first} and ${second}";

  static String m21(count) =>
      "${Intl.plural(count, one: '1 node', other: '${count} nodes')}";

  static String m22(name) => "Added: ${name}";

  static String m23(mode) =>
      "Past the server, but still inside the VPN tunnel. The «${mode}» mode takes an app out of it.";

  static String m24(rule, route) => "${rule} → ${route}";

  static String m25(count) =>
      "${Intl.plural(count, one: '1 rule', other: '${count} rules')}";

  static String m26(error) => "The core didn\'t accept it: ${error}";

  static String m27(names) => "used by ${names}";

  static String m28(names) => "Can\'t delete: it is used by ${names}";

  static String m29(count) =>
      "${Intl.plural(count, one: 'Scenario: 1 rule', other: 'Scenario: ${count} rules')}";

  static String m30(count) =>
      "${Intl.plural(count, one: 'Scenario · 1 rule', other: 'Scenario · ${count} rules')}";

  static String m31(count) =>
      "${Intl.plural(count, one: '1 scenario', other: '${count} scenarios')}";

  static String m32(target) => "there is a spare MATCH: ${target}";

  static String m33(target) =>
      "Spare MATCH: ${target}. It takes the UDP traffic the main one cannot carry; change it in the YAML.";

  static String m34(count) =>
      "${Intl.plural(count, one: '1 subscription', other: '${count} subscriptions')}";

  static String m35(error) => "Couldn\'t update: ${error}";

  static String m36(time) => "Updated ${time}";

  static String m37(names) => "used by ${names}";

  static String m38(names) => "Used by: ${names}";

  static String m39(type) => "Doesn\'t fit «${type}»";

  static String m40(label) => "${label} cannot be empty";

  static String m41(label) => "Current ${label} already exists";

  static String m42(upstream) =>
      "Based on ${upstream} (GPL-3.0), modified since 2026 · No warranty";

  static String m43(name) => "Open group ${name}";

  static String m44(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m45(ip) =>
      "Checking will send ${ip} to each service below over HTTPS, so it can look up its ownership, risk and network type.";

  static String m46(version) => "Core ${version}";

  static String m47(version) => "Selected ${version} failed to load";

  static String m48(version) => "Selected ${version} did not attach";

  static String m49(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m50(count) =>
      "${Intl.plural(count, one: '1 month ago', other: '${count} months ago')}";

  static String m51(ssid) => "Wi-Fi «${ssid}»";

  static String m52(label) => "No ${label} yet";

  static String m53(label) => "${label} must be a number";

  static String m54(name) => "now via ${name}";

  static String m55(name) => "Pinned ${name}";

  static String m56(label) => "${label} must be between 1024 and 49151";

  static String m57(count) => "${count} groups";

  static String m58(count) => "${count} nodes";

  static String m59(source) => "via ${source}";

  static String m60(count) => "${count} servers";

  static String m61(count) => "${count} items have been selected";

  static String m62(code) => "Server responded with HTTP ${code}";

  static String m63(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m64(count) =>
      "${Intl.plural(count, one: '1 hour left', other: '${count} hours left')}";

  static String m65(value) => "${value} left";

  static String m66(app) =>
      "Replace all data here with the data from ${app}? Android permissions are granted per app and will be asked again.";

  static String m67(app) => "Transfer from ${app}";

  static String m68(version) => "Flint ${version} available";

  static String m69(version) => "Update to ${version}";

  static String m70(label) => "${label} must be a url";

  static String m71(count) =>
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
    "coreDesc": MessageLookupByLibrary.simpleMessage(
      "Ports, IPv6, hosts, find-process, geodata loader, test URL",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Core status"),
    "crashReporting": MessageLookupByLibrary.simpleMessage("Crash reporting"),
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
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "For resolving DNS server",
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
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS queries"),
    "dnsQueriesDesc": MessageLookupByLibrary.simpleMessage(
      "Recent DNS lookups handled by the core",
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
    "edAAboveApps": MessageLookupByLibrary.simpleMessage("above app routes"),
    "edAAddCondition": MessageLookupByLibrary.simpleMessage("Add condition"),
    "edAAllApps": MessageLookupByLibrary.simpleMessage("All apps"),
    "edAAllTypes": MessageLookupByLibrary.simpleMessage("What to compare"),
    "edAAllow": MessageLookupByLibrary.simpleMessage("Allow"),
    "edAAppLabel": MessageLookupByLibrary.simpleMessage("App name or package"),
    "edAAppRouted": m6,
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
    "edAAppsRerouted": m7,
    "edAAppsSummary": m8,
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
    "edADeleteScenarioText": m9,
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
    "edAEveryMinutes": m10,
    "edAEveryWeek": MessageLookupByLibrary.simpleMessage("Once a week"),
    "edAEverythingElse": MessageLookupByLibrary.simpleMessage(
      "Everything else",
    ),
    "edAFallThrough": MessageLookupByLibrary.simpleMessage(
      "On to the main rules",
    ),
    "edAFile": MessageLookupByLibrary.simpleMessage("File"),
    "edAFileChanged": m11,
    "edAFix": MessageLookupByLibrary.simpleMessage("Fix"),
    "edAGeoRefused": MessageLookupByLibrary.simpleMessage(
      "the geo database does not know a category or country of the rules",
    ),
    "edAGotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "edAGroups": MessageLookupByLibrary.simpleMessage("Groups"),
    "edAGroupsCount": m12,
    "edAHelpDomain": MessageLookupByLibrary.simpleMessage("Only this domain"),
    "edAHelpKeyword": m13,
    "edAHelpSuffix": MessageLookupByLibrary.simpleMessage("With subdomains"),
    "edAHelpSuffixKnown": m14,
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
    "edAListUsedIn": m15,
    "edAListsCount": m16,
    "edAListsHint": MessageLookupByLibrary.simpleMessage(
      "A list is a set of domains or IPs from a link. Rules use it through «From a list».",
    ),
    "edALoadFailed": m17,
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
    "edAModeSwitched": m18,
    "edAMore": MessageLookupByLibrary.simpleMessage("More"),
    "edAMoreExact": MessageLookupByLibrary.simpleMessage("More precisely"),
    "edAMoreExactHint": MessageLookupByLibrary.simpleMessage(
      "Port, network, how to compare",
    ),
    "edAMoreSubtitle": MessageLookupByLibrary.simpleMessage(
      "Override, YAML, export",
    ),
    "edANamesMore": m19,
    "edANamesTwo": m20,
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
    "edANodesCount": m21,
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
    "edAPresetAdded": m22,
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
    "edARouteDirectlyHint": m23,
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
    "edARuleRouted": m24,
    "edARules": MessageLookupByLibrary.simpleMessage("Rules"),
    "edARulesCount": m25,
    "edARulesHint": MessageLookupByLibrary.simpleMessage(
      "Checked top to bottom until the first match.",
    ),
    "edASaveFailed": m26,
    "edAScenarioGoes": m27,
    "edAScenarioInUse": m28,
    "edAScenarioMenu": MessageLookupByLibrary.simpleMessage(
      "More: rename, delete",
    ),
    "edAScenarioName": MessageLookupByLibrary.simpleMessage("Scenario name"),
    "edAScenarioRulesHint": m29,
    "edAScenarioSubtitle": m30,
    "edAScenariosCount": m31,
    "edAScenariosHint": MessageLookupByLibrary.simpleMessage(
      "A scenario is a set of rules of its own. It is given to an app or a rule as «Where to».",
    ),
    "edASearch": MessageLookupByLibrary.simpleMessage("Search"),
    "edASearchApps": MessageLookupByLibrary.simpleMessage("Search apps"),
    "edASearchRules": MessageLookupByLibrary.simpleMessage("Search rules"),
    "edASegLists": MessageLookupByLibrary.simpleMessage("Lists"),
    "edASegScenarios": MessageLookupByLibrary.simpleMessage("Scenarios"),
    "edAShowSystem": MessageLookupByLibrary.simpleMessage("Show system apps"),
    "edASpareMatch": m32,
    "edASpareMatchHint": m33,
    "edASrcAddress": MessageLookupByLibrary.simpleMessage("Address"),
    "edASrcList": MessageLookupByLibrary.simpleMessage("From a list"),
    "edASubscription": MessageLookupByLibrary.simpleMessage("Subscription"),
    "edASubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "Subscription link",
    ),
    "edASubscriptionsCount": m34,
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
    "edAUpdateFailed": m35,
    "edAUpdateNow": MessageLookupByLibrary.simpleMessage("Update now"),
    "edAUpdatedAgo": m36,
    "edAUrlInvalid": MessageLookupByLibrary.simpleMessage("This isn\'t a link"),
    "edAUrlWarnText": MessageLookupByLibrary.simpleMessage(
      "When it updates, its scenarios, lists and groups are replaced; app routes stay. Add rules that must survive this in More → Override.",
    ),
    "edAUrlWarnTitle": MessageLookupByLibrary.simpleMessage(
      "The subscription replaces some edits",
    ),
    "edAUsedBy": m37,
    "edAUsedByTitle": m38,
    "edAValueInvalid": MessageLookupByLibrary.simpleMessage(
      "Not an address, IP, country or app",
    ),
    "edAValueLabel": MessageLookupByLibrary.simpleMessage(
      "Address, IP, country or app",
    ),
    "edAValueNotType": m39,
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
    "emptyTip": m40,
    "en": MessageLookupByLibrary.simpleMessage("English"),
    "engine": MessageLookupByLibrary.simpleMessage("Engine"),
    "entries": MessageLookupByLibrary.simpleMessage(" entries"),
    "existsTip": m41,
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "expand": MessageLookupByLibrary.simpleMessage("Standard"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Export file"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Export logs"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export Success"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Expressive"),
    "externalFetch": MessageLookupByLibrary.simpleMessage("External fetch"),
    "externalLink": MessageLookupByLibrary.simpleMessage("External link"),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fakeip filter"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fakeip range"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Fidelity"),
    "file": MessageLookupByLibrary.simpleMessage("File"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("Directly upload profile"),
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
    "forkOf": m42,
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
    "groupOpen": m43,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Do you want to cache the changes?",
    ),
    "hideFromRecents": MessageLookupByLibrary.simpleMessage(
      "Hide from recents",
    ),
    "hideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "App icon does not appear in the recent apps list while the app is in background",
    ),
    "host": MessageLookupByLibrary.simpleMessage("Host"),
    "hosts": MessageLookupByLibrary.simpleMessage("Hosts"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("Add Hosts"),
    "hoursAgo": m44,
    "iconStyle": MessageLookupByLibrary.simpleMessage("Icon style"),
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importFile": MessageLookupByLibrary.simpleMessage("Import from file"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "inAppLogBuffer": MessageLookupByLibrary.simpleMessage("In-app log buffer"),
    "inAppLogBufferDesc": MessageLookupByLibrary.simpleMessage(
      "Keep recent events in the Logs view (internal buffer, separate from adb logcat)",
    ),
    "inUse": MessageLookupByLibrary.simpleMessage("In use"),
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
    "ipQualityIntro": m45,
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
    "libCore": m46,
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
    "libLoadFailed": m47,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage(
      "Requires app update",
    ),
    "libNotAttached": m48,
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
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "Back button sends the app to background instead of closing it",
    ),
    "minutesAgo": m49,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed Port"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "monthsAgo": m50,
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
    "networkRulesNetWifiNamed": m51,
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
    "networkType": MessageLookupByLibrary.simpleMessage("Network type"),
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
    "nullTip": m52,
    "numberTip": m53,
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Icon"),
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
    "pinNowVia": m54,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("Back to auto"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "pinnedNode": m55,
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
    "portTip": m56,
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
    "process": MessageLookupByLibrary.simpleMessage("Process"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileGroupCount": m57,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "The profile has been modified. Do you want to disable auto update?",
    ),
    "profileNodeCount": m58,
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Profiles sort"),
    "project": MessageLookupByLibrary.simpleMessage("Project"),
    "providers": MessageLookupByLibrary.simpleMessage("Providers"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("Proxy chains"),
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
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Proxy providers"),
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
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup local data to WebDAV",
    ),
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
    "resetSection": MessageLookupByLibrary.simpleMessage("Reset"),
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
    "routingGroupVia": m59,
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
    "routingServerCount": m60,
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
    "ruleNameOptional": MessageLookupByLibrary.simpleMessage("Name (optional)"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Rule providers"),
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
    "selectedCountTitle": m61,
    "serverHttpError": m62,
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
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "System DNS will be used when turned off",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Stopping VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "subDaysLeft": m63,
    "subExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "subHoursLeft": m64,
    "subRemaining": m65,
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
    "tight": MessageLookupByLibrary.simpleMessage("Tight"),
    "tip": MessageLookupByLibrary.simpleMessage("tip"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("TonalSpot"),
    "tools": MessageLookupByLibrary.simpleMessage("Tools"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy Port"),
    "traffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Traffic usage"),
    "transferConfirm": m66,
    "transferFrom": m67,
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
    "updateAvailable": m68,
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
    "updateToVersion": m69,
    "updates": MessageLookupByLibrary.simpleMessage("Updates"),
    "upload": MessageLookupByLibrary.simpleMessage("Upload"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage(
      "Obtain profile through URL",
    ),
    "urlTip": m70,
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
    "yearsAgo": m71,
    "zh_CN": MessageLookupByLibrary.simpleMessage("Simplified Chinese"),
  };
}
