import 'dart:async';

import 'package:flint/models/models.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flutter_test/flutter_test.dart';

const _id = 7001;

void main() {
  late ProfileQueue queue;
  late Profile? stored;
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

  // As the app keeps a download: put back when the core refuses it.
  Future<String?> save({
    required Future<String?> Function() write,
    required void Function() onWritten,
    required void Function() onPutBack,
    String? refusal,
  }) async {
    final before = file;
    final error = await write();
    if (error != null) {
      file = before;
      return error;
    }
    onWritten();
    if (refusal == null) return null;
    file = before;
    onPutBack();
    return refusal;
  }

  // An update as everyone runs it: the editor, with a new link too, and the
  // one in the background.
  Future<String?> update({String? url, Future<void>? gate, String? refusal}) =>
      queue.run(
        _id,
        () => updateStoredProfile(
          url: url,
          stored: () => stored,
          put: (p) => stored = p,
          download: (p) async {
            await gate;
            file = 'nodes of ${p.url}';
            return p.copyWith(lastUpdateDate: DateTime(2026));
          },
          save: ({required write, required onWritten, required onPutBack}) =>
              save(
                write: write,
                onWritten: onWritten,
                onPutBack: onPutBack,
                refusal: refusal,
              ),
          gone: 'gone',
        ),
      );

  test(
    'a late answer of the old subscription leaves a new link alone',
    () async {
      final slow = Completer<void>();
      final background = update(gate: slow.future);
      final link = update(url: 'new');
      await pumpEventQueue();
      slow.complete();
      expect(await Future.wait([background, link]), [null, null]);
      expect(stored!.url, 'new');
      expect(file, 'nodes of new');
    },
  );

  test('an update that waited for a new link uses it', () async {
    await Future.wait([update(url: 'new'), update()]);
    expect(stored!.url, 'new');
    expect(file, 'nodes of new');
  });

  test('what was set up during a download stays', () async {
    final slow = Completer<void>();
    final background = update(gate: slow.future);
    await pumpEventQueue();
    stored = stored!.copyWith(
      label: 'Renamed',
      autoUpdateDuration: const Duration(minutes: 30),
    );
    slow.complete();
    await background;
    expect(stored!.label, 'Renamed');
    expect(stored!.autoUpdateDuration, const Duration(minutes: 30));
    expect(stored!.lastUpdateDate, DateTime(2026));
  });

  test('a refused update leaves the link, the file and the rest', () async {
    final before = stored;
    expect(await update(url: 'new', refusal: 'no'), 'no');
    expect(stored, before);
    expect(file, 'nodes of old');
  });

  test('a failed task does not hold up the next', () async {
    final failed = queue.run<void>(_id, () => Future.error('HTTP 403'));
    final next = update();
    await expectLater(failed, throwsA('HTTP 403'));
    expect(await next, isNull);
    expect(stored!.url, 'old');
  });

  test('a profile deleted meanwhile does not come back', () async {
    final slow = Completer<void>();
    final background = update(gate: slow.future);
    await pumpEventQueue();
    stored = null;
    slow.complete();
    expect(await background, 'gone');
    expect(stored, isNull);
    expect(await update(), 'gone');
  });
}
