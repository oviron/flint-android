import 'dart:async';

import 'package:flint/models/models.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flutter_test/flutter_test.dart';

const _id = 7001;

void main() {
  late ProfileQueue queue;
  late Profile stored;
  late String file;

  setUp(() {
    queue = ProfileQueue();
    stored = const Profile(
      id: _id,
      label: 'Home',
      url: 'old',
      autoUpdateDuration: Duration(days: 1),
    );
    file = 'nodes of old';
  });

  // A download, as [Profile.update] makes it: writes the file, then returns.
  Future<Profile> download(Profile p, [Future<void>? gate]) async {
    await gate;
    file = 'nodes of ${p.url}';
    return p.copyWith(lastUpdateDate: DateTime(2026));
  }

  Future<Profile?> background([Future<void>? gate]) => queue.refresh(
    _id,
    stored: () => stored,
    download: (p) => download(p, gate),
    put: (p) => stored = p,
  );

  // The editor's new link: the same queue, as ProfileRouting runs it.
  Future<void> newLink() => queue.run(_id, () async {
    final asked = stored.copyWith(url: 'new');
    final updated = await download(asked);
    stored = updatedProfile(asked: asked, updated: updated, now: stored);
  });

  test(
    'a late answer of the old subscription leaves a new link alone',
    () async {
      final slow = Completer<void>();
      final refresh = background(slow.future);
      final link = newLink();
      await pumpEventQueue();
      slow.complete();
      await Future.wait([refresh, link]);
      expect(stored.url, 'new');
      expect(file, 'nodes of new');
    },
  );

  test('an update that waited for a new link uses it', () async {
    await Future.wait([newLink(), background()]);
    expect(stored.url, 'new');
    expect(file, 'nodes of new');
  });

  test('what was set up during a download stays', () async {
    final slow = Completer<void>();
    final refresh = background(slow.future);
    await pumpEventQueue();
    stored = stored.copyWith(
      label: 'Renamed',
      autoUpdateDuration: const Duration(minutes: 30),
    );
    slow.complete();
    await refresh;
    expect(stored.label, 'Renamed');
    expect(stored.autoUpdateDuration, const Duration(minutes: 30));
    expect(stored.lastUpdateDate, DateTime(2026));
  });

  test('a failed task does not hold up the next', () async {
    final failed = queue.run<void>(_id, () => Future.error('HTTP 403'));
    final next = background();
    await expectLater(failed, throwsA('HTTP 403'));
    expect((await next)!.url, 'old');
  });

  test('a profile deleted meanwhile does not come back', () async {
    final slow = Completer<void>();
    Profile? kept = stored;
    final refresh = queue.refresh(
      _id,
      stored: () => kept,
      download: (p) => download(p, slow.future),
      put: (p) => kept = p,
    );
    await pumpEventQueue();
    kept = null;
    slow.complete();
    expect(await refresh, isNull);
    expect(kept, isNull);
  });
}
