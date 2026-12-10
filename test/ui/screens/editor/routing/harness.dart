import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import '../profile/fakes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

const profileId = 7;

// The profile file, the core and the phone, in memory: the profile screens'
// fake with the routing pages' controls on top.
class FakeEditorIo extends FakeProfileEditRepo {
  List<Package> apps;
  bool restricted;
  bool warningSeen;

  // The next write is refused with this, once.
  String? refuseNext;

  // The models written, one per write.
  final models = <RoutingModel>[];
  final modeSwitches = <TunnelMode>[];

  // Writes and the list of apps wait for these.
  Future<void>? writeGate;
  Future<void>? appsGate;

  // What picking a file does.
  FileReplacement replacement = (replaced: false, error: null);
  List<String> categories = const [];

  FakeEditorIo(
    RoutingModel model, {
    this.apps = const [],
    this.restricted = false,
    this.warningSeen = true,
  }) : super('rules: []\n') {
    this.model = model;
  }

  // A profile whose file is [yaml] as written.
  FakeEditorIo.file(
    super.yaml, {
    this.apps = const [],
    this.restricted = false,
    this.warningSeen = true,
  });

  // The profile's file as it reads; set, the file is patched to read so.
  set model(RoutingModel next) => yaml = next.patchOnto(yaml);

  @override
  Future<String?> writeChecked(int profileId, String text) async {
    if (writeGate case final gate?) await gate;
    final refusal = refuseNext;
    if (refusal != null) {
      refuseNext = null;
      return refusal;
    }
    yaml = text;
    models.add(model);
    return null;
  }

  @override
  Future<({ModeSwitch? done, String? error})> switchTunnelMode(
    int profileId,
    TunnelMode mode,
  ) {
    modeSwitches.add(mode);
    return super.switchTunnelMode(profileId, mode);
  }

  @override
  Future<List<String>> geoCategories() async => categories;

  @override
  Future<List<Package>> installedApps() async {
    if (appsGate case final gate?) await gate;
    return apps;
  }

  @override
  Future<bool> appListRestricted() async => restricted;

  /// Holds the picker open until it completes, when set.
  Completer<void>? picking;

  // A picked file is the profile as it is, so only a refusal changes
  // anything.
  @override
  Future<String?> pickTextFile() async {
    await picking?.future;
    final r = replacement;
    if (r.error case final error?) {
      refuseNext = error;
      return '$yaml# picked\n';
    }
    return r.replaced ? yaml : null;
  }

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
      id: 'blocked-domains',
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
        ListRule(listId: 'blocked-domains', dest: toVpn),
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
        profileEditRepoProvider.overrideWithValue(fake),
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
