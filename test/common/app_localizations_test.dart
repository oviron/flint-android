import 'package:flint/common/app_localizations.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('strings outside widgets follow a switch of language', () async {
    await AppLocalizations.load(const Locale('en'));
    expect(appLocalizations.profile, 'Profile');

    await AppLocalizations.load(const Locale('ru'));
    expect(identical(appLocalizations, AppLocalizations.current), isTrue);
    expect(appLocalizations.profile, isNot('Profile'));

    await AppLocalizations.load(const Locale('en'));
    expect(appLocalizations.profile, 'Profile');
  });
}
