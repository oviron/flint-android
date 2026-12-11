import 'dart:convert';

import 'package:flint/profile_routing/node_draft.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

// Made-up hosts and keys. Each node carries keys the form does not know
// (`smux`, `ip-version`, `x-custom`, nested ones) next to the ones it shows.
final _nodes = <String, Map<String, dynamic>>{
  'VLESS Reality': {
    'name': 'vless-reality',
    'type': 'vless',
    'server': '203.0.113.10',
    'port': 443,
    'uuid': '00000000-0000-4000-8000-000000000001',
    'network': 'xhttp',
    'tls': true,
    'udp': true,
    'flow': 'xtls-rprx-vision',
    'servername': 'cdn.example.com',
    'client-fingerprint': 'firefox',
    'reality-opts': {
      'public-key': 'A-made_up-Reality-key-of-43-characters-0000',
      'short-id': 'abcd1234',
      'support-x25519mlkem768': true,
    },
    'xhttp-opts': {
      'path': '/qde',
      'mode': 'auto',
      'download-settings': {'path': '/down', 'server': 'dl.example.com'},
    },
    'encryption': 'mlkem768x25519plus.native.0rtt.FAKE',
    'smux': {'enabled': true, 'protocol': 'h2mux'},
    'ip-version': 'ipv4-prefer',
  },
  'VMess WS': {
    'name': 'vmess-ws',
    'type': 'vmess',
    'server': 'vm.example.com',
    'port': 8443,
    'uuid': '00000000-0000-4000-8000-000000000002',
    'alterId': 0,
    'cipher': 'auto',
    'tls': true,
    'network': 'ws',
    'ws-opts': {
      'path': '/ws',
      'headers': {'Host': 'vm.example.com', 'X-Forwarded': 'yes'},
      'max-early-data': 2048,
      'early-data-header-name': 'Sec-WebSocket-Protocol',
    },
    'global-padding': true,
    'authenticated-length': true,
  },
  'Trojan': {
    'name': 'trojan',
    'type': 'trojan',
    'server': 'tr.example.com',
    'port': 443,
    'password': 'fake-trojan-password',
    'sni': 'tr.example.com',
    'alpn': ['h2', 'http/1.1'],
    'skip-cert-verify': false,
    'ss-opts': {'enabled': false, 'method': 'aes-128-gcm', 'password': 'x'},
    'x-custom': [1, 2, 3],
  },
  'SS': {
    'name': 'ss',
    'type': 'ss',
    'server': 'ss.example.com',
    'port': 8388,
    'cipher': '2022-blake3-aes-256-gcm',
    'password': 'bWFkZS11cC1zaGFkb3dzb2Nrcy0yMDIyLWtleS0zMmI=',
    'udp': true,
    'udp-over-tcp': true,
    'udp-over-tcp-version': 2,
    'plugin': 'shadow-tls',
    'plugin-opts': {'host': 'cloud.example.com', 'password': 'p', 'version': 3},
  },
  'Hy2': {
    'name': 'hy2',
    'type': 'hysteria2',
    'server': 'hy.example.com',
    'port': 443,
    'ports': '20000-30000',
    'password': 'fake-hy2-password',
    'up': '30 Mbps',
    'down': '200 Mbps',
    'obfs': 'salamander',
    'obfs-password': 'fake-obfs',
    'sni': 'hy.example.com',
    'hop-interval': 30,
  },
  'TUIC': {
    'name': 'tuic',
    'type': 'tuic',
    'server': 'tu.example.com',
    'port': 10443,
    'uuid': '00000000-0000-4000-8000-000000000003',
    'password': 'fake-tuic-password',
    'congestion-controller': 'bbr',
    'udp-relay-mode': 'native',
    'reduce-rtt': true,
    'heartbeat-interval': 10000,
    'alpn': ['h3'],
  },
};

// What the form changes in each protocol, and how the result must look.
final _edits = <String, (String, Object, List<String>, Object)>{
  'VLESS Reality': ('xhttpPath', '/next', ['xhttp-opts', 'path'], '/next'),
  'VMess WS': (
    'wsHost',
    'cdn.example.org',
    ['ws-opts', 'headers', 'Host'],
    'cdn.example.org',
  ),
  'Trojan': ('alpn', ['h2'], ['alpn'], ['h2']),
  'SS': ('ssCipher', 'aes-256-gcm', ['cipher'], 'aes-256-gcm'),
  'Hy2': ('obfsPassword', 'new-obfs', ['obfs-password'], 'new-obfs'),
  'TUIC': ('congestion', 'cubic', ['congestion-controller'], 'cubic'),
};

Object? _at(Map<String, dynamic> map, List<String> path) {
  Object? v = map;
  for (final k in path) {
    v = (v as Map)[k];
  }
  return v;
}

Map<String, dynamic> _without(Map<String, dynamic> map, List<String> path) {
  final copy = deepCopyMap(map);
  var m = copy;
  for (final k in path.take(path.length - 1)) {
    m = m[k] as Map<String, dynamic>;
  }
  m.remove(path.last);
  return copy;
}

void main() {
  group('a node the form did not touch', () {
    for (final entry in _nodes.entries) {
      test('${entry.key} comes back exactly as it was', () {
        final draft = NodeDraft.fromProxy(entry.value);
        expect(draft.isDirty, isFalse);
        expect(draft.toProxy(), entry.value);
      });
    }
  });

  group('an edit keeps every key the form does not know', () {
    for (final entry in _nodes.entries) {
      test(entry.key, () {
        final (field, value, path, expected) = _edits[entry.key]!;
        final draft = NodeDraft.fromProxy(entry.value)..[field] = value;
        expect(draft.isDirty, isTrue);
        final out = draft.toProxy();
        expect(_at(out, path), expected);
        // Everything but the edited key is the original, byte for byte.
        expect(_without(out, path), _without(entry.value, path));
      });
    }
  });

  group('the edited node survives the profile file', () {
    for (final entry in _nodes.entries) {
      test(entry.key, () {
        final name = entry.value['name'] as String;
        final (field, value, path, expected) = _edits[entry.key]!;
        final draft = NodeDraft.fromProxy(entry.value)..[field] = value;
        final base = RoutingModel.fromYaml(
          'proxies:\n  - ${_flow(entry.value)}\n',
        );
        final yaml = base
            .updateNode(name, draft.toProxy())
            .patchOnto('mode: rule\nproxies:\n  - ${_flow(entry.value)}\n');
        final read = RoutingModel.fromYaml(
          yaml,
        ).servers.whereType<NodeSource>().single.proxy;
        expect(_at(read, path), expected);
        expect(_without(read, path), _without(entry.value, path));
      });
    }
  });

  test('a field emptied in the form leaves the file with its parent', () {
    final draft = NodeDraft.fromProxy({
      'name': 'n',
      'type': 'vless',
      'server': 's.example.com',
      'port': 443,
      'network': 'ws',
      'ws-opts': {'path': '/ws'},
    })..['wsPath'] = '';
    expect(draft.toProxy().containsKey('ws-opts'), isFalse);
  });

  test('a field filled in creates the nested maps it needs', () {
    final draft = NodeDraft.fromProxy({
      'name': 'n',
      'type': 'vless',
      'server': 's.example.com',
      'port': 443,
    })..['realityKey'] = 'KEY';
    expect(draft.toProxy()['reality-opts'], {'public-key': 'KEY'});
  });

  test('the port is written as a number', () {
    final draft = NodeDraft.fromProxy(_nodes['SS']!)..['port'] = '9000';
    expect(draft.toProxy()['port'], 9000);
  });

  test('a switch turned on and back off leaves an absent key absent', () {
    final draft = NodeDraft.fromProxy({'name': 'n', 'type': 'vmess'})
      ..['tls'] = true
      ..['tls'] = false;
    expect(draft.isDirty, isFalse);
    expect(draft.toProxy().containsKey('tls'), isFalse);
  });

  test('fields of another protocol are not written', () {
    final draft = NodeDraft.fromProxy(_nodes['Trojan']!)..['uuid'] = 'x';
    expect(draft.toProxy().containsKey('uuid'), isFalse);
  });

  test('the form shows only the fields of the protocol and transport', () {
    final draft = NodeDraft.fromProxy(_nodes['VMess WS']!);
    final transport = draft.fieldsIn(NodeSection.transport).map((f) => f.id);
    expect(transport, containsAll(['network', 'wsPath', 'wsHost']));
    expect(transport, isNot(contains('xhttpPath')));
    expect(
      NodeDraft.fromProxy(_nodes['SS']!).fieldsIn(NodeSection.transport),
      isEmpty,
    );
  });

  test('a node reads as its protocol and address', () {
    expect(nodeSummary(_nodes['VLESS Reality']!), 'VLESS · 203.0.113.10');
    expect(nodeSummary(_nodes['Hy2']!), 'Hysteria2 · hy.example.com');
    expect(nodeSummary({'type': 'wireguard'}), 'WireGuard');
  });

  group('what a protocol needs', () {
    const missing = NodeProblem.required;
    const unsupported = NodeProblem.unsupported;
    final key16 = base64.encode(List.filled(16, 1));
    for (final (proxy, problems) in [
      ({'type': 'vless'}, {'uuid': missing}),
      ({'type': 'vmess'}, {'uuid': missing}),
      (
        {'type': 'vmess', 'uuid': 'u', 'cipher': 'chacha20-ietf-poly1305'},
        {'vmessCipher': unsupported},
      ),
      ({'type': 'vmess', 'uuid': 'u', 'cipher': 'AUTO'}, <String, Object>{}),
      ({'type': 'trojan'}, {'password': missing}),
      ({'type': 'ss'}, {'ssCipher': missing, 'password': missing}),
      (
        {'type': 'ss', 'cipher': 'rot13', 'password': 'p'},
        {'ssCipher': unsupported},
      ),
      ({'type': 'ss', 'cipher': 'none', 'password': ''}, <String, Object>{}),
      ({'type': 'ss', 'cipher': 'none'}, {'password': missing}),
      (
        {'type': 'ss', 'cipher': '2022-blake3-aes-256-gcm', 'password': key16},
        {'password': NodeProblem.key},
      ),
      (
        {
          'type': 'ss',
          'cipher': '2022-blake3-aes-128-gcm',
          'password': '$key16:$key16',
        },
        <String, Object>{},
      ),
      ({'type': 'hysteria2'}, {'password': missing}),
      (
        {'type': 'hysteria2', 'password': 'p', 'obfs': 'salamander'},
        {'obfsPassword': missing},
      ),
      ({'type': 'tuic'}, {'uuid': missing, 'password': missing}),
      ({'type': 'tuic', 'token': 't'}, <String, Object>{}),
      ({'type': 'wireguard'}, <String, Object>{}),
    ]) {
      test('$proxy', () {
        expect(nodeProblems(NodeDraft.fromProxy(proxy)), problems);
      });
    }

    for (final (opts, problems) in [
      (
        {
          'public-key': 'A-made_up-Reality-key-of-43-characters-0000',
          'short-id': 'ab12',
        },
        <String, Object>{},
      ),
      (
        {
          'public-key': 'A-made_up-Reality-key-of-43-characters-0000',
          'short-id': 12,
        },
        <String, Object>{},
      ),
      (
        {'public-key': 'A-made_up-Reality-key-of-43-characters-0000='},
        {'realityKey': NodeProblem.realityKey},
      ),
      ({'public-key': '+' * 43}, {'realityKey': NodeProblem.realityKey}),
      (
        {
          'public-key': 'A-made_up-Reality-key-of-43-characters-0000',
          'short-id': 'abc',
        },
        {'realityShortId': NodeProblem.shortId},
      ),
      ({'short-id': 'ab'}, {'realityKey': missing}),
      ({'public-key': '', 'short-id': ''}, <String, Object>{}),
    ]) {
      test('Reality $opts', () {
        for (final (type, secret) in [
          ('vless', 'uuid'),
          ('vmess', 'uuid'),
          ('trojan', 'password'),
        ]) {
          final proxy = {'type': type, secret: 's', 'reality-opts': opts};
          expect(nodeProblems(NodeDraft.fromProxy(proxy)), problems);
        }
      });
    }

    test('nodes as files have them', () {
      for (final node in _nodes.entries) {
        expect(storedNodeProblem(node.value), isNull, reason: node.key);
      }
      expect(storedNodeProblem({..._nodes['VMess WS']!}..remove('alterId')), (
        key: 'alterId',
        problem: missing,
      ));
      // Ports instead of a port, and no password, as Hysteria2 allows.
      expect(
        storedNodeProblem({
          'name': 'hy2',
          'type': 'hysteria2',
          'server': 'h.example.com',
          'ports': '2000-3000',
        }),
        isNull,
      );
    });

    test('a new VMess node gets the keys the core insists on', () {
      final draft = NodeDraft.blank(type: 'vmess')..['uuid'] = 'u';
      expect(draft.toProxy(), containsPair('alterId', 0));
      expect(draft.toProxy(), containsPair('cipher', 'auto'));
    });
  });
}

// A YAML flow mapping of [map], enough for the fixtures above.
String _flow(Object? v) => switch (v) {
  final Map<dynamic, dynamic> m =>
    '{${m.entries.map((e) => '"${e.key}": ${_flow(e.value)}').join(', ')}}',
  final List<dynamic> l => '[${l.map(_flow).join(', ')}]',
  final String s => '"$s"',
  _ => '$v',
};
