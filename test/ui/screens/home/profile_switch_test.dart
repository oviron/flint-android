import 'package:flint/enum/enum.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/home/home_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_host.dart';

void main() {
  group('a profile switch the core refuses', () {
    const ids = [1, 2, 3];
    late ProfileSwitchGuard guard;

    setUp(() {
      guard = ProfileSwitchGuard();
      expect(
        guard.finish(attempted: 1, current: 1, profileIds: ids),
        isA<ApplyDone>(),
      );
    });

    test('goes back to the last good profile and says so once it is back', () {
      final back = guard.finish(
        attempted: 2,
        current: 2,
        failure: 'bad key',
        profileIds: ids,
      );
      expect((back as ApplyRollback).keep, 1);
      final done =
          guard.finish(attempted: 1, current: 1, profileIds: ids) as ApplyDone;
      expect(done.refusal, (reason: 'bad key', kept: 1));
    });

    test('a failed way back stops instead of claiming the old one stayed', () {
      guard.finish(attempted: 2, current: 2, failure: 'bad', profileIds: ids);
      final stop = guard.finish(
        attempted: 1,
        current: 1,
        failure: 'network',
        profileIds: ids,
      );
      expect((stop as ApplyStop).reason, 'network');
    });

    test('a refusal overtaken by a newer switch changes nothing', () {
      expect(
        guard.finish(attempted: 2, current: 3, failure: 'bad', profileIds: ids),
        isA<ApplyStale>(),
      );
      final done =
          guard.finish(attempted: 3, current: 3, profileIds: ids) as ApplyDone;
      expect(done.refusal, isNull);
    });

    test('nothing good to go back to stops', () {
      final fresh = ProfileSwitchGuard();
      expect(
        fresh.finish(attempted: 2, current: 2, failure: 'x', profileIds: ids),
        isA<ApplyStop>(),
      );
      expect(
        guard.finish(attempted: 2, current: 2, failure: 'x', profileIds: [2]),
        isA<ApplyStop>(),
      );
    });

    // An empty profile passes the core and fails the proxy check after it;
    // the way back is still the profile that fully worked.
    test('a profile the core took but that has no proxy still goes back', () {
      final back = guard.finish(
        attempted: 2,
        current: 2,
        failure: 'no proxy',
        profileIds: ids,
      );
      expect((back as ApplyRollback).keep, 1);
    });
  });

  testWidgets('the sheet says «Применяем…» while the switch applies', (
    tester,
  ) async {
    await pumpHome(
      tester,
      const HomeView(),
      overrides: [
        ...homeOverrides(),
        loadingProvider(LoadingTag.proxies).overrideWithBuild((_, _) => true),
      ],
    );
    await tester.tap(text('Mobile.yaml'));
    await tester.pumpAndSettle();
    expect(text('Применяем…'), findsOneWidget);
  });

  testWidgets('a refused profile is named with the reason and the one kept', (
    tester,
  ) async {
    final container = await pumpHome(
      tester,
      const HomeView(),
      overrides: homeOverrides(),
    );
    container
        .read(profileRefusalProvider.notifier)
        .report(
          const ProfileRefusal(
            reason: 'unknown key tun.stack',
            kept: 'Mobile.yaml',
          ),
        );
    await tester.tap(text('Mobile.yaml'));
    await tester.pumpAndSettle();
    expect(
      text(
        'Ядро не приняло профиль: unknown key tun.stack · остался Mobile.yaml',
      ),
      findsOneWidget,
    );
  });
}
