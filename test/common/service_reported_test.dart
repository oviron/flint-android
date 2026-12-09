import 'package:flint/state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    globalState.startTime = null;
    globalState.listening = false;
  });

  test('a stop the service reports takes the port from our core', () {
    final start = DateTime(2026, 12, 9, 8);
    globalState.listening = true;
    // Running: the listener the start opened stays ours.
    globalState.serviceReported(start);
    expect(globalState.startTime, start);
    expect(globalState.listening, isTrue);
    // Stopped from outside the app (a revoke, the tile): its listener went
    // with the service, so a port held now is another program's.
    globalState.serviceReported(null);
    expect(globalState.startTime, isNull);
    expect(globalState.listening, isFalse);
  });
}
