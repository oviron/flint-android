import 'package:flint/l10n/l10n.dart';
import 'package:flint/services/country_codes.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a country is named in the language of the app', () async {
    final names = <String, String>{};
    for (final locale in const [
      Locale('en'),
      Locale('ru'),
      Locale('ja'),
      Locale('zh', 'CN'),
    ]) {
      final l10n = await AppLocalizations.load(locale);
      names['$locale'] = countryLabel(l10n, 'ru');
    }
    expect(names, {
      'en': '🇷🇺 Russia',
      'ru': '🇷🇺 Россия',
      'ja': '🇷🇺 ロシア',
      'zh_CN': '🇷🇺 俄罗斯',
    });
  });

  test('every country offered has a name of its own', () async {
    final l10n = await AppLocalizations.load(const Locale('en'));
    for (final (:code, :flag) in routingCountries) {
      expect(countryLabel(l10n, code), isNot(endsWith(code)));
      expect(countryLabel(l10n, code), startsWith(flag));
    }
  });

  test('a country not offered goes by its code', () async {
    final l10n = await AppLocalizations.load(const Locale('en'));
    expect(countryLabel(l10n, 'BR'), 'BR');
  });
}
