import 'package:flint/enum/enum.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void expectGuess(
    String input,
    RuleAction type,
    String value, {
    List<RuleAction>? alternatives,
    Set<String> installedPackages = const {},
  }) {
    final g = classifyRuleInput(input, installedPackages: installedPackages);
    expect(g.type, type, reason: 'type of "$input"');
    expect(g.value, value, reason: 'value of "$input"');
    expect(g.isValid, isTrue);
    expect(g.alternatives.first, type, reason: 'detected type leads');
    if (alternatives != null) expect(g.alternatives, alternatives);
  }

  void expectInvalid(String input) {
    final g = classifyRuleInput(input);
    expect(g.type, isNull, reason: '"$input" must not be understood');
    expect(g.isValid, isFalse);
    expect(g.alternatives, isEmpty);
  }

  group('domains', () {
    test('a bare domain matches with subdomains, as the design shows', () {
      expectGuess(
        'auberge78.space',
        RuleAction.DOMAIN_SUFFIX,
        'auberge78.space',
        alternatives: const [
          RuleAction.DOMAIN_SUFFIX,
          RuleAction.DOMAIN,
          RuleAction.DOMAIN_KEYWORD,
          RuleAction.DOMAIN_REGEX,
          RuleAction.PROCESS_NAME,
        ],
      );
    });

    test('a leading dot or +. is an explicit suffix', () {
      expectGuess('.example.com', RuleAction.DOMAIN_SUFFIX, 'example.com');
      expectGuess('+.example.com', RuleAction.DOMAIN_SUFFIX, 'example.com');
      expectGuess(
        'domain:example.com',
        RuleAction.DOMAIN_SUFFIX,
        'example.com',
      );
    });

    test('full: is this domain only', () {
      expectGuess(
        'full:sub.example.com',
        RuleAction.DOMAIN,
        'sub.example.com',
        alternatives: const [RuleAction.DOMAIN],
      );
    });

    test('domains are lower-cased and lose a trailing dot', () {
      expectGuess(
        'Sub.Example.COM.',
        RuleAction.DOMAIN_SUFFIX,
        'sub.example.com',
      );
    });

    test('a pasted URL yields its host', () {
      expectGuess(
        'https://www.Example.com:8443/path?q=1',
        RuleAction.DOMAIN_SUFFIX,
        'www.example.com',
      );
      expectGuess('http://10.1.2.3/x', RuleAction.IP_CIDR, '10.1.2.3/32');
    });

    test('a star pattern is a wildcard, *. also offers the suffix', () {
      expectGuess(
        '*.example.com',
        RuleAction.DOMAIN_WILDCARD,
        '*.example.com',
        alternatives: const [
          RuleAction.DOMAIN_WILDCARD,
          RuleAction.DOMAIN_SUFFIX,
        ],
      );
      expect(
        normalizeRuleValue(RuleAction.DOMAIN_SUFFIX, '*.example.com'),
        'example.com',
      );
      expectGuess(
        'img?.example.com',
        RuleAction.DOMAIN_WILDCARD,
        'img?.example.com',
      );
    });

    test('regex syntax is a domain regex', () {
      expectGuess(
        r'^ads\d+\.example\.com$',
        RuleAction.DOMAIN_REGEX,
        r'^ads\d+\.example\.com$',
      );
      expectGuess(
        'regexp:.*\\.cdn\\..*',
        RuleAction.DOMAIN_REGEX,
        '.*\\.cdn\\..*',
      );
    });

    // The core matches rules against the host as sent on the wire, which is
    // ASCII (punycode), and only lower-cases the rule: a Cyrillic rule would
    // never match, so international names are written in punycode.
    test('an international domain is written in punycode', () {
      expectGuess(
        'пример.рф',
        RuleAction.DOMAIN_SUFFIX,
        'xn--e1afmkfd.xn--p1ai',
        alternatives: const [RuleAction.DOMAIN_SUFFIX, RuleAction.DOMAIN],
      );
      expectGuess(
        'Пример.РФ',
        RuleAction.DOMAIN_SUFFIX,
        'xn--e1afmkfd.xn--p1ai',
      );
      expectGuess(
        '.пример.рф',
        RuleAction.DOMAIN_SUFFIX,
        'xn--e1afmkfd.xn--p1ai',
      );
      expectGuess('full:пример.рф', RuleAction.DOMAIN, 'xn--e1afmkfd.xn--p1ai');
      expectGuess('bücher.de', RuleAction.DOMAIN_SUFFIX, 'xn--bcher-kva.de');
      expectGuess('mañana.com', RuleAction.DOMAIN_SUFFIX, 'xn--maana-pta.com');
      expectGuess(
        'сайт.пример.рф',
        RuleAction.DOMAIN_SUFFIX,
        'xn--80aswg.xn--e1afmkfd.xn--p1ai',
      );
    });

    test('a pasted international URL yields its punycode host', () {
      expectGuess(
        'https://пример.рф/путь?q=1',
        RuleAction.DOMAIN_SUFFIX,
        'xn--e1afmkfd.xn--p1ai',
      );
      expectGuess(
        'http://user@[2001:db8::1]:8080/',
        RuleAction.IP_CIDR6,
        '2001:db8::1/128',
      );
    });

    test('punycode input is kept as it is', () {
      expectGuess(
        'xn--e1afmkfd.xn--p1ai',
        RuleAction.DOMAIN_SUFFIX,
        'xn--e1afmkfd.xn--p1ai',
      );
    });

    test('non-ASCII text that can never match the wire host is refused', () {
      expectInvalid('пример');
      expectInvalid('при мер.рф');
      expect(normalizeRuleValue(RuleAction.DOMAIN_KEYWORD, 'пример'), isNull);
      expect(normalizeRuleValue(RuleAction.DOMAIN_REGEX, 'пример.рф'), isNull);
      expect(normalizeRuleValue(RuleAction.DOMAIN, 'при_мер.рф'), isNull);
    });

    test('a broken regex is not understood', () {
      expectInvalid('^(ads');
    });
  });

  group('keywords and geo', () {
    test('a single word is a keyword', () {
      expectGuess(
        'youtube',
        RuleAction.DOMAIN_KEYWORD,
        'youtube',
        alternatives: const [
          RuleAction.DOMAIN_KEYWORD,
          RuleAction.GEOSITE,
          RuleAction.PROCESS_NAME,
        ],
      );
      expectGuess('keyword:ads', RuleAction.DOMAIN_KEYWORD, 'ads');
    });

    test('two letters are a country code', () {
      expectGuess(
        'ru',
        RuleAction.GEOIP,
        'RU',
        alternatives: const [RuleAction.GEOIP, RuleAction.DOMAIN_KEYWORD],
      );
      expectGuess('geoip:US', RuleAction.GEOIP, 'US');
    });

    test('geoip: keeps a named tag lower-case', () {
      expectGuess('geoip:Private', RuleAction.GEOIP, 'private');
    });

    test('category-* and geosite: are geosite categories', () {
      expectGuess(
        'category-ads-all',
        RuleAction.GEOSITE,
        'category-ads-all',
        alternatives: const [RuleAction.GEOSITE, RuleAction.DOMAIN_KEYWORD],
      );
      expectGuess('geosite:Google', RuleAction.GEOSITE, 'google');
      expectGuess('geosite:google@cn', RuleAction.GEOSITE, 'google@cn');
    });

    test('AS numbers are an IP ASN', () {
      expectGuess('AS13335', RuleAction.IP_ASN, '13335');
    });
  });

  group('IP addresses', () {
    test('a bare IPv4 becomes a /32 host route', () {
      expectGuess(
        '45.142.164.71',
        RuleAction.IP_CIDR,
        '45.142.164.71/32',
        alternatives: const [RuleAction.IP_CIDR, RuleAction.SRC_IP_CIDR],
      );
    });

    test('an IPv4 CIDR is kept', () {
      expectGuess('10.0.0.0/8', RuleAction.IP_CIDR, '10.0.0.0/8');
    });

    test('a bare IPv6 becomes a /128 host route', () {
      expectGuess(
        '2001:DB8::1',
        RuleAction.IP_CIDR6,
        '2001:db8::1/128',
        alternatives: const [RuleAction.IP_CIDR6, RuleAction.SRC_IP_CIDR],
      );
      expectGuess('[2001:db8::1]', RuleAction.IP_CIDR6, '2001:db8::1/128');
    });

    test('an IPv6 CIDR is kept', () {
      expectGuess('2001:db8::/32', RuleAction.IP_CIDR6, '2001:db8::/32');
    });

    test('malformed addresses are not domains or ports', () {
      expectInvalid('999.1.1.1');
      expectInvalid('1.2.3');
      expectInvalid('1.2.3.4/33');
      expectInvalid('2001:db8::/129');
      expectInvalid('2001:zz8::1');
    });
  });

  group('apps', () {
    test('an installed package is an app', () {
      expectGuess(
        'org.telegram.messenger',
        RuleAction.PROCESS_NAME,
        'org.telegram.messenger',
        installedPackages: const {'org.telegram.messenger'},
        alternatives: const [
          RuleAction.PROCESS_NAME,
          RuleAction.DOMAIN_SUFFIX,
          RuleAction.DOMAIN,
          RuleAction.DOMAIN_KEYWORD,
          RuleAction.DOMAIN_REGEX,
        ],
      );
    });

    test('a package-shaped name that cannot be a host is an app', () {
      expectGuess(
        'com.example.My_App',
        RuleAction.PROCESS_NAME,
        'com.example.My_App',
        alternatives: const [RuleAction.PROCESS_NAME],
      );
    });

    test(
      'an unknown package-shaped name stays a domain but offers the app',
      () {
        final g = classifyRuleInput('com.android.chrome');
        expect(g.type, RuleAction.DOMAIN_SUFFIX);
        expect(g.alternatives, contains(RuleAction.PROCESS_NAME));
      },
    );
  });

  group('ports', () {
    test('a number is a destination port', () {
      expectGuess(
        '443',
        RuleAction.DST_PORT,
        '443',
        alternatives: const [RuleAction.DST_PORT, RuleAction.SRC_PORT],
      );
    });

    test('ranges and lists use the core slash form', () {
      expectGuess('6881-6889', RuleAction.DST_PORT, '6881-6889');
      expectGuess('80,443', RuleAction.DST_PORT, '80/443');
      expectGuess('80/443/8000-9000', RuleAction.DST_PORT, '80/443/8000-9000');
    });

    test('out-of-range or reversed ports are not understood', () {
      expectInvalid('0');
      expectInvalid('65536');
      expectInvalid('9000-8000');
    });
  });

  group('invalid input', () {
    test('empty, spaces, commas and junk are not understood', () {
      expectInvalid('');
      expectInvalid('   ');
      expectInvalid('two words');
      expectInvalid('a.com,DIRECT');
      expectInvalid('a..com');
      expectInvalid('-bad.com');
      expectInvalid('кириллица.рф,');
    });
  });

  group('normalizeRuleValue', () {
    test('every offered alternative accepts the input', () {
      const inputs = [
        'auberge78.space',
        '.example.com',
        '*.example.com',
        'youtube',
        'ru',
        'category-ads-all',
        '45.142.164.71',
        '2001:db8::1',
        '443',
        '80,443',
        'com.example.My_App',
      ];
      for (final input in inputs) {
        final g = classifyRuleInput(input);
        for (final alt in g.alternatives) {
          expect(
            normalizeRuleValue(alt, input),
            isNotNull,
            reason: '$alt offered for "$input"',
          );
        }
        expect(normalizeRuleValue(g.type!, input), g.value);
      }
    });

    test('switching the chip re-normalizes the same input', () {
      expect(
        normalizeRuleValue(RuleAction.DOMAIN, '.example.com'),
        'example.com',
      );
      expect(
        normalizeRuleValue(RuleAction.DOMAIN_KEYWORD, 'YouTube'),
        'youtube',
      );
      expect(
        normalizeRuleValue(RuleAction.SRC_IP_CIDR, '10.0.0.1'),
        '10.0.0.1/32',
      );
      expect(normalizeRuleValue(RuleAction.SRC_PORT, '80,443'), '80/443');
    });

    test('a type that does not fit the input yields null', () {
      expect(normalizeRuleValue(RuleAction.IP_CIDR, 'example.com'), isNull);
      expect(normalizeRuleValue(RuleAction.IP_CIDR, '2001:db8::1'), isNull);
      expect(normalizeRuleValue(RuleAction.IP_CIDR6, '10.0.0.1'), isNull);
      expect(normalizeRuleValue(RuleAction.DST_PORT, 'example.com'), isNull);
      expect(normalizeRuleValue(RuleAction.GEOIP, 'ru.com'), isNull);
      expect(normalizeRuleValue(RuleAction.DOMAIN, 'a b'), isNull);
    });

    test('rule shapes that carry no single value yield null', () {
      for (final t in const [
        RuleAction.MATCH,
        RuleAction.AND,
        RuleAction.OR,
        RuleAction.NOT,
        RuleAction.SUB_RULE,
      ]) {
        expect(normalizeRuleValue(t, 'x'), isNull, reason: '$t');
      }
    });
  });
}
