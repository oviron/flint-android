import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/common/future.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/profile_routing/routing_model.dart' as model_;
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/rule_place.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

const profileId = 7;

// The profile file, the core and the phone, in memory.
class FakeEditorIo implements ProfileEditorIo {
  RoutingModel model;
  List<Package> apps;
  bool restricted;
  bool warningSeen;

  // The next write is refused with this, once.
  String? refuseNext;
  final writes = <RoutingModel>[];
  final putProfiles = <Profile>[];
  // The links updated from; null for the one the profile has.
  final updated = <String?>[];
  final modeSwitches = <TunnelMode>[];
  AppFilterStash? stash;
  String? updateError;

  // Writes and the list of apps wait for these.
  Future<void>? writeGate;
  Future<void>? appsGate;

  // What picking a file does.
  FileReplacement replacement = (replaced: false, error: null);
  List<String> categories = const [];

  // The profile's text, when the model goes through a real file's format.
  String? yaml;

  FakeEditorIo(
    this.model, {
    this.apps = const [],
    this.restricted = false,
    this.warningSeen = true,
  });

  @override
  Future<RoutingModel> readRouting(int id) async => model;

  @override
  Future<RulePlace?> rulePlace(int id, int number) async =>
      rulePlaceOf(yaml ?? '', number);

  @override
  Future<List<String>> geoCategories() async => categories;

  @override
  Future<String?> writeRouting(int id, RoutingModel next) async {
    if (writeGate case final gate?) await gate;
    final refusal = refuseNext;
    if (refusal != null) {
      refuseNext = null;
      return refusal;
    }
    writes.add(next);
    if (yaml case final base?) {
      model = RoutingModel.fromYaml(yaml = next.patchOnto(base));
    } else {
      model = next;
    }
    return null;
  }

  @override
  Future<String?> routingText(int id) async => yaml;

  @override
  Future<String?> writeRoutingText(int id, String text) async {
    if (writeGate case final gate?) await gate;
    final refusal = refuseNext;
    if (refusal != null) {
      refuseNext = null;
      return refusal;
    }
    writes.add(model = RoutingModel.fromYaml(yaml = text));
    return null;
  }

  @override
  Future<String?> switchTunnelMode(int id, TunnelMode mode) async {
    final read = model;
    if (writeGate case final gate?) await gate;
    modeSwitches.add(mode);
    final result = model_.switchTunnelMode(
      current: read,
      stashInclude: stash?.include ?? const [],
      stashExclude: stash?.exclude ?? const [],
      newMode: mode,
    );
    if (yaml case final base?) {
      model = RoutingModel.fromYaml(yaml = result.model.patchOnto(base));
    } else {
      model = result.model;
    }
    stash = AppFilterStash(
      include: result.stashInclude,
      exclude: result.stashExclude,
    );
    return null;
  }

  @override
  AppFilterStash? appFilterStash(int id) => stash;

  @override
  void putAppFilterStash(int id, AppFilterStash? next) => stash = next;

  @override
  Future<List<Package>> installedApps() async {
    if (appsGate case final gate?) await gate;
    return apps;
  }

  @override
  Future<bool> appListRestricted() async => restricted;

  @override
  void putProfile(Profile profile) => putProfiles.add(profile);

  @override
  Future<String?> updateProfile(int id, {String? url}) async {
    if (updateError case final e?) return e;
    updated.add(url);
    return null;
  }

  /// Holds the picker open until it completes, when set.
  Completer<void>? picking;

  @override
  Future<String?> pickProfileText() async {
    await picking?.future;
    final r = replacement;
    return r.replaced || r.error != null ? 'proxies: []' : null;
  }

  @override
  Future<String?> replaceProfileYaml(int profileId, String yaml) async =>
      replacement.error;

  @override
  Future<bool> urlWarningSeen() async => warningSeen;

  @override
  Future<void> markUrlWarningSeen() async => warningSeen = true;
}

Package app(String packageName, String label, {bool system = false}) => Package(
  packageName: packageName,
  label: label,
  system: system,
  internet: true,
  lastUpdateTime: 0,
);

Profile urlProfile({String label = 'Mobile.yaml'}) => Profile(
  id: profileId,
  label: label,
  url: 'https://sub.example.test/mobile',
  autoUpdateDuration: const Duration(days: 1),
  lastUpdateDate: DateTime.now().subtract(const Duration(days: 10)),
);

const sampleModel = RoutingModel(
  exitGroup: 'PROXY',
  lists: [
    RoutingList(
      id: 'blocked',
      name: 'blocked-domains',
      kind: ListKind.url,
      url: 'https://lists.example.test/blocked.yaml',
      behavior: 'domain',
    ),
  ],
  scenarios: [
    Scenario(
      name: 'browser-route',
      rules: [
        ListRule(listId: 'blocked', dest: toVpn),
        MatchRule(
          action: RuleAction.GEOSITE,
          value: 'category-bank',
          dest: toBypass,
        ),
      ],
      defaultDest: toVpn,
    ),
  ],
  apps: [
    AppAssignment(
      packageName: 'org.example.chrome',
      dest: ToScenario('browser-route'),
    ),
    AppAssignment(packageName: 'org.example.chat', dest: toVpn),
  ],
  globalRules: [
    MatchRule(
      action: RuleAction.DOMAIN,
      value: 'qde.example.us',
      dest: toBypass,
    ),
    MatchRule(
      action: RuleAction.DOMAIN_SUFFIX,
      value: 'static.example.space',
      dest: toBypass,
    ),
    MatchRule(
      action: RuleAction.IP_CIDR,
      value: '192.0.2.0/24',
      dest: toBypass,
      noResolve: true,
    ),
  ],
  defaultRoute: toVpn,
);

final sampleApps = [
  app('org.example.chat', 'ChatGPT'),
  app('org.example.chrome', 'Chrome'),
  app('org.example.claude', 'Claude'),
  app('org.example.system', 'System UI', system: true),
];

Future<FakeEditorIo> pumpEditor(
  WidgetTester tester,
  Widget page, {
  RoutingModel model = sampleModel,
  List<Package>? apps,
  Profile? profile,
  bool restricted = false,
  bool warningSeen = true,
  FakeEditorIo? io,
  Size size = const Size(390, 844),
  double textScale = 1,
  List<Override> overrides = const [],
}) async {
  final fake =
      io ??
      FakeEditorIo(
        model,
        apps: apps ?? sampleApps,
        restricted: restricted,
        warningSeen: warningSeen,
      );
  tester.view.physicalSize = size * 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // A fresh navigator, so nothing a previous pump opened stays on top.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileEditorIoProvider.overrideWithValue(fake),
        // A lane of its own: the app's outlives the fake time of one test.
        profileQueueProvider.overrideWithValue(SerialQueue()),
        profilesProvider.overrideWithBuild((_, _) => [profile ?? urlProfile()]),
        ...overrides,
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        locale: const Locale('ru'),
        theme: buildIskraTheme(brightness: Brightness.dark),
        home: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return fake;
}
