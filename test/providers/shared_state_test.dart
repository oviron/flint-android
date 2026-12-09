import 'dart:convert';

import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the service is told the language picked in the app', () async {
    await AppLocalizations.load(const Locale('en'));
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWithBuild((_, _) => const []),
        effectiveAccessControlProvider.overrideWith(
          (_) async => const AccessControlProps(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(sharedStateProvider, (_, _) {});
    expect(container.read(sharedStateProvider).locale, isNull);

    container
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(locale: 'ru'));
    final state = container.read(sharedStateProvider);
    expect(state.locale, 'ru');
    expect(
      json.decode(json.encode(state.needSyncSharedState)),
      containsPair('locale', 'ru'),
    );
  });
}
