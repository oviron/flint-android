import 'package:flint/common/future.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/profile_references.dart';
import 'package:flint/providers/cold_config.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/ui/screens/settings/dns.dart';
import 'package:flint/ui/screens/settings/logic.dart';
import 'package:flint/ui/screens/settings/widgets.dart';
import 'package:flint/ui/screens/settings/scripts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_host.dart';
import 'settings_fakes.dart';

void main() {
  testWidgets('an emptied server list is flagged on the DNS page', (
    tester,
  ) async {
    final container = await pumpSettings(tester, const DnsView());
    container.read(overrideDnsProvider.notifier).value = true;
    container
        .read(patchClashConfigProvider.notifier)
        .update((s) => s.withDns(s.dns.copyWith(nameserver: const [])));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('A server list is empty', findRichText: true),
      findsOneWidget,
    );
    // Toggling something else afterwards still builds with servers.
    container
        .read(patchClashConfigProvider.notifier)
        .update((s) => s.withDns(s.dns.copyWith(preferH3: true)));
    final keys = container.read(patchClashConfigProvider).dnsOverrideKeys;
    expect(keys, containsAll(['nameserver', 'prefer-h3']));
    expect(
      container
          .read(patchClashConfigProvider)
          .dns
          .withServersFilled()
          .nameserver,
      defaultDns.nameserver,
    );
  });

  group('DNS modes', () {
    testWidgets('only the DNS modes the core takes are offered', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const DnsView());
      container.read(overrideDnsProvider.notifier).value = true;
      container
          .read(patchClashConfigProvider.notifier)
          .update(
            (s) => s.copyWith(dns: s.dns.copyWith(enhancedMode: DnsMode.hosts)),
          );
      await tester.pumpAndSettle();
      expect(find.text('hosts'), findsNothing);
      expect(
        find.text(
          'The core does not support the “hosts” mode, so fakeIp runs. Pick a mode.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('normal'));
      await tester.pumpAndSettle();
      expect(
        container.read(patchClashConfigProvider).dns.enhancedMode,
        DnsMode.normal,
      );
    });
  });

  test('DNS servers are checked as they are typed', () {
    expect(dnsServerValid('https://9.9.9.9/dns-query'), isTrue);
    expect(dnsServerValid('tls://dns.example'), isTrue);
    expect(dnsServerValid('8.8.8.8'), isTrue);
    expect(dnsServerValid('system://'), isTrue);
    expect(dnsServerValid('ftp://dns.example'), isFalse);
    expect(dnsServerValid('not a server'), isFalse);
    expect(dnsBootstrapValid('1.1.1.1'), isTrue);
    expect(dnsBootstrapValid('dns.example'), isFalse);
    expect(dnsBootstrapValid('https://1.1.1.1/dns-query'), isTrue);
    expect(listenAddressValid('0.0.0.0:1053'), isTrue);
    expect(listenAddressValid('0.0.0.0'), isFalse);
  });

  group('Renamed groups and DNS keys', () {
    final group = {
      'name': 'Proxy',
      'type': 'select',
      'proxies': ['DIRECT'],
    };

    test('a renamed group left in rules is found', () {
      expect(
        missingReferences({
          'proxy-groups': [
            {...group, 'name': 'Main'},
          ],
          'rules': ['DOMAIN,a.example,Proxy', 'MATCH,DIRECT'],
        }),
        ['Proxy'],
      );
      expect(
        missingReferences({
          'proxy-groups': [
            group,
            {
              'name': 'Auto',
              'type': 'url-test',
              'proxies': ['Proxy', 'gone'],
            },
          ],
          'rules': ['MATCH,Proxy'],
        }),
        ['gone'],
      );
      expect(
        missingReferences({
          'proxy-groups': [group],
          'rules': ['MATCH,Proxy'],
        }),
        isEmpty,
      );
    });

    test(
      'a refreshed script renaming a group is refused before it is kept',
      () async {
        final profile = testProfile.copyWith(
          overwriteType: OverwriteType.script,
          scriptId: 7,
        );
        final container = ProviderContainer(
          overrides: [
            profilesProvider.overrideWithBuild((_, _) => [profile]),
          ],
        );
        addTearDown(container.dispose);
        final script = Script(
          id: 7,
          label: 's',
          lastUpdateTime: DateTime(2026),
        );
        final error = await checkScriptForProfiles(
          container,
          script,
          'renames',
          loadConfig: (_) async => {
            'proxy-groups': [group],
            'rules': ['MATCH,Proxy'],
          },
          // Valid JavaScript that renames the group the rule points to.
          evaluate: (_, config) async => {
            ...config,
            'proxy-groups': [
              {...group, 'name': 'Main'},
            ],
          },
          validate: (_) async => '',
        );
        expect(error, contains('Proxy'));
      },
    );

    test('a refreshed script the core then refuses comes back', () async {
      final container = ProviderContainer(
        overrides: [
          profilesProvider.overrideWithBuild((_, _) => const []),
          // The save runs in the profile lane; this test's own.
          profileQueueProvider.overrideWithValue(SerialQueue()),
          scriptsProvider.overrideWith(
            () => FakeScripts([
              Script(id: 1, label: 'a', lastUpdateTime: DateTime(2026)),
            ], []),
          ),
          // The profile in use runs the script.
          currentSetupStateProvider.overrideWithValue(
            SetupState(
              profileId: 1,
              profileLastUpdateDate: 1,
              overwriteType: OverwriteType.script,
              addedRules: const [],
              script: Script(id: 1, label: 'a', lastUpdateTime: DateTime(2026)),
              overrideDns: false,
              dns: defaultDns,
              dnsOverrideKeys: const {},
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final keep = container.listen(scriptsProvider, (_, _) {});
      addTearDown(keep.close);
      await container.read(scriptsProvider.future);
      final written = <String>[];
      final result = await refreshScript(
        container,
        container.read(scriptsProvider).value!.single,
        urlOf: (_) async => 'https://scripts.example/a.js',
        download: (_) async => 'new',
        contentOf: (_) async => written.lastOrNull ?? 'old',
        check: (_, _) async => null,
        save: (s, c) async {
          written.add(c);
          return s;
        },
      );
      expect(result.outcome, ScriptRefresh.updated);
      // The apply queue takes the record with the change and runs it on a
      // refusal.
      final taken = container.read(settingsUndoJournalProvider).take(script: 1);
      expect(taken, hasLength(1));
      await taken.single.undo();
      expect(written, ['new', 'old']);
    });

    test('taking back one DNS key keeps another changed with it', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final q = ColdApplyQueue(
        read: c.read,
        apply: () async =>
            c
                .read(patchClashConfigProvider)
                .dns
                .nameserverPolicy
                .containsKey('bad')
            ? ApplyVerdict.refused
            : ApplyVerdict.accepted,
        applyFinal: () async => ApplyVerdict.accepted,
        onRolledBack: () {},
        delay: const Duration(days: 1),
      );
      addTearDown(q.dispose);
      c
          .read(patchClashConfigProvider.notifier)
          .update(
            (s) => s.withDns(s.dns.copyWith(nameserverPolicy: {'bad': 'x'})),
          );
      q.changed();
      c
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.withDns(s.dns.copyWith(preferH3: true)));
      q.changed();
      await q.run();
      final dns = c.read(patchClashConfigProvider).dns;
      expect(dns.nameserverPolicy, isEmpty);
      expect(dns.preferH3, isTrue);
    });

    test('bootstrap servers may use DoH or DoT to an IP', () {
      expect(dnsBootstrapValid('https://1.1.1.1/dns-query'), isTrue);
      expect(dnsBootstrapValid('tls://1.1.1.1'), isTrue);
      expect(dnsBootstrapValid('https://dns.example/dns-query'), isFalse);
    });

    testWidgets('a map entry saved and edited reaches the setting', (
      tester,
    ) async {
      final writes = <Map<String, String>>[];
      await pumpSettings(
        tester,
        SetMapEditorPage(
          title: 'hosts',
          map: const {'a.example': '1.1.1.1'},
          onChanged: writes.add,
          addLabel: 'Add',
          keyLabel: 'Key',
          valueLabel: 'Value',
        ),
      );
      await tester.tap(find.text('a.example'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(1), '9.9.9.9');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(writes.last, {'a.example': '9.9.9.9'});
    });
  });
}
