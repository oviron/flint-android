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

  static String m6(key, name) =>
      "«${name}», ${key}: the regular expression has an error";

  static String m7(name, section) =>
      "the list «${name}» has a type the ${section} settings do not take";

  static String m8(key, name, reason) => "node «${name}», ${key}: ${reason}";

  static String m9(line) => "the rule «${line}» has no target";

  static String m10(group) =>
      "Can\'t delete: group ${group} would be left empty, and rules point to it";

  static String m11(node) =>
      "Can\'t delete: node ${node} connects through the group";

  static String m12(number) =>
      "Can\'t delete: rule ${number} points to the group";

  static String m13(scenario) =>
      "Can\'t delete: scenario ${scenario} points to the group";

  static String m14(section) =>
      "Can\'t delete: the profile\'s ${section} settings use it";

  static String m15(name, node) =>
      "Can\'t delete: node ${node} connects through ${name}";

  static String m16(name) =>
      "Can\'t delete: ${name} is used in «Everything else»";

  static String m17(name, number) =>
      "Can\'t delete: ${name} is used in rule ${number}";

  static String m18(name, scenario) =>
      "Can\'t delete: ${name} is used in scenario ${scenario}";

  static String m19(group) =>
      "Can\'t delete: «Via VPN» rules in Override go through group ${group}";

  static String m20(seconds) => "Checks every ${seconds} s";

  static String m21(profile) => "${profile} · compiled config";

  static String m22(error) => "The core did not accept it: ${error}";

  static String m23(names) => "these refer to each other in a circle: ${names}";

  static String m24(next) =>
      "This is the active profile: ${next} becomes active. This can\'t be undone.";

  static String m25(name) => "Delete ${name}?";

  static String m26(profile) => "Delete ${profile}?";

  static String m27(count) => "Delete (${count})";

  static String m28(name) => "Deleted: ${name}";

  static String m29(name) => "scenario ${name}";

  static String m30(name) => "Duplicate ${name}";

  static String m31(name) => "Copy added: ${name}";

  static String m32(count) =>
      "${Intl.plural(count, one: '1 entry', other: '${count} entries')}";

  static String m33(profile) => "Save ${profile} to a file";

  static String m34(profile) => "${profile} · for this profile";

  static String m35(name) => "from subscription ${name}";

  static String m36(count) =>
      "${Intl.plural(count, one: '1 group', other: '${count} groups')}";

  static String m37(profile) => "Group · ${profile}";

  static String m38(field) => "Hide ${field}";

  static String m39(section) =>
      "This type doesn\'t fit: the profile\'s ${section} settings use the list";

  static String m40(number) =>
      "Can\'t rename: rule ${number} names the list in a way only YAML can change";

  static String m41(scenario) =>
      "Can\'t rename: scenario ${scenario} names the list in a way only YAML can change";

  static String m42(profile) => "${profile} · Rules";

  static String m43(number) => "Can\'t delete: rule ${number} uses the list";

  static String m44(scenario) =>
      "Can\'t delete: scenario ${scenario} uses the list";

  static String m45(name) => "nothing in the profile is called «${name}»";

  static String m46(mode) => "mode ${mode}";

  static String m47(name) => "More: ${name}";

  static String m48(profile) => "to ${profile}";

  static String m49(count) =>
      "${Intl.plural(count, one: '1 node', other: '${count} nodes')}";

  static String m50(profile) => "Node · ${profile}";

  static String m51(count) =>
      "${Intl.plural(count, one: '1 node added', other: '${count} nodes added')}";

  static String m52(mode) => "Your own rules that survive an update · ${mode}";

  static String m53(path) => "path ${path}";

  static String m54(mask) => "Key and short-id: ${mask}";

  static String m55(name) => "Remove ${name} from the group";

  static String m56(count) =>
      "${Intl.plural(count, one: '1 rule deleted', other: '${count} rules deleted')}";

  static String m57(field) => "Show ${field}";

  static String m58(ago) => "Updated ${ago}";

  static String m59(number) => "Rule ${number}";

  static String m60(dest) => "Rules → ${dest}";

  static String m61(name, dest) => "Scenario ${name} → ${dest}";

  static String m62(text, count) => "${text} and ${count} more";

  static String m63(profile) => "${profile} · editing";

  static String m64(label) => "${label} cannot be empty";

  static String m65(label) => "Current ${label} already exists";

  static String m66(upstream) =>
      "Based on ${upstream} (GPL-3.0), modified since 2026 · No warranty";

  static String m67(name) => "Open group ${name}";

  static String m68(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m69(ip) =>
      "Checking will send ${ip} to each service below over HTTPS, so it can look up its ownership, risk and network type.";

  static String m70(version) => "Core ${version}";

  static String m71(version) => "Selected ${version} failed to load";

  static String m72(version) => "Selected ${version} did not attach";

  static String m73(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m74(count) =>
      "${Intl.plural(count, one: '1 month ago', other: '${count} months ago')}";

  static String m75(ssid) => "Wi-Fi «${ssid}»";

  static String m76(label) => "No ${label} yet";

  static String m77(label) => "${label} must be a number";

  static String m78(name) => "now via ${name}";

  static String m79(name) => "Pinned ${name}";

  static String m80(label) => "${label} must be between 1024 and 49151";

  static String m81(count) => "${count} groups";

  static String m82(count) => "${count} nodes";

  static String m83(count) => "${count} rules";

  static String m84(count) => "${count} lists";

  static String m85(count) => "${count} scenarios";

  static String m86(count) => "${count} rules";

  static String m87(count) => "${count} servers";

  static String m88(count) => "${count} items have been selected";

  static String m89(code) => "Server responded with HTTP ${code}";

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
    "edBAdd": MessageLookupByLibrary.simpleMessage("Add"),
    "edBAddByLink": MessageLookupByLibrary.simpleMessage(
      "Paste a link or subscription URL",
    ),
    "edBAddByLinkSub": MessageLookupByLibrary.simpleMessage(
      "vless://, ss://, trojan://… A subscription adds all its nodes",
    ),
    "edBAddByQr": MessageLookupByLibrary.simpleMessage("QR code"),
    "edBAddByQrSub": MessageLookupByLibrary.simpleMessage(
      "Scan with the camera",
    ),
    "edBAddManually": MessageLookupByLibrary.simpleMessage("Manually"),
    "edBAddManuallySub": MessageLookupByLibrary.simpleMessage(
      "Fill in the address, port and keys",
    ),
    "edBAddNode": MessageLookupByLibrary.simpleMessage("Add node"),
    "edBAddSubscription": MessageLookupByLibrary.simpleMessage(
      "Add subscription",
    ),
    "edBAddToGroup": MessageLookupByLibrary.simpleMessage("Add to the group"),
    "edBAlsoNodes": MessageLookupByLibrary.simpleMessage("Also nodes"),
    "edBApplyRefused": MessageLookupByLibrary.simpleMessage(
      "the profile did not start with this change; the previous one keeps running",
    ),
    "edBApplyRefusedKeptNewer": MessageLookupByLibrary.simpleMessage(
      "the profile did not start with this change, and the file was updated meanwhile: the newer file stays",
    ),
    "edBBadFilter": m6,
    "edBBadListKind": m7,
    "edBBadNode": m8,
    "edBBadRule": m9,
    "edBBlockedCascade": m10,
    "edBBlockedGroupChain": m11,
    "edBBlockedGroupFallback": MessageLookupByLibrary.simpleMessage(
      "Can\'t delete: «Everything else» points to the group",
    ),
    "edBBlockedGroupRule": m12,
    "edBBlockedGroupScenario": m13,
    "edBBlockedLast": MessageLookupByLibrary.simpleMessage(
      "Can\'t delete: the profile would be left without nodes or groups",
    ),
    "edBBlockedSection": m14,
    "edBBlockedServerChain": m15,
    "edBBlockedServerFallback": m16,
    "edBBlockedServerRule": m17,
    "edBBlockedServerScenario": m18,
    "edBBlockedVpnRules": m19,
    "edBCheckDefault": MessageLookupByLibrary.simpleMessage(
      "Default check interval",
    ),
    "edBCheckEvery": m20,
    "edBCommaList": MessageLookupByLibrary.simpleMessage(
      "Separate values with commas",
    ),
    "edBCompiledSubtitle": m21,
    "edBContentsDomains": MessageLookupByLibrary.simpleMessage("Domains"),
    "edBContentsDomainsHint": MessageLookupByLibrary.simpleMessage(
      "Each line is a domain; subdomains match too",
    ),
    "edBContentsIpHint": MessageLookupByLibrary.simpleMessage(
      "Each line is an IP address or a subnet",
    ),
    "edBContentsMixed": MessageLookupByLibrary.simpleMessage("Mixed"),
    "edBContentsMixedHint": MessageLookupByLibrary.simpleMessage(
      "Each line is a rule, e.g. DOMAIN-SUFFIX,example.com",
    ),
    "edBCopied": MessageLookupByLibrary.simpleMessage("Copied"),
    "edBCopy": MessageLookupByLibrary.simpleMessage("Copy"),
    "edBCoreRefused": m22,
    "edBCreateGroup": MessageLookupByLibrary.simpleMessage("Create group"),
    "edBCycle": m23,
    "edBDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "edBDeleteActiveProfileText": m24,
    "edBDeleteConfirm": m25,
    "edBDeleteLastProfileText": MessageLookupByLibrary.simpleMessage(
      "This is the only profile: the VPN turns off. This can\'t be undone.",
    ),
    "edBDeleteProfile": MessageLookupByLibrary.simpleMessage("Delete profile"),
    "edBDeleteProfileSubtitle": MessageLookupByLibrary.simpleMessage(
      "Asks for confirmation",
    ),
    "edBDeleteProfileText": MessageLookupByLibrary.simpleMessage(
      "The profile and its settings will be removed. This can\'t be undone.",
    ),
    "edBDeleteProfileTitle": m26,
    "edBDeleteSelected": m27,
    "edBDeleted": m28,
    "edBDestScenario": m29,
    "edBDuplicate": MessageLookupByLibrary.simpleMessage("Duplicate"),
    "edBDuplicateNode": m30,
    "edBDuplicated": m31,
    "edBEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "edBEntryCount": m32,
    "edBErrEntries": MessageLookupByLibrary.simpleMessage(
      "Add at least one entry",
    ),
    "edBErrFilter": MessageLookupByLibrary.simpleMessage(
      "The regular expression has an error",
    ),
    "edBErrLink": MessageLookupByLibrary.simpleMessage("Enter a link"),
    "edBErrName": MessageLookupByLibrary.simpleMessage("Enter a name"),
    "edBErrNameTaken": MessageLookupByLibrary.simpleMessage(
      "This name is taken",
    ),
    "edBErrNoMembers": MessageLookupByLibrary.simpleMessage(
      "Add at least one node",
    ),
    "edBErrNoSubscription": MessageLookupByLibrary.simpleMessage(
      "Add at least one subscription",
    ),
    "edBErrPort": MessageLookupByLibrary.simpleMessage(
      "A port from 1 to 65535",
    ),
    "edBErrRealityKey": MessageLookupByLibrary.simpleMessage(
      "A Reality key is 43 base64url characters",
    ),
    "edBErrRequired": MessageLookupByLibrary.simpleMessage(
      "Needed for this protocol",
    ),
    "edBErrServer": MessageLookupByLibrary.simpleMessage("Enter an address"),
    "edBErrShortId": MessageLookupByLibrary.simpleMessage(
      "A short-id is up to 16 hex digits, an even number",
    ),
    "edBErrSsKey": MessageLookupByLibrary.simpleMessage(
      "The key does not fit this cipher",
    ),
    "edBErrUnsupported": MessageLookupByLibrary.simpleMessage(
      "The core does not know this value",
    ),
    "edBExport": MessageLookupByLibrary.simpleMessage("Export"),
    "edBExportSubtitle": m33,
    "edBExported": MessageLookupByLibrary.simpleMessage("Saved to a file"),
    "edBFieldCipher": MessageLookupByLibrary.simpleMessage("Cipher"),
    "edBFieldCongestion": MessageLookupByLibrary.simpleMessage(
      "Congestion control",
    ),
    "edBFieldDown": MessageLookupByLibrary.simpleMessage("Download speed"),
    "edBFieldFingerprint": MessageLookupByLibrary.simpleMessage("Fingerprint"),
    "edBFieldMode": MessageLookupByLibrary.simpleMessage("Mode"),
    "edBFieldName": MessageLookupByLibrary.simpleMessage("Name"),
    "edBFieldNetwork": MessageLookupByLibrary.simpleMessage("Network"),
    "edBFieldObfs": MessageLookupByLibrary.simpleMessage("Obfuscation"),
    "edBFieldObfsPassword": MessageLookupByLibrary.simpleMessage(
      "Obfuscation password",
    ),
    "edBFieldPacketEncoding": MessageLookupByLibrary.simpleMessage(
      "Packet encoding",
    ),
    "edBFieldPassword": MessageLookupByLibrary.simpleMessage("Password"),
    "edBFieldPath": MessageLookupByLibrary.simpleMessage("Path"),
    "edBFieldPort": MessageLookupByLibrary.simpleMessage("Port"),
    "edBFieldRealityKey": MessageLookupByLibrary.simpleMessage("Public key"),
    "edBFieldServer": MessageLookupByLibrary.simpleMessage("Address"),
    "edBFieldServiceName": MessageLookupByLibrary.simpleMessage("Service name"),
    "edBFieldSkipCert": MessageLookupByLibrary.simpleMessage(
      "Skip certificate check",
    ),
    "edBFieldSni": MessageLookupByLibrary.simpleMessage("Server name (SNI)"),
    "edBFieldType": MessageLookupByLibrary.simpleMessage("Type"),
    "edBFieldUdpRelay": MessageLookupByLibrary.simpleMessage("UDP relay mode"),
    "edBFieldUp": MessageLookupByLibrary.simpleMessage("Upload speed"),
    "edBFind": MessageLookupByLibrary.simpleMessage("Find"),
    "edBFineTune": MessageLookupByLibrary.simpleMessage("Fine-tune"),
    "edBForThisProfile": m34,
    "edBFromSubscription": m35,
    "edBGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Rules for all profiles",
    ),
    "edBGlobalRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "No rules for all profiles yet",
    ),
    "edBGlobalRulesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Settings › Advanced",
    ),
    "edBGroupChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "The group changed since it was opened (a subscription update?). Open it again",
    ),
    "edBGroupCount": m36,
    "edBGroupMember": MessageLookupByLibrary.simpleMessage("group"),
    "edBGroupMenu": MessageLookupByLibrary.simpleMessage(
      "More: duplicate, delete",
    ),
    "edBGroupSubtitle": m37,
    "edBGroupYamlSubtitle": MessageLookupByLibrary.simpleMessage(
      "Group · YAML",
    ),
    "edBGroupsEmpty": MessageLookupByLibrary.simpleMessage("No groups yet"),
    "edBGroupsEmptyText": MessageLookupByLibrary.simpleMessage(
      "A group picks a node for the rules: by itself or by your choice",
    ),
    "edBGroupsTitle": MessageLookupByLibrary.simpleMessage("Groups"),
    "edBHideField": m38,
    "edBHowToPick": MessageLookupByLibrary.simpleMessage("How to pick a node"),
    "edBLinkField": MessageLookupByLibrary.simpleMessage("Link or URL"),
    "edBListByLink": MessageLookupByLibrary.simpleMessage("By link"),
    "edBListChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "The list changed since it was opened (a subscription update?). Open it again",
    ),
    "edBListContents": MessageLookupByLibrary.simpleMessage("What\'s inside"),
    "edBListEntries": MessageLookupByLibrary.simpleMessage("Entries"),
    "edBListEntriesHint": MessageLookupByLibrary.simpleMessage("One per line"),
    "edBListFromFile": MessageLookupByLibrary.simpleMessage("From file"),
    "edBListKindBlocked": m39,
    "edBListLink": MessageLookupByLibrary.simpleMessage("Link"),
    "edBListLoadFile": MessageLookupByLibrary.simpleMessage("Load from file"),
    "edBListLocalFile": MessageLookupByLibrary.simpleMessage(
      "File next to the profile",
    ),
    "edBListLocalFileHint": MessageLookupByLibrary.simpleMessage(
      "Its entries live in the file; here only what is inside can change",
    ),
    "edBListMixedMrs": MessageLookupByLibrary.simpleMessage(
      "An .mrs file holds only domains or only IPs. Pick which",
    ),
    "edBListNotLoaded": MessageLookupByLibrary.simpleMessage(
      "Counted once this profile is connected",
    ),
    "edBListRenameBlockedRule": m40,
    "edBListRenameBlockedScenario": m41,
    "edBListSource": MessageLookupByLibrary.simpleMessage("Source"),
    "edBListSubtitle": m42,
    "edBListTitle": MessageLookupByLibrary.simpleMessage("List"),
    "edBListUsedByRule": m43,
    "edBListUsedByScenario": m44,
    "edBMissingReference": m45,
    "edBModeAuto": MessageLookupByLibrary.simpleMessage("Auto"),
    "edBModeAutoHint": MessageLookupByLibrary.simpleMessage(
      "Picks the node with the lowest latency itself",
    ),
    "edBModeFallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "edBModeFallbackHint": MessageLookupByLibrary.simpleMessage(
      "Takes the first working node, in order",
    ),
    "edBModeManual": MessageLookupByLibrary.simpleMessage("Manual"),
    "edBModeManualHint": MessageLookupByLibrary.simpleMessage(
      "You pick the node on the Servers tab",
    ),
    "edBModeScript": MessageLookupByLibrary.simpleMessage("Script"),
    "edBModeStandard": MessageLookupByLibrary.simpleMessage("Standard"),
    "edBModeValue": m46,
    "edBMoreFor": m47,
    "edBMoreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "edBMoreTitle": MessageLookupByLibrary.simpleMessage("More"),
    "edBMoveDown": MessageLookupByLibrary.simpleMessage("Move down"),
    "edBMoveUp": MessageLookupByLibrary.simpleMessage("Move up"),
    "edBNewGroup": MessageLookupByLibrary.simpleMessage("New group"),
    "edBNewList": MessageLookupByLibrary.simpleMessage("New list"),
    "edBNewNode": MessageLookupByLibrary.simpleMessage("New node"),
    "edBNoSubscriptions": MessageLookupByLibrary.simpleMessage(
      "This profile has no subscriptions",
    ),
    "edBNodeAddCrumb": m48,
    "edBNodeChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "The node changed since it was opened (a subscription update?). Open it again",
    ),
    "edBNodeCount": m49,
    "edBNodeSubtitle": m50,
    "edBNodeYamlSubtitle": MessageLookupByLibrary.simpleMessage("Node · YAML"),
    "edBNodesAdded": m51,
    "edBNodesEmpty": MessageLookupByLibrary.simpleMessage("No nodes yet"),
    "edBNodesEmptyText": MessageLookupByLibrary.simpleMessage(
      "Paste a link or a subscription, or fill in a node by hand",
    ),
    "edBNodesSearchHint": MessageLookupByLibrary.simpleMessage("Search nodes"),
    "edBNodesTitle": MessageLookupByLibrary.simpleMessage("Nodes"),
    "edBNoneYet": MessageLookupByLibrary.simpleMessage("none yet"),
    "edBNotSavedTitle": MessageLookupByLibrary.simpleMessage("Not saved"),
    "edBNotSet": MessageLookupByLibrary.simpleMessage("not set"),
    "edBNotUsed": MessageLookupByLibrary.simpleMessage("Not used yet"),
    "edBNothingFound": MessageLookupByLibrary.simpleMessage("Nothing found"),
    "edBNothingToAdd": MessageLookupByLibrary.simpleMessage(
      "Everything is already in the group",
    ),
    "edBOnUpdateApps": MessageLookupByLibrary.simpleMessage("App routes"),
    "edBOnUpdateReplace": MessageLookupByLibrary.simpleMessage("are replaced"),
    "edBOnUpdateReplaced": MessageLookupByLibrary.simpleMessage(
      "Nodes, groups, rules, scenarios and lists from the subscription, with your edits",
    ),
    "edBOnUpdateRules": MessageLookupByLibrary.simpleMessage(
      "Rules on this screen",
    ),
    "edBOnUpdateStay": MessageLookupByLibrary.simpleMessage("stay"),
    "edBOnUpdateTitle": MessageLookupByLibrary.simpleMessage(
      "When updated by link",
    ),
    "edBOpenNodeYaml": MessageLookupByLibrary.simpleMessage(
      "Open the node\'s YAML",
    ),
    "edBOverride": MessageLookupByLibrary.simpleMessage("Override"),
    "edBOverrideSubtitle": m52,
    "edBOwnRules": MessageLookupByLibrary.simpleMessage("Your rules"),
    "edBPathValue": m53,
    "edBProfileChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "The profile changed while saving. Open it again and repeat the edit",
    ),
    "edBRealitySubtitle": m54,
    "edBRedoStep": MessageLookupByLibrary.simpleMessage("Redo"),
    "edBRefreshList": MessageLookupByLibrary.simpleMessage("Update list"),
    "edBRemoveFromGroup": m55,
    "edBResult": MessageLookupByLibrary.simpleMessage("Result"),
    "edBRuleBadValue": MessageLookupByLibrary.simpleMessage(
      "This doesn\'t fit the type",
    ),
    "edBRuleDeleted": MessageLookupByLibrary.simpleMessage("Rule deleted"),
    "edBRuleEdit": MessageLookupByLibrary.simpleMessage("Rule"),
    "edBRuleMoved": MessageLookupByLibrary.simpleMessage("Rule moved"),
    "edBRuleNew": MessageLookupByLibrary.simpleMessage("New rule"),
    "edBRuleType": MessageLookupByLibrary.simpleMessage("Rule type"),
    "edBRuleValue": MessageLookupByLibrary.simpleMessage(
      "Address, IP, country or app",
    ),
    "edBRuleWhere": MessageLookupByLibrary.simpleMessage("Where to"),
    "edBRulesDeleted": m56,
    "edBSaved": MessageLookupByLibrary.simpleMessage("Saved"),
    "edBScriptHint": MessageLookupByLibrary.simpleMessage(
      "The script gets the assembled config and can change it. The profile itself doesn\'t change.",
    ),
    "edBScriptPickAnother": MessageLookupByLibrary.simpleMessage(
      "The chosen script does not work, so the mode is not on yet. Pick another one",
    ),
    "edBScripts": MessageLookupByLibrary.simpleMessage("Scripts"),
    "edBScriptsEmpty": MessageLookupByLibrary.simpleMessage("No scripts yet"),
    "edBScriptsManage": MessageLookupByLibrary.simpleMessage("Manage scripts"),
    "edBSectionTls": MessageLookupByLibrary.simpleMessage("Encryption"),
    "edBSelect": MessageLookupByLibrary.simpleMessage("Select"),
    "edBSelectAll": MessageLookupByLibrary.simpleMessage("All"),
    "edBShow": MessageLookupByLibrary.simpleMessage("Show"),
    "edBShowField": m57,
    "edBSourcePick": MessageLookupByLibrary.simpleMessage("Pick nodes"),
    "edBSourceSubscription": MessageLookupByLibrary.simpleMessage(
      "From subscription",
    ),
    "edBStandardHint": MessageLookupByLibrary.simpleMessage(
      "Your rules are added to the profile and checked before its own rules. The profile itself doesn\'t change.",
    ),
    "edBSubscriptionsSection": MessageLookupByLibrary.simpleMessage(
      "From subscriptions",
    ),
    "edBTransport": MessageLookupByLibrary.simpleMessage("Transport"),
    "edBUndoConflict": MessageLookupByLibrary.simpleMessage(
      "Can\'t undo: the profile changed since",
    ),
    "edBUndoStep": MessageLookupByLibrary.simpleMessage("Step back"),
    "edBUnknownType": MessageLookupByLibrary.simpleMessage(
      "The form doesn\'t know this protocol: edit the rest of its fields in YAML",
    ),
    "edBUpdatedAgo": m58,
    "edBUsed": MessageLookupByLibrary.simpleMessage("Used"),
    "edBUsedInRule": m59,
    "edBUsedInRules": m60,
    "edBUsedInScenario": m61,
    "edBUsedMore": m62,
    "edBYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "edBYamlEditing": m63,
    "edBYamlMenu": MessageLookupByLibrary.simpleMessage("More: copy, export"),
    "edBYamlNotMap": MessageLookupByLibrary.simpleMessage(
      "Expected a YAML map",
    ),
    "edBYamlSubtitle": MessageLookupByLibrary.simpleMessage(
      "View and edit the whole profile",
    ),
    "edBYamlUpdateWarning": MessageLookupByLibrary.simpleMessage(
      "An update by link overwrites edits. Lasting ones go in ",
    ),
    "edBYamlUpdateWarningLink": MessageLookupByLibrary.simpleMessage(
      "Override",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editRule": MessageLookupByLibrary.simpleMessage("Edit rule"),
    "emptyTip": m64,
    "en": MessageLookupByLibrary.simpleMessage("English"),
    "engine": MessageLookupByLibrary.simpleMessage("Engine"),
    "entries": MessageLookupByLibrary.simpleMessage(" entries"),
    "existsTip": m65,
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
    "forkOf": m66,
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
    "groupNow": MessageLookupByLibrary.simpleMessage("now"),
    "groupOpen": m67,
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
    "hoursAgo": m68,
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
    "ipQualityIntro": m69,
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
    "libCore": m70,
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
    "libLoadFailed": m71,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage(
      "Requires app update",
    ),
    "libNotAttached": m72,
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
    "minutesAgo": m73,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed Port"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "monthsAgo": m74,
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
    "networkRulesNetWifiNamed": m75,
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
    "nullTip": m76,
    "numberTip": m77,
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
    "pinNowVia": m78,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("Back to auto"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "pinnedNode": m79,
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
    "portTip": m80,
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
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Please input a valid interval time format",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Please enter the auto update interval time",
        ),
    "profileGroupCount": m81,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "The profile has been modified. Do you want to disable auto update?",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input the profile name",
    ),
    "profileNodeCount": m82,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input a valid profile URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input the profile URL",
    ),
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
    "routingAddCondition": MessageLookupByLibrary.simpleMessage(
      "Add condition",
    ),
    "routingAddList": MessageLookupByLibrary.simpleMessage("Add list"),
    "routingAddPreset": MessageLookupByLibrary.simpleMessage("Add preset"),
    "routingAddRule": MessageLookupByLibrary.simpleMessage("Add rule"),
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
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "Can\'t delete: it\'s still in use. Remove the reference first.",
    ),
    "routingEverythingElse": MessageLookupByLibrary.simpleMessage(
      "Everything else",
    ),
    "routingGlobalRules": MessageLookupByLibrary.simpleMessage("Global rules"),
    "routingGlobalRulesCount": m83,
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
    "routingGroupTestUrl": MessageLookupByLibrary.simpleMessage(
      "Health-check URL",
    ),
    "routingGroupTolerance": MessageLookupByLibrary.simpleMessage(
      "Tolerance (ms)",
    ),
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
    "routingListByCountry": MessageLookupByLibrary.simpleMessage("By country"),
    "routingListCount": m84,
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
    "routingRename": MessageLookupByLibrary.simpleMessage("Rename"),
    "routingRuleByList": MessageLookupByLibrary.simpleMessage("By list"),
    "routingRuleByMatcher": MessageLookupByLibrary.simpleMessage("By matcher"),
    "routingRuleCombined": MessageLookupByLibrary.simpleMessage(
      "Combined condition",
    ),
    "routingRules": MessageLookupByLibrary.simpleMessage("Routing rules"),
    "routingScenarioCount": m85,
    "routingScenarioName": MessageLookupByLibrary.simpleMessage(
      "Scenario name",
    ),
    "routingScenarioRuleCount": m86,
    "routingScenarios": MessageLookupByLibrary.simpleMessage("Scenarios"),
    "routingSearchHint": MessageLookupByLibrary.simpleMessage("Search"),
    "routingSendTo": MessageLookupByLibrary.simpleMessage("Send to"),
    "routingServerCount": m87,
    "routingSkippedNodes": MessageLookupByLibrary.simpleMessage(
      "Some nodes of an unsupported type were skipped",
    ),
    "routingSourceCountry": MessageLookupByLibrary.simpleMessage("By country"),
    "routingSourceLink": MessageLookupByLibrary.simpleMessage("By link"),
    "routingSourcePaste": MessageLookupByLibrary.simpleMessage("Paste domains"),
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
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Rule providers"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Rule target"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveChanges": MessageLookupByLibrary.simpleMessage(
      "Do you want to save the changes?",
    ),
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage("Save changes?"),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptUpdated": MessageLookupByLibrary.simpleMessage("Script updated"),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "selectedCountTitle": m88,
    "serverHttpError": m89,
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
    "tight": MessageLookupByLibrary.simpleMessage("Tight"),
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
