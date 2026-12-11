import 'package:flint/common/num.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('fixed', () {
    test('trims trailing zeros and the dangling dot', () {
      expect(1.50.fixed(), '1.5');
      expect(2.00.fixed(), '2');
      expect(1.234.fixed(), '1.23');
      expect(0.fixed(), '0');
      expect(1.999.fixed(decimals: 1), '2');
    });
  });

  group('traffic', () {
    test('scales through the units', () {
      expect(512.traffic.value, '512');
      expect(512.traffic.unit, 'B');
      expect(1024.traffic.unit, 'KB');
      expect((1024 * 1024).traffic.unit, 'MB');
      expect((1536 * 1024).traffic.value, '1.5');
    });

    test('a size reads in the language of the app', () async {
      await AppLocalizations.load(const Locale('ru'));
      expect(4300000.traffic.show, '4,1 МБ');
      await AppLocalizations.load(const Locale('en'));
      expect(4300000.traffic.show, '4.1 MB');
    });
  });
}
