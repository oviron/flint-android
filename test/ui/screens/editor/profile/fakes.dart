import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/common/future.dart';
import 'package:flint/core/interface.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ingest/pipeline.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/checked_write.dart';
import 'package:flint/profile_routing/profile_problem.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/theme.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// Made-up profile with a VLESS Reality node carrying keys the form does
/// not know, a subscription, and groups referenced by rules.
const sampleProfile = '''
mode: rule
proxies:
  - name: qde-xhttp
    type: vless
    server: 203.0.113.10
    port: 443
    uuid: 00000000-0000-4000-8000-000000000001
    tls: true
    servername: cdn.example.com
    client-fingerprint: firefox
    network: xhttp
    reality-opts: {public-key: A-made_up-Reality-key-of-43-characters-0000, short-id: abcd}
    xhttp-opts: {path: /qde, mode: auto}
    smux: {enabled: true}
  - {name: ru-up, type: trojan, server: ru.example.com, port: 443, password: fake}
proxy-providers:
  blanc:
    type: http
    url: https://sub.example.com/blanc
    path: ./providers/blanc.yaml
proxy-groups:
  - {name: VPN, type: select, proxies: [qde, ru-up]}
  - {name: qde, type: url-test, proxies: [qde-xhttp], url: http://example.com/204, interval: 90}
  - {name: Blanc, type: url-test, use: [blanc]}
  - {name: video, type: fallback, proxies: [qde-xhttp, ru-up]}
rule-providers:
  ru-blocked:
    type: http
    behavior: domain
    format: text
    url: https://lists.example.com/ru-blocked.txt
    path: ./ruleset/ru-blocked.txt
rules:
  - RULE-SET,ru-blocked,VPN
  - DOMAIN-SUFFIX,video.example.com,video
  - MATCH,VPN
''';

/// An in-memory profile file behind the real edit, undo and Override logic
/// of [ProfileEditRepo], with the real checks before a write, for a profile
/// that is not running. A set [refusal] plays a core that refuses writes;
/// [gate], when set, holds a write until it completes. Override rules live
/// in [overrideRules] and stream to [watchOverrideRules]; a set
/// [startRefusal] plays a running core that does not start the Override
/// applied, which is then put back.
class FakeProfileEditRepo extends ProfileEditRepo {
  String yaml;
  String? refusal;
  Completer<void>? gate;
  int writes = 0;
  bool deleted = false;
  int applies = 0;
  List<Rule> overrideRules = [];
  final disabledRules = <int>{};
  String? overrideRefusal;
  String? startRefusal;

  /// How the profile is overridden now, and what scripts make of a config.
  OverwriteType overwriteType = OverwriteType.standard;
  Script? script;
  final scriptResults =
      <int, Map<dynamic, dynamic> Function(Map<dynamic, dynamic> config)>{};

  /// Rules of every profile, before the profile's own in a built config.
  List<Rule> globalRules = [];
  final _rules = StreamController<List<Rule>>.broadcast();

  /// The app lists of the tunnel modes not in use.
  AppFilterStash? stash;

  /// The links a subscription was updated from; null for the one it has.
  final updated = <String?>[];
  String? updateError;
  final putProfiles = <Profile>[];

  FakeProfileEditRepo([this.yaml = sampleProfile]);

  RoutingModel get model => RoutingModel.fromYaml(yaml);

  @override
  Future<String> readYaml(int profileId) async => yaml;

  @override
  final queue = SerialQueue();

  // As the app writes: the core's check of the file, then what keeps the
  // config it builds from starting; the file only changes once both pass.
  @override
  Future<String?> writeChecked(int profileId, String text) async {
    await gate?.future;
    if (refusal case final refused?) return refused;
    final problem = await configRefusal(
      build: () async => loadYaml(text) as YamlMap,
      describe: (problem) =>
          profileProblemText(AppLocalizations.current, problem),
      validate: (_) async => '',
      checkFilter: validateFilter,
    );
    if (problem.isNotEmpty) return problem;
    if (text != yaml) writes++;
    yaml = text;
    return null;
  }

  @override
  AppFilterStash? appFilterStash(int profileId) => stash;

  @override
  void putAppFilterStash(int profileId, AppFilterStash? next) => stash = next;

  @override
  Future<String?> download(int profileId, {String? url}) async {
    if (updateError case final e?) return e;
    updated.add(url);
    return null;
  }

  @override
  Future<String?> pickTextFile() async => 'one.example\ntwo.example';

  @override
  void putProfile(Profile profile) => putProfiles.add(profile);

  @override
  Future<List<Package>> installedApps() async => const [];

  @override
  Future<bool> appListRestricted() async => false;

  @override
  Future<List<String>> geoCategories() async => const [];

  @override
  Future<bool> urlWarningSeen() async => true;

  @override
  Future<void> markUrlWarningSeen() async {}

  @override
  Future<String> compiledYaml(int profileId) async => yaml;

  /// What a subscription URL serves; any other URL fails to download.
  final served = <String, String>{};

  // The pure part of the pipeline: inline links, and the bodies [served]
  // serves; no fetch.
  @override
  Future<Ingested> ingest(String input) async {
    final body = isSubscriptionUrl(input) ? served[input] : input;
    if (body == null) throw StateError('no network in tests');
    return (
      normalized: normalize(body),
      meta: (userinfo: null, title: null, disposition: null, updateHours: null),
      body: body,
    );
  }

  @override
  Future<bool> exportProfile(int profileId) async => true;

  @override
  Future<void> deleteProfile(int profileId) async => deleted = true;

  @override
  Future<String> updateRuleProvider(ExternalProvider provider) async => '';

  Stream<List<Rule>> watchOverrideRules() async* {
    yield List.of(overrideRules);
    yield* _rules.stream;
  }

  @override
  Future<List<Rule>> storedOverrideRules(int profileId) async =>
      List.of(overrideRules);

  @override
  Future<void> storeOverrideRuleAt(int profileId, Rule rule, int index) async {
    final next = [
      for (final r in overrideRules)
        if (r.id != rule.id) r,
    ];
    next.insert(index.clamp(0, next.length), rule);
    overrideRules = next;
  }

  @override
  Future<void> deleteRules(List<int> ruleIds) async {
    overrideRules = [
      for (final r in overrideRules)
        if (!ruleIds.contains(r.id)) r,
    ];
  }

  @override
  Future<void> moveOverrideRule(int profileId, int ruleId, int index) async {
    final next = List.of(overrideRules);
    final from = next.indexWhere((r) => r.id == ruleId);
    if (from == -1) return;
    next.insert(index.clamp(0, next.length - 1), next.removeAt(from));
    overrideRules = next;
  }

  @override
  Future<void> setRuleDisabled(int profileId, Rule rule, bool disabled) async {
    if (disabled) {
      disabledRules.add(rule.id);
    } else {
      disabledRules.remove(rule.id);
    }
  }

  // The file with the override rules on top, or run through its script.
  @override
  Future<Map<dynamic, dynamic>> buildConfig(
    int profileId, {
    SetupState Function(SetupState current)? change,
    String? yaml,
  }) async {
    final current = SetupState(
      profileId: profileId,
      profileLastUpdateDate: null,
      overwriteType: overwriteType,
      addedRules: [
        for (final r in globalRules)
          if (!disabledRules.contains(r.id)) r,
        ...overrideRules,
      ],
      script: script,
      overrideDns: false,
      dns: defaultDns,
      dnsOverrideKeys: const {},
    );
    final state = change?.call(current) ?? current;
    final config = Map<dynamic, dynamic>.of(
      loadYaml(yaml ?? this.yaml) as YamlMap,
    );
    if (state.overwriteType == OverwriteType.script) {
      return scriptResults[state.script?.id]?.call(config) ?? config;
    }
    config['rules'] = [
      for (final r in state.addedRules) r.value.replaceFirst('@VPN', 'VPN'),
      ...config['rules'] as List,
    ];
    return config;
  }

  /// Sees each config the core is asked to check.
  void Function(Map<dynamic, dynamic> config)? overrideCheck;

  @override
  Future<String> validateConfig(Map<dynamic, dynamic> config) async {
    overrideCheck?.call(config);
    return overrideRefusal ?? '';
  }

  /// The core's verdict on a filter, as `validateFilter` gives it: '' or
  /// why not; null plays a core that does not answer.
  String? Function(String filter) filterVerdict = fakeCoreFilter;
  final checkedFilters = <String>[];

  @override
  Future<String> validateFilter(String filter) async {
    checkedFilters.add(filter);
    return filterVerdict(filter) ?? coreNoReply;
  }

  @override
  Future<String?> applyOverride(
    int profileId, {
    Future<void> Function()? revert,
  }) async {
    applies++;
    final refused = startRefusal;
    if (refused != null && revert != null) await revert();
    _rules.add(List.of(overrideRules));
    return revert == null ? null : refused;
  }
}

/// A stand-in for the core's regexp2: Dart compiles each part of [filter]
/// (but for a leading `(?i)`, which regexp2 takes and Dart does not).
String fakeCoreFilter(String filter) {
  for (final part in filter.split('`')) {
    try {
      RegExp(part.replaceFirst('(?i)', ''));
    } on FormatException {
      return 'error parsing regexp: $part';
    }
  }
  return '';
}

const sampleProfileId = 7;

const sampleProfileRow = Profile(
  id: sampleProfileId,
  label: 'Mobile.yaml',
  url: 'https://sub.example.com/mobile',
  autoUpdateDuration: Duration(days: 1),
);

/// The profiles list without the database.
class FakeProfiles extends Profiles {
  final List<Profile> initial;

  FakeProfiles(this.initial);

  @override
  List<Profile> build() => initial;

  @override
  void updateProfile(int profileId, Profile Function(Profile profile) builder) {
    state = [for (final p in state) p.id == profileId ? builder(p) : p];
  }
}

/// Pumps [screen] in a Russian Iskra app over [repo] and the profiles.
Future<void> pumpEditorScreen(
  WidgetTester tester,
  Widget screen, {
  required FakeProfileEditRepo repo,
  List<Override> overrides = const [],
  List<Profile>? profiles,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileEditRepoProvider.overrideWithValue(repo),
        profilesProvider.overrideWith(
          () => FakeProfiles(profiles ?? [sampleProfileRow]),
        ),
        ...overrides,
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        locale: const Locale('ru'),
        theme: buildIskraTheme(brightness: Brightness.dark),
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens [screen] from a [HostPage], so leaving it shows «host» again.
Future<void> openFromHost(
  WidgetTester tester,
  Widget screen,
  FakeProfileEditRepo repo,
) async {
  await pumpEditorScreen(tester, HostPage(screen), repo: repo);
  await tester.tap(find.text('host'));
  await tester.pumpAndSettle();
}

/// A page that pushes [screen], so popping it shows «host» again.
class HostPage extends StatelessWidget {
  final Widget screen;

  const HostPage(this.screen, {super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => screen)),
        child: const Text('host'),
      ),
    ),
  );
}
