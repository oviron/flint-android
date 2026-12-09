import 'package:flint/plugins/file.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const asked = 32 << 20;

  PlatformException refusal(Object? details) =>
      PlatformException(code: Files.tooLarge, details: details);

  test('a refusal under a small heap names the lower limit', () {
    expect(Files.refusedLimit(refusal(12 << 20), asked), 12 << 20);
  });

  test('a refusal without a limit names the one asked for', () {
    expect(Files.refusedLimit(refusal(null), asked), asked);
    expect(Files.refusedLimit(refusal('12'), asked), asked);
  });

  test('a limit above the one asked for is not believed', () {
    expect(Files.refusedLimit(refusal(64 << 20), asked), asked);
  });
}
