import 'dart:convert';

import 'package:flint/ingest/happ/happ_resolver.dart';
import 'package:flint/ingest/init.dart';
import 'package:flint/ingest/pipeline.dart';
import 'package:flint/ingest/registry.dart';
import 'package:flutter_test/flutter_test.dart';

// 5 remark-profiles, 11 vless nodes total: mirrors the real cloVPN /api/sub.
String _panelXray() {
  final counts = [3, 2, 2, 2, 2];
  String node(int g, int i) =>
      '{"protocol":"vless","settings":{"vnext":[{"address":"h$g$i","port":443,'
      '"users":[{"id":"u$g$i"}]}]},"streamSettings":{"network":"tcp",'
      '"security":"tls","tlsSettings":{"serverName":"s"}}}';
  final profiles = <String>[];
  for (var g = 0; g < counts.length; g++) {
    final nodes = [for (var i = 0; i < counts[g]; i++) node(g, i)];
    profiles.add('{"remarks":"Group$g","outbounds":[${nodes.join(',')}]}');
  }
  return '[${profiles.join(',')}]';
}

// Serves an HTML launcher at /happ and the real xray subscription at /api/sub.
class _FakePanel implements FetchStrategy {
  @override
  Future<FetchResult> fetch(String url, {Map<String, String>? headers}) async {
    if (url.contains('/api/sub')) {
      return (
        body: _panelXray(),
        headers: const {'subscription-userinfo': 'upload=1; total=100'},
      );
    }
    return (
      body: '<html>open in Happ</html>',
      headers: const <String, String>{},
    );
  }
}

class _NeverFetch implements FetchStrategy {
  @override
  Future<FetchResult> fetch(String url, {Map<String, String>? headers}) async {
    fail('fetch must not run for inline content');
  }
}

class _FakeYamlSub implements FetchStrategy {
  final String body;
  _FakeYamlSub(this.body);

  @override
  Future<FetchResult> fetch(String url, {Map<String, String>? headers}) async {
    return (body: body, headers: const <String, String>{});
  }
}

void main() {
  test(
    'Happ module on: /happ?token resolves to /api/sub -> 5 groups / 11 nodes',
    () async {
      final registry = IngestRegistry(
        resolvers: [HappResolver()],
        fetchStrategy: _FakePanel(),
      );

      final res = await ingest(
        'https://links.clovpn.org/happ?token=x',
        registry: registry,
      );
      expect(res.normalized.groups!.length, 5);
      expect(res.normalized.proxies.length, 11);
      expect(res.meta.userinfo, contains('total=100'));
    },
  );

  test(
    'Happ module off: /happ is fetched raw -> HTML -> empty (fails cleanly)',
    () async {
      // The core only, no resolver.
      final registry = IngestRegistry(fetchStrategy: _FakePanel());

      final res = await ingest(
        'https://links.clovpn.org/happ?token=x',
        registry: registry,
      );
      expect(res.normalized.proxies, isEmpty);
      expect(res.normalized.groups, isNull);
    },
  );

  test('inline share link normalizes without any fetch', () async {
    final res = await ingest(
      'vless://u@h:443?security=tls#n',
      registry: IngestRegistry(fetchStrategy: _NeverFetch()),
    );
    expect(res.normalized.proxies.length, 1);
  });

  test('fetched proxies-only Clash YAML normalizes to proxies', () async {
    const body = '''
proxies:
  - name: Node 1
    type: vless
    server: example.com
    port: 443
    uuid: 00000000-0000-4000-8000-000000000001
''';
    final res = await ingest(
      'https://example.com/sub.yaml',
      registry: IngestRegistry(fetchStrategy: _FakeYamlSub(body)),
    );
    expect(res.normalized.groups, isNull);
    expect(res.normalized.proxies.length, 1);
    expect(res.normalized.proxies.single['name'], 'Node 1');
  });

  group('utf8HeaderValue', () {
    // A header's bytes as HTTP hands them over, one character each.
    String wire(String s) => latin1.decode(utf8.encode(s));

    test('UTF-8 bytes are read as UTF-8', () {
      expect(utf8HeaderValue(wire('Дом')), 'Дом');
      expect(utf8HeaderValue(wire('Café ✓')), 'Café ✓');
    });

    test('ASCII stays; bytes that are not UTF-8 are marked', () {
      expect(utf8HeaderValue('base64:0J_QvtC8'), 'base64:0J_QvtC8');
      expect(utf8HeaderValue('Caf\u00e9'), 'Caf\uFFFD');
    });
  });
}
