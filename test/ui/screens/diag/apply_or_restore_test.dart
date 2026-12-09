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
}
