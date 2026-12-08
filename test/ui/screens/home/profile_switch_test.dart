import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/home/home_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_host.dart';

void main() {
  group('the profile kept when a switch is refused', () {
    test('goes back to the profile the core last accepted', () {
      expect(
        profileToKeep(target: 2, current: 2, accepted: 1, profileIds: [1, 2]),
        1,
      );
    });

    test('no way back: nothing accepted before, or it is gone', () {
      expect(
        profileToKeep(
          target: 2,
          current: 2,
          accepted: null,
          profileIds: [1, 2],
        ),
        isNull,
      );
      expect(
        profileToKeep(target: 2, current: 2, accepted: 3, profileIds: [1, 2]),
        isNull,
      );
    });

    test('a re-apply of the accepted profile has nothing to go back to', () {
      expect(
        profileToKeep(target: 1, current: 1, accepted: 1, profileIds: [1, 2]),
        isNull,
      );
    });

    test('a newer switch wins over the rollback', () {
      expect(
        profileToKeep(
          target: 2,
          current: 3,
          accepted: 1,
          profileIds: [1, 2, 3],
        ),
        isNull,
      );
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
