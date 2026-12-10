import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  test('every supported locale has a non-empty display name', () {
    for (final l in AppLocalizations.delegate.supportedLocales) {
      expect(localeDisplayName(l.toString()), isNotEmpty);
    }
  });

  test('an unknown locale code falls back to itself', () {
    expect(localeDisplayName('xx_YY'), 'xx_YY');
  });
}
