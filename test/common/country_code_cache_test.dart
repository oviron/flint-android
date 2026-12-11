import 'package:flint/common/country_code_cache.dart';
import 'package:flint/common/print.dart';
import 'package:flint/core/interface.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CountryCodeCache', () {
    test(
      'caches a resolved lookup and never calls fetch again for it',
      () async {
        var calls = 0;
        final cache = CountryCodeCache(
          fetch: (ip) async {
            calls++;
            return const IpInfo(ip: '8.8.8.8', countryCode: 'US');
          },
        );

        final first = await cache.resolve('8.8.8.8');
        final second = await cache.resolve('8.8.8.8');

        expect(first?.countryCode, 'US');
        expect(second?.countryCode, 'US');
        expect(calls, 1);
        expect(cache.containsKey('8.8.8.8'), isTrue);
        expect(cache.peek('8.8.8.8')?.countryCode, 'US');
      },
    );

    test('dedupes concurrent lookups for the same ip into one fetch', () async {
      var calls = 0;
      final cache = CountryCodeCache(
        fetch: (ip) async {
          calls++;
          await Future<void>.delayed(Duration.zero);
          return const IpInfo(ip: '1.1.1.1', countryCode: 'AU');
        },
      );

      final results = await Future.wait([
        cache.resolve('1.1.1.1'),
        cache.resolve('1.1.1.1'),
        cache.resolve('1.1.1.1'),
      ]);

      expect(calls, 1);
      expect(results.every((r) => r?.countryCode == 'AU'), isTrue);
    });

    test('caches the core knowing no country without asking again', () async {
      var calls = 0;
      final cache = CountryCodeCache(
        fetch: (ip) async {
          calls++;
          return null;
        },
      );

      final first = await cache.resolve('2.2.2.2');
      final second = await cache.resolve('2.2.2.2');

      expect(first, isNull);
      expect(second, isNull);
      expect(calls, 1);
      expect(cache.containsKey('2.2.2.2'), isTrue);
    });

    test('a failed lookup is logged and not kept: the next ask tries '
        'again', () async {
      final logged = <String>[];
      commonPrint.attach((text, level) {
        if (level == LogLevel.warning) logged.add(text);
      });
      addTearDown(() => commonPrint.attach(null));
      var calls = 0;
      final cache = CountryCodeCache(
        fetch: (ip) async {
          if (calls++ == 0) throw const CoreNotConnected('getCountryCode');
          return IpInfo(ip: ip, countryCode: 'NL');
        },
      );

      expect(await cache.resolve('3.3.3.3'), isNull);
      expect(cache.containsKey('3.3.3.3'), isFalse);
      expect(logged, ['country lookup failed: $coreNoReply']);

      expect((await cache.resolve('3.3.3.3'))?.countryCode, 'NL');
      expect(calls, 2);
    });

    test('evicts the oldest entry once maxEntries is reached', () async {
      final cache = CountryCodeCache(
        maxEntries: 2,
        fetch: (ip) async => IpInfo(ip: ip, countryCode: 'US'),
      );

      await cache.resolve('1.1.1.1');
      await cache.resolve('2.2.2.2');
      await cache.resolve('3.3.3.3');

      expect(cache.containsKey('1.1.1.1'), isFalse);
      expect(cache.containsKey('2.2.2.2'), isTrue);
      expect(cache.containsKey('3.3.3.3'), isTrue);
    });
  });

  test('a core that comes up again starts a fresh cache: its database may '
      'be another', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final before = container.read(countryCodeCacheProvider);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    expect(container.read(countryCodeCacheProvider), isNot(same(before)));
  });
}
