import 'dart:async';
import 'dart:io';

import 'package:flint/common/future.dart';
import 'package:flint/models/models.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/services/profile_write.dart';
import 'package:flutter_test/flutter_test.dart';

const _id = 7001;

void main() {
  late SerialQueue queue;
  late Profile? stored;
  late String file;

  setUp(() {
    queue = SerialQueue();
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
  Future<String?> update({
    String? url,
    Future<void>? gate,
    String? refusal,
    String? label,
  }) => queue.run(
    () => updateStoredProfile(
      url: url,
      stored: () => stored,
      put: (p) => stored = p,
      download: (p) async {
        await gate;
        file = 'nodes of ${p.url}';
        return p.copyWith(
          label: label ?? p.label,
          lastUpdateDate: DateTime(2026),
        );
      },
      save: ({required write, required onWritten, required onPutBack}) => save(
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

  test('the name a download gives is kept', () async {
    expect(await update(label: 'Home (provider)'), isNull);
    expect(stored!.label, 'Home (provider)');
  });

  test('a rename during a download beats the name it gives', () async {
    final slow = Completer<void>();
    final background = update(gate: slow.future, label: 'Home (provider)');
    await pumpEventQueue();
    stored = stored!.copyWith(label: 'Renamed');
    slow.complete();
    await background;
    expect(stored!.label, 'Renamed');
  });

  test('a refused update puts the name back too', () async {
    expect(await update(refusal: 'no', label: 'Home (provider)'), 'no');
    expect(stored!.label, 'Home');
  });

  test('a refusal puts back the name the store numbered', () async {
    // The store numbers a taken name, as ProfilesExt.copyAndAddProfile does.
    void put(Profile p) =>
        stored = p.label == 'Taken' ? p.copyWith(label: 'Taken(1)') : p;
    final result = await queue.run(
      () => updateStoredProfile(
        stored: () => stored,
        put: put,
        download: (p) async => p.copyWith(label: 'Taken'),
        save: ({required write, required onWritten, required onPutBack}) =>
            save(
              write: write,
              onWritten: onWritten,
              onPutBack: onPutBack,
              refusal: 'no',
            ),
        gone: 'gone',
      ),
    );
    expect(result, 'no');
    expect(stored!.label, 'Home');
  });

  test('a refusal keeps a rename to the name the download gave', () async {
    final slow = Completer<void>();
    final background = update(
      gate: slow.future,
      label: 'Home (provider)',
      refusal: 'no',
    );
    await pumpEventQueue();
    stored = stored!.copyWith(label: 'Home (provider)');
    slow.complete();
    expect(await background, 'no');
    expect(stored!.label, 'Home (provider)');
  });

  test('a refused update leaves the link, the file and the rest', () async {
    final before = stored;
    expect(await update(url: 'new', refusal: 'no'), 'no');
    expect(stored, before);
    expect(file, 'nodes of old');
  });

  test('a failed task does not hold up the next', () async {
    final failed = queue.run<void>(() => Future.error('HTTP 403'));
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

  group('one lane for every profile write', () {
    late Directory dir;
    late File profile;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('profile_lane');
      profile = File('${dir.path}/1.yaml')..writeAsStringSync('rules: [v1]');
    });

    tearDown(() => dir.delete(recursive: true));

    // The write every editor runs: check and write, then the core's say,
    // which puts the file back on a refusal.
    Future<String?> edit(
      String Function(String) change, {
      Future<String?> Function()? core,
      List<String>? log,
      String name = '',
    }) => queue.run(
      () => writeProfileFile(
        files: [profile],
        cache: null,
        write: () async {
          log?.add('$name reads ${profile.readAsStringSync()}');
          profile.writeAsStringSync(change(profile.readAsStringSync()));
          return null;
        },
        active: () => true,
        checkBuilt: () async => const [],
        apply: core ?? () async => null,
        restore: () async => log?.add('$name restores'),
        onWritten: () {},
        onPutBack: () {},
      ),
    );

    test('a Diagnostics rule, an editor save and a background update '
        'interleave safely', () async {
      final log = <String>[];
      final coreBusy = Completer<String?>();
      final diagAtCore = Completer<void>();
      // Diagnostics adds a rule; the core is slow and then refuses it.
      final diag = edit(
        (raw) => raw.replaceFirst(']', ', diag]'),
        core: () {
          diagAtCore.complete();
          return coreBusy.future;
        },
        log: log,
        name: 'diag',
      );
      // Waited for, not pumped: the write does file work a busy run may not
      // finish within a fixed number of event-loop turns.
      await diagAtCore.future;
      // Meanwhile the editor saves and the subscription updates; the update
      // writes its download through the same lane from inside its turn, as
      // `Profile.saveFile` does.
      final editor = edit(
        (raw) => raw.replaceFirst(']', ', editor]'),
        log: log,
        name: 'editor',
      );
      final update = queue.run(() async {
        log.add('update reads ${profile.readAsStringSync()}');
        await queue.run(
          () async => profile.writeAsStringSync('rules: [subscription]'),
        );
      });
      await pumpEventQueue();
      expect(log, ['diag reads rules: [v1]']);
      coreBusy.complete('refused');
      expect(await diag, 'refused');
      await Future.wait([editor, update]);
      // Neither later write saw the refused candidate, and the refusal did
      // not put the old file back over them.
      expect(log, [
        'diag reads rules: [v1]',
        'diag restores',
        'editor reads rules: [v1]',
        'update reads rules: [v1, editor]',
      ]);
      expect(profile.readAsStringSync(), 'rules: [subscription]');
    });

    test('a bake set off during an edit reads the file once the edit is '
        'settled, not the refused candidate', () async {
      Future<String>? bake;
      final result = await edit(
        (raw) => raw.replaceFirst(']', ', rule]'),
        core: () async {
          // Network rules change while the core loads the candidate.
          bake ??= queue.run(
            () async => profile.readAsStringSync(),
            reentrant: false,
          );
          return 'refused';
        },
      );
      expect(result, 'refused');
      expect(await bake, 'rules: [v1]');
    });
  });
}
