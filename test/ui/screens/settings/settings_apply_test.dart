import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/profile_routing/profile_references.dart';
import 'package:flint/providers/applied_port_auth.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/manager/effects/vpn_reestablish_effect.dart';
import 'package:flint/manager/network_rules_bridge.dart';
import 'package:flint/providers/cold_config.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/script_rollbacks.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/settings/appearance.dart';
import 'package:flint/ui/screens/settings/backup.dart';
import 'package:flint/ui/screens/settings/providers.dart';
import 'package:flint/ui/screens/settings/core_version.dart';
import 'package:flint/ui/screens/settings/dns.dart';
import 'package:flint/ui/screens/settings/geodata.dart';
import 'package:flint/ui/screens/settings/global_rules.dart';
import 'package:flint/ui/screens/settings/logging.dart';
import 'package:flint/ui/screens/settings/logic.dart';
import 'package:flint/ui/screens/settings/widgets.dart';
import 'package:flint/ui/screens/settings/scripts.dart';
import 'package:flint/ui/screens/settings/settings_view.dart';
import 'package:flint/ui/screens/settings/work_mode.dart';
import 'package:flint/ui/screens/diag/diag_logic.dart';
import 'package:flint/ui/screens/diag/diagnostics_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_host.dart';
import '../../finders.dart';

class _InUse extends Notifier<SetupState?> {
  @override
  SetupState? build() => null;

  void set(SetupState? setup) => state = setup;
}

final _inUseProvider = NotifierProvider<_InUse, SetupState?>(_InUse.new);

class _StoredGlobalRules extends GlobalRules {
  final List<Rule> initial;

  _StoredGlobalRules(this.initial);

  @override
  Stream<List<Rule>> build() => Stream.value(initial);

  @override
  void delAll(Iterable<int> ruleIds) => value = [
    for (final r in value)
      if (!ruleIds.contains(r.id)) r,
  ];

  @override
  void put(Rule rule) => value = value.copyAndPut(rule);
}

class _FakeScripts extends Scripts {
  final List<Script> initial;
  final List<int> deleted;

  _FakeScripts(this.initial, this.deleted);

  @override
  Stream<List<Script>> build() => Stream.value(initial);

  @override
  void put(Script script) => value = [...value, script];

  @override
  void del(int id) {
    deleted.add(id);
    value = [
      for (final s in value)
        if (s.id != id) s,
    ];
  }
}

class _MemoryRollbackStore implements ScriptRollbackStore {
  Map<int, ScriptRollback> records;

  _MemoryRollbackStore([this.records = const {}]);

  @override
  Future<Map<int, ScriptRollback>> load() async => records;

  @override
  Future<void> save(Map<int, ScriptRollback> records) async =>
      this.records = records;
}

class _FakeLibrary extends LibraryController {
  final resets = <String>[];

  @override
  Future<void> resetToBundled(String label, {required bool wasRunning}) async {
    resets.add(label);
  }
}

void main() {
  group('Logging', () {
    testWidgets('the core can be told to log nothing', (tester) async {
      final container = await pumpSettings(tester, const LoggingView());
      await tester.tap(find.text('Log nothing'));
      await tester.pumpAndSettle();
      expect(
        container.read(patchClashConfigProvider).logLevel,
        LogLevel.silent,
      );
    });

    testWidgets('logcat can be silenced too', (tester) async {
      final container = await pumpSettings(tester, const LoggingView());
      await tester.tap(find.text('File and logcat level'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nothing').first);
      await tester.pumpAndSettle();
      expect(container.read(appSettingProvider).logcatLevel, LogLevel.silent);
    });

    testWidgets('«Open the logs» opens the logs', (tester) async {
      await pumpSettings(tester, const LoggingView());
      await tester.tap(find.text('Open the logs'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final diag = tester.widget<DiagnosticsView>(find.byType(DiagnosticsView));
      expect(diag.initialSegment, DiagSegment.logs);
    });
  });

  group('geo databases', () {
    test('the core\'s answer is what the page says', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(await runGeoUpdate(container, update: () async => ''), '');
      expect(
        await runGeoUpdate(container, update: () async => 'blocked'),
        'blocked',
      );
      expect(
        await runGeoUpdate(container, update: () async => throw 'gone'),
        'gone',
      );
      expect(container.read(isUpdatingProvider(geoUpdatingKey)), isFalse);
    });
  });

  group('Work mode', () {
    testWidgets('a profile with its own logins shows those', (tester) async {
      await pumpSettings(
        tester,
        const WorkModeView(),
        overrides: {
          appliedPortAuthProvider: appliedPortAuthProvider.overrideWithBuild(
            (_, _) => ['alice:s3cret'],
          ),
        },
      );
      expect(find.text('From the profile'), findsOneWidget);
      await tester.tap(find.text('Password'));
      await tester.pumpAndSettle();
      expect(find.text('alice'), findsOneWidget);
      expect(find.text('s3cret'), findsOneWidget);
    });

    testWidgets('without a local address the port is named alone', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      container.read(localIpProvider.notifier).value = '';
      await tester.pumpAndSettle();
      expect(find.text('Other devices can connect to 7890'), findsOneWidget);
    });
  });

  group('Core version', () {
    testWidgets('⋮ «Reset» asks once', (tester) async {
      final library = _FakeLibrary();
      await pumpSettings(
        tester,
        const CoreVersionView(),
        overrides: {
          activeLibraryDirsProvider: activeLibraryDirsProvider.overrideWith(
            (_) async => const {kLibMihomo: '/libs/mihomo-v0.3.15'},
          ),
          libraryControllerProvider: libraryControllerProvider.overrideWith(
            () => library,
          ),
        },
      );
      await tester.tap(findTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      expect(find.text('Switch core version'), findsNothing);
      expect(library.resets, [kLibMihomo]);
    });

    testWidgets('no releases say so instead of an empty card', (tester) async {
      await pumpSettings(tester, const CoreVersionView());
      expect(
        find.text('No other versions for this phone yet.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('connecting at boot says it also follows an update', (
    tester,
  ) async {
    await pumpSettings(tester, const SettingsView());
    expect(find.text('And after Flint updates'), findsOneWidget);
  });

  testWidgets('accent swatches can be tapped by TalkBack', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpSettings(tester, const AppearanceView());
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp(r'^Colour: ')).first,
    );
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('an added colour can be removed alone', (tester) async {
    final container = await pumpSettings(tester, const AppearanceView());
    const custom = 0xFF123456;
    container
        .read(themeSettingProvider.notifier)
        .update(
          (s) => s.copyWith(
            primaryColor: custom,
            primaryColors: [...defaultPrimaryColors, custom],
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove this colour'));
    await tester.pumpAndSettle();
    final theme = container.read(themeSettingProvider);
    expect(theme.primaryColors, defaultPrimaryColors);
    expect(theme.primaryColor, defaultPrimaryColor);
    expect(find.text('Remove this colour'), findsNothing);
  });

  group('Port logins and list editors', () {
    test('the port logins are those the core accepted', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final auth = container.read(appliedPortAuthProvider.notifier);
      expect(container.read(appliedPortAuthProvider), isNull);
      auth.publish(const {
        'mixed-port': 7890,
        'authentication': ['alice:a'],
      }, accepted: true);
      expect(container.read(appliedPortAuthProvider), ['alice:a']);
      // A refused config is not shown, and the last one is gone with it.
      auth.publish(const {
        'authentication': ['bob:b'],
      }, accepted: false);
      expect(container.read(appliedPortAuthProvider), isNull);
      auth.publish(const {'mixed-port': 7890}, accepted: true);
      expect(container.read(appliedPortAuthProvider), isEmpty);
      // No profile yet: the core runs no port, and its logins say nothing
      // of those the port will take.
      auth.publish(const <String, dynamic>{}, accepted: true);
      expect(container.read(appliedPortAuthProvider), isNull);
      expect(isFlintAuthentication(['fl-clash:x'], 'fl-clash'), isTrue);
      expect(
        isFlintAuthentication(['fl-clash:x', 'bob:y'], 'fl-clash'),
        isFalse,
      );
    });

    testWidgets('the page follows a config the core accepts later', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      expect(find.text('After connecting'), findsOneWidget);
      container.read(appliedPortAuthProvider.notifier).publish(const {
        'mixed-port': 7890,
        'authentication': ['alice:a'],
      }, accepted: true);
      await tester.pumpAndSettle();
      expect(find.text('From the profile'), findsOneWidget);
    });

    testWidgets('a port refused while «Только порт» runs is said here', (
      tester,
    ) async {
      final container = await pumpSettings(
        tester,
        const WorkModeView(),
        overrides: {isStartProvider: isStartProvider.overrideWithValue(true)},
      );
      final config = container.read(patchClashConfigProvider.notifier);
      config.update((c) => c.copyWith(mixedPort: 7890));
      config.update((c) => c.copyWith(mixedPort: 7891));
      container.read(portTakenProvider.notifier).refuse(7891, listened: 7890);
      await tester.pump();
      expect(
        find.text('Port 7891 is taken by another program'),
        findsOneWidget,
      );
      // The row shows the port that runs, not the one refused.
      expect(find.text('7890'), findsWidgets);
      expect(find.text('7891'), findsNothing);
    });

    testWidgets('a port refused with Flint off is said here too', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      final config = container.read(patchClashConfigProvider.notifier);
      config.update((c) => c.copyWith(mixedPort: 7890));
      config.update((c) => c.copyWith(mixedPort: 7891));
      container.read(portTakenProvider.notifier).refuse(7891, listened: 7890);
      await tester.pump();
      expect(
        find.text('Port 7891 is taken by another program'),
        findsOneWidget,
      );
    });

    testWidgets('before the first connection the logins are not guessed', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      expect(find.text('After connecting'), findsOneWidget);
      // The core's config without a profile opens no port: not «Not needed».
      container
          .read(appliedPortAuthProvider.notifier)
          .publish(const <String, dynamic>{}, accepted: true);
      await tester.pumpAndSettle();
      expect(find.text('After connecting'), findsOneWidget);
      expect(find.text('Not needed'), findsNothing);
    });

    testWidgets('Flint\'s own login reads as set', (tester) async {
      await pumpSettings(
        tester,
        const WorkModeView(),
        overrides: {
          appliedPortAuthProvider: appliedPortAuthProvider.overrideWithBuild(
            (_, _) => ['flint:abc', 'fl-clash:abc'],
          ),
        },
      );
      expect(find.text('Set'), findsOneWidget);
    });

    test('a download in flight is not started twice', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final gate = Completer<String>();
      var calls = 0;
      Future<String> slow() {
        calls++;
        return gate.future;
      }

      final first = runGeoUpdate(container, update: slow);
      // Time for an unwatched auto-dispose provider to go away.
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      expect(await runGeoUpdate(container, update: slow), isNull);
      expect(calls, 1);
      gate.complete('');
      expect(await first, '');
      expect(container.read(isUpdatingProvider(geoUpdatingKey)), isFalse);
    });

    testWidgets('a nested list brings back its default', (tester) async {
      final writes = <List<String>>[];
      await pumpSettings(
        tester,
        SetListEditorPage(
          title: 'list',
          items: const ['mine'],
          onChanged: writes.add,
          addLabel: 'Add',
          fieldLabel: 'Value',
          resetTo: const ['default'],
        ),
      );
      await tester.tap(findTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      expect(writes.last, ['default']);
      expect(find.text('default'), findsOneWidget);
    });

    testWidgets('hosts keep several values and lose only the removed one', (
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
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'b.example');
      await tester.enterText(find.byType(TextField).at(1), '2.2.2.2, 3.3.3.3');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(writes.last, {
        'a.example': '1.1.1.1',
        'b.example': '2.2.2.2,3.3.3.3',
      });
      await tester.tap(findTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(writes.last, {'b.example': '2.2.2.2,3.3.3.3'});
    });
  });

  group('script reset', () {
    final scripts = [
      Script(id: 1, label: 'a', lastUpdateTime: DateTime(2026)),
      Script(id: 2, label: 'b', lastUpdateTime: DateTime(2026)),
    ];

    test('drops every record before touching any file', () async {
      final deleted = <int>[];
      final container = ProviderContainer(
        overrides: [
          scriptsProvider.overrideWith(() => _FakeScripts(scripts, deleted)),
        ],
      );
      addTearDown(container.dispose);
      final keep = container.listen(scriptsProvider, (_, _) {});
      addTearDown(keep.close);
      await container.read(scriptsProvider.future);
      final files = Completer<void>();
      final reset = deleteScripts(
        container,
        scripts,
        clearFiles: (_) => files.future,
      );
      // The files are still being cleared; the records are all gone.
      expect(deleted, [1, 2]);
      expect(container.read(scriptsProvider).value, isEmpty);
      files.complete();
      await reset;
    });

    Future<ProviderContainer> container0(List<int> deleted) async {
      final fake = _FakeScripts(scripts, deleted);
      final container = ProviderContainer(
        overrides: [scriptsProvider.overrideWith(() => fake)],
      );
      addTearDown(container.dispose);
      final keep = container.listen(scriptsProvider, (_, _) {});
      addTearDown(keep.close);
      await container.read(scriptsProvider.future);
      return container;
    }

    for (final stage in ['download', 'save']) {
      test('a reset during the $stage of a refresh wins', () async {
        final deleted = <int>[];
        final cleared = <int>[];
        final container = await container0(deleted);
        final gate = Completer<void>();
        final refresh = refreshScript(
          container,
          scripts.first,
          urlOf: (_) async => 'https://scripts.example/a.js',
          download: (_) async {
            if (stage == 'download') await gate.future;
            return 'new';
          },
          contentOf: (_) async => 'old',
          check: (_, _) async => null,
          save: (s, _) async {
            if (stage == 'save') await gate.future;
            return s;
          },
          clearFiles: (id) async => cleared.add(id),
        );
        await Future<void>.delayed(Duration.zero);
        await deleteScripts(container, scripts, clearFiles: (_) async {});
        gate.complete();
        expect((await refresh).outcome, ScriptRefresh.gone);
        expect(container.read(scriptsProvider).value, isEmpty);
        // A file written after the reset is taken back out.
        expect(cleared, stage == 'save' ? [1] : isEmpty);
      });
    }

    test('a manual save during a refresh is not overwritten', () async {
      final container = await container0([]);
      final gate = Completer<void>();
      var saved = 0;
      final refresh = refreshScript(
        container,
        scripts.first,
        urlOf: (_) async => 'https://scripts.example/a.js',
        download: (_) async {
          await gate.future;
          return 'from the link';
        },
        contentOf: (_) async => 'old',
        check: (_, _) async => null,
        save: (s, _) async {
          saved++;
          return s.copyWith(label: 'overwritten');
        },
      );
      await Future<void>.delayed(Duration.zero);
      markScriptChanged(container, scripts.first.id);
      gate.complete();
      expect((await refresh).outcome, ScriptRefresh.gone);
      expect(saved, 0);
      expect(container.read(scriptsProvider).value!.map((s) => s.label), [
        'a',
        'b',
      ]);
    });

    test('a new version the core refuses keeps the old script', () async {
      final container = await container0([]);
      var saved = 0;
      final result = await refreshScript(
        container,
        scripts.first,
        urlOf: (_) async => 'https://scripts.example/a.js',
        download: (_) async => 'broken',
        contentOf: (_) async => 'old',
        check: (_, content) async =>
            content == 'broken' ? 'proxy group has no proxies' : null,
        save: (s, _) async {
          saved++;
          return s;
        },
      );
      expect(result.outcome, ScriptRefresh.refused);
      expect(result.error, 'proxy group has no proxies');
      expect(saved, 0);
      expect(container.read(scriptsProvider).value, scripts);
    });

    testWidgets('⋮ «Reset» deletes all scripts', (tester) async {
      final deleted = <int>[];
      await pumpSettings(
        tester,
        const ScriptsSettingsView(),
        overrides: {
          scriptsProvider: scriptsProvider.overrideWith(
            () => _FakeScripts(scripts, deleted),
          ),
        },
      );
      await tester.tap(
        find.descendant(
          of: find.byType(IskraAppBar),
          matching: findTooltip('More'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      expect(deleted, [1, 2]);
      expect(find.text('No scripts'), findsOneWidget);
    });
  });

  testWidgets('a linked WebDAV shows when the last backup was made', (
    tester,
  ) async {
    final container = await pumpSettings(
      tester,
      const BackupView(),
      overrides: {
        davLastBackupProvider: davLastBackupProvider.overrideWith(
          (_) async => DateTime.now().subtract(const Duration(days: 2)),
        ),
      },
    );
    container.read(davSettingProvider.notifier).value = const DAVProps(
      uri: 'https://dav.example',
      user: 'me',
      password: 'p',
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Last backup: 2 days ago'), findsOneWidget);
    // Let the connection check of the made-up server time out.
    await tester.pump(const Duration(minutes: 2));
  });

  group('settings reach the running core', () {
    const setup = SetupState(
      profileId: 1,
      profileLastUpdateDate: 0,
      overwriteType: OverwriteType.standard,
      addedRules: [],
      script: null,
      overrideDns: false,
      dns: defaultDns,
      dnsOverrideKeys: {},
    );

    ProviderContainer containerWith(SetupState? state) {
      final container = ProviderContainer(
        overrides: [currentSetupStateProvider.overrideWithValue(state)],
      );
      addTearDown(container.dispose);
      return container;
    }

    void expectApply(
      String what,
      void Function(ProviderContainer c) change, {
      bool apply = true,
    }) {
      test('$what ${apply ? 'is' : 'is not'} applied again', () {
        final container = containerWith(setup);
        final before = container.read(coldConfigInputsProvider);
        change(container);
        expect(
          needsColdApply(before, container.read(coldConfigInputsProvider)),
          apply,
        );
      });
    }

    void patch(ProviderContainer c, ClashConfig Function(ClashConfig) f) =>
        c.read(patchClashConfigProvider.notifier).update(f);

    expectApply(
      'a DNS server',
      (c) => patch(
        c,
        (s) => s.withDns(s.dns.copyWith(nameserver: ['tls://dns.example'])),
      ),
    );
    expectApply(
      'the own DNS switch',
      (c) => c.read(overrideDnsProvider.notifier).value = true,
    );
    expectApply(
      'the system DNS',
      (c) => c
          .read(networkSettingProvider.notifier)
          .update((s) => s.copyWith(appendSystemDns: true)),
    );
    expectApply(
      'a sniffer protocol',
      (c) => patch(
        c,
        (s) =>
            s.copyWith(sniffer: toggleSniffProtocol(s.sniffer, 'QUIC', false)),
      ),
    );
    expectApply(
      'hosts',
      (c) => patch(c, (s) => s.copyWith(hosts: {'a.example': '1.1.1.1'})),
    );
    expectApply(
      'the lists on demand',
      (c) => patch(c, (s) => s.copyWith(onDemandLists: true)),
    );
    expectApply(
      'the SOCKS port',
      (c) => patch(c, (s) => s.copyWith(socksPort: 7891)),
    );
    expectApply(
      'geo database addresses',
      (c) => patch(
        c,
        (s) => s.copyWith(
          geoXUrl: s.geoXUrl.copyWith(mmdb: 'https://geo.example/c.mmdb'),
        ),
      ),
    );
    expectApply(
      'the subscription User-Agent',
      (c) => c
          .read(appSettingProvider.notifier)
          .update((s) => s.copyWith(userAgent: 'MyClient/1.0')),
    );
    // Hot settings go through updateConfig, not a full apply.
    expectApply(
      'the routing mode',
      (c) => patch(c, (s) => s.copyWith(mode: Mode.global)),
      apply: false,
    );
    expectApply(
      'the MTU',
      (c) => patch(c, (s) => s.copyWith.tun(mtu: 1500)),
      apply: false,
    );

    test('rules for all profiles and scripts are applied again', () {
      final before = containerWith(setup).read(coldConfigInputsProvider);
      final rules = containerWith(
        setup.copyWith(addedRules: [const Rule(id: 1, value: 'MATCH,DIRECT')]),
      ).read(coldConfigInputsProvider);
      expect(needsColdApply(before, rules), isTrue);
      final script = containerWith(
        setup.copyWith(overwriteType: OverwriteType.script),
      ).read(coldConfigInputsProvider);
      expect(needsColdApply(before, script), isTrue);
    });

    test('a new profile is left to its own switch', () {
      final before = containerWith(setup).read(coldConfigInputsProvider);
      final other = containerWith(
        setup.copyWith(profileId: 2),
      ).read(coldConfigInputsProvider);
      expect(needsColdApply(before, other), isFalse);
      final none = containerWith(null).read(coldConfigInputsProvider);
      expect(needsColdApply(none, before), isFalse);
    });
  });

  group('What a setting restarts', () {
    const setup = SetupState(
      profileId: 1,
      profileLastUpdateDate: 0,
      overwriteType: OverwriteType.standard,
      addedRules: [],
      script: null,
      overrideDns: false,
      dns: defaultDns,
      dnsOverrideKeys: {},
    );

    ProviderContainer container() {
      final c = ProviderContainer(
        overrides: [currentSetupStateProvider.overrideWithValue(setup)],
      );
      addTearDown(c.dispose);
      return c;
    }

    // Each setting is the tunnel's (re-established by VpnManager when the
    // VpnState differs from the one the tunnel was made with), the core's
    // (a full apply), or both.
    final cases = <String, (void Function(ProviderContainer), bool, bool)>{
      'system proxy': (
        (c) => c
            .read(vpnSettingProvider.notifier)
            .update((s) => s.copyWith(systemProxy: true)),
        true,
        true,
      ),
      'IPv6 of the tunnel': (
        (c) => c
            .read(vpnSettingProvider.notifier)
            .update((s) => s.copyWith(ipv6: true)),
        true,
        false,
      ),
      'MTU': (
        (c) => c
            .read(patchClashConfigProvider.notifier)
            .update((s) => s.copyWith.tun(mtu: 1500)),
        true,
        false,
      ),
      'stack': (
        (c) => c
            .read(patchClashConfigProvider.notifier)
            .update((s) => s.copyWith.tun(stack: TunStack.gvisor)),
        true,
        false,
      ),
      'routing': (
        (c) => c
            .read(networkSettingProvider.notifier)
            .update((s) => s.copyWith(routeMode: RouteMode.bypassPrivate)),
        true,
        false,
      ),
      'DNS hijacking': (
        (c) => c
            .read(vpnSettingProvider.notifier)
            .update((s) => s.copyWith(dnsHijacking: false)),
        true,
        false,
      ),
      'a DNS server': (
        (c) => c
            .read(patchClashConfigProvider.notifier)
            .update(
              (s) => s.withDns(s.dns.copyWith(nameserver: ['tls://d.example'])),
            ),
        false,
        true,
      ),
      'hosts': (
        (c) => c
            .read(patchClashConfigProvider.notifier)
            .update((s) => s.copyWith(hosts: {'a.example': '1.1.1.1'})),
        false,
        true,
      ),
    };
    for (final MapEntry(key: what, value: (change, tunnel, core))
        in cases.entries) {
      test('$what: tunnel $tunnel, core $core', () {
        final c = container();
        final vpn = c.read(vpnStateProvider);
        final cold = c.read(coldConfigInputsProvider);
        change(c);
        expect(c.read(vpnStateProvider) != vpn, tunnel);
        expect(needsColdApply(cold, c.read(coldConfigInputsProvider)), core);
        // The tunnel is re-established against the state it was made with.
        expect(
          shouldRunVpnReestablish(
            isStarted: true,
            forceReestablish: false,
            currentVpnState: c.read(vpnStateProvider),
            lastVpnState: vpn,
          ),
          tunnel,
        );
      });
    }

    test('an emptied server list holds nothing back', () async {
      final c = container();
      var applies = 0;
      final sub = c.listen(
        coldConfigInputsProvider,
        (p, n) => reapplyOnColdChange(p, n, () => applies++),
      );
      addTearDown(sub.close);
      c.read(overrideDnsProvider.notifier).value = true;
      await c.pump();
      expect(applies, 1);
      void servers(List<String> list) => c
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.withDns(s.dns.copyWith(defaultNameserver: list)));
      // The build puts other servers in place of an emptied list, so the
      // change goes out like any other.
      servers([]);
      await c.pump();
      expect(applies, 2);
      servers(['8.8.8.8']);
      await c.pump();
      expect(applies, 3);
    });

    test('the hot settings are left to updateConfig', () async {
      final c = container();
      var applies = 0;
      final sub = c.listen(
        coldConfigInputsProvider,
        (p, n) => reapplyOnColdChange(p, n, () => applies++),
      );
      addTearDown(sub.close);
      c
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.copyWith(mode: Mode.global, allowLan: true));
      await c.pump();
      expect(applies, 0);
      c
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.copyWith(hosts: {'b.example': '2.2.2.2'}));
      await c.pump();
      expect(applies, 1);
    });
  });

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

  group('Edits the core refuses', () {
    test('a rule the core would refuse is caught before saving', () {
      expect(ruleValueValid('IP-CIDR,10.0.0.0/33,DIRECT'), isFalse);
      expect(ruleValueValid('IP-CIDR,10.0.0.0/8,DIRECT'), isTrue);
      expect(ruleValueValid('DOMAIN-SUFFIX,bank.example,DIRECT'), isTrue);
      expect(ruleValueValid('MATCH,DIRECT'), isTrue);
      expect(ruleContentValid(RuleAction.IP_CIDR, '10.0.0.0/33'), isFalse);
    });

    // A core that refuses a DNS server listening on «bad».
    ColdApplyQueue queue(
      ProviderContainer c, {
      void Function()? rolledBack,
      Future<void> Function()? slow,
      List<String>? log,
      bool Function()? refuse,
    }) {
      Future<ApplyVerdict> core() async {
        await slow?.call();
        log?.add('apply');
        final bad =
            c.read(patchClashConfigProvider).dns.listen == 'bad' ||
            (refuse?.call() ?? false);
        return bad ? ApplyVerdict.refused : ApplyVerdict.accepted;
      }

      final q = ColdApplyQueue(
        read: c.read,
        apply: core,
        applyFinal: () async {
          log?.add('final');
          return core();
        },
        onRolledBack: rolledBack ?? () {},
        delay: const Duration(days: 1),
      );
      addTearDown(q.dispose);
      return q;
    }

    void dnsListen(ProviderContainer c, String v) => c
        .read(patchClashConfigProvider.notifier)
        .update((s) => s.withDns(s.dns.copyWith(listen: v)));
    void hosts(ProviderContainer c) => c
        .read(patchClashConfigProvider.notifier)
        .update((s) => s.copyWith(hosts: {'a.example': '1.1.1.1'}));

    test(
      'an edit of the profile that applied itself is not applied again',
      () async {
        final c = ProviderContainer();
        addTearDown(c.dispose);
        var applies = 0;
        var stillNeeded = false;
        final q = ColdApplyQueue(
          read: c.read,
          apply: () async {
            applies++;
            return ApplyVerdict.accepted;
          },
          applyFinal: () async => ApplyVerdict.accepted,
          onRolledBack: () {},
          delay: const Duration(days: 1),
          needed: () async => stillNeeded,
        );
        addTearDown(q.dispose);
        // An editor saved the profile: no setting moved, nothing journaled.
        q.changed();
        await q.run();
        expect(applies, 0);
        // The same, while the core does not run the profile as it is now.
        stillNeeded = true;
        q.changed();
        await q.run();
        expect(applies, 1);
        // A settings change always goes to the core.
        stillNeeded = false;
        hosts(c);
        q.changed();
        await q.run();
        expect(applies, 2);
      },
    );

    for (final order in ['hosts first', 'bad DNS first']) {
      test(
        'hosts and a bad DNS together: only the DNS goes back ($order)',
        () async {
          final c = ProviderContainer();
          addTearDown(c.dispose);
          var rolled = 0;
          final q = queue(c, rolledBack: () => rolled++);
          if (order == 'hosts first') {
            hosts(c);
            q.changed();
            dnsListen(c, 'bad');
            q.changed();
          } else {
            dnsListen(c, 'bad');
            q.changed();
            hosts(c);
            q.changed();
          }
          await q.run();
          final patch = c.read(patchClashConfigProvider);
          expect(patch.dns.listen, defaultDns.listen);
          expect(patch.hosts, {'a.example': '1.1.1.1'});
          expect(rolled, 1);
        },
      );
    }

    test('an edit made while the first apply runs keeps its own', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final gate = Completer<void>();
      var waited = false;
      final q = queue(
        c,
        slow: () async {
          if (!waited) {
            waited = true;
            await gate.future;
          }
        },
      );
      dnsListen(c, 'bad');
      q.changed();
      final running = q.run();
      // The second edit lands while the core is still answering the first.
      hosts(c);
      q.changed();
      gate.complete();
      await running;
      final patch = c.read(patchClashConfigProvider);
      expect(patch.dns.listen, defaultDns.listen);
      expect(patch.hosts, {'a.example': '1.1.1.1'});
    });

    test('a refused switch of the lists on demand is taken back', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      var rolled = 0;
      final q = queue(
        c,
        rolledBack: () => rolled++,
        refuse: () => c.read(patchClashConfigProvider).onDemandLists,
      );
      c
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.copyWith(onDemandLists: true));
      q.changed();
      await q.run();
      expect(c.read(patchClashConfigProvider).onDemandLists, isFalse);
      expect(rolled, 1);
    });

    test('a refused rule or script change is undone', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      var undone = 0;
      final q = queue(c, refuse: () => undone == 0);
      c.read(settingsUndoJournalProvider).record(() async => undone++);
      q.changed();
      await q.run();
      expect(undone, 1);
    });

    test('a refused setting does not undo a rule saved with it', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      var undone = 0;
      final q = queue(c);
      c.read(settingsUndoJournalProvider).record(() async => undone++);
      dnsListen(c, 'bad');
      q.changed();
      await q.run();
      expect(undone, 0);
      expect(c.read(patchClashConfigProvider).dns.listen, defaultDns.listen);
    });

    test('an edit of the profile alone leaves the record of a setting', () {
      const setup = SetupState(
        profileId: 1,
        profileLastUpdateDate: 1,
        overwriteType: OverwriteType.standard,
        addedRules: [],
        script: null,
        overrideDns: false,
        dns: defaultDns,
        dnsOverrideKeys: {},
      );
      // The file of the profile was edited: its own apply follows.
      expect(
        profileEditOnly(setup, setup.copyWith(profileLastUpdateDate: 2)),
        isTrue,
      );
      // A rule for all profiles came with it: the record is that rule's.
      expect(
        profileEditOnly(
          setup,
          setup.copyWith(
            profileLastUpdateDate: 2,
            addedRules: const [Rule(id: 7, value: 'DOMAIN,a.example,DIRECT')],
          ),
        ),
        isFalse,
      );
      expect(profileEditOnly(setup, setup), isFalse);
    });

    test('a record goes only with the change of its own rule or script', () {
      final journal = SettingsUndoJournal(
        inUse: () => SetupState(
          profileId: 1,
          profileLastUpdateDate: 1,
          overwriteType: OverwriteType.script,
          addedRules: const [Rule(id: 7, value: 'DOMAIN,a.example,DIRECT')],
          script: Script(id: 5, label: 's', lastUpdateTime: DateTime(2026)),
          overrideDns: false,
          dns: defaultDns,
          dnsOverrideKeys: const {},
        ),
      );
      journal.record(() async {}, script: 5);
      journal.record(() async {}, rules: {7});
      // Another profile's edit, another script: neither record is theirs.
      expect(journal.take(script: 6), isEmpty);
      expect(journal.take(rules: {7}), hasLength(1));
      expect(journal.take(script: 5), hasLength(1));
      expect(journal.take(), isEmpty);
    });

    test('a change of the setup names the rules and the script it moved', () {
      const rule = Rule(id: 7, value: 'DOMAIN,a.example,DIRECT');
      const setup = SetupState(
        profileId: 1,
        profileLastUpdateDate: 1,
        overwriteType: OverwriteType.standard,
        addedRules: [rule],
        script: null,
        overrideDns: false,
        dns: defaultDns,
        dnsOverrideKeys: {},
      );
      final moved = storedChange(
        setup,
        setup.copyWith(
          addedRules: [rule.copyWith(value: 'DOMAIN,b.example,DIRECT')],
        ),
      );
      expect(moved.rules, {7});
      expect(moved.script, isNull);
      expect(storedChange(setup, setup).rules, isEmpty);
    });

    group('Records settled by their own change', () {
      const rule7 = Rule(id: 7, value: 'DOMAIN,a.example,DIRECT');
      const rule8 = Rule(id: 8, value: 'DOMAIN,b.example,DIRECT');
      const inUse = SetupState(
        profileId: 1,
        profileLastUpdateDate: 1,
        overwriteType: OverwriteType.standard,
        addedRules: [rule7, rule8],
        script: null,
        overrideDns: false,
        dns: defaultDns,
        dnsOverrideKeys: {},
      );
      const rule7b = Rule(id: 7, value: 'DOMAIN,c.example,DIRECT');
      const rule8b = Rule(id: 8, value: 'DOMAIN,d.example,DIRECT');

      ProviderContainer withSetup() {
        final c = ProviderContainer(
          overrides: [
            currentSetupStateProvider.overrideWith(
              (ref) => ref.watch(_inUseProvider),
            ),
          ],
        );
        addTearDown(c.dispose);
        c.read(_inUseProvider.notifier).set(inUse);
        return c;
      }

      void setSetup(ProviderContainer c, SetupState setup) =>
          c.read(_inUseProvider.notifier).set(setup);

      test(
        'a script the profile in use does not run is settled at once',
        () async {
          final c = withSetup();
          var undone = 0;
          final q = queue(c);
          final command = c
              .read(settingsUndoJournalProvider)
              .record(() async => undone++, script: 9);
          expect(command.settlement, ColdSettlement.unvalidated);
          // A refused change made right after it is not its own.
          dnsListen(c, 'bad');
          q.changed();
          await q.run();
          expect(undone, 0);
        },
      );

      test(
        'a rule record waits for its own change, whenever it comes',
        () async {
          final c = withSetup();
          var undone = 0;
          var refusing = true;
          final q = queue(
            c,
            refuse: () =>
                refusing &&
                c.read(currentSetupStateProvider)!.addedRules.first == rule7b,
          );
          final command = c.read(settingsUndoJournalProvider).record(() async {
            undone++;
            refusing = false;
          }, rules: {7});
          // An unrelated change, refused: the record is not its own.
          dnsListen(c, 'bad');
          q.changed();
          await q.run();
          expect(undone, 0);
          expect(command.settlement, isNull);
          // Its own change, refused: it is undone and settled as such.
          setSetup(c, inUse.copyWith(addedRules: const [rule7b, rule8]));
          q.changed();
          await q.run();
          expect(undone, 1);
          expect(command.settlement, ColdSettlement.undone);
        },
      );

      test('of two rule records only the refused one is undone', () async {
        final c = withSetup();
        var undone7 = 0;
        var undone8 = 0;
        var bad8 = true;
        final q = queue(c, refuse: () => bad8);
        final journal = c.read(settingsUndoJournalProvider);
        final first = journal.record(() async => undone7++, rules: {7});
        final second = journal.record(() async {
          undone8++;
          bad8 = false;
        }, rules: {8});
        setSetup(c, inUse.copyWith(addedRules: const [rule7b, rule8b]));
        q.changed();
        await q.run();
        expect(undone8, 1);
        expect(undone7, 0);
        expect(second.settlement, ColdSettlement.undone);
        expect(first.settlement, ColdSettlement.kept);
      });

      test(
        'a record made after the batch was taken waits for its own change',
        () async {
          final c = withSetup();
          final gate = Completer<void>();
          var waited = false;
          var undone = 0;
          final q = queue(
            c,
            slow: () async {
              if (!waited) {
                waited = true;
                await gate.future;
              }
            },
          );
          hosts(c);
          q.changed();
          final running = q.run();
          // The first batch is with the core; this record is not part of it.
          final late = c
              .read(settingsUndoJournalProvider)
              .record(() async => undone++, rules: {7});
          dnsListen(c, 'other');
          q.changed();
          gate.complete();
          await running;
          expect(late.settlement, isNull);
          setSetup(c, inUse.copyWith(addedRules: const [rule7b, rule8]));
          q.changed();
          await q.run();
          expect(late.settlement, ColdSettlement.kept);
          expect(undone, 0);
        },
      );

      test('a switch to another profile settles the records of the last', () {
        final c = withSetup();
        final q = queue(c);
        final command = c
            .read(settingsUndoJournalProvider)
            .record(() async {}, rules: {7});
        setSetup(c, inUse.copyWith(profileId: 2));
        q.seen();
        expect(command.settlement, ColdSettlement.unvalidated);
        expect(c.read(settingsUndoJournalProvider).take(rules: {7}), isEmpty);
      });

      test(
        'a refused save of a rule saved again meanwhile leaves the later save',
        () async {
          final c = ProviderContainer(
            overrides: [
              currentSetupStateProvider.overrideWith(
                (ref) => ref.watch(_inUseProvider),
              ),
              globalRulesProvider.overrideWith(
                () => _StoredGlobalRules([rule7]),
              ),
            ],
          );
          addTearDown(c.dispose);
          final keep = c.listen(globalRulesProvider, (_, _) {});
          addTearDown(keep.close);
          await c.read(globalRulesProvider.future);
          c.read(_inUseProvider.notifier).set(inUse);
          Rule stored() => c.read(globalRulesProvider).value!.single;
          // The core refuses every version of the rule but the first.
          final q = queue(c, refuse: () => stored() != rule7);
          const first = Rule(id: 7, value: 'DOMAIN,first.example,DIRECT');
          const second = Rule(id: 7, value: 'DOMAIN,second.example,DIRECT');
          putGlobalRule(c, first);
          setSetup(c, inUse.copyWith(addedRules: const [first, rule8]));
          q.changed();
          // Saved again before the first save's apply is answered.
          putGlobalRule(c, second);
          await q.run();
          expect(stored(), second);
        },
      );

      test('no answer from the core takes nothing back', () async {
        final c = withSetup();
        var applies = 0;
        var undone = 0;
        final q = ColdApplyQueue(
          read: c.read,
          apply: () async {
            applies++;
            return ApplyVerdict.unknown;
          },
          applyFinal: () async {
            applies++;
            return ApplyVerdict.unknown;
          },
          onRolledBack: () {},
          delay: const Duration(days: 1),
        );
        addTearDown(q.dispose);
        final command = c
            .read(settingsUndoJournalProvider)
            .record(() async => undone++, rules: {7});
        dnsListen(c, 'bad');
        setSetup(c, inUse.copyWith(addedRules: const [rule7b, rule8]));
        q.changed();
        await q.run();
        expect(applies, 1);
        expect(undone, 0);
        expect(c.read(patchClashConfigProvider).dns.listen, 'bad');
        expect(command.settlement, ColdSettlement.unknown);
      });

      test(
        'a final apply the core refuses does not keep the records',
        () async {
          final c = withSetup();
          // Refused, then the state without the DNS change taken, then the
          // DNS change alone refused, then the final apply refused as well.
          final verdicts = [
            ApplyVerdict.refused,
            ApplyVerdict.accepted,
            ApplyVerdict.refused,
            ApplyVerdict.refused,
          ];
          final q = ColdApplyQueue(
            read: c.read,
            apply: () async => verdicts.removeAt(0),
            applyFinal: () async => verdicts.removeAt(0),
            onRolledBack: () {},
            delay: const Duration(days: 1),
          );
          addTearDown(q.dispose);
          final command = c
              .read(settingsUndoJournalProvider)
              .record(() async {}, rules: {7});
          dnsListen(c, 'other');
          setSetup(c, inUse.copyWith(addedRules: const [rule7b, rule8]));
          q.changed();
          await q.run();
          expect(verdicts, isEmpty);
          expect(command.settlement, ColdSettlement.refused);
        },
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
          scriptsProvider.overrideWith(
            () => _FakeScripts([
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

  group('Script rollbacks per profile', () {
    test(
      'a profile not in use keeps the way back until it is applied',
      () async {
        var restored = 0;
        final container = ProviderContainer(
          overrides: [
            scriptRollbackStoreProvider.overrideWithValue(
              _MemoryRollbackStore(),
            ),
            scriptRestorerProvider.overrideWithValue(
              (_, _) async => restored++,
            ),
          ],
        );
        addTearDown(container.dispose);
        final rollbacks = container.read(scriptRollbacksProvider.notifier);
        rollbacks.register(7, {1, 2}, 'old');
        // Profile 1 is in use and the core takes it with the new version.
        rollbacks.applied(1);
        expect(container.read(scriptRollbacksProvider)[7]!.profileIds, {2});
        // Another profile is refused for its own reasons: nothing to put back.
        expect(await rollbacks.restoreFor(3), isFalse);
        // Profile 2 is switched to later and refused: the old version returns.
        expect(await rollbacks.restoreFor(2), isTrue);
        expect(restored, 1);
        expect(container.read(scriptRollbacksProvider), isEmpty);
      },
    );

    test(
      'a refresh keeps a way back for each profile using the script',
      () async {
        final active = testProfile.copyWith(
          overwriteType: OverwriteType.script,
          scriptId: 1,
        );
        const idle = Profile(
          id: 2,
          autoUpdateDuration: Duration.zero,
          overwriteType: OverwriteType.script,
          scriptId: 1,
        );
        final written = <String>[];
        final container = ProviderContainer(
          overrides: [
            profilesProvider.overrideWithBuild((_, _) => [active, idle]),
            scriptRollbackStoreProvider.overrideWithValue(
              _MemoryRollbackStore(),
            ),
            scriptRestorerProvider.overrideWithValue(
              (_, content) async => written.add(content),
            ),
            scriptsProvider.overrideWith(
              () => _FakeScripts([
                Script(id: 1, label: 'a', lastUpdateTime: DateTime(2026)),
              ], []),
            ),
          ],
        );
        addTearDown(container.dispose);
        final keep = container.listen(scriptsProvider, (_, _) {});
        addTearDown(keep.close);
        await container.read(scriptsProvider.future);
        final checked = <int>[];
        await refreshScript(
          container,
          container.read(scriptsProvider).value!.single,
          urlOf: (_) async => 'https://scripts.example/a.js',
          download: (_) async => 'new',
          contentOf: (_) async => 'old',
          // The pre-check builds every user, active or not.
          check: (s, c) => checkScriptForProfiles(
            container,
            s,
            c,
            loadConfig: (id) async {
              checked.add(id);
              return {
                'rules': ['MATCH,DIRECT'],
              };
            },
            evaluate: (_, config) async => config,
            validate: (_) async => '',
          ),
          save: (s, c) async {
            written.add(c);
            return s;
          },
        );
        expect(checked, [1, 2]);
        expect(container.read(scriptRollbacksProvider)[1]!.profileIds, {1, 2});
        container.read(scriptRollbacksProvider.notifier).applied(1);
        expect(
          await container.read(scriptRollbacksProvider.notifier).restoreFor(2),
          isTrue,
        );
        expect(written, ['new', 'old']);
      },
    );
  });

  group('Script rollbacks across restarts', () {
    test('the way back survives a restart', () async {
      final store = _MemoryRollbackStore();
      final before = ProviderContainer(
        overrides: [scriptRollbackStoreProvider.overrideWithValue(store)],
      );
      before.read(scriptRollbacksProvider.notifier).register(7, {2}, 'old');
      await before.read(scriptRollbacksProvider.notifier).settled;
      before.dispose();
      expect(store.records[7]!.profileIds, {2});

      final restored = <(int, String)>[];
      final after = ProviderContainer(
        overrides: [
          scriptRollbackStoreProvider.overrideWithValue(store),
          scriptRestorerProvider.overrideWithValue(
            (id, content) async => restored.add((id, content)),
          ),
        ],
      );
      addTearDown(after.dispose);
      final rollbacks = after.read(scriptRollbacksProvider.notifier);
      expect(await rollbacks.restoreFor(2), isTrue);
      expect(restored, [(7, 'old')]);
      await rollbacks.settled;
      expect(store.records, isEmpty);
    });

    test('what this run settled wins over the saved records', () async {
      final store = _MemoryRollbackStore({
        7: const ScriptRollback(profileIds: {1, 2}, content: 'old'),
        8: const ScriptRollback(profileIds: {2}, content: 'old'),
      });
      final c = ProviderContainer(
        overrides: [scriptRollbackStoreProvider.overrideWithValue(store)],
      );
      addTearDown(c.dispose);
      final rollbacks = c.read(scriptRollbacksProvider.notifier)
        ..clear(8)
        ..applied(1);
      await rollbacks.settled;
      expect(c.read(scriptRollbacksProvider).keys, [7]);
      expect(c.read(scriptRollbacksProvider)[7]!.profileIds, {2});
    });

    test('the file keeps the records between runs', () async {
      final dir = await Directory.systemTemp.createTemp('rollbacks');
      addTearDown(() => dir.delete(recursive: true));
      final store = FileScriptRollbackStore(directory: () async => dir.path);
      await store.save({
        7: const ScriptRollback(profileIds: {1, 2}, content: 'a = 1;'),
      });
      final read = await store.load();
      expect(read[7]!.profileIds, {1, 2});
      expect(read[7]!.content, 'a = 1;');
      await store.save(const {});
      expect(await store.load(), isEmpty);
    });

    test('a profile the service switches to is built with the old script '
        'when the new one is refused', () async {
      var script = 'new';
      final c = ProviderContainer(
        overrides: [
          scriptRollbackStoreProvider.overrideWithValue(_MemoryRollbackStore()),
          scriptRestorerProvider.overrideWithValue(
            (_, content) async => script = content,
          ),
        ],
      );
      addTearDown(c.dispose);
      final rollbacks = c.read(scriptRollbacksProvider.notifier)
        ..register(7, {2}, 'old');
      var checks = 0;
      Future<Map<String, dynamic>> build(int id, Map<int, String> scripts) =>
          Future.value({
            'script': scripts[7] ?? script,
            'rules': ['MATCH,DIRECT'],
          });
      Future<String?> check(Map<String, dynamic> config) async {
        checks++;
        return config['script'] == 'new' ? 'refused' : null;
      }

      // A profile with nothing unproven is not checked.
      final other = await buildProvenProfile(
        3,
        build: build,
        rollbacks: rollbacks,
        check: check,
      );
      expect(other.config['script'], 'new');
      expect(other.previous, isNull);
      expect(checks, 0);
      final baked = await buildProvenProfile(
        2,
        build: build,
        rollbacks: rollbacks,
        check: check,
      );
      expect(checks, 1);
      expect(baked.config['script'], 'old');
      expect(baked.previous, isNull);
      expect(c.read(scriptRollbacksProvider), isEmpty);
    });

    test('a script that leaves no servers is refused', () async {
      final profile = testProfile.copyWith(
        overwriteType: OverwriteType.script,
        scriptId: 7,
      );
      final c = ProviderContainer(
        overrides: [
          profilesProvider.overrideWithBuild((_, _) => [profile]),
        ],
      );
      addTearDown(c.dispose);
      final script = Script(id: 7, label: 's', lastUpdateTime: DateTime(2026));
      Future<String?> run(Map<String, dynamic> raw) => checkScriptForProfiles(
        c,
        script,
        'filters',
        loadConfig: (_) async => raw,
        evaluate: (_, config) async => {...config, 'proxies': const []},
        validate: (_) async => '',
      );
      expect(
        await run({
          'proxies': [
            {'name': 'a', 'type': 'socks5', 'server': 'a.example', 'port': 1},
          ],
          'rules': ['MATCH,DIRECT'],
        }),
        appLocalizations.setScriptNoProxies,
      );
      // A profile that had none to begin with is no worse for it.
      expect(
        await run({
          'rules': ['MATCH,DIRECT'],
        }),
        isNull,
      );
    });
  });

  group('Background switches', () {
    ProviderContainer container() {
      final c = ProviderContainer(
        overrides: [
          scriptRollbackStoreProvider.overrideWithValue(_MemoryRollbackStore()),
          scriptRestorerProvider.overrideWithValue((_, _) async {}),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('a profile that passes the check is baked with its previous scripts '
        'beside it, for the service to fall back on', () async {
      final c = container();
      final rollbacks = c.read(scriptRollbacksProvider.notifier)
        ..register(7, {2}, 'old');
      final baked = await buildProvenProfile(
        2,
        build: (id, scripts) async => {'script': scripts[7] ?? 'new'},
        rollbacks: rollbacks,
        check: (_) async => null,
      );
      expect(baked.config['script'], 'new');
      expect(baked.previous!['script'], 'old');
      // Nothing is decided yet: the record waits for a real apply.
      expect(c.read(scriptRollbacksProvider)[7]!.profileIds, {2});
    });

    test('A applied while B is chosen settles A only', () async {
      final c = container();
      final rollbacks = c.read(scriptRollbacksProvider.notifier)
        ..register(7, {2}, 'old');
      // Profile 1 was being applied when profile 2 was picked.
      expect(
        await settleProfileApply(
          rollbacks,
          accepted: true,
          builtProfileId: 1,
          selectedProfileId: 2,
        ),
        ApplyFollowUp.done,
      );
      expect(c.read(scriptRollbacksProvider)[7]!.profileIds, {2});
      // Profile 2's own apply is refused: its old script is still at hand.
      expect(
        await settleProfileApply(
          rollbacks,
          accepted: false,
          builtProfileId: 2,
          selectedProfileId: 2,
        ),
        ApplyFollowUp.retry,
      );
      expect(c.read(scriptRollbacksProvider), isEmpty);
    });

    test(
      'a refused profile no longer chosen leaves the next apply be',
      () async {
        final c = container();
        final rollbacks = c.read(scriptRollbacksProvider.notifier)
          ..register(7, {1}, 'old')
          ..register(8, {2}, 'old');
        expect(
          await settleProfileApply(
            rollbacks,
            accepted: false,
            builtProfileId: 1,
            selectedProfileId: 2,
            fallbackProfileId: 3,
          ),
          ApplyFollowUp.superseded,
        );
        // Its own script went back; profile 2's record is untouched.
        expect(c.read(scriptRollbacksProvider).keys, [8]);
      },
    );

    test('a background switch refused even on old scripts goes back to the '
        'profile before', () async {
      final c = container();
      final rollbacks = c.read(scriptRollbacksProvider.notifier);
      expect(
        await settleProfileApply(
          rollbacks,
          accepted: false,
          builtProfileId: 2,
          selectedProfileId: 2,
          fallbackProfileId: 1,
        ),
        ApplyFollowUp.fallBack,
      );
      // Chosen by hand, with nothing to go back to: the tunnel stops.
      expect(
        await settleProfileApply(
          rollbacks,
          accepted: false,
          builtProfileId: 2,
          selectedProfileId: 2,
        ),
        ApplyFollowUp.stop,
      );
    });

    test('a rule set the config no longer has is found', () {
      expect(
        missingReferences({
          'rule-providers': {'ads-v2': <String, dynamic>{}},
          'rules': ['RULE-SET,ads,REJECT', 'MATCH,DIRECT'],
        }),
        ['ads'],
      );
      expect(
        missingReferences({
          'rule-providers': {'ads': <String, dynamic>{}},
          'rules': ['RULE-SET,ads,REJECT', 'MATCH,DIRECT'],
        }),
        isEmpty,
      );
    });
  });

  group('Refused network-rule switches', () {
    // What a network-rule switch runs through: the bridge handler, then
    // one apply that settles itself, with a core that refuses profile 2
    // unless its old script is back.
    Future<
      ({
        List<int> attempts,
        int switches,
        int current,
        bool vpnOn,
        bool ok,
        List<int?> settled,
        int? switchedAs,
      })
    >
    switchTo(int target, {bool withRecord = false}) async {
      final c = ProviderContainer(
        overrides: [
          scriptRollbackStoreProvider.overrideWithValue(_MemoryRollbackStore()),
          scriptRestorerProvider.overrideWithValue((_, _) async {}),
        ],
      );
      addTearDown(c.dispose);
      var restored = false;
      final rollbacks = c.read(scriptRollbacksProvider.notifier);
      if (withRecord) {
        rollbacks.register(7, {2}, 'old');
        c.listen(scriptRollbacksProvider, (_, next) {
          if (next.isEmpty) restored = true;
        });
      }
      var current = 1;
      var vpnOn = true;
      var switches = 0;
      final attempts = <int>[];
      var ok = false;
      final settled = <int?>[];
      int? switchedAs;
      await switchForNetworkRule(
        target,
        request: 9,
        current: () => current,
        lastApplied: () async => 1,
        settled: (profileId) async => settled.add(profileId),
        switchProfile: (id, {fallbackProfileId}) async {
          switches++;
          // The stop and start the switch may bring about name it.
          switchedAs = requestInScope;
          current = id;
          final guard = ProfileSwitchGuard();
          final settled = await applyUntilSettled(
            step: (fallback) async {
              attempts.add(current);
              final accepted = current != 2 || restored;
              return settleApplyStep(
                guard,
                rollbacks,
                attempted: current,
                current: current,
                failure: accepted ? null : 'refused',
                fallbackProfileId: fallback,
                profileIds: const [1, 2],
              );
            },
            select: (id) => current = id,
            fallbackProfileId: fallbackProfileId,
          );
          if (settled.outcome is ApplyStop) vpnOn = false;
          return ok = settled.outcome is ApplyDone && !settled.fellBack;
        },
      );
      return (
        attempts: attempts,
        switches: switches,
        current: current,
        vpnOn: vpnOn,
        ok: ok,
        settled: settled,
        switchedAs: switchedAs,
      );
    }

    test('a refused network-rule switch brings the profile before back '
        'in the same apply, with the tunnel up', () async {
      final r = await switchTo(2);
      expect(r.switches, 1);
      expect(r.attempts, [2, 1]);
      expect(r.current, 1);
      expect(r.vpnOn, isTrue);
      expect(r.ok, isFalse);
    });

    test('a switch says where it ended: the rule\'s profile, or the one '
        'before when refused', () async {
      expect((await switchTo(2, withRecord: true)).settled, [2]);
      expect((await switchTo(2)).settled, [1]);
      expect((await switchTo(1)).settled, [1]);
    });

    test('what a switch runs carries its number', () async {
      expect((await switchTo(2)).switchedAs, 9);
      // Outside it, nothing does.
      expect(requestInScope, isNull);
    });

    test('a switch is done only once the service has heard where it '
        'ended', () async {
      final heard = Completer<void>();
      var done = false;
      final switching = switchForNetworkRule(
        2,
        request: 9,
        current: () => 2,
        lastApplied: () async => 1,
        settled: (_) => heard.future,
        switchProfile: (_, {fallbackProfileId}) async => true,
      ).then((_) => done = true);
      await pumpEventQueue();
      expect(done, isFalse);
      heard.complete();
      await switching;
      expect(done, isTrue);
    });

    test('a profile picked by hand during the switch is not said to be '
        'where it ended', () async {
      final settled = <int?>[];
      var current = 1;
      await switchForNetworkRule(
        2,
        request: 9,
        current: () => current,
        lastApplied: () async => 1,
        settled: (profileId) async => settled.add(profileId),
        switchProfile: (_, {fallbackProfileId}) async {
          current = 3;
          return false;
        },
      );
      expect(settled, [null]);
    });

    group('with the tunnel down and the rule wanting it up', () {
      // The switch carries the start: config A is loaded, and a start of its
      // own would bring the tunnel up on A before B is applied.
      Future<List<String>> switchAndStart(int current) async {
        final events = <String>[];
        await switchForNetworkRule(
          2,
          request: 9,
          current: () => current,
          lastApplied: () async => 1,
          settled: (profileId) async => events.add('settled $profileId'),
          switchProfile: (id, {fallbackProfileId}) async {
            await Future<void>.delayed(Duration.zero);
            events.add('switch $id');
            current = id;
            return true;
          },
          thenStart: (request) async => events.add('start $request'),
        );
        return events;
      }

      test(
        'the start comes once the switch has ended, under its number',
        () async {
          expect(await switchAndStart(1), ['switch 2', 'settled 2', 'start 9']);
        },
      );

      test('with the profile in use already, it starts all the same', () async {
        expect(await switchAndStart(2), ['settled 2', 'start 9']);
      });
    });

    test(
      'a refused switch with a refreshed script tries the old one first',
      () async {
        final r = await switchTo(2, withRecord: true);
        expect(r.switches, 1);
        expect(r.attempts, [2, 2]);
        expect(r.current, 2);
        expect(r.vpnOn, isTrue);
        expect(r.ok, isTrue);
      },
    );

    test('a fallback deleted during the switch is not chosen', () async {
      final c = ProviderContainer(
        overrides: [
          scriptRollbackStoreProvider.overrideWithValue(_MemoryRollbackStore()),
          scriptRestorerProvider.overrideWithValue((_, _) async {}),
        ],
      );
      addTearDown(c.dispose);
      final outcome = await settleApplyStep(
        ProfileSwitchGuard(),
        c.read(scriptRollbacksProvider.notifier),
        attempted: 2,
        current: 2,
        failure: 'refused',
        fallbackProfileId: 1,
        profileIds: const [2],
      );
      expect(outcome, isNot(isA<ApplyFallBack>()));
    });

    test('a switch to the profile in use does nothing', () async {
      final r = await switchTo(1);
      expect(r.switches, 0);
    });

    test('the choice a switch makes is not applied a second time', () {
      // No switch in flight: every change is applied.
      expect(needsFullSetup(1, 2, null), isTrue);
      expect(needsFullSetup(1, null, null), isTrue);
      // Switching to 2, or back to 1 after a refusal: applied by the switch.
      expect(needsFullSetup(1, 2, 2), isFalse);
      expect(needsFullSetup(1, null, 2), isFalse);
      expect(needsFullSetup(2, 1, 1), isFalse);
      // Another profile picked by hand meanwhile still gets its apply.
      expect(needsFullSetup(2, 3, 2), isTrue);
    });
  });
}
