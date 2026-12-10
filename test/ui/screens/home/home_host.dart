import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/now.dart';
import 'package:flint/network_rules/plugin.dart';
import 'package:flint/providers/clock.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/network_state.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/theme.dart';
import 'package:flint/ui/screens/home/profiles_sheet.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

/// Mobile.yaml (active) and Blacklist.yaml, as in the design.
final mobile = Profile(
  id: 1,
  label: 'Mobile.yaml',
  url: 'https://sub.example.com/mobile',
  autoUpdateDuration: const Duration(days: 1),
  lastUpdateDate: DateTime.now().subtract(const Duration(days: 10)),
);
final blacklist = Profile(
  id: 2,
  label: 'Blacklist.yaml',
  url: 'https://sub.example.com/blacklist',
  autoUpdateDuration: const Duration(days: 1),
  lastUpdateDate: DateTime.now().subtract(const Duration(days: 10)),
);

Group _group(
  String name,
  GroupType type,
  List<String> members, {
  String? now,
}) => Group(
  name: name,
  type: type,
  now: now,
  hidden: false,
  all: [for (final m in members) Proxy(name: m, type: 'vless')],
);

/// VPN → auto → qde → qde-xhttp-2053, and GLOBAL.
final groups = [
  _group('VPN', GroupType.Selector, ['auto', 'udp'], now: 'auto'),
  _group('auto', GroupType.Fallback, ['qde', 'backup'], now: 'qde'),
  _group('qde', GroupType.URLTest, ['qde-xhttp-2053'], now: 'qde-xhttp-2053'),
  _group('udp', GroupType.Selector, ['qde-awg'], now: 'qde-awg'),
  _group('GLOBAL', GroupType.Selector, ['VPN', 'qde-xhttp-2053'], now: 'VPN'),
];

const rulesOff = NetworkRulesNow(
  enabled: false,
  snapshot: NetworkSnapshot.wifi(ssid: 'AZATOTH HOME'),
  decision: NetworkDecision.leaveAsIs,
);

class FakeUpdate extends AppUpdateNotifier {
  final UpdateState initial;
  bool dismissed = false;

  FakeUpdate([this.initial = const UpdateState(enabled: false)]);

  @override
  UpdateState build() => initial;

  @override
  Future<void> dismissBanner() async {
    dismissed = true;
    state = state.copyWith(dismissedVersion: state.latest?.version);
  }
}

class FakeRuleStatus extends LastNetworkRuleStatus {
  bool resumed = false;

  @override
  NetworkRuleStatus? build() => null;

  @override
  Future<void> resumeAutomation() async => resumed = true;
}

/// A clock that stands, with no timer to outlive a test.
class StillClock extends Clock {
  @override
  DateTime build() => now();
}

final _started = DateTime(2026);

/// The overrides every Home test starts from: two profiles, the groups
/// above, rules off and no update.
List<Override> homeOverrides({
  List<Profile>? profiles,
  int? runTime,
  NetworkDetectionState? detection,
  NetworkRulesNow now = rulesOff,
  VpnProps vpn = const VpnProps(),
  Mode mode = Mode.rule,
  FakeUpdate? update,
  FakeRuleStatus? ruleStatus,
  List<Group>? groupList,
  Clock Function() clock = StillClock.new,
}) => [
  clockProvider.overrideWith(clock),
  profilesStreamProvider.overrideWithValue(
    AsyncData(profiles ?? [mobile, blacklist]),
  ),
  currentProfileIdProvider.overrideWithBuild(
    (_, _) => (profiles ?? [mobile]).isEmpty ? null : mobile.id,
  ),
  groupsProvider.overrideWithBuild((_, _) => groupList ?? groups),
  runStateProvider.overrideWithBuild(
    (_, _) => RunState(
      startTime: runTime == null ? null : _started,
      runningSince: runTime == null ? null : _started,
    ),
  ),
  runTimeProvider.overrideWithValue(runTime),
  networkDetectionProvider.overrideWithBuild(
    (_, _) =>
        detection ?? const NetworkDetectionState(isLoading: true, ipInfo: null),
  ),
  networkRulesNowProvider.overrideWithValue(now),
  vpnSettingProvider.overrideWithBuild((_, _) => vpn),
  patchClashConfigProvider.overrideWithBuild((_, _) => ClashConfig(mode: mode)),
  appUpdateProvider.overrideWith(() => update ?? FakeUpdate()),
  lastNetworkRuleStatusProvider.overrideWith(
    () => ruleStatus ?? FakeRuleStatus(),
  ),
  profileStatsProvider.overrideWith(
    (ref, key) async => (groups: 10, nodes: 24, providers: 0),
  ),
];

/// Pumps [child] at 390×844 in Russian, the language of the design.
Future<ProviderContainer> pumpHome(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
  String? clipboard,
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await AppLocalizations.load(const Locale('ru'));
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async => call.method == 'Clipboard.getData' && clipboard != null
        ? {'text': clipboard}
        : null,
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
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
        home: child,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return container;
}

/// Finds text inside rich text too.
Finder text(String s) => find.textContaining(s, findRichText: true);
