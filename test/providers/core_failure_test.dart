import 'package:flint/l10n/l10n.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a core process that went away is said in the person\'s words',
    () async {
      await AppLocalizations.load(const Locale('ru'));
      expect(
        coreFailureText('Service disconnected'),
        'Процесс ядра остановился',
      );
      expect(coreFailureText('bad config'), 'bad config');
    },
  );

  test('«Перезапустить» brings back the tunnel that was on', () {
    expect(restartStartsTunnel(asked: false, wanted: true), isTrue);
    expect(restartStartsTunnel(asked: false, wanted: false), isFalse);
    expect(restartStartsTunnel(asked: true, wanted: false), isTrue);
  });
}
