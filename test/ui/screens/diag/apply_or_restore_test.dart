import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flutter_test/flutter_test.dart';

/// A core that refuses the edited profile and runs the one before, and the
/// tunnel an apply stops when it fails with stopOnFailure.
class _Core {
  _Core({required this.acceptsEdit, this.acceptsOld = true});

  final bool acceptsEdit;
  final bool acceptsOld;
  var tunnelUp = true;
  var file = 'edited';
  final calls = <String>[];

  Future<bool> apply({required bool stopOnFailure}) async {
    calls.add('apply(stopOnFailure: $stopOnFailure)');
    final ok = file == 'edited' ? acceptsEdit : acceptsOld;
    if (!ok && stopOnFailure) tunnelUp = false;
    return ok;
  }

  Future<void> restore() async {
    calls.add('restore');
    file = 'old';
  }
}

void main() {
  group('applyOrRestore', () {
    test('a refused edit goes back and the tunnel stays up', () async {
      final core = _Core(acceptsEdit: false);
      final result = await applyOrRestore(
        apply: core.apply,
        restore: core.restore,
        refusal: 'refused',
      );
      expect(result, 'refused');
      expect(core.file, 'old');
      expect(core.tunnelUp, isTrue);
      expect(core.calls, [
        'apply(stopOnFailure: false)',
        'restore',
        'apply(stopOnFailure: true)',
      ]);
    });

    test('when the old profile fails too, the tunnel stops', () async {
      final core = _Core(acceptsEdit: false, acceptsOld: false);
      await applyOrRestore(
        apply: core.apply,
        restore: core.restore,
        refusal: 'refused',
      );
      expect(core.tunnelUp, isFalse);
    });

    test('an accepted edit stays', () async {
      final core = _Core(acceptsEdit: true);
      final result = await applyOrRestore(
        apply: core.apply,
        restore: core.restore,
        refusal: 'refused',
      );
      expect(result, isNull);
      expect(core.file, 'edited');
      expect(core.calls, ['apply(stopOnFailure: false)']);
    });

    test('without a way back, a refusal stops the tunnel as before', () async {
      final core = _Core(acceptsEdit: false);
      final result = await applyOrRestore(apply: core.apply, refusal: 'x');
      expect(result, isNull);
      expect(core.tunnelUp, isFalse);
    });
  });

  group('restoreIfUnchanged', () {
    test('puts the old file back over this edit', () async {
      var file = 'edit A';
      final restored = await restoreIfUnchanged(
        read: () async => file,
        write: (text) async => file = text,
        written: 'edit A',
        previous: 'before',
      );
      expect(restored, isTrue);
      expect(file, 'before');
    });

    test('never undoes an edit saved meanwhile', () async {
      var file = 'edit B';
      final restored = await restoreIfUnchanged(
        read: () async => file,
        write: (text) async => file = text,
        written: 'edit A',
        previous: 'before',
      );
      expect(restored, isFalse);
      expect(file, 'edit B');
    });
  });

  test('profile edits run one after another', () async {
    final tasks = SerialTasks();
    final first = Completer<void>();
    final order = <String>[];
    final a = tasks.run(() async {
      order.add('a starts');
      await first.future;
      order.add('a ends');
    });
    final b = tasks.run(() async => order.add('b starts'));
    await Future<void>.delayed(Duration.zero);
    expect(order, ['a starts']);
    first.complete();
    await Future.wait([a, b]);
    expect(order, ['a starts', 'a ends', 'b starts']);
  });

  test('a failed edit does not block the next one', () async {
    final tasks = SerialTasks();
    await expectLater(
      tasks.run(() async => throw StateError('x')),
      throwsStateError,
    );
    expect(await tasks.run(() async => 1), 1);
  });

  group('editProfileFile', () {
    late String file;
    late List<String> events;
    late bool accepts;

    Future<String?> run({
      Future<void> Function()? duringValidation,
      String? refuse,
      bool active = true,
    }) => editProfileFile(
      read: () async => file,
      write: (text) async {
        events.add('write $text');
        file = text;
      },
      edit: (raw) => '$raw+rule',
      validate: (next) async {
        await duringValidation?.call();
        return '';
      },
      check: (next) async => refuse,
      apply: active
          ? ({required bool stopOnFailure}) async {
              events.add('apply');
              return file == 'v1+rule' ? accepts : true;
            }
          : null,
      touch: () => events.add('touch'),
      changedMeanwhile: 'changed',
      refused: 'refused',
    );

    setUp(() {
      file = 'v1';
      events = [];
      accepts = true;
    });

    test('writes, applies, then tells the profile changed', () async {
      expect(await run(), isNull);
      expect(file, 'v1+rule');
      expect(events, ['write v1+rule', 'apply', 'touch']);
    });

    test('a profile saved during validation is never overwritten', () async {
      final result = await run(
        duringValidation: () async => file = 'v2 from a subscription update',
      );
      expect(result, 'changed');
      expect(file, 'v2 from a subscription update');
      expect(events, isEmpty);
    });

    test('a refusing check leaves the file alone', () async {
      expect(await run(refuse: 'shadowed'), 'shadowed');
      expect(file, 'v1');
      expect(events, isEmpty);
    });

    test('a refused apply restores the file before the profile is marked '
        'changed', () async {
      accepts = false;
      expect(await run(), 'refused');
      expect(file, 'v1');
      expect(events, ['write v1+rule', 'apply', 'write v1', 'apply', 'touch']);
    });
  });

  group('profile queue', () {
    test('a reentrant task asked for by a running one runs at once', () async {
      final tasks = SerialTasks();
      final order = <String>[];
      await tasks.run(() async {
        order.add('edit');
        await tasks.run(
          () async => order.add('subscription save'),
          reentrant: true,
        );
        order.add('edit ends');
      });
      expect(order, ['edit', 'subscription save', 'edit ends']);
    });

    test('a bake asked for during an edit reads the file once the edit is '
        'settled, not the refused candidate', () async {
      final tasks = SerialTasks();
      var file = 'v1';
      Future<String>? bake;
      final result = await tasks.run(
        () => editProfileFile(
          read: () async => file,
          write: (text) async => file = text,
          edit: (raw) => '$raw+rule',
          validate: (_) async => '',
          apply: ({required bool stopOnFailure}) async {
            // Network rules change while the core loads the candidate.
            bake ??= tasks.run(() async => file);
            return file != 'v1+rule';
          },
          touch: () {},
          changedMeanwhile: 'changed',
          refused: 'refused',
        ),
      );
      expect(result, 'refused');
      expect(await bake, 'v1');
    });
  });
}
