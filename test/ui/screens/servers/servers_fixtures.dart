import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/theme.dart';
import 'package:flint/ui/screens/servers/servers_actions.dart';
import 'package:flint/ui/screens/servers/servers_logic.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const qdeUrl = 'https://qde.example.test/204';

/// The groups of a phone profile, as the core reports them: a manual entry
/// group, fallback and url-test groups nested in it, and one with no pick.
const fixtureGroups = [
  Group(
    hidden: false,
    name: 'VPN',
    type: GroupType.Selector,
    now: 'auto',
    all: [
      Proxy(name: 'auto', type: 'Fallback'),
      Proxy(name: 'udp', type: 'Selector'),
    ],
  ),
  Group(
    hidden: false,
    name: 'own',
    type: GroupType.Fallback,
    all: [
      Proxy(name: 'own-a', type: 'Vless'),
      Proxy(name: 'own-b', type: 'Vless'),
      Proxy(name: 'own-c', type: 'Vless'),
    ],
  ),
  Group(
    hidden: false,
    name: 'auto',
    type: GroupType.Fallback,
    now: 'qde',
    all: [
      Proxy(name: 'qde', type: 'URLTest'),
      Proxy(name: 'ru', type: 'URLTest'),
    ],
  ),
  Group(
    hidden: false,
    name: 'qde',
    type: GroupType.URLTest,
    now: 'qde-xhttp-2053',
    testUrl: qdeUrl,
    all: [
      Proxy(name: 'qde-xhttp-2053', type: 'Vless'),
      Proxy(name: 'qde-xhttp', type: 'Vless'),
      Proxy(name: 'qde-up', type: 'Vless'),
    ],
  ),
  Group(
    hidden: false,
    name: 'ru',
    type: GroupType.URLTest,
    now: 'ru-xhttp',
    all: [Proxy(name: 'ru-xhttp', type: 'Vless')],
  ),
  Group(
    hidden: false,
    name: 'udp',
    type: GroupType.Selector,
    now: 'qde-awg',
    all: [Proxy(name: 'qde-awg', type: 'WireGuard')],
  ),
];

class FakeServersActions extends ServersActions {
  final calls = <String>[];
  final updateResults = <String, String>{};

  /// What an import returns; null as if the pick was cancelled.
  String? importResult = '';
  Object? importError;

  @override
  bool select(Group group, String proxyName) {
    calls.add('select ${group.name} $proxyName');
    return true;
  }

  @override
  Future<void> testNode(String proxyName, String? testUrl) async {
    calls.add('testNode $proxyName $testUrl');
  }

  @override
  Future<void> testGroups(List<Group> groups) async {
    calls.add('testGroups ${groups.map((g) => g.name).join(',')}');
  }

  @override
  void changeMode(Mode mode) => calls.add('mode ${mode.name}');

  @override
  void changeSort(ProxiesSortType type) => calls.add('sort ${type.name}');

  @override
  void rememberOpenGroup(String name) => calls.add('open $name');

  @override
  Future<String> updateProvider(ExternalProvider provider) async {
    calls.add('update ${provider.name}');
    return updateResults[provider.name] ?? '';
  }

  @override
  Future<List<UpdatingMessage>> updateAllProviders(
    List<ExternalProvider> providers,
  ) async {
    calls.add('updateAll ${providers.map((p) => p.name).join(',')}');
    return [
      for (final p in providers)
        if ((updateResults[p.name] ?? '').isNotEmpty)
          UpdatingMessage(label: p.name, message: updateResults[p.name]!),
    ];
  }

  @override
  Future<String?> importProviderFile(
    ExternalProvider provider, {
    required int? profileId,
  }) async {
    calls.add('import ${provider.type} ${provider.name} profile $profileId');
    if (importError != null) throw importError!;
    return importResult;
  }
}

/// Pumps [child] on a 390×844 phone with the app's providers overridden.
Future<void> pumpServers(
  WidgetTester tester,
  Widget child, {
  required FakeServersActions actions,
  List<Group> groups = fixtureGroups,
  Map<String, String> selectedMap = const {},
  DelayMap delays = const {},
  Mode mode = Mode.rule,
  Profile? profile,
  Profile? applied,
  List<ExternalProvider> providers = const [],
  double textScale = 1,
  Size size = const Size(390, 844),
  Map<String, RuleSetSpec> ruleSets = const {},
  bool groupsRead = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        serversActionsProvider.overrideWithValue(actions),
        groupsProvider.overrideWithBuild((_, _) => groups),
        groupsReadForProvider.overrideWithBuild(
          (_, _) => groupsRead ? profile?.id : null,
        ),
        selectedMapProvider.overrideWithValue(selectedMap),
        delayDataSourceProvider.overrideWithBuild((_, _) => delays),
        patchClashConfigProvider.overrideWithBuild(
          (_, _) => ClashConfig(mode: mode),
        ),
        currentProfileProvider.overrideWithValue(profile),
        profilesProvider.overrideWithBuild((_, _) => [?profile, ?applied]),
        providersProfileIdProvider.overrideWithBuild(
          (_, _) => (applied ?? profile)?.id,
        ),
        runningRuleSetsProvider.overrideWith((_) async => ruleSets),
        providersProvider.overrideWithBuild((_, _) => providers),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        locale: const Locale('en'),
        theme: buildIskraTheme(brightness: Brightness.dark),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<AppLocalizations> loadEnglish() =>
    AppLocalizations.load(const Locale('en'));
