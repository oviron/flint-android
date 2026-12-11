import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/enum/enum.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/location_permission.dart';
import 'package:flint/providers/network_rules.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/theme.dart';
import 'package:flint/ui/screens/settings/logic.dart';
import 'package:flint/ui/screens/settings/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

final testProfile = Profile(
  id: 1,
  label: 'Mobile.yaml',
  autoUpdateDuration: const Duration(hours: 24),
  lastUpdateDate: DateTime.now().subtract(const Duration(days: 10)),
);

/// What the settings screens read from the system or the database,
/// replaced with quiet defaults, keyed by provider so a test can swap one.
Map<Object, Override> settingsBaseOverrides({
  Profile? profile,
  List<NetworkRule> rules = const [],
}) => {
  appVersionProvider: appVersionProvider.overrideWithValue('0.2.7'),
  batteryExemptionProvider: batteryExemptionProvider.overrideWithBuild(
    (_, _) => true,
  ),
  autoStartProvider: autoStartProvider.overrideWithBuild((_, _) => false),
  currentProfileProvider: currentProfileProvider.overrideWithValue(profile),
  profilesProvider: profilesProvider.overrideWithBuild((_, _) => [?profile]),
  effectiveAccessControlProvider: effectiveAccessControlProvider.overrideWith(
    (_) async => const AccessControlProps(),
  ),
  if (profile != null)
    profileRuleCountProvider(profile.id): profileRuleCountProvider(
      profile.id,
    ).overrideWith((_) async => 36),
  profileSnifferProvider: profileSnifferProvider.overrideWith(
    (_) async => ProfileSniffer.none,
  ),
  dnsSourceProvider: dnsSourceProvider.overrideWith(
    (_) async => DnsSource.profile,
  ),
  siblingBuildProvider: siblingBuildProvider.overrideWith((_) async => null),
  logDirectoryProvider: logDirectoryProvider.overrideWith((_) async => null),
  locationPermissionProvider: locationPermissionProvider.overrideWithBuild(
    (_, _) => LocationPermissionState.granted,
  ),
  networkRulesStreamProvider: networkRulesStreamProvider.overrideWith(
    (_) => Stream.value(rules),
  ),
  globalRulesProvider: globalRulesProvider.overrideWithBuild(
    (_, _) => Stream.value(const []),
  ),
  scriptsProvider: scriptsProvider.overrideWithBuild(
    (_, _) => Stream.value(const []),
  ),
  libraryBundledVersionsProvider: libraryBundledVersionsProvider.overrideWith(
    (_) async => const {kLibMihomo: '0.3.14-compat.2'},
  ),
  activeLibraryDirsProvider: activeLibraryDirsProvider.overrideWith(
    (_) async => const {},
  ),
  runningCoreProvider: runningCoreProvider.overrideWith((_) async => null),
  installedLibrariesProvider: installedLibrariesProvider.overrideWith(
    (_) async => const [],
  ),
  libraryExpectedAbiProvider: libraryExpectedAbiProvider.overrideWith(
    (_) async => const {},
  ),
  libraryDeviceAbiProvider: libraryDeviceAbiProvider.overrideWith(
    (_) async => 'arm64-v8a',
  ),
  libraryReleasesProvider(kLibMihomo): libraryReleasesProvider(
    kLibMihomo,
  ).overrideWith((_) async => const []),
};

/// Pumps [child] as a page of the app, in [locale], and settles.
Future<ProviderContainer> pumpSettings(
  WidgetTester tester,
  Widget child, {
  Map<Object, Override> overrides = const {},
  Profile? profile,
  List<NetworkRule> rules = const [],
  Locale locale = const Locale('en'),
  Size size = const Size(390, 1600),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: {
      ...settingsBaseOverrides(profile: profile, rules: rules),
      ...overrides,
    }.values.toList(),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: uiHost.navigatorKey,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        locale: locale,
        theme: buildIskraTheme(brightness: Brightness.dark),
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}
