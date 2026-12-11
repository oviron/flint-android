import 'package:flint/ingest/happ/happ_fetch.dart';
import 'package:flint/ingest/happ/happ_module.dart';
import 'package:flint/ingest/happ/happ_resolver.dart';
import 'package:flint/ingest/init.dart';
import 'package:flint/ingest/registry.dart';
import 'package:flutter_test/flutter_test.dart';

class _Rewrite implements Resolver {
  _Rewrite(this.from, this.to);
  final String from;
  final String to;
  @override
  String? resolve(String input) => input == from ? to : null;
}

class _FakeFetch implements FetchStrategy {
  int calls = 0;
  @override
  Future<FetchResult> fetch(String url, {Map<String, String>? headers}) async {
    calls++;
    return (body: 'body-of:$url', headers: const <String, String>{});
  }
}

void main() {
  group('resolvers', () {
    test('none -> input passes through unchanged', () {
      final registry = IngestRegistry(fetchStrategy: _FakeFetch());
      expect(
        registry.resolve('https://h/happ?token=x'),
        'https://h/happ?token=x',
      );
    });

    test('a resolver rewrites its input', () {
      final registry = IngestRegistry(
        resolvers: [_Rewrite('a', 'b')],
        fetchStrategy: _FakeFetch(),
      );
      expect(registry.resolve('a'), 'b');
      expect(registry.resolve('other'), 'other');
    });

    test('the first resolver returning non-null wins', () {
      final registry = IngestRegistry(
        resolvers: [_Rewrite('a', 'first'), _Rewrite('a', 'second')],
        fetchStrategy: _FakeFetch(),
      );
      expect(registry.resolve('a'), 'first');
    });
  });

  test('a fetch goes to the strategy', () async {
    final fake = _FakeFetch();
    final registry = IngestRegistry(fetchStrategy: fake);
    final res = await registry.fetch('https://h/sub');
    expect(res.body, 'body-of:https://h/sub');
    expect(fake.calls, 1);
  });

  test('the Happ module brings its resolver and its fetch', () {
    final registry = happIngestRegistry((url, {headers}) async {
      fail('not fetched here');
    });
    expect(registry.resolvers.single, isA<HappResolver>());
    expect(registry.fetchStrategy, isA<HappFetchStrategy>());
  });

  test('the app ingests through the Happ module', () {
    expect(appIngestRegistry.resolvers.single, isA<HappResolver>());
    expect(appIngestRegistry.fetchStrategy, isA<HappFetchStrategy>());
  });
}
