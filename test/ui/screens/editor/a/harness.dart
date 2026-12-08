import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  final updated = <Profile>[];
  final modeSwitches = <TunnelMode>[];
  Object? updateError;

  FakeEditorIo(
    this.model, {
    this.apps = const [],
    this.restricted = false,
    this.warningSeen = true,
  });

  @override
  Future<RoutingModel> readRouting(int id) async => model;

  @override
  Future<String?> writeRouting(int id, RoutingModel next) async {
    final refusal = refuseNext;
    if (refusal != null) {
      refuseNext = null;
      return refusal;
    }
    model = next;
    writes.add(next);
    return null;
  }

  @override
  Future<String?> switchTunnelMode(int id, TunnelMode mode) async {
    modeSwitches.add(mode);
    model = model.copyWith(tunnelMode: mode);
    return null;
  }

  @override
  Future<List<Package>> installedApps() async => apps;

  @override
  Future<bool> appListRestricted() async => restricted;

  @override
  void putProfile(Profile profile) => putProfiles.add(profile);

  @override
  Future<void> updateProfile(Profile profile) async {
    if (updateError case final e?) throw e;
    updated.add(profile);
  }

  @override
  Future<bool> replaceProfileFile(Profile profile) async => false;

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
      value: '192.0.2.71/32',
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
}) async {
  final fake =
      io ??
      FakeEditorIo(
        model,
        apps: apps ?? sampleApps,
        restricted: restricted,
        warningSeen: warningSeen,
      );
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // A fresh navigator, so nothing a previous pump opened stays on top.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileEditorIoProvider.overrideWithValue(fake),
        profilesProvider.overrideWithBuild((_, _) => [profile ?? urlProfile()]),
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
