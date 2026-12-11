import 'dart:async';

import 'package:flint/controllers/profile_applier.dart';
import 'package:flint/common/future.dart';
import 'package:flint/core/interface.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/script_rollbacks.dart';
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

    test('a failed way back keeps the tunnel on what the core runs, without '
        'claiming the old one stayed', () {
      guard.finish(attempted: 2, current: 2, failure: 'bad', profileIds: ids);
      final kept = guard.finish(
        attempted: 1,
        current: 1,
        failure: 'network',
        profileIds: ids,
      );
      expect((kept as ApplyKept).reason, 'network');
    });

    test('a refused apply of the profile that runs keeps the tunnel', () {
      final kept = guard.finish(
        attempted: 1,
        current: 1,
        failure: 'bad dns',
        profileIds: ids,
      );
      expect((kept as ApplyKept).reason, 'bad dns');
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

    test('a tunnel the core runs from an accepted config, started before the '
        'app opened, is never stopped by a refusal', () {
      // Started from the tile: the accepted snapshot names profile 1.
      final opened = ProfileSwitchGuard()..knowAccepted(1);
      expect(
        opened.finish(attempted: 2, current: 2, failure: 'x', profileIds: ids),
        isA<ApplyRollback>(),
      );
      final same = ProfileSwitchGuard()..knowAccepted(2);
      expect(
        same.finish(attempted: 2, current: 2, failure: 'x', profileIds: ids),
        isA<ApplyKept>(),
      );
      // A snapshot that names no profile is still a config the core runs.
      final nameless = ProfileSwitchGuard()..knowAccepted(null);
      expect(
        nameless.finish(
          attempted: 2,
          current: 2,
          failure: 'x',
          profileIds: ids,
        ),
        isA<ApplyKept>(),
      );
    });

    test('only a run in which nothing was accepted stops', () {
      final fresh = ProfileSwitchGuard();
      expect(
        fresh.finish(attempted: 2, current: 2, failure: 'x', profileIds: ids),
        isA<ApplyStop>(),
      );
      // The profile accepted before was deleted: the core still runs its
      // config, and the tunnel stays.
      expect(
        guard.finish(attempted: 2, current: 2, failure: 'x', profileIds: [2]),
        isA<ApplyKept>(),
      );
    });

    // A lost connection says nothing about the profile: no rollback, no
    // stop, and the last good profile stays the way back for later.
    test('a core that did not answer neither rolls back nor stops', () {
      final unanswered = guard.finish(
        attempted: 2,
        current: 2,
        failure: 'No reply from the core',
        unanswered: true,
        profileIds: ids,
      );
      expect(unanswered, isA<ApplyUnanswered>());
      final back = guard.finish(
        attempted: 2,
        current: 2,
        failure: 'bad key',
        profileIds: ids,
      );
      expect((back as ApplyRollback).keep, 1);
    });
  });

  // Before: the group check ran after the queue, so an overlapping apply
  // could feed it its groups and B could be recorded as the last good one.
  test(
    'two overlapping applies run config, check and verdict in turn',
    () async {
      final queue = SerialQueue();
      final steps = <String>[];
      final checkA = Completer<void>();
      ApplyOutcome done(int? id, String? failure) {
        steps.add('finish $id ${failure ?? 'ok'}');
        return const ApplyDone();
      }

      final a = applyInTurn(
        queue,
        setup: (onProfile) async {
          onProfile(2);
          steps.add('setup 2');
        },
        check: () async {
          await checkA.future;
          throw 'no proxy';
        },
        finish: done,
      );
      final b = applyInTurn(
        queue,
        setup: (onProfile) async {
          onProfile(3);
          steps.add('setup 3');
        },
        check: () async => steps.add('check 3'),
        finish: done,
      );
      await Future<void>.delayed(Duration.zero);
      expect(steps, ['setup 2']);
      checkA.complete();
      await Future.wait([a, b]);
      expect(steps, [
        'setup 2',
        'finish 2 no proxy',
        'setup 3',
        'check 3',
        'finish 3 ok',
      ]);
    },
  );

  group('servers in a profile', () {
    Group g(String name, List<(String, String)> members) => Group(
      name: name,
      type: GroupType.Selector,
      all: [for (final (n, t) in members) Proxy(name: n, type: t)],
    );

    test('a node of any proxy type is a server; a relay is a group', () {
      expect(
        [
          g('VPN', [('auto', 'URLTest'), ('qde', 'Vless')]),
        ].hasProxy,
        isTrue,
      );
    });

    // A DIRECT/REJECT-only profile («Пустой профиль») is valid: the core
    // took it, traffic follows the rules directly.
    test('only DIRECT, REJECT or groups, or no groups, is no server', () {
      expect(const <Group>[].hasProxy, isFalse);
      expect(
        [
          g('Chain', [('hop', 'Relay')]),
        ].hasProxy,
        isFalse,
      );
      expect(
        [
          g('GLOBAL', [('DIRECT', 'Direct'), ('REJECT', 'Reject')]),
        ].hasProxy,
        isFalse,
      );
    });
  });

  test(
    'a group read the core did not answer is no answer, not «no servers»',
    () async {
      String? seen;
      await applyInTurn(
        SerialQueue(),
        setup: (onProfile) async => onProfile(2),
        check: () async => throw const CoreNoAnswer('getProxies'),
        finish: (attempted, failure) {
          seen = failure;
          return const ApplyDone();
        },
      );
      expect(seen, coreNoReply);
    },
  );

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

  test('a retry and a fallback keep the lane: nothing queued meanwhile '
      'runs between the tries', () async {
    final queue = SerialQueue();
    final order = <String>[];
    var tries = 0;
    Future<void>? other;
    final settled = await queue.run(
      () => applyUntilSettled(
        fallbackProfileId: 1,
        select: (id) => order.add('select $id'),
        step: (fallback) => applyInTurn(
          queue,
          setup: (onProfile) async {
            onProfile(2);
            order.add('try ${++tries}');
            // A picker's write, say, asks for the lane now, from outside.
            other ??= Zone.root.run(
              () => queue.run(() async => order.add('other')),
            );
          },
          check: () async {},
          finish: (_, _) => switch (tries) {
            1 => const ApplyRetry(),
            2 => ApplyFallBack(fallback!),
            _ => const ApplyDone(),
          },
        ),
      ),
    );
    await other;
    expect(settled.fellBack, isTrue);
    expect(order, ['try 1', 'try 2', 'select 1', 'try 3', 'other']);
  });

  test('«В профиле нет серверов» needs a profile the core took', () {
    expect(tellsNoServers(attempted: 1, failure: null, missing: true), isTrue);
    expect(
      tellsNoServers(attempted: null, failure: null, missing: true),
      isFalse,
    );
    expect(
      tellsNoServers(attempted: 1, failure: 'bad', missing: true),
      isFalse,
    );
    expect(
      tellsNoServers(attempted: 1, failure: null, missing: false),
      isFalse,
    );
  });
}
