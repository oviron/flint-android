import 'dart:convert';

import 'package:flint/enum/enum.dart';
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

  test('the tunnel is built with the app set accepted with the config, '
      'never a set the selection last resolved', () async {
    await AppLocalizations.load(const Locale('en'));
    const accepted = AccessControlProps(
      enable: true,
      acceptList: ['org.example.bank'],
    );
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWithBuild((_, _) => const []),
        // Another profile's set, still held after a read that failed.
        effectiveAccessControlProvider.overrideWith(
          (_) async => const AccessControlProps(
            enable: true,
            acceptList: ['org.example.other'],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(sharedStateProvider, (_, _) {});
    await container.read(effectiveAccessControlProvider.future);

    container
        .read(appliedCoreProvider.notifier)
        .accepted(
          const {},
          profileId: 3,
          port: 7890,
          lan: false,
          setupState: const SetupState(
            profileId: 3,
            profileLastUpdateDate: 0,
            overwriteType: OverwriteType.standard,
            addedRules: [],
            script: null,
            overrideDns: false,
            dns: defaultDns,
            dnsOverrideKeys: {},
          ),
          accessControl: accepted,
        );

    expect(
      container.read(sharedStateProvider).vpnOptions?.accessControlProps,
      accepted,
    );
  });
}
