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
      "${Intl.plural(count, one: 'A report is saved on this phone. Send it so the cause gets fixed? It has no addresses or keys.', other: '${count} reports are saved on this phone. Send them so the cause gets fixed? They have no addresses or keys.')}";

  static String m3(count) =>
      "${Intl.plural(count, one: '1 day ago', other: '${count} days ago')}";

  static String m4(count) =>
      "${Intl.plural(count, one: '1 active', other: '${count} active')}";

  static String m5(rule, profile) =>
      "Adds the rule “${rule}” to ${profile} and applies it at once. You can undo it.";

  static String m6(rule, profile) =>
      "Adds the rule “${rule}” to the Override of ${profile}, so it survives subscription updates, and applies it at once. You can undo it.";

  static String m7(rule, profile) =>
      "Adds the rule “${rule}” to the file of ${profile} and applies it at once. Its override script builds the config, so the rule lasts until the next subscription update. You can undo it.";

  static String m8(rcode) => "no address (${rcode})";

  static String m9(hours, minutes) => "${hours} h ${minutes} min";

  static String m10(minutes, seconds) => "${minutes} min ${seconds} s";

  static String m11(seconds) => "${seconds} s";

  static String m12(count) => "${count} in history";

  static String m13(level) => "Level: ${level}";

  static String m14(memory, ip) => "Memory ${memory} · Local IP ${ip}";

  static String m15(rule) => "Rule added: ${rule}";

  static String m16(rule) =>
      "Rule added until the next subscription update: ${rule}";

  static String m17(error) => "The core did not accept the rule: ${error}";

  static String m18(address) => "Rule for ${address}";

  static String m19(rule) =>
      "Rule saved, but “${rule}” comes first and may catch this address.";

  static String m20(rule) =>
      "It would not take effect: “${rule}” comes first. Change or remove that rule in the profile or in Override.";

  static String m21(order) => "Sort: ${order}";

  static String m22(date) => "started ${date}";

  static String m23(time) => "started today at ${time}";

  static String m24(error) => "Could not undo: ${error}";

  static String m25(app, route) => "${app} → ${route}";

  static String m26(count, group) =>
      "${Intl.plural(count, one: '1 app now goes', other: '${count} apps now go')} through “${group}”: the scenario or group is gone from the subscription";

  static String m27(mode, count) => "${mode} · ${count} changed";

  static String m28(name) => "“${name}” and its rules will be deleted.";

  static String m29(count) => "Every ${count} min";

  static String m30(time) => "Changed ${time}";

  static String m31(count) =>
      "${Intl.plural(count, one: '1 group', other: '${count} groups')}";

  static String m32(word) => "Any address with “${word}”";

  static String m33(names) => "With subdomains: ${names}";

  static String m34(names) => "used in ${names}";

  static String m35(count) =>
      "${Intl.plural(count, one: '1 list', other: '${count} lists')}";

  static String m36(error) => "Couldn\'t read the profile: ${error}";

  static String m37(mode) => "Mode: ${mode}";

  static String m38(names, count) => "${names} and ${count} more";

  static String m39(first, second) => "${first} and ${second}";

  static String m40(count) =>
      "${Intl.plural(count, one: '1 node', other: '${count} nodes')}";

  static String m41(reason) => "Not updated: ${reason}";

  static String m42(reason, time) =>
      "Not updated: ${reason} · last updated ${time}";

  static String m43(name) => "Added: ${name}";

  static String m44(mode) =>
      "Past the server, but still inside the VPN tunnel. The “${mode}” mode takes an app out of it.";

  static String m45(rule, route) => "${rule} → ${route}";

  static String m46(count) =>
      "${Intl.plural(count, one: '1 rule', other: '${count} rules')}";

  static String m47(names) => "used by ${names}";

  static String m48(names) => "Can\'t delete: it is used by ${names}";

  static String m49(count) =>
      "${Intl.plural(count, one: 'Scenario: 1 rule', other: 'Scenario: ${count} rules')}";

  static String m50(count) =>
      "${Intl.plural(count, one: 'Scenario · 1 rule', other: 'Scenario · ${count} rules')}";

  static String m51(count) =>
      "${Intl.plural(count, one: '1 scenario', other: '${count} scenarios')}";

  static String m52(section) =>
      "The “${section}” section of this profile uses YAML anchors. Change it in the YAML editor";

  static String m53(section) =>
      "The “${section}” section couldn\'t be written. Change it in the YAML editor";

  static String m54(target) => "there is a spare MATCH: ${target}";

  static String m55(target) =>
      "Spare MATCH: ${target}. It takes the UDP traffic the main one cannot carry; change it in the YAML.";

  static String m56(count) =>
      "${Intl.plural(count, one: '1 subscription', other: '${count} subscriptions')}";

  static String m57(error) => "Couldn\'t update: ${error}";

  static String m58(time) => "Updated ${time}";

  static String m59(names) => "used by ${names}";

  static String m60(names) => "Used by: ${names}";

  static String m61(type) => "Doesn\'t fit “${type}”";

  static String m62(key, name) =>
      "“${name}”, ${key}: the regular expression has an error";

  static String m63(name, section) =>
      "the list “${name}” has a type the ${section} settings do not take";

  static String m64(key, name, reason) => "node “${name}”, ${key}: ${reason}";

  static String m65(line) => "the rule “${line}” has no target";

  static String m66(group) =>
      "Can\'t delete: group ${group} would be left empty, and rules point to it";

  static String m67(node) =>
      "Can\'t delete: node ${node} connects through the group";

  static String m68(number) =>
      "Can\'t delete: rule ${number} points to the group";

  static String m69(scenario) =>
      "Can\'t delete: scenario ${scenario} points to the group";

  static String m70(section) =>
      "Can\'t delete: the profile\'s ${section} settings use it";

  static String m71(name, node) =>
      "Can\'t delete: node ${node} connects through ${name}";

  static String m72(name) =>
      "Can\'t delete: ${name} is used in “Everything else”";

  static String m73(name, number) =>
      "Can\'t delete: ${name} is used in rule ${number}";

  static String m74(name, scenario) =>
      "Can\'t delete: ${name} is used in scenario ${scenario}";

  static String m75(group) =>
      "Can\'t delete: “Via VPN” rules in Override go through group ${group}";

  static String m76(seconds) => "Checks every ${seconds} s";

  static String m77(profile) => "${profile} · compiled config";

  static String m78(error) => "The core did not accept it: ${error}";

  static String m79(names) => "these refer to each other in a circle: ${names}";

  static String m80(next) =>
      "This is the active profile: ${next} becomes active. This can\'t be undone.";

  static String m81(name) => "Delete ${name}?";

  static String m82(profile) => "Delete ${profile}?";

  static String m83(count) => "Delete (${count})";

  static String m84(name) => "Deleted: ${name}";

  static String m85(name) => "scenario ${name}";

  static String m86(name) => "Duplicate ${name}";

  static String m87(name) => "Copy added: ${name}";

  static String m88(count) =>
      "${Intl.plural(count, one: '1 entry', other: '${count} entries')}";

  static String m89(profile) => "Save ${profile} to a file";

  static String m90(key, name) =>
      "“${name}”, ${key}: the core did not answer, so the regular expression was not checked";

  static String m91(profile) => "${profile} · for this profile";

  static String m92(name) => "from subscription ${name}";

  static String m93(count) =>
      "${Intl.plural(count, one: '1 group', other: '${count} groups')}";

  static String m94(name, groups) =>
      "“${name}” is in the groups ${groups}. Delete it and take it out of them?";

  static String m95(profile) => "Group · ${profile}";

  static String m96(field) => "Hide ${field}";

  static String m97(section) =>
      "This type doesn\'t fit: the profile\'s ${section} settings use the list";

  static String m98(number) =>
      "Can\'t rename: rule ${number} names the list in a way only YAML can change";

  static String m99(scenario) =>
      "Can\'t rename: scenario ${scenario} names the list in a way only YAML can change";

  static String m100(profile) => "${profile} · Rules";

  static String m101(number) => "Can\'t delete: rule ${number} uses the list";

  static String m102(scenario) =>
      "Can\'t delete: scenario ${scenario} uses the list";

  static String m103(name) => "nothing in the profile is called “${name}”";

  static String m104(mode) => "mode ${mode}";

  static String m105(name) => "More: ${name}";

  static String m106(profile) => "to ${profile}";

  static String m107(count) =>
      "${Intl.plural(count, one: '1 node', other: '${count} nodes')}";

  static String m108(profile) => "Node · ${profile}";

  static String m109(count) =>
      "${Intl.plural(count, one: '1 node added', other: '${count} nodes added')}";

  static String m110(mode) => "Your own rules that survive an update · ${mode}";

  static String m111(path) => "path ${path}";

  static String m112(mask) => "Key and short-id: ${mask}";

  static String m113(name) => "Remove ${name} from the group";

  static String m114(count) =>
      "${Intl.plural(count, one: '1 rule deleted', other: '${count} rules deleted')}";

  static String m115(field) => "Show ${field}";

  static String m116(error) =>
      "The subscription is saved but did not download (${error})";

  static String m117(ago) => "Updated ${ago}";

  static String m118(number) => "Rule ${number}";

  static String m119(dest) => "Rules → ${dest}";

  static String m120(name, dest) => "Scenario ${name} → ${dest}";

  static String m121(text, count) => "${text} and ${count} more";

  static String m122(profile) => "${profile} · editing";

  static String m123(line) =>
      "Line ${line} has a tag and no value after it: add the value in quotes";

  static String m124(line) =>
      "The value on line ${line} begins with “!”: put it in quotes";

  static String m125(line, column) =>
      "YAML error: line ${line}, column ${column}";

  static String m126(size) => "The file is too large to open (over ${size})";

  static String m127(upstream) =>
      "Based on ${upstream} (GPL-3.0), modified since 2026 · No warranty";

  static String m128(names) =>
      "The ${names} database is not on the device and could not be downloaded. Connect to the internet or import it from a file in Settings → Geo databases";

  static String m129(message) =>
      "A geo database could not be read (${message}). Update the databases in Settings → Geo databases";

  static String m130(name) => "Open group ${name}";

  static String m131(name) => "Server ${name} didn\'t answer.";

  static String m132(version) => "Running core ${version} (downloaded).";

  static String m133(next) =>
      "This is the active profile. ${next} becomes active.";

  static String m134(name) => "Delete ${name}?";

  static String m135(name) =>
      "The tunnel came up, but ${name} didn\'t answer. The profile is saved; you can retry later.";

  static String m136(name) =>
      "The proxy port is working, but ${name} didn\'t answer. The profile is saved; you can retry later.";

  static String m137(name) =>
      "The core reaches ${name}, but the phone\'s traffic does not pass through the tunnel.";

  static String m138(name) => "First connection to ${name}";

  static String m139(name) => "Group ${name}";

  static String m140(count) =>
      "${Intl.plural(count, one: '${count} group', other: '${count} groups')}";

  static String m141(name) => "Wi‑Fi ${name}";

  static String m142(count) =>
      "${Intl.plural(count, one: '${count} node', other: '${count} nodes')}";

  static String m143(port) => "Port ${port} is taken by another program";

  static String m144(port) => "Port ${port} is working";

  static String m145(name) => "Actions for ${name}";

  static String m146(reason, kept) =>
      "The core didn\'t accept the profile: ${reason} · ${kept} stays";

  static String m147(used, total) => "${used} of ${total}";

  static String m148(date) => "until ${date}";

  static String m149(time) => "Tunnel on · ${time}";

  static String m150(reason) => "Not updated: ${reason}";

  static String m151(when) => "updated ${when}";

  static String m152(when) => "Updated ${when}";

  static String m153(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m154(ip) =>
      "Checking will send ${ip} to each service below over HTTPS, so it can look up its ownership, risk and network type.";

  static String m155(version) => "Selected ${version} failed to load";

  static String m156(version) => "Selected ${version} did not attach";

  static String m157(reason) => "This link was not imported: ${reason}";

  static String m158(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m159(count) =>
      "${Intl.plural(count, one: '1 month ago', other: '${count} months ago')}";

  static String m160(label) => "No ${label} yet";

  static String m161(name) => "now via ${name}";

  static String m162(name) => "Pinned ${name}";

  static String m163(count) => "and ${count} more";

  static String m164(reason) =>
      "A restore was cut off and could not be finished, so the data is half restored: ${reason}. Start the app again to finish it.";

  static String m165(list, error) =>
      "The list “${list}” did not download (${error}): the rule uses the built-in database until it does";

  static String m166(list) =>
      "There is no list “${list}” in the catalogue: the rule uses the built-in database";

  static String m167(code) => "Server responded with HTTP ${code}";

  static String m168(reasons) => "Some servers were skipped:\n${reasons}";

  static String m169(name) => "Colour: ${name}";

  static String m170(version) => "Version ${version}";

  static String m171(mode, count) => "${mode} · ${count} changed";

  static String m172(host) => "WebDAV: ${host}";

  static String m173(version) => "${version} · running";

  static String m174(count) =>
      "${Intl.plural(count, one: 'The 1 key', other: 'All ${count} keys')}";

  static String m175(count, total) => "DNS · ${count} of ${total} ticked";

  static String m176(count, total) => "${count} of ${total}";

  static String m177(mode) =>
      "The core does not support the “${mode}” mode, so fakeIp runs. Pick a mode.";

  static String m178(mode) => "Own · ${mode}";

  static String m179(name) => "Import ${name} from a file";

  static String m180(names) =>
      "This GeoSite file lacks categories the profile uses: ${names}";

  static String m181(name, reason) =>
      "The imported ${name} did not work (${reason}); the previous one is back";

  static String m182(name) => "This file is not a ${name} database";

  static String m183(name) => "${name} imported";

  static String m184(source) =>
      "Source: ${source}. Tap a database to change its address.";

  static String m185(names) =>
      "“Via VPN” has nowhere to go in profiles without groups: ${names}. Pick “Bypass VPN” or “Block” for a rule of every profile.";

  static String m186(count) =>
      "${Intl.plural(count, one: '1 address', other: '${count} addresses')}";

  static String m187(address) => "Other devices can connect to ${address}";

  static String m188(level) => "${level}, but no more than chosen above";

  static String m189(level) => "Core: ${level}";

  static String m190(mtu) => "Custom · ${mtu}";

  static String m191(min, max) => "From ${min} to ${max}";

  static String m192(condition) => "not ${condition}";

  static String m193(network) => "Now: ${network}";

  static String m194(action) => "Nothing matched: ${action}";

  static String m195(number, action) => "Rule ${number}: ${action}";

  static String m196(name) => "Profile ${name}";

  static String m197(number) => "Edit rule ${number}";

  static String m198(number) => "Rule ${number}";

  static String m199(state) => "On · now: ${state}";

  static String m200(network) => "This network: ${network}";

  static String m201(number) =>
      "As specific as rule ${number}: that one is above and checked first";

  static String m202(number) =>
      "As specific as rule ${number}: this one is above and checked first";

  static String m203(ssid) => "Wi-Fi ${ssid}";

  static String m204(port) =>
      "Flint sets a password itself so other apps cannot use the port unasked. Enter these in the app you set up to use 127.0.0.1:${port}.";

  static String m205(count) => "Selected: ${count}";

  static String m206(time) => "Updated ${time}";

  static String m207(reason) =>
      "Data restored, but the core did not take it and keeps the previous config: ${reason}";

  static String m208(count) =>
      "${Intl.plural(count, one: '1 rule', other: '${count} rules')}";

  static String m209(count) =>
      "${Intl.plural(count, one: 'Delete 1 rule?', other: 'Delete ${count} rules?')}";

  static String m210(count) =>
      "${Intl.plural(count, one: '1 rule deleted', other: '${count} rules deleted')}";

  static String m211(name) => "Delete the script “${name}”?";

  static String m212(names) =>
      "The config lacks groups or proxies the rules point to: ${names}";

  static String m213(error) =>
      "The new version of the script failed the check, so the old one stays: ${error}";

  static String m214(count) =>
      "${Intl.plural(count, one: '1 script', other: '${count} scripts')}";

  static String m215(profile) =>
      "The YAML of ${profile} sets no site detection, so Flint\'s setting runs";

  static String m216(profile) =>
      "The YAML of ${profile} sets its own site detection, and it runs";

  static String m217(count) => "exceptions: ${count}";

  static String m218(profile) =>
      "Site detection is off: the YAML of ${profile} has none either";

  static String m219(profile) =>
      "The YAML of ${profile} sets its own site detection; Flint replaces it";

  static String m220(ports) => "Ports ${ports}";

  static String m221(protocol) => "${protocol}: edit ports";

  static String m222(protocol) => "${protocol} ports";

  static String m223(profile) =>
      "The YAML of ${profile} turns site detection off, and Flint leaves it off";

  static String m224(percent) => "Now ${percent}%";

  static String m225(app) => "From ${app} on this phone";

  static String m226(stack, mtu) => "Stack ${stack} · MTU ${mtu}";

  static String m227(value) => "Custom: ${value}";

  static String m228(verge, cfw) =>
      "Sent when updating subscriptions and providers. Verge is ${verge}, CFW is ${cfw}.";

  static String m229(time) => "Last backup: ${time}";

  static String m230(port) =>
      "Only apps set up to use 127.0.0.1:${port} go through Flint. Everything else goes direct.";

  static String m231(port) =>
      "All phone traffic goes through Flint. In “Port only” mode only apps set up to use 127.0.0.1:${port} do.";

  static String m232(size) => "${size}/s";

  static String m233(mode) => "Routing mode: ${mode}";

  static String m234(count) =>
      "${Intl.plural(count, one: '1 node', other: '${count} nodes')}";

  static String m235(name) => "Pin ${name}";

  static String m236(pin) => "pinned ${pin}";

  static String m237(pin, now) => "pinned ${pin} · going via ${now}";

  static String m238(name) => "${name} updated";

  static String m239(name) => "${name} loaded from file";

  static String m240(count, n) =>
      "${Intl.plural(count, one: '1 node', other: '${n} nodes')}";

  static String m241(used, total, left) => "${used} of ${total} · ${left} left";

  static String m242(count, n) =>
      "${Intl.plural(count, one: '1 entry', other: '${n} entries')}";

  static String m243(ago) => "updated ${ago}";

  static String m244(held, total) =>
      "The core took ${held} of ${total} rules, so the file was not loaded and the previous one is back";

  static String m245(count) =>
      "${Intl.plural(count, one: 'in 1 group', other: 'in ${count} groups')}";

  static String m246(order) => "Sort: ${order}";

  static String m247(name) => "Unpin ${name}";

  static String m248(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m249(count) =>
      "${Intl.plural(count, one: '1 hour left', other: '${count} hours left')}";

  static String m250(app) =>
      "Replace all data here with the data from ${app}? Android permissions are granted per app and will be asked again.";

  static String m251(app) => "Transfer from ${app}";

  static String m252(error) => "The tunnel did not start: ${error}";

  static String m253(version) => "Flint ${version} available";

  static String m254(need, have) =>
      "This version needs Android ${need}; your device has Android ${have}. Flint keeps working on this version.";

  static String m255(version) => "Update to ${version}";

  static String m256(count) =>
      "${Intl.plural(count, one: '1 year ago', other: '${count} years ago')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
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
    "agree": MessageLookupByLibrary.simpleMessage("Agree"),
    "allApplications": MessageLookupByLibrary.simpleMessage("All applications"),
    "appRoutingDanglingTargets": m0,
    "appRoutingRulesReapplied": m1,
    "autoCheckUpdates": MessageLookupByLibrary.simpleMessage(
      "Check automatically",
    ),
    "autoCheckUpdatesDesc": MessageLookupByLibrary.simpleMessage(
      "Check GitHub releases once a day",
    ),
    "backgroundLocationRationale": MessageLookupByLibrary.simpleMessage(
      "To switch automatically while the app is in the background, allow location access all the time.",
    ),
    "backupFromNewerApp": MessageLookupByLibrary.simpleMessage(
      "The backup comes from a newer version of the app; update this one first",
    ),
    "backupNoRoom": MessageLookupByLibrary.simpleMessage(
      "The backup could not be written out on this device. Free some storage and try again",
    ),
    "backupUnsupported": MessageLookupByLibrary.simpleMessage(
      "This backup is from FlClash or another app Flint does not restore",
    ),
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
    "codeFindCase": MessageLookupByLibrary.simpleMessage("Match case"),
    "codeFindNext": MessageLookupByLibrary.simpleMessage("Next match"),
    "codeFindPrevious": MessageLookupByLibrary.simpleMessage("Previous match"),
    "codeFindRegex": MessageLookupByLibrary.simpleMessage("Regular expression"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to force crash the core?",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
    "content": MessageLookupByLibrary.simpleMessage("Content"),
    "copy": MessageLookupByLibrary.simpleMessage("Copy"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copy success"),
    "core": MessageLookupByLibrary.simpleMessage("Core"),
    "coreServiceDisconnected": MessageLookupByLibrary.simpleMessage(
      "The core\'s process stopped",
    ),
    "crashCardDismiss": MessageLookupByLibrary.simpleMessage("Don\'t send"),
    "crashCardSend": MessageLookupByLibrary.simpleMessage("Send"),
    "crashCardText": m2,
    "crashCardTitle": MessageLookupByLibrary.simpleMessage(
      "Flint stopped unexpectedly",
    ),
    "crashTest": MessageLookupByLibrary.simpleMessage("Crash test"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "cut": MessageLookupByLibrary.simpleMessage("Cut"),
    "daysAgo": m3,
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Android mihomo proxy client. Open source, no ads, no telemetry.",
    ),
    "detectionTimeout": MessageLookupByLibrary.simpleMessage("timeout"),
    "developerMode": MessageLookupByLibrary.simpleMessage("Developer mode"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Developer mode is enabled.",
    ),
    "diagActiveCount": m4,
    "diagAddRuleHint": m5,
    "diagAddRuleHintOverride": m6,
    "diagAddRuleHintUntilUpdate": m7,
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
    "diagAutoScroll": MessageLookupByLibrary.simpleMessage("Auto-scroll"),
    "diagBatteryText": MessageLookupByLibrary.simpleMessage(
      "The system bills tunnelled traffic to the app it came from, and Flint releases its wake lock 20 s after the screen goes off. The numbers here come from the system\'s own counters.",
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
    "diagCoreOwnConnection": MessageLookupByLibrary.simpleMessage(
      "This is the core\'s own connection (DNS, lists, subscriptions): a rule for its address would only cut the core off.",
    ),
    "diagDnsClear": MessageLookupByLibrary.simpleMessage("Clear the DNS log"),
    "diagDnsEmptyText": MessageLookupByLibrary.simpleMessage(
      "Queries show up once the core resolves names.",
    ),
    "diagDnsEmptyTitle": MessageLookupByLibrary.simpleMessage("No DNS queries"),
    "diagDnsFail": MessageLookupByLibrary.simpleMessage("no response"),
    "diagDnsMode": MessageLookupByLibrary.simpleMessage("DNS mode"),
    "diagDnsNoAddress": m8,
    "diagDnsOk": MessageLookupByLibrary.simpleMessage("responds"),
    "diagDnsTitle": MessageLookupByLibrary.simpleMessage("DNS"),
    "diagDurationHours": m9,
    "diagDurationMinutes": m10,
    "diagDurationSeconds": m11,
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
    "diagHistoryCount": m12,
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
    "diagLogLevel": m13,
    "diagLogsEmpty": MessageLookupByLibrary.simpleMessage("No log lines yet"),
    "diagLogsEnable": MessageLookupByLibrary.simpleMessage("Turn on"),
    "diagLogsOffText": MessageLookupByLibrary.simpleMessage(
      "Turn it on to see what the core is doing. The level of detail and writing to a file are in Logging.",
    ),
    "diagLogsOffTitle": MessageLookupByLibrary.simpleMessage("Logging is off"),
    "diagMemoryAndIp": m14,
    "diagModeDirect": MessageLookupByLibrary.simpleMessage(
      "In “No proxy” mode the profile\'s rules do not apply. Add a rule for this address in “By rules” mode.",
    ),
    "diagModeGlobal": MessageLookupByLibrary.simpleMessage(
      "In “All through proxy” mode the profile\'s rules do not apply. Add a rule for this address in “By rules” mode.",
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
    "diagRuleAdded": m15,
    "diagRuleAddedUntilUpdate": m16,
    "diagRuleFailed": m17,
    "diagRuleFor": m18,
    "diagRuleMaybe": m19,
    "diagRuleMissing": MessageLookupByLibrary.simpleMessage(
      "The rule did not reach the core\'s config: the profile\'s override script leaves it out.",
    ),
    "diagRuleShadowed": m20,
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
    "diagSortTooltip": m21,
    "diagSortTraffic": MessageLookupByLibrary.simpleMessage("By traffic"),
    "diagStartedOn": m22,
    "diagStartedToday": m23,
    "diagThisAddress": MessageLookupByLibrary.simpleMessage("This address"),
    "diagToNewest": MessageLookupByLibrary.simpleMessage("To new entries"),
    "diagTraffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "diagUndoFailed": m24,
    "diagVpnOff": MessageLookupByLibrary.simpleMessage("VPN is off"),
    "diagnostics": MessageLookupByLibrary.simpleMessage("Diagnostics"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Disclaimer"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Flint is free and open-source software licensed under GNU GPL-3.0 and is provided as-is without any warranty. You are responsible for complying with applicable laws.",
    ),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage(
      "Do you want to pass",
    ),
    "edAAboveApps": MessageLookupByLibrary.simpleMessage("above app routes"),
    "edAAddCondition": MessageLookupByLibrary.simpleMessage("Add condition"),
    "edAAllApps": MessageLookupByLibrary.simpleMessage("All apps"),
    "edAAllTypes": MessageLookupByLibrary.simpleMessage("What to compare"),
    "edAAllow": MessageLookupByLibrary.simpleMessage("Allow"),
    "edAAppLabel": MessageLookupByLibrary.simpleMessage("App name or package"),
    "edAAppRouted": m25,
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
    "edAAppsRerouted": m26,
    "edAAppsSummary": m27,
    "edAAutoUpdate": MessageLookupByLibrary.simpleMessage("Update by itself"),
    "edAAutoUpdateOff": MessageLookupByLibrary.simpleMessage("Off"),
    "edABothText": MessageLookupByLibrary.simpleMessage(
      "The profile has both “only these” and “except these” apps. It works as “only these” without the excluded ones. Fix it to edit.",
    ),
    "edABothTitle": MessageLookupByLibrary.simpleMessage(
      "Both app lists are set",
    ),
    "edAChangeInApps": MessageLookupByLibrary.simpleMessage("Change in “Apps”"),
    "edAChanged": MessageLookupByLibrary.simpleMessage("Changed"),
    "edACmpDomain": MessageLookupByLibrary.simpleMessage("Only this domain"),
    "edACmpKeyword": MessageLookupByLibrary.simpleMessage("Contains the word"),
    "edACmpRegex": MessageLookupByLibrary.simpleMessage("Regex"),
    "edACmpSuffix": MessageLookupByLibrary.simpleMessage("With subdomains"),
    "edACompareAs": MessageLookupByLibrary.simpleMessage(
      "How to compare the address",
    ),
    "edACountryDE": MessageLookupByLibrary.simpleMessage("Germany"),
    "edACountryFI": MessageLookupByLibrary.simpleMessage("Finland"),
    "edACountryFR": MessageLookupByLibrary.simpleMessage("France"),
    "edACountryGB": MessageLookupByLibrary.simpleMessage("United Kingdom"),
    "edACountryJP": MessageLookupByLibrary.simpleMessage("Japan"),
    "edACountryNL": MessageLookupByLibrary.simpleMessage("Netherlands"),
    "edACountryRU": MessageLookupByLibrary.simpleMessage("Russia"),
    "edACountrySE": MessageLookupByLibrary.simpleMessage("Sweden"),
    "edACountrySG": MessageLookupByLibrary.simpleMessage("Singapore"),
    "edACountryTR": MessageLookupByLibrary.simpleMessage("Türkiye"),
    "edACountryUS": MessageLookupByLibrary.simpleMessage("United States"),
    "edACreate": MessageLookupByLibrary.simpleMessage("Create"),
    "edACustomInterval": MessageLookupByLibrary.simpleMessage(
      "Another interval…",
    ),
    "edADeleteRule": MessageLookupByLibrary.simpleMessage("Delete rule"),
    "edADeleteScenario": MessageLookupByLibrary.simpleMessage(
      "Delete scenario",
    ),
    "edADeleteScenarioText": m28,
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
    "edAEveryMinutes": m29,
    "edAEveryWeek": MessageLookupByLibrary.simpleMessage("Once a week"),
    "edAEverythingElse": MessageLookupByLibrary.simpleMessage(
      "Everything else",
    ),
    "edAFallThrough": MessageLookupByLibrary.simpleMessage(
      "On to the main rules",
    ),
    "edAFile": MessageLookupByLibrary.simpleMessage("File"),
    "edAFileChanged": m30,
    "edAFix": MessageLookupByLibrary.simpleMessage("Fix"),
    "edAGeoRefused": MessageLookupByLibrary.simpleMessage(
      "the geo database does not know a category or country of the rules",
    ),
    "edAGotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "edAGroups": MessageLookupByLibrary.simpleMessage("Groups"),
    "edAGroupsCount": m31,
    "edAHelpDomain": MessageLookupByLibrary.simpleMessage("Only this domain"),
    "edAHelpKeyword": m32,
    "edAHelpSuffix": MessageLookupByLibrary.simpleMessage("With subdomains"),
    "edAHelpSuffixKnown": m33,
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
    "edAListUsedIn": m34,
    "edAListsCount": m35,
    "edAListsHint": MessageLookupByLibrary.simpleMessage(
      "A list is a set of domains or IPs from a link. Rules use it through “From a list”.",
    ),
    "edALoadFailed": m36,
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
    "edAModeSwitched": m37,
    "edAMore": MessageLookupByLibrary.simpleMessage("More"),
    "edAMoreExact": MessageLookupByLibrary.simpleMessage("More precisely"),
    "edAMoreExactHint": MessageLookupByLibrary.simpleMessage(
      "Port, network, how to compare",
    ),
    "edAMoreSubtitle": MessageLookupByLibrary.simpleMessage(
      "Override, YAML, export",
    ),
    "edANamesMore": m38,
    "edANamesTwo": m39,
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
      "Everything goes where “Everything else” says.",
    ),
    "edANoScenarioForCombined": MessageLookupByLibrary.simpleMessage(
      "A combined rule can\'t go to a scenario",
    ),
    "edANoScenarios": MessageLookupByLibrary.simpleMessage("No scenarios yet"),
    "edANobodyUses": MessageLookupByLibrary.simpleMessage("No app uses it"),
    "edANodes": MessageLookupByLibrary.simpleMessage("Nodes"),
    "edANodesCount": m40,
    "edANotFound": MessageLookupByLibrary.simpleMessage(
      "This profile no longer exists",
    ),
    "edANotUpdated": m41,
    "edANotUpdatedLast": m42,
    "edANotUsed": MessageLookupByLibrary.simpleMessage("not used"),
    "edANothingFound": MessageLookupByLibrary.simpleMessage("Nothing found"),
    "edAOpAnd": MessageLookupByLibrary.simpleMessage("All conditions"),
    "edAOpNot": MessageLookupByLibrary.simpleMessage("None"),
    "edAOpOr": MessageLookupByLibrary.simpleMessage("Any condition"),
    "edAOpenYaml": MessageLookupByLibrary.simpleMessage("Open YAML"),
    "edAOtherType": MessageLookupByLibrary.simpleMessage("Another type…"),
    "edAOverride": MessageLookupByLibrary.simpleMessage("Override"),
    "edAPickApp": MessageLookupByLibrary.simpleMessage("Choose an app"),
    "edAPickCategory": MessageLookupByLibrary.simpleMessage(
      "Choose a category",
    ),
    "edAPickCountry": MessageLookupByLibrary.simpleMessage("Choose a country"),
    "edAPortAny": MessageLookupByLibrary.simpleMessage("Any"),
    "edAPortInvalid": MessageLookupByLibrary.simpleMessage("1 to 65535"),
    "edAPresetAdded": m43,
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
      "As the rules and “Everything else” decide",
    ),
    "edARouteDirectHint": MessageLookupByLibrary.simpleMessage(
      "Directly, without the tunnel",
    ),
    "edARouteDirectly": MessageLookupByLibrary.simpleMessage("Directly"),
    "edARouteDirectlyHint": m44,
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
    "edARuleRouted": m45,
    "edARules": MessageLookupByLibrary.simpleMessage("Rules"),
    "edARulesCount": m46,
    "edARulesHint": MessageLookupByLibrary.simpleMessage(
      "Checked top to bottom until the first match.",
    ),
    "edAScenarioAnchors": MessageLookupByLibrary.simpleMessage(
      "The scenarios of this profile use YAML anchors. Change them in the YAML editor",
    ),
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
      "A scenario is a set of rules of its own. It is given to an app or a rule as “Where to”.",
    ),
    "edASearch": MessageLookupByLibrary.simpleMessage("Search"),
    "edASearchApps": MessageLookupByLibrary.simpleMessage("Search apps"),
    "edASearchRules": MessageLookupByLibrary.simpleMessage("Search rules"),
    "edASectionAnchors": m52,
    "edASectionNotWritten": m53,
    "edASegLists": MessageLookupByLibrary.simpleMessage("Lists"),
    "edASegScenarios": MessageLookupByLibrary.simpleMessage("Scenarios"),
    "edAShowSystem": MessageLookupByLibrary.simpleMessage("Show system apps"),
    "edASpareMatch": m54,
    "edASpareMatchHint": m55,
    "edASrcAddress": MessageLookupByLibrary.simpleMessage("Address"),
    "edASrcList": MessageLookupByLibrary.simpleMessage("From a list"),
    "edASubscription": MessageLookupByLibrary.simpleMessage("Subscription"),
    "edASubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "Subscription link",
    ),
    "edASubscriptionsCount": m56,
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
    "edATypeIp6": MessageLookupByLibrary.simpleMessage("IPv6 range"),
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
    "edAUpdateFailed": m57,
    "edAUpdateNow": MessageLookupByLibrary.simpleMessage("Update now"),
    "edAUpdatedAgo": m58,
    "edAUrlInvalid": MessageLookupByLibrary.simpleMessage("This isn\'t a link"),
    "edAUrlWarnText": MessageLookupByLibrary.simpleMessage(
      "When it updates, the nodes, groups, rules, scenarios and lists from the subscription are replaced along with your edits; app routes stay. Add rules that must survive this in More → Override.",
    ),
    "edAUrlWarnTitle": MessageLookupByLibrary.simpleMessage(
      "The subscription replaces some edits",
    ),
    "edAUsedBy": m59,
    "edAUsedByTitle": m60,
    "edAValueInvalid": MessageLookupByLibrary.simpleMessage(
      "Not an address, IP, country or app",
    ),
    "edAValueLabel": MessageLookupByLibrary.simpleMessage(
      "Address, IP, country or app",
    ),
    "edAValueNotType": m61,
    "edAWhat": MessageLookupByLibrary.simpleMessage("What"),
    "edAWhatHint": MessageLookupByLibrary.simpleMessage(
      " · understood from the input, can be changed",
    ),
    "edAWhere": MessageLookupByLibrary.simpleMessage("Where to"),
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
    "edBBadFilter": m62,
    "edBBadListKind": m63,
    "edBBadNode": m64,
    "edBBadRule": m65,
    "edBBlockedCascade": m66,
    "edBBlockedGroupChain": m67,
    "edBBlockedGroupFallback": MessageLookupByLibrary.simpleMessage(
      "Can\'t delete: “Everything else” points to the group",
    ),
    "edBBlockedGroupRule": m68,
    "edBBlockedGroupScenario": m69,
    "edBBlockedLast": MessageLookupByLibrary.simpleMessage(
      "Can\'t delete: the profile would be left without nodes or groups",
    ),
    "edBBlockedSection": m70,
    "edBBlockedServerChain": m71,
    "edBBlockedServerFallback": m72,
    "edBBlockedServerRule": m73,
    "edBBlockedServerScenario": m74,
    "edBBlockedVpnRules": m75,
    "edBCheckDefault": MessageLookupByLibrary.simpleMessage(
      "Default check interval",
    ),
    "edBCheckEvery": m76,
    "edBCommaList": MessageLookupByLibrary.simpleMessage(
      "Separate values with commas",
    ),
    "edBCompiledSubtitle": m77,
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
    "edBCoreRefused": m78,
    "edBCreateGroup": MessageLookupByLibrary.simpleMessage("Create group"),
    "edBCycle": m79,
    "edBDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "edBDeleteActiveProfileText": m80,
    "edBDeleteConfirm": m81,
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
    "edBDeleteProfileTitle": m82,
    "edBDeleteSelected": m83,
    "edBDeleted": m84,
    "edBDestScenario": m85,
    "edBDuplicate": MessageLookupByLibrary.simpleMessage("Duplicate"),
    "edBDuplicateNode": m86,
    "edBDuplicated": m87,
    "edBEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "edBEntryCount": m88,
    "edBErrEntries": MessageLookupByLibrary.simpleMessage(
      "Add at least one entry",
    ),
    "edBErrFilter": MessageLookupByLibrary.simpleMessage(
      "The regular expression has an error",
    ),
    "edBErrFilterUnchecked": MessageLookupByLibrary.simpleMessage(
      "The core did not answer, so the regular expression was not checked. Try again",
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
    "edBExportSubtitle": m89,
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
    "edBFilterUnchecked": m90,
    "edBFind": MessageLookupByLibrary.simpleMessage("Find"),
    "edBFineTune": MessageLookupByLibrary.simpleMessage("Fine-tune"),
    "edBForThisProfile": m91,
    "edBFromSubscription": m92,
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
    "edBGroupCount": m93,
    "edBGroupInGroups": m94,
    "edBGroupMember": MessageLookupByLibrary.simpleMessage("group"),
    "edBGroupMenu": MessageLookupByLibrary.simpleMessage(
      "More: duplicate, delete",
    ),
    "edBGroupSubtitle": m95,
    "edBGroupYamlSubtitle": MessageLookupByLibrary.simpleMessage(
      "Group · YAML",
    ),
    "edBGroupsEmpty": MessageLookupByLibrary.simpleMessage("No groups yet"),
    "edBGroupsEmptyText": MessageLookupByLibrary.simpleMessage(
      "A group picks a node for the rules: by itself or by your choice",
    ),
    "edBGroupsTitle": MessageLookupByLibrary.simpleMessage("Groups"),
    "edBHideField": m96,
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
    "edBListKindBlocked": m97,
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
    "edBListRenameBlockedRule": m98,
    "edBListRenameBlockedScenario": m99,
    "edBListSource": MessageLookupByLibrary.simpleMessage("Source"),
    "edBListSubtitle": m100,
    "edBListTitle": MessageLookupByLibrary.simpleMessage("List"),
    "edBListUsedByRule": m101,
    "edBListUsedByScenario": m102,
    "edBMissingReference": m103,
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
    "edBModeValue": m104,
    "edBMoreFor": m105,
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
    "edBNodeAddCrumb": m106,
    "edBNodeChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "The node changed since it was opened (a subscription update?). Open it again",
    ),
    "edBNodeCount": m107,
    "edBNodeSubtitle": m108,
    "edBNodeYamlSubtitle": MessageLookupByLibrary.simpleMessage("Node · YAML"),
    "edBNodesAdded": m109,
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
    "edBOverrideSubtitle": m110,
    "edBOwnRules": MessageLookupByLibrary.simpleMessage("Your rules"),
    "edBPathValue": m111,
    "edBProfileChangedMeanwhile": MessageLookupByLibrary.simpleMessage(
      "The profile changed while saving. Open it again and repeat the edit",
    ),
    "edBRealitySubtitle": m112,
    "edBRedoStep": MessageLookupByLibrary.simpleMessage("Redo"),
    "edBRefreshList": MessageLookupByLibrary.simpleMessage("Update list"),
    "edBRemoveFromGroup": m113,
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
    "edBRulesDeleted": m114,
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
    "edBShowField": m115,
    "edBSourcePick": MessageLookupByLibrary.simpleMessage("Pick nodes"),
    "edBSourceSubscription": MessageLookupByLibrary.simpleMessage(
      "From subscription",
    ),
    "edBStandardHint": MessageLookupByLibrary.simpleMessage(
      "Your rules are added to the profile and checked before its own rules. The profile itself doesn\'t change.",
    ),
    "edBSubscriptionNotFetched": m116,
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
    "edBUpdatedAgo": m117,
    "edBUsed": MessageLookupByLibrary.simpleMessage("Used"),
    "edBUsedInRule": m118,
    "edBUsedInRules": m119,
    "edBUsedInScenario": m120,
    "edBUsedMore": m121,
    "edBYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "edBYamlEditing": m122,
    "edBYamlEmptyTag": m123,
    "edBYamlLocalTag": m124,
    "edBYamlMenu": MessageLookupByLibrary.simpleMessage("More: copy, export"),
    "edBYamlNotMap": MessageLookupByLibrary.simpleMessage(
      "Expected a YAML map",
    ),
    "edBYamlSubtitle": MessageLookupByLibrary.simpleMessage(
      "View and edit the whole profile",
    ),
    "edBYamlSyntax": m125,
    "edBYamlUnreadable": MessageLookupByLibrary.simpleMessage(
      "This YAML cannot be read: put values that begin with “!” in quotes",
    ),
    "edBYamlUpdateWarning": MessageLookupByLibrary.simpleMessage(
      "An update by link overwrites edits. Lasting ones go in ",
    ),
    "edBYamlUpdateWarningLink": MessageLookupByLibrary.simpleMessage(
      "Override",
    ),
    "en": MessageLookupByLibrary.simpleMessage("English"),
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export Success"),
    "externalLink": MessageLookupByLibrary.simpleMessage("External link"),
    "fileTooLarge": m126,
    "forkOf": m127,
    "geoRefusedMissing": m128,
    "geoRefusedUnreadable": m129,
    "geoSeedFailed": MessageLookupByLibrary.simpleMessage(
      "The geo databases could not be copied to the device. Free some storage and start again",
    ),
    "go": MessageLookupByLibrary.simpleMessage("Go"),
    "groupNow": MessageLookupByLibrary.simpleMessage("now"),
    "groupOpen": m130,
    "homeActive": MessageLookupByLibrary.simpleMessage("Active"),
    "homeAdd": MessageLookupByLibrary.simpleMessage("Add"),
    "homeAddByLink": MessageLookupByLibrary.simpleMessage("Add by link"),
    "homeAddProfile": MessageLookupByLibrary.simpleMessage("Add profile"),
    "homeAdding": MessageLookupByLibrary.simpleMessage("adding a profile…"),
    "homeAllServers": MessageLookupByLibrary.simpleMessage("All servers"),
    "homeAllow": MessageLookupByLibrary.simpleMessage("Allow"),
    "homeAnsweredAround": MessageLookupByLibrary.simpleMessage(
      "The answer came around the VPN",
    ),
    "homeAppTitle": MessageLookupByLibrary.simpleMessage("Flint"),
    "homeApplyTimeout": MessageLookupByLibrary.simpleMessage(
      "The profile didn\'t apply in time",
    ),
    "homeApplying": MessageLookupByLibrary.simpleMessage("applying…"),
    "homeApplyingTitle": MessageLookupByLibrary.simpleMessage("Applying…"),
    "homeCancelCheck": MessageLookupByLibrary.simpleMessage("Cancel"),
    "homeCancelConnect": MessageLookupByLibrary.simpleMessage(
      "Cancel connecting",
    ),
    "homeChangePort": MessageLookupByLibrary.simpleMessage("Change the port"),
    "homeCheckByRules": MessageLookupByLibrary.simpleMessage(
      "Profile rules block the check",
    ),
    "homeCheckDirectByRules": MessageLookupByLibrary.simpleMessage(
      "Profile rules send the check direct",
    ),
    "homeCheckFailedText": m131,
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
    "homeCoreDownloaded": m132,
    "homeCoreFailedTitle": MessageLookupByLibrary.simpleMessage(
      "The core didn\'t start",
    ),
    "homeCoreOpen": MessageLookupByLibrary.simpleMessage("Core"),
    "homeCoreResetBundled": MessageLookupByLibrary.simpleMessage(
      "Back to built-in",
    ),
    "homeCoreRestart": MessageLookupByLibrary.simpleMessage("Restart"),
    "homeDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "homeDeleteActiveText": m133,
    "homeDeleteLastText": MessageLookupByLibrary.simpleMessage(
      "This is the last profile: the VPN turns off.",
    ),
    "homeDeleteText": MessageLookupByLibrary.simpleMessage(
      "The profile and its file are deleted for good.",
    ),
    "homeDeleteTitle": m134,
    "homeDiagnostics": MessageLookupByLibrary.simpleMessage("Diagnostics"),
    "homeDrag": MessageLookupByLibrary.simpleMessage("Drag"),
    "homeEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "homeEmptyProfile": MessageLookupByLibrary.simpleMessage("Empty profile"),
    "homeEmptyProfileHint": MessageLookupByLibrary.simpleMessage(
      "Build nodes and rules yourself",
    ),
    "homeEmptyProfileName": MessageLookupByLibrary.simpleMessage("New profile"),
    "homeErrAroundText": MessageLookupByLibrary.simpleMessage(
      "The page loaded, but not through the VPN: check the tunnel\'s routes.",
    ),
    "homeErrCheckText": m135,
    "homeErrCheckTextPort": m136,
    "homeErrCheckTitle": MessageLookupByLibrary.simpleMessage(
      "The server isn\'t answering",
    ),
    "homeErrLinkTitle": MessageLookupByLibrary.simpleMessage(
      "The link isn\'t recognised",
    ),
    "homeErrNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "The subscription did not download",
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
    "homeErrStoppedText": MessageLookupByLibrary.simpleMessage(
      "It went off while the connection was being checked. The profile is saved.",
    ),
    "homeErrStoppedTitle": MessageLookupByLibrary.simpleMessage(
      "The VPN was turned off",
    ),
    "homeErrTunnelText": m137,
    "homeExport": MessageLookupByLibrary.simpleMessage("Export"),
    "homeExported": MessageLookupByLibrary.simpleMessage("Profile saved"),
    "homeFile": MessageLookupByLibrary.simpleMessage("File"),
    "homeFileHint": MessageLookupByLibrary.simpleMessage(
      "A YAML profile from the phone",
    ),
    "homeFirstConnect": m138,
    "homeGroupSection": m139,
    "homeGroups": m140,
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
    "homeModeDirectHint": MessageLookupByLibrary.simpleMessage(
      "Direct; the tunnel stays up",
    ),
    "homeModeGlobalHint": MessageLookupByLibrary.simpleMessage(
      "Through the chosen node",
    ),
    "homeModeRuleHint": MessageLookupByLibrary.simpleMessage(
      "As the profile says",
    ),
    "homeMoveDown": MessageLookupByLibrary.simpleMessage("Move down"),
    "homeMoveUp": MessageLookupByLibrary.simpleMessage("Move up"),
    "homeNetworkCellular": MessageLookupByLibrary.simpleMessage("mobile data"),
    "homeNetworkEthernet": MessageLookupByLibrary.simpleMessage("Ethernet"),
    "homeNetworkNone": MessageLookupByLibrary.simpleMessage("no network"),
    "homeNetworkWifi": m141,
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
    "homeNodes": m142,
    "homeOff": MessageLookupByLibrary.simpleMessage("Disconnected"),
    "homeOnboardText": MessageLookupByLibrary.simpleMessage(
      "A subscription or server link. Flint works out the format.",
    ),
    "homeOnboardTitle": MessageLookupByLibrary.simpleMessage("Add a profile"),
    "homeOpenDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Open diagnostics",
    ),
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
    "homePortTaken": m143,
    "homePortTakenText": MessageLookupByLibrary.simpleMessage(
      "Choose another port in the work mode, or close the program that holds it.",
    ),
    "homePortWorks": m144,
    "homeProfileActions": m145,
    "homeProfileRefused": m146,
    "homeProfiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "homeQr": MessageLookupByLibrary.simpleMessage("QR code"),
    "homeQrHint": MessageLookupByLibrary.simpleMessage("Scan with the camera"),
    "homeQuota": m147,
    "homeQuotaUntil": m148,
    "homeRestoring": MessageLookupByLibrary.simpleMessage("Restoring…"),
    "homeRestoringHint": MessageLookupByLibrary.simpleMessage(
      "The tunnel dropped; bringing it back",
    ),
    "homeResumeAutomation": MessageLookupByLibrary.simpleMessage(
      "Resume automation",
    ),
    "homeRetry": MessageLookupByLibrary.simpleMessage("Retry"),
    "homeRouteSection": MessageLookupByLibrary.simpleMessage("Route"),
    "homeRouteUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "The route is not confirmed",
    ),
    "homeRuleOff": MessageLookupByLibrary.simpleMessage(
      "Turned off by a network rule: ",
    ),
    "homeServer": MessageLookupByLibrary.simpleMessage("Server"),
    "homeStepAround": MessageLookupByLibrary.simpleMessage("around the VPN"),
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
    "homeStepLinkNetwork": MessageLookupByLibrary.simpleMessage(
      "not downloaded",
    ),
    "homeStepLinkTitle": MessageLookupByLibrary.simpleMessage("Link"),
    "homeStepNoAnswer": MessageLookupByLibrary.simpleMessage("no answer"),
    "homeStepNoServers": MessageLookupByLibrary.simpleMessage("no servers"),
    "homeStepNotApplied": MessageLookupByLibrary.simpleMessage("not applied"),
    "homeStepNotGranted": MessageLookupByLibrary.simpleMessage("not granted"),
    "homeStepNotNeeded": MessageLookupByLibrary.simpleMessage("not needed"),
    "homeStepPermission": MessageLookupByLibrary.simpleMessage(
      "Android permission",
    ),
    "homeStepPortOnly": MessageLookupByLibrary.simpleMessage("port only"),
    "homeStepProfileTitle": MessageLookupByLibrary.simpleMessage("Profile"),
    "homeStepRunning": MessageLookupByLibrary.simpleMessage("in progress"),
    "homeStepSubscriptionTitle": MessageLookupByLibrary.simpleMessage(
      "Subscription",
    ),
    "homeStepTunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "homeStepTunnelBroken": MessageLookupByLibrary.simpleMessage(
      "passes no traffic",
    ),
    "homeStepTunnelUp": MessageLookupByLibrary.simpleMessage("up"),
    "homeStepWaiting": MessageLookupByLibrary.simpleMessage("waiting"),
    "homeStopPort": MessageLookupByLibrary.simpleMessage("Stop the proxy port"),
    "homeTapManual": MessageLookupByLibrary.simpleMessage(
      "Tap to turn it on until the network changes",
    ),
    "homeTapToConnect": MessageLookupByLibrary.simpleMessage("Tap to connect"),
    "homeTunnelBroken": MessageLookupByLibrary.simpleMessage(
      "The tunnel passes no traffic",
    ),
    "homeTunnelOnFor": m149,
    "homeUpdate": MessageLookupByLibrary.simpleMessage("Update"),
    "homeUpdateAll": MessageLookupByLibrary.simpleMessage("Update all"),
    "homeUpdateFailed": m150,
    "homeUpdatedAgo": m151,
    "homeUpdatedAgoTitle": m152,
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
    "hoursAgo": m153,
    "importFile": MessageLookupByLibrary.simpleMessage("Import from file"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Long term effective"),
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
    "ipQualityIntro": m154,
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
    "ja": MessageLookupByLibrary.simpleMessage("Japanese"),
    "justNow": MessageLookupByLibrary.simpleMessage("just now"),
    "latencyMeasuring": MessageLookupByLibrary.simpleMessage("measuring"),
    "latencyTest": MessageLookupByLibrary.simpleMessage("Test latency"),
    "latencyTimeout": MessageLookupByLibrary.simpleMessage("timeout"),
    "latencyUnit": MessageLookupByLibrary.simpleMessage("ms"),
    "latencyUntested": MessageLookupByLibrary.simpleMessage(
      "Latency not measured",
    ),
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
    "libLoadFailed": m155,
    "libNeedsUpdate": MessageLookupByLibrary.simpleMessage(
      "Requires app update",
    ),
    "libNotAttached": m156,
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
    "linkRefused": m157,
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
    "messageTest": MessageLookupByLibrary.simpleMessage("Message test"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "This is a message.",
    ),
    "minutesAgo": m158,
    "monthsAgo": m159,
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
    "noNetwork": MessageLookupByLibrary.simpleMessage("No network"),
    "noProxy": MessageLookupByLibrary.simpleMessage("No available proxies"),
    "noResolve": MessageLookupByLibrary.simpleMessage("No resolve IP"),
    "none": MessageLookupByLibrary.simpleMessage("none"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "The current proxy group cannot be selected.",
    ),
    "nullTip": m160,
    "openSettings": MessageLookupByLibrary.simpleMessage("Open settings"),
    "paste": MessageLookupByLibrary.simpleMessage("Paste"),
    "pendingChanges": MessageLookupByLibrary.simpleMessage("Unsaved changes"),
    "permissionAllow": MessageLookupByLibrary.simpleMessage("Allow"),
    "permissionNotNow": MessageLookupByLibrary.simpleMessage("Not now"),
    "permissionRequiredHint": MessageLookupByLibrary.simpleMessage(
      "Permission required",
    ),
    "pinAction": MessageLookupByLibrary.simpleMessage("Pin"),
    "pinNowVia": m161,
    "pinUnpin": MessageLookupByLibrary.simpleMessage("Back to auto"),
    "pinnedNode": m162,
    "powerConnect": MessageLookupByLibrary.simpleMessage("Connect"),
    "powerDisconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileNoRoutingWarning": MessageLookupByLibrary.simpleMessage(
      "Imported without routing groups or rules; traffic may not route as expected",
    ),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Prune cache"),
    "qrNotImportable": MessageLookupByLibrary.simpleMessage(
      "QR code read, but it is not a subscription, link or config",
    ),
    "qrNotRecognized": MessageLookupByLibrary.simpleMessage(
      "No QR code found in that image",
    ),
    "quickStartImported": MessageLookupByLibrary.simpleMessage("Imported"),
    "quickStartNoServers": MessageLookupByLibrary.simpleMessage(
      "No servers found in what you pasted",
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
    "refresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "refusedMore": m163,
    "releases": MessageLookupByLibrary.simpleMessage("Releases"),
    "reportAttachLog": MessageLookupByLibrary.simpleMessage("Attach the log"),
    "reportAttachLogDesc": MessageLookupByLibrary.simpleMessage(
      "Off by default. It may name your servers and groups; addresses, links and keys are removed",
    ),
    "reportFailed": MessageLookupByLibrary.simpleMessage(
      "Could not send. Check the connection and try again",
    ),
    "reportProblem": MessageLookupByLibrary.simpleMessage("Report a problem"),
    "reportProblemDesc": MessageLookupByLibrary.simpleMessage(
      "Goes straight to the developers",
    ),
    "reportProblemHint": MessageLookupByLibrary.simpleMessage(
      "What did you do, what did you expect, what happened instead",
    ),
    "reportProblemLabel": MessageLookupByLibrary.simpleMessage("What happened"),
    "reportSend": MessageLookupByLibrary.simpleMessage("Send"),
    "reportSent": MessageLookupByLibrary.simpleMessage("Sent. Thank you!"),
    "resetConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Reset to defaults?",
    ),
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
      "Held while the screen is on and for 20 s after, released in Doze",
    ),
    "resourceUsageWindow": MessageLookupByLibrary.simpleMessage(
      "Measured window",
    ),
    "resourceUsageWindowDesc": MessageLookupByLibrary.simpleMessage(
      "Time on battery this report covers",
    ),
    "restoreNotFinished": m164,
    "routeBlock": MessageLookupByLibrary.simpleMessage("Block"),
    "routeDirect": MessageLookupByLibrary.simpleMessage("Bypass VPN"),
    "routeViaVpn": MessageLookupByLibrary.simpleMessage("Via VPN"),
    "routingDeleteInUse": MessageLookupByLibrary.simpleMessage(
      "Can\'t delete: it\'s still in use. Remove the reference first.",
    ),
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
    "routingImportFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t read that link",
    ),
    "routingModeSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "Switch mode?",
    ),
    "routingSkippedNodes": MessageLookupByLibrary.simpleMessage(
      "Some nodes of an unsupported type were skipped",
    ),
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
    "ruleListFailed": m165,
    "ruleListMissing": m166,
    "saveChangesTitle": MessageLookupByLibrary.simpleMessage("Save changes?"),
    "scanFromGallery": MessageLookupByLibrary.simpleMessage("From the gallery"),
    "scanNoCamera": MessageLookupByLibrary.simpleMessage(
      "No access to the camera",
    ),
    "scanTorch": MessageLookupByLibrary.simpleMessage("Torch"),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "serverHttpError": m167,
    "serversRefused": m168,
    "setAbout": MessageLookupByLibrary.simpleMessage("About"),
    "setAboutResetText": MessageLookupByLibrary.simpleMessage(
      "Automatic update checks and developer mode go back to their defaults.",
    ),
    "setAccentBrightness": MessageLookupByLibrary.simpleMessage("Brightness"),
    "setAccentColor": m169,
    "setAccentCustom": MessageLookupByLibrary.simpleMessage("Custom colour"),
    "setAccentHue": MessageLookupByLibrary.simpleMessage("Hue"),
    "setAccentRemove": MessageLookupByLibrary.simpleMessage(
      "Remove this colour",
    ),
    "setAccentSaturation": MessageLookupByLibrary.simpleMessage("Saturation"),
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
    "setAppVersion": m170,
    "setAppearance": MessageLookupByLibrary.simpleMessage("Appearance"),
    "setAppearanceResetText": MessageLookupByLibrary.simpleMessage(
      "The theme, accent, background, text size and language go back to their defaults.",
    ),
    "setApps": MessageLookupByLibrary.simpleMessage("Apps"),
    "setAppsAll": MessageLookupByLibrary.simpleMessage("All apps"),
    "setAppsExcept": MessageLookupByLibrary.simpleMessage("All except"),
    "setAppsSelected": MessageLookupByLibrary.simpleMessage("Selected"),
    "setAppsSummary": m171,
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
    "setBackupBound": m172,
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
      "Node switch, “Back”",
    ),
    "setBehaviorResetText": MessageLookupByLibrary.simpleMessage(
      "Closing connections, “Back” and hiding from recents go back to their defaults.",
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
    "setColorBlack": MessageLookupByLibrary.simpleMessage("black"),
    "setColorBlue": MessageLookupByLibrary.simpleMessage("blue"),
    "setColorBrown": MessageLookupByLibrary.simpleMessage("brown"),
    "setColorCoral": MessageLookupByLibrary.simpleMessage("coral"),
    "setColorGreen": MessageLookupByLibrary.simpleMessage("green"),
    "setColorGrey": MessageLookupByLibrary.simpleMessage("grey"),
    "setColorLightBlue": MessageLookupByLibrary.simpleMessage("light blue"),
    "setColorOrange": MessageLookupByLibrary.simpleMessage("orange"),
    "setColorPink": MessageLookupByLibrary.simpleMessage("pink"),
    "setColorPurple": MessageLookupByLibrary.simpleMessage("purple"),
    "setColorRed": MessageLookupByLibrary.simpleMessage("red"),
    "setColorTeal": MessageLookupByLibrary.simpleMessage("teal"),
    "setColorWhite": MessageLookupByLibrary.simpleMessage("white"),
    "setColorYellow": MessageLookupByLibrary.simpleMessage("yellow"),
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
    "setCoreRunningSummary": m173,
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
      "Developer mode turns off and this row leaves “Advanced”.",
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
    "setDnsKeysAll": m174,
    "setDnsKeysCounter": m175,
    "setDnsKeysHint": MessageLookupByLibrary.simpleMessage(
      "Flint replaces only the ticked keys in the profile\'s DNS and takes the rest from the profile. A setting you change is ticked by itself.",
    ),
    "setDnsKeysNone": MessageLookupByLibrary.simpleMessage("Nothing"),
    "setDnsKeysResetText": MessageLookupByLibrary.simpleMessage(
      "Flint stops overriding the profile\'s DNS keys.",
    ),
    "setDnsKeysSome": m176,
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
    "setDnsModeUnsupported": m177,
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
    "setDnsOwn": m178,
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
      "A server list is empty, so the profile\'s or the default servers are used instead. Add a server here or under “More”.",
    ),
    "setDnsSystem": MessageLookupByLibrary.simpleMessage("System"),
    "setDnsUseHosts": MessageLookupByLibrary.simpleMessage("Own hosts"),
    "setDnsUseHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Answer from “Core › Own addresses”",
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
      "“Always” costs battery. A mode set in the profile wins.",
    ),
    "setFindStrict": MessageLookupByLibrary.simpleMessage("For rules"),
    "setGeoDaily": MessageLookupByLibrary.simpleMessage("Daily"),
    "setGeoEvery3Days": MessageLookupByLibrary.simpleMessage("Every 3 days"),
    "setGeoImport": m179,
    "setGeoImportLacks": m180,
    "setGeoImportRefused": m181,
    "setGeoImportWrong": m182,
    "setGeoImported": m183,
    "setGeoLoader": MessageLookupByLibrary.simpleMessage(
      "Light geo database loading",
    ),
    "setGeoLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Less memory, slower loading",
    ),
    "setGeoMissing": MessageLookupByLibrary.simpleMessage(
      "Not on the device; downloaded when a rule needs it",
    ),
    "setGeoSource": m184,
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
    "setGeoUpdateAll": MessageLookupByLibrary.simpleMessage(
      "Update the ones in use",
    ),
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
    "setGlobalVpnNoGroups": m185,
    "setHide": MessageLookupByLibrary.simpleMessage("Hide"),
    "setHideFromRecents": MessageLookupByLibrary.simpleMessage(
      "Hide from recents",
    ),
    "setHideFromRecentsDesc": MessageLookupByLibrary.simpleMessage(
      "Flint is not shown in recent apps while it runs in the background",
    ),
    "setHosts": MessageLookupByLibrary.simpleMessage("Own addresses (hosts)"),
    "setHostsAdd": MessageLookupByLibrary.simpleMessage("Add an address"),
    "setHostsCount": m186,
    "setHostsHint": MessageLookupByLibrary.simpleMessage(
      "Domain → address. Works while “Own hosts” is on in DNS.",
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
    "setLanDesc": m187,
    "setLanguage": MessageLookupByLibrary.simpleMessage("Language"),
    "setLanguageSystem": MessageLookupByLibrary.simpleMessage("System"),
    "setLiveUpdate": MessageLookupByLibrary.simpleMessage("Live update"),
    "setLiveUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Connection timer in the status bar and on the lock screen",
    ),
    "setLiveUpdateOff": MessageLookupByLibrary.simpleMessage(
      "Live updates are off for Flint in Android settings.",
    ),
    "setLiveUpdateOpen": MessageLookupByLibrary.simpleMessage("Open settings"),
    "setLogCap": MessageLookupByLibrary.simpleMessage(
      "The core writes no more than “How much to log” allows.",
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
      "Recent events show in Diagnostics, the “Logs” tab",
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
    "setLogSinksDesc": m188,
    "setLogWarning": MessageLookupByLibrary.simpleMessage("Important"),
    "setLogWarningDesc": MessageLookupByLibrary.simpleMessage("warnings too"),
    "setLogging": MessageLookupByLibrary.simpleMessage("Logging"),
    "setLoggingResetText": MessageLookupByLibrary.simpleMessage(
      "Log levels and destinations go back to their defaults.",
    ),
    "setLoggingSummary": m189,
    "setLogin": MessageLookupByLibrary.simpleMessage("Login"),
    "setMinimizeOnBack": MessageLookupByLibrary.simpleMessage(
      "“Back” minimises Flint",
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
    "setMtuCustomValue": m190,
    "setMtuEdit": MessageLookupByLibrary.simpleMessage("Edit the custom MTU"),
    "setMtuHint": MessageLookupByLibrary.simpleMessage(
      "Smaller is safer on mobile networks and tunnels, bigger is faster at home.",
    ),
    "setMtuRange": m191,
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
    "setNetNot": m192,
    "setNetNow": m193,
    "setNetNowDefault": m194,
    "setNetNowRule": m195,
    "setNetOr": MessageLookupByLibrary.simpleMessage("OR"),
    "setNetOrderHint": MessageLookupByLibrary.simpleMessage(
      "An exact network beats a general rule; when equally exact, top to bottom.",
    ),
    "setNetProblemNoConditions": MessageLookupByLibrary.simpleMessage(
      "Add at least one condition.",
    ),
    "setNetProblemNoop": MessageLookupByLibrary.simpleMessage(
      "The rule changes nothing: pick a VPN action or a profile.",
    ),
    "setNetProfile": MessageLookupByLibrary.simpleMessage("Profile"),
    "setNetProfileIs": m196,
    "setNetProfileKeep": MessageLookupByLibrary.simpleMessage("Do not switch"),
    "setNetResume": MessageLookupByLibrary.simpleMessage("Resume automation"),
    "setNetRuleEdit": m197,
    "setNetRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "Rule not recognised",
    ),
    "setNetRuleMatched": MessageLookupByLibrary.simpleMessage("matched"),
    "setNetRuleN": m198,
    "setNetRuleName": MessageLookupByLibrary.simpleMessage("Name"),
    "setNetRuleNameHint": MessageLookupByLibrary.simpleMessage("Optional"),
    "setNetRuleNew": MessageLookupByLibrary.simpleMessage("New rule"),
    "setNetRulesChecking": MessageLookupByLibrary.simpleMessage(
      "Checking the rules…",
    ),
    "setNetRulesEmpty": MessageLookupByLibrary.simpleMessage("No rules yet"),
    "setNetRulesEmptyText": MessageLookupByLibrary.simpleMessage(
      "For example: turn the VPN off on home Wi-Fi and on in mobile data.",
    ),
    "setNetRulesManualSummary": MessageLookupByLibrary.simpleMessage(
      "On · manual until the network changes",
    ),
    "setNetRulesNoAnswer": MessageLookupByLibrary.simpleMessage(
      "No answer from the rules service",
    ),
    "setNetRulesOnSummary": m199,
    "setNetRulesResetText": MessageLookupByLibrary.simpleMessage(
      "The rules stay. The master switch and “If nothing matches” go back to their defaults.",
    ),
    "setNetRulesWantLeave": MessageLookupByLibrary.simpleMessage(
      "VPN left as is",
    ),
    "setNetRulesWantOff": MessageLookupByLibrary.simpleMessage("VPN off"),
    "setNetRulesWantOn": MessageLookupByLibrary.simpleMessage("VPN on"),
    "setNetSsid": MessageLookupByLibrary.simpleMessage("Network name (SSID)"),
    "setNetThisNetwork": m200,
    "setNetTieAfter": m201,
    "setNetTieBefore": m202,
    "setNetTurnOff": MessageLookupByLibrary.simpleMessage("Turn off"),
    "setNetTurnOn": MessageLookupByLibrary.simpleMessage("Turn on"),
    "setNetVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "setNetVpnLeave": MessageLookupByLibrary.simpleMessage("VPN as is"),
    "setNetVpnOff": MessageLookupByLibrary.simpleMessage("VPN off"),
    "setNetVpnOn": MessageLookupByLibrary.simpleMessage("VPN on"),
    "setNetWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "setNetWifiNamed": m203,
    "setOff": MessageLookupByLibrary.simpleMessage("Off"),
    "setOn": MessageLookupByLibrary.simpleMessage("On"),
    "setOnDemandLists": MessageLookupByLibrary.simpleMessage("Lists on demand"),
    "setOnDemandListsDesc": MessageLookupByLibrary.simpleMessage(
      "Off: rules read the geo databases. On: before each of your plain GEOSITE and GEOIP rules goes a small list downloaded through the profile\'s exit group; the database rule stays behind it in case the list is empty. Rules of the profile and conditions inside AND, OR, NOT and SUB-RULE are left as they are",
    ),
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
    "setPasswordText": m204,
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
    "setPicked": m205,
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
    "setProfileUpdated": m206,
    "setPureBlack": MessageLookupByLibrary.simpleMessage("Black background"),
    "setPureBlackDesc": MessageLookupByLibrary.simpleMessage(
      "For OLED screens",
    ),
    "setRemove": MessageLookupByLibrary.simpleMessage("Remove"),
    "setRestoreAll": MessageLookupByLibrary.simpleMessage("Everything"),
    "setRestoreAllDesc": MessageLookupByLibrary.simpleMessage(
      "Profiles and rules; settings are replaced by the backup\'s",
    ),
    "setRestoreDone": MessageLookupByLibrary.simpleMessage("Data restored"),
    "setRestoreHint": MessageLookupByLibrary.simpleMessage(
      "Merge adds the backup\'s profiles, scripts and rules to the current ones. Replace deletes the current ones. When restoring “Everything”, settings come from the backup either way.",
    ),
    "setRestoreMerge": MessageLookupByLibrary.simpleMessage("Merge"),
    "setRestoreNotApplied": m207,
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
      "Not used while “Bypass private networks” is chosen",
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
    "setRulesCount": m208,
    "setRulesDeleteConfirm": m209,
    "setRulesDeleted": m210,
    "setRulesNone": MessageLookupByLibrary.simpleMessage("No rules"),
    "setScriptDeleteConfirm": m211,
    "setScriptEmptyDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing came from the link",
    ),
    "setScriptMissingTargets": m212,
    "setScriptName": MessageLookupByLibrary.simpleMessage("Script name"),
    "setScriptNameTaken": MessageLookupByLibrary.simpleMessage(
      "A script with this name exists",
    ),
    "setScriptNoConfig": MessageLookupByLibrary.simpleMessage(
      "The script’s main returned no config",
    ),
    "setScriptNoProxies": MessageLookupByLibrary.simpleMessage(
      "No servers are left in the config after the script",
    ),
    "setScriptNoUrl": MessageLookupByLibrary.simpleMessage(
      "The script has no link",
    ),
    "setScriptRefused": m213,
    "setScriptSync": MessageLookupByLibrary.simpleMessage(
      "Update from the link",
    ),
    "setScriptUpToDate": MessageLookupByLibrary.simpleMessage(
      "The script has not changed",
    ),
    "setScriptUpdated": MessageLookupByLibrary.simpleMessage("Script updated"),
    "setScripts": MessageLookupByLibrary.simpleMessage("Scripts"),
    "setScriptsAdd": MessageLookupByLibrary.simpleMessage("Add a script"),
    "setScriptsCount": m214,
    "setScriptsEmpty": MessageLookupByLibrary.simpleMessage("No scripts"),
    "setScriptsEmptyText": MessageLookupByLibrary.simpleMessage(
      "A script changes a profile on every load: it adds rules, groups or nodes. It comes from a file or a link and is turned on in the profile editor, under “Override”.",
    ),
    "setScriptsHint": MessageLookupByLibrary.simpleMessage(
      "Turned on in the profile editor, under “Override”.",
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
    "setSnifferFromFlint": m215,
    "setSnifferFromProfile": m216,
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
    "setSnifferMoreSkips": m217,
    "setSnifferNone": m218,
    "setSnifferOverProfile": m219,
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
    "setSnifferPorts": m220,
    "setSnifferPortsEdit": m221,
    "setSnifferPortsError": MessageLookupByLibrary.simpleMessage(
      "Use ports from 1 to 65535 or ranges like 8080-8880",
    ),
    "setSnifferPortsField": MessageLookupByLibrary.simpleMessage(
      "Ports and ranges",
    ),
    "setSnifferPortsHelp": MessageLookupByLibrary.simpleMessage(
      "Comma-separated, for example 80, 8080-8880",
    ),
    "setSnifferPortsTitle": m222,
    "setSnifferProfileOff": m223,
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
    "setStackMips": MessageLookupByLibrary.simpleMessage(
      "mips — mihomo\'s own light stack, the core\'s default: TCP and UDP in pure Go, newer than the rest.",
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
    "setTelemetry": MessageLookupByLibrary.simpleMessage(
      "Reports and statistics",
    ),
    "setTelemetryAll": MessageLookupByLibrary.simpleMessage("All"),
    "setTelemetryClear": MessageLookupByLibrary.simpleMessage("Delete unsent"),
    "setTelemetryClearDesc": MessageLookupByLibrary.simpleMessage(
      "Reports and events still on this phone",
    ),
    "setTelemetryCleared": MessageLookupByLibrary.simpleMessage("Deleted"),
    "setTelemetryCrashes": MessageLookupByLibrary.simpleMessage(
      "Crash reports",
    ),
    "setTelemetryCrashesDesc": MessageLookupByLibrary.simpleMessage(
      "When Flint fails: the error, the app and Android versions, the phone model",
    ),
    "setTelemetryCrashesOnly": MessageLookupByLibrary.simpleMessage("Crashes"),
    "setTelemetryNever": MessageLookupByLibrary.simpleMessage(
      "Never sent: servers, addresses, links, keys, visited sites, any identifier of you or your phone. Reports go only to the developers\' own server and are kept there for up to six months.",
    ),
    "setTelemetryOff": MessageLookupByLibrary.simpleMessage("Off"),
    "setTelemetryPrivacy": MessageLookupByLibrary.simpleMessage(
      "What is sent, in full",
    ),
    "setTelemetryQueue": MessageLookupByLibrary.simpleMessage(
      "Waiting to be sent",
    ),
    "setTelemetrySend": MessageLookupByLibrary.simpleMessage(
      "Send to the developers",
    ),
    "setTelemetryStats": MessageLookupByLibrary.simpleMessage(
      "Usage statistics",
    ),
    "setTelemetryStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Whether connections succeed: mode, protocol type, network type",
    ),
    "setTelemetryStatsOnly": MessageLookupByLibrary.simpleMessage("Statistics"),
    "setTestUrl": MessageLookupByLibrary.simpleMessage("Latency test address"),
    "setTextScale": MessageLookupByLibrary.simpleMessage("Custom text size"),
    "setTextScaleSystem": MessageLookupByLibrary.simpleMessage(
      "Now as in the system",
    ),
    "setTextScaleValue": m224,
    "setThemeDark": MessageLookupByLibrary.simpleMessage("Dark"),
    "setThemeLight": MessageLookupByLibrary.simpleMessage("Light"),
    "setThemeSystem": MessageLookupByLibrary.simpleMessage("System"),
    "setTile": MessageLookupByLibrary.simpleMessage("Quick Settings tile"),
    "setTileResetText": MessageLookupByLibrary.simpleMessage(
      "The shade will collapse after a tap on the tile again.",
    ),
    "setTitle": MessageLookupByLibrary.simpleMessage("Settings"),
    "setTransfer": MessageLookupByLibrary.simpleMessage(
      "Move over from another Flint build",
    ),
    "setTransferAction": MessageLookupByLibrary.simpleMessage("Move over"),
    "setTransferDesc": m225,
    "setTunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "setTunnelResetText": MessageLookupByLibrary.simpleMessage(
      "IPv6, DNS hijacking, VPN bypass, stack, MTU and routing go back to their defaults.",
    ),
    "setTunnelSummary": m226,
    "setUaCustomHint": m227,
    "setUaCustomTitle": MessageLookupByLibrary.simpleMessage(
      "Custom User-Agent",
    ),
    "setUaEdit": MessageLookupByLibrary.simpleMessage(
      "Edit the custom User-Agent",
    ),
    "setUaHint": m228,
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
    "setWebdavLastBackup": m229,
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
    "setWorkModePortHint": m230,
    "setWorkModePortShort": MessageLookupByLibrary.simpleMessage("Port only"),
    "setWorkModeResetText": MessageLookupByLibrary.simpleMessage(
      "The mode, ports, LAN access and system proxy go back to their defaults.",
    ),
    "setWorkModeVpn": MessageLookupByLibrary.simpleMessage("VPN — whole phone"),
    "setWorkModeVpnHint": m231,
    "setWorkModeVpnShort": MessageLookupByLibrary.simpleMessage("VPN"),
    "sizeUnitB": MessageLookupByLibrary.simpleMessage("B"),
    "sizeUnitGb": MessageLookupByLibrary.simpleMessage("GB"),
    "sizeUnitKb": MessageLookupByLibrary.simpleMessage("KB"),
    "sizeUnitMb": MessageLookupByLibrary.simpleMessage("MB"),
    "sizeUnitTb": MessageLookupByLibrary.simpleMessage("TB"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Source IP"),
    "speedPerSecond": m232,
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
    "srvHiddenGroupsText": MessageLookupByLibrary.simpleMessage(
      "This profile hides its groups. Its rules still send traffic through their servers.",
    ),
    "srvHiddenGroupsTitle": MessageLookupByLibrary.simpleMessage(
      "No visible groups",
    ),
    "srvLatencyHint": MessageLookupByLibrary.simpleMessage(
      "Tap a latency to test that node alone.",
    ),
    "srvModeChip": m233,
    "srvModeDirect": MessageLookupByLibrary.simpleMessage("No proxy"),
    "srvModeGlobal": MessageLookupByLibrary.simpleMessage(
      "Everything via proxy",
    ),
    "srvModeRule": MessageLookupByLibrary.simpleMessage("By rules"),
    "srvNoServersText": MessageLookupByLibrary.simpleMessage(
      "Add nodes in the profile editor or pick another profile.",
    ),
    "srvNoServersTitle": MessageLookupByLibrary.simpleMessage(
      "No servers in this profile",
    ),
    "srvNodeCount": m234,
    "srvPinNode": m235,
    "srvPinnedLine": m236,
    "srvPinnedVia": m237,
    "srvProviderBusy": MessageLookupByLibrary.simpleMessage(
      "The provider is already updating",
    ),
    "srvProviderDone": m238,
    "srvProviderFromFile": MessageLookupByLibrary.simpleMessage("From file"),
    "srvProviderInline": MessageLookupByLibrary.simpleMessage(
      "built in, nothing to update",
    ),
    "srvProviderLoaded": m239,
    "srvProviderLocal": MessageLookupByLibrary.simpleMessage(
      "local file, nothing to update",
    ),
    "srvProviderNoAnswer": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm the load, so the file was not loaded",
    ),
    "srvProviderNodeCount": m240,
    "srvProviderProfileChanged": MessageLookupByLibrary.simpleMessage(
      "The profile changed, so the file was not loaded",
    ),
    "srvProviderQuota": m241,
    "srvProviderRuleCount": m242,
    "srvProviderUpdate": MessageLookupByLibrary.simpleMessage("Update"),
    "srvProviderUpdateNoAnswer": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm the update",
    ),
    "srvProviderUpdated": m243,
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
    "srvProvidersNothing": MessageLookupByLibrary.simpleMessage(
      "Nothing to update: these providers are built in or local files",
    ),
    "srvProvidersRules": MessageLookupByLibrary.simpleMessage("Rules"),
    "srvProvidersUpdateAll": MessageLookupByLibrary.simpleMessage("Update all"),
    "srvRoute": MessageLookupByLibrary.simpleMessage("Current route"),
    "srvRuleFileEmpty": MessageLookupByLibrary.simpleMessage(
      "The file has no rules for this list",
    ),
    "srvRuleFileNotList": MessageLookupByLibrary.simpleMessage(
      "This is not a rule list in the provider’s format",
    ),
    "srvRuleFilePartial": m244,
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
    "srvSearchInGroups": m245,
    "srvShowSelected": MessageLookupByLibrary.simpleMessage(
      "Show the selected node",
    ),
    "srvSort": m246,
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
    "srvUnpinNode": m247,
    "startVpn": MessageLookupByLibrary.simpleMessage("Starting VPN…"),
    "stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Stopping VPN…"),
    "subDaysLeft": m248,
    "subExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "subHoursLeft": m249,
    "subscriptionUnreachable": MessageLookupByLibrary.simpleMessage(
      "The subscription server can\'t be reached",
    ),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabServers": MessageLookupByLibrary.simpleMessage("Servers"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "telemetryConsentAll": MessageLookupByLibrary.simpleMessage("Send both"),
    "telemetryConsentCrashes": MessageLookupByLibrary.simpleMessage(
      "Crash reports only",
    ),
    "telemetryConsentDesc": MessageLookupByLibrary.simpleMessage(
      "Flint can send crash reports and anonymous usage statistics to its developers. They show what breaks on which phones, networks and setups, so it gets fixed.\n\nCrash reports: the error and where in the app it happened, the app and Android versions, the phone model. Statistics: whether connections succeed, the mode, the protocol type, the network type.\n\nNever sent: your servers, addresses, links, keys, the sites you visit, or any identifier of you or your phone. You can change this at any time in Settings › Reports and statistics.",
    ),
    "telemetryConsentNone": MessageLookupByLibrary.simpleMessage("Don\'t send"),
    "telemetryConsentTitle": MessageLookupByLibrary.simpleMessage(
      "Help make Flint better",
    ),
    "tip": MessageLookupByLibrary.simpleMessage("tip"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "transferConfirm": m250,
    "transferFrom": m251,
    "transferSuccess": MessageLookupByLibrary.simpleMessage("Data transferred"),
    "tunnelStartFailed": m252,
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Unknown network error",
    ),
    "unnamed": MessageLookupByLibrary.simpleMessage("Unnamed"),
    "upToDate": MessageLookupByLibrary.simpleMessage("Up to date"),
    "updateAvailable": m253,
    "updateCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Could not check for updates",
    ),
    "updateDownloading": MessageLookupByLibrary.simpleMessage(
      "Downloading update…",
    ),
    "updateErrBusy": MessageLookupByLibrary.simpleMessage(
      "An update is already being installed",
    ),
    "updateErrConflict": MessageLookupByLibrary.simpleMessage(
      "Android could not install the update: it clashes with another installed app",
    ),
    "updateErrDamaged": MessageLookupByLibrary.simpleMessage(
      "The downloaded update is damaged. Try again.",
    ),
    "updateErrIncompatible": MessageLookupByLibrary.simpleMessage(
      "This update does not work on this phone",
    ),
    "updateErrInstallBlocked": MessageLookupByLibrary.simpleMessage(
      "This phone blocked the update: a device policy or Android\'s app checks refused it",
    ),
    "updateErrNotThisApp": MessageLookupByLibrary.simpleMessage(
      "The downloaded file is not an update of this Flint, so it was not installed",
    ),
    "updateErrPermission": MessageLookupByLibrary.simpleMessage(
      "Flint is not allowed to install apps. Allow it in Settings, then try again.",
    ),
    "updateErrStorage": MessageLookupByLibrary.simpleMessage(
      "Could not save the update on this device",
    ),
    "updateErrTooLarge": MessageLookupByLibrary.simpleMessage(
      "The update is larger than allowed",
    ),
    "updateErrUntrusted": MessageLookupByLibrary.simpleMessage(
      "The update did not come from Flint\'s release page",
    ),
    "updateErrVerificationBlocked": MessageLookupByLibrary.simpleMessage(
      "Android\'s developer verification blocked this update",
    ),
    "updateErrVerificationOffline": MessageLookupByLibrary.simpleMessage(
      "Android needs a network connection to verify the update\'s developer. Connect and try again.",
    ),
    "updateInstall": MessageLookupByLibrary.simpleMessage("Install"),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "Could not install update",
    ),
    "updateInstalling": MessageLookupByLibrary.simpleMessage(
      "Installing update…",
    ),
    "updateLater": MessageLookupByLibrary.simpleMessage("Later"),
    "updateNeedsNewerAndroid": m254,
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
    "updateToVersion": m255,
    "updates": MessageLookupByLibrary.simpleMessage("Updates"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "userAgentCustom": MessageLookupByLibrary.simpleMessage("Custom"),
    "userAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "Printable ASCII only, on one line",
    ),
    "vpnReestablishing": MessageLookupByLibrary.simpleMessage(
      "Reconnecting to apply the change. Active connections briefly drop.",
    ),
    "vpnRestoringTunnel": MessageLookupByLibrary.simpleMessage(
      "Restoring the tunnel…",
    ),
    "yearsAgo": m256,
    "zh_CN": MessageLookupByLibrary.simpleMessage("Simplified Chinese"),
  };
}
