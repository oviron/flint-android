import 'dart:async';

import 'package:flint/manager/network_rules_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

// A network rule's profile switches with the app open, and the rules mirror
// that shows the active profile to the service. The service takes the
// profile a switch ended with for the rule's only while the mirror on disk
// shows it too.
void main() {
  late List<String> events;
  late RuleSwitches switches;
  var active = 1;

  setUp(() {
    events = [];
    active = 1;
    switches = RuleSwitches(
      writeMirror: () async {
        await Future<void>.delayed(Duration.zero);
        events.add('mirror $active');
      },
      settle: (request, profileId) async =>
          events.add('settled $request $profileId'),
    );
  });

  // A switch to [target] that ends when [done] completes.
  Future<void> switchTo(int request, int target, Future<void> done) =>
      switches.run(request, (settled) async {
        events.add('switch $request');
        await done;
        active = target;
        await settled(target);
      });

  // A mirror write of the app's own, as on a profile picked by hand.
  Future<void> write() async {
    await switches.idle();
    events.add('write $active');
  }

  test('the service hears where a switch ended only once the mirror on disk '
      'shows it', () async {
    await switchTo(9, 2, Future.value());
    expect(events, ['switch 9', 'mirror 2', 'settled 9 2']);
  });

  test('a write waiting for a switch also waits for one that starts '
      'meanwhile', () async {
    final first = Completer<void>();
    final second = Completer<void>();
    final a = switchTo(9, 2, first.future);
    final waiting = write();
    await pumpEventQueue();
    final b = switchTo(10, 3, second.future);

    first.complete();
    await a;
    await pumpEventQueue();
    expect(events, isNot(contains('write 2')));

    second.complete();
    await Future.wait([b, waiting]);
    expect(events, [
      'switch 9',
      'mirror 2',
      'settled 9 2',
      'switch 10',
      'mirror 3',
      'settled 10 3',
      'write 3',
    ]);
  });

  test('a switch that fails lets the next one and the writes go on', () async {
    final failed = switches.run(9, (_) async => throw StateError('gone'));
    await switchTo(10, 3, Future.value());
    await failed;
    await write();
    expect(events.last, 'write 3');
  });
}
