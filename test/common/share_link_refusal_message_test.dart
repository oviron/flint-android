import 'package:flint/common/share_link.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.load(const Locale('en'));
  });

  test('no refusal, nothing to say', () {
    expect(refusalMessage([], l10n, nothingImported: true), isNull);
  });

  test('a single refused link says its reason', () {
    expect(
      refusalMessage(
        ['x: extra: is not a JSON object'],
        l10n,
        nothingImported: true,
      ),
      'This link was not imported: x: extra: is not a JSON object',
    );
  });

  test('refused lines of a list: the first three and how many more', () {
    final refused = [for (var i = 1; i <= 5; i++) 'n$i: why'];
    expect(
      refusalMessage(refused, l10n, nothingImported: false),
      'Some servers were skipped:\nn1: why\nn2: why\nn3: why\nand 2 more',
    );
    expect(
      refusalMessage(['n1: why'], l10n, nothingImported: false),
      'Some servers were skipped:\nn1: why',
    );
  });
}
