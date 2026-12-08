import 'dart:async';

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
}
