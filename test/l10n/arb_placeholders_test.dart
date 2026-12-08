import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The argument names of an ICU message: `{name}` and `{name, plural, ...}`.
// An empty `{}` is reported as `<empty>` so a translation that lost its
// argument name never passes.
Set<String> placeholdersOf(String message) => {
  for (final m in RegExp(r'\{\s*([A-Za-z_]\w*)?\s*[,}]').allMatches(message))
    m.group(1) ?? '<empty>',
};

Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File('arb/intl_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('placeholdersOf reads plain, plural and broken arguments', () {
    expect(placeholdersOf('{label} details'), {'label'});
    expect(
      placeholdersOf('{count, plural, one{{count} day} other{{count} days}}'),
      {'count'},
    );
    expect(placeholdersOf('Детали {}'), {'<empty>'});
    expect(placeholdersOf('no arguments'), isEmpty);
  });

  test('every arb message has the same placeholders as English', () {
    final en = _arb('en');
    final locales = [
      for (final f in Directory('arb').listSync())
        if (f is File && f.path.endsWith('.arb'))
          RegExp(r'intl_(.+)\.arb$').firstMatch(f.path)!.group(1)!,
    ]..sort();
    expect(locales, containsAll(['en', 'ru', 'ja', 'zh_CN']));

    final problems = <String>[];
    for (final locale in locales) {
      final arb = _arb(locale);
      for (final MapEntry(:key, :value) in arb.entries) {
        if (key.startsWith('@') || value is! String) continue;
        final want = placeholdersOf(en[key] as String? ?? '');
        final got = placeholdersOf(value);
        if (want.length != got.length || !want.containsAll(got)) {
          problems.add('$locale.$key: $got, English has $want');
        }
      }
    }
    expect(problems, isEmpty);
  });
}
