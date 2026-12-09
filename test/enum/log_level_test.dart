import 'package:flint/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LogLevelExt.allows (in-app log filter)', () {
    test('a filter passes logs at or above its own severity', () {
      expect(LogLevel.info.allows(LogLevel.info), isTrue);
      expect(LogLevel.info.allows(LogLevel.warning), isTrue);
      expect(LogLevel.info.allows(LogLevel.error), isTrue);
      expect(LogLevel.info.allows(LogLevel.debug), isFalse);
    });

    test('a stricter filter drops lower-severity logs', () {
      expect(LogLevel.warning.allows(LogLevel.info), isFalse);
      expect(LogLevel.error.allows(LogLevel.warning), isFalse);
    });

    test('the debug filter passes everything from debug up', () {
      expect(LogLevel.debug.allows(LogLevel.debug), isTrue);
      expect(LogLevel.debug.allows(LogLevel.error), isTrue);
    });

    test('a silent filter suppresses every log', () {
      expect(LogLevel.silent.allows(LogLevel.error), isFalse);
      expect(LogLevel.silent.allows(LogLevel.debug), isFalse);
    });

    test('a silent-level log is never shown, whatever the filter', () {
      expect(LogLevel.debug.allows(LogLevel.silent), isFalse);
      expect(LogLevel.error.allows(LogLevel.silent), isFalse);
    });
  });

  group('LogLevelExt.cappedBy (file and logcat sinks)', () {
    test('a sink gets no more than the core level allows', () {
      expect(LogLevel.info.cappedBy(LogLevel.error), LogLevel.error);
      expect(LogLevel.debug.cappedBy(LogLevel.warning), LogLevel.warning);
    });

    test('a sink quieter than the core keeps its own level', () {
      expect(LogLevel.error.cappedBy(LogLevel.info), LogLevel.error);
      expect(LogLevel.info.cappedBy(LogLevel.info), LogLevel.info);
    });

    test('a silent core silences every sink', () {
      expect(LogLevel.debug.cappedBy(LogLevel.silent), LogLevel.silent);
    });
  });
}
