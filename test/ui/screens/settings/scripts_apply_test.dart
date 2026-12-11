import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/script_rollbacks.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/settings/scripts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import 'settings_host.dart';
import '../../finders.dart';
import 'settings_fakes.dart';

void main() {
  // The strings the tests read without a widget, whichever runs first.
  setUpAll(() => AppLocalizations.load(const Locale('en')));

  group('script reset', () {
    final scripts = [
      Script(id: 1, label: 'a', lastUpdateTime: DateTime(2026)),
      Script(id: 2, label: 'b', lastUpdateTime: DateTime(2026)),
    ];

    test('drops every record before touching any file', () async {
      final deleted = <int>[];
      final container = ProviderContainer(
        overrides: [
          scriptsProvider.overrideWith(() => FakeScripts(scripts, deleted)),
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
      final fake = FakeScripts(scripts, deleted);
      final container = ProviderContainer(
        overrides: [
          scriptsProvider.overrideWith(() => fake),
          // No database here: no profile uses the scripts.
          profilesProvider.overrideWithBuild((_, _) => const []),
        ],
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
        // The refresh is at [stage]: what comes before it may wait on the
        // platform, longer than a turn of the event loop under load.
        final there = Completer<void>();
        Future<void> hold(String at) async {
          if (stage != at) return;
          there.complete();
          await gate.future;
        }

        final refresh = refreshScript(
          container,
          scripts.first,
          urlOf: (_) async => 'https://scripts.example/a.js',
          download: (_) async {
            await hold('download');
            return 'new';
          },
          contentOf: (_) async => 'old',
          check: (_, _) async => null,
          save: (s, _) async {
            await hold('save');
            return s;
          },
          clearFiles: (id) async => cleared.add(id),
        );
        await there.future;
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
            () => FakeScripts(scripts, deleted),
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

  group('Script rollbacks per profile', () {
    test(
      'a profile not in use keeps the way back until it is applied',
      () async {
        var restored = 0;
        final container = ProviderContainer(
          overrides: [
            scriptRollbackStoreProvider.overrideWithValue(
              MemoryRollbackStore(),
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
              MemoryRollbackStore(),
            ),
            scriptRestorerProvider.overrideWithValue(
              (_, content) async => written.add(content),
            ),
            scriptsProvider.overrideWith(
              () => FakeScripts([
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
      final store = MemoryRollbackStore();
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
      final store = MemoryRollbackStore({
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
          scriptRollbackStoreProvider.overrideWithValue(MemoryRollbackStore()),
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
}
