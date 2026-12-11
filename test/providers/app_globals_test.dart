import 'package:flint/common/common.dart';
import 'package:flint/providers/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// What used to be loose fields of the app's global state, now read from the
// graph.
void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('start and stop requests share one lane', () {
    expect(
      container.read(statusQueueProvider),
      same(container.read(statusQueueProvider)),
    );
  });

  test('delay tests count while they run, also when one fails', () async {
    final tests = container.read(delayTestsProvider.notifier);
    final seen = <int>[];
    await tests.during(
      () async => seen.add(container.read(delayTestsProvider)),
    );
    expect(seen, [1]);
    expect(container.read(delayTestsProvider), 0);

    await expectLater(
      tests.during<void>(() async => throw StateError('no core')),
      throwsStateError,
    );
    expect(container.read(delayTestsProvider), 0);
  });

  group('the scheme without a color of its own', () {
    Color seedOf(ProviderContainer container, Brightness brightness) =>
        container.read(genColorSchemeProvider(brightness)).primary;

    test('follows the default accent until the system says', () {
      expect(
        seedOf(container, Brightness.light),
        ColorScheme.fromSeed(
          seedColor: const Color(defaultPrimaryColor),
          dynamicSchemeVariant: container
              .read(themeSettingProvider)
              .schemeVariant,
        ).primary,
      );
    });

    test('follows the wallpaper of its brightness', () {
      const light = Color(0xFF2266AA);
      const dark = Color(0xFFAA6622);
      final colored = ProviderContainer(
        overrides: [
          systemColorsProvider.overrideWithValue(
            const SystemColors(
              accent: Color(0xFF00FF00),
              wallpaper: (light: light, dark: dark),
            ),
          ),
        ],
      );
      addTearDown(colored.dispose);
      expect(
        seedOf(colored, Brightness.dark),
        ColorScheme.fromSeed(
          seedColor: dark,
          brightness: Brightness.dark,
          dynamicSchemeVariant: colored
              .read(themeSettingProvider)
              .schemeVariant,
        ).primary,
      );
    });
  });
}
