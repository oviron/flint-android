import 'package:flint/profile_routing/core_regex.dart';
import 'package:flutter_test/flutter_test.dart';

// The verdicts are those of regexp2 v1.12, which the core compiles with.
void main() {
  for (final pattern in [
    '',
    'HK|香港|🇭🇰',
    '(?i)hk|hong ?kong',
    r'^(?!.*(US|美国|过期)).*$',
    r'(?<=\[)x\d(?=\])',
    r'(?<!no)(?>a|b)+?',
    r'(?<n>a)\k<n>',
    r'(a)(b)\2',
    r"(?'q'a){2,3}",
    r'[]a]',
    r'[^\s\p{Han}\]-]+',
    '[a-z-[aeiou]]',
    '{,3}',
    'a{x',
    'a]}',
    r'\x41A\x{1F1ED}',
    '(?#note)a',
    '(?(?=a)b|c)',
    '(?x) HK | SG # a ( in a comment',
    '(?x:a b)c ',
  ]) {
    test('the core takes $pattern', () => expect(isCoreRegex(pattern), isTrue));
  }

  for (final pattern in [
    '(HK',
    'HK)',
    '[HK',
    '[]',
    '[z-a]',
    r'[a-\d]',
    '*HK',
    'a|+',
    'a**',
    'a{3,2}',
    r'HK\',
    r'\y',
    r'\x4',
    r'\p{Nope}',
    r'\1',
    r'\k<n>',
    '(?P<n>a)',
    '(?<n',
    '(?z)a',
    '(?#note',
    '(?x)^(HK|SG',
    '(?x:a #)',
    '(?x) *',
  ]) {
    test('the core refuses $pattern', () {
      expect(isCoreRegex(pattern), isFalse);
    });
  }

  test('a filter is several expressions split by backticks', () {
    expect(isCoreFilter('HK`(?i)us`'), isTrue);
    expect(isCoreFilter('HK`(us'), isFalse);
    // Not one expression across the backtick.
    expect(isCoreFilter('(HK`us)'), isFalse);
  });
}
