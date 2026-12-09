import 'package:collection/collection.dart';

/// Where a node field sits in the structured node form.
enum NodeSection { main, tls, transport, extra }

/// How a node field is edited.
enum NodeFieldKind { text, secret, number, toggle, choice, list }

/// One field of a mihomo proxy the node form knows, addressed by its key
/// path in the proxy map. Everything else in the map is left as it is.
class NodeField {
  final String id;
  final List<String> path;
  final NodeFieldKind kind;
  final NodeSection section;

  /// Proxy types it applies to; empty means every type.
  final Set<String> types;

  /// Transport networks it applies to; null means any network.
  final Set<String>? networks;
  final List<String> choices;

  const NodeField(
    this.id,
    this.path, {
    required this.kind,
    this.section = NodeSection.main,
    this.types = const {},
    this.networks,
    this.choices = const [],
  });

  bool appliesTo(String type, String network) =>
      (types.isEmpty || types.contains(type)) &&
      (networks == null || networks!.contains(network));
}

/// The protocols the form has structured fields for.
const nodeFormTypes = ['vless', 'vmess', 'trojan', 'ss', 'hysteria2', 'tuic'];

const _tlsTypes = {'vless', 'vmess', 'trojan', 'hysteria2', 'tuic'};
const _transportTypes = {'vless', 'vmess', 'trojan'};

/// Every field the node form shows, in form order.
const nodeFields = <NodeField>[
  NodeField('name', ['name'], kind: NodeFieldKind.text),
  NodeField('server', ['server'], kind: NodeFieldKind.text),
  NodeField(
    'type',
    ['type'],
    kind: NodeFieldKind.choice,
    choices: nodeFormTypes,
  ),
  NodeField('port', ['port'], kind: NodeFieldKind.number),
  NodeField(
    'uuid',
    ['uuid'],
    kind: NodeFieldKind.secret,
    types: {'vless', 'vmess', 'tuic'},
  ),
  NodeField(
    'password',
    ['password'],
    kind: NodeFieldKind.secret,
    types: {'trojan', 'ss', 'hysteria2', 'tuic'},
  ),
  NodeField(
    'ssCipher',
    ['cipher'],
    kind: NodeFieldKind.choice,
    types: {'ss'},
    choices: [
      'aes-128-gcm',
      'aes-256-gcm',
      'chacha20-ietf-poly1305',
      '2022-blake3-aes-128-gcm',
      '2022-blake3-aes-256-gcm',
      '2022-blake3-chacha20-poly1305',
    ],
  ),
  NodeField(
    'tls',
    ['tls'],
    kind: NodeFieldKind.toggle,
    section: NodeSection.tls,
    types: {'vless', 'vmess'},
  ),
  NodeField(
    'servername',
    ['servername'],
    kind: NodeFieldKind.text,
    section: NodeSection.tls,
    types: {'vless', 'vmess'},
  ),
  NodeField(
    'sni',
    ['sni'],
    kind: NodeFieldKind.text,
    section: NodeSection.tls,
    types: {'trojan', 'hysteria2', 'tuic'},
  ),
  NodeField(
    'realityKey',
    ['reality-opts', 'public-key'],
    kind: NodeFieldKind.secret,
    section: NodeSection.tls,
    types: _transportTypes,
  ),
  NodeField(
    'realityShortId',
    ['reality-opts', 'short-id'],
    kind: NodeFieldKind.secret,
    section: NodeSection.tls,
    types: _transportTypes,
  ),
  NodeField(
    'fingerprint',
    ['client-fingerprint'],
    kind: NodeFieldKind.choice,
    section: NodeSection.tls,
    types: {'vless', 'vmess', 'trojan'},
    choices: [
      'chrome',
      'firefox',
      'safari',
      'ios',
      'android',
      'edge',
      'random',
    ],
  ),
  NodeField(
    'network',
    ['network'],
    kind: NodeFieldKind.choice,
    section: NodeSection.transport,
    types: _transportTypes,
    choices: ['tcp', 'ws', 'grpc', 'h2', 'http', 'xhttp'],
  ),
  NodeField(
    'wsPath',
    ['ws-opts', 'path'],
    kind: NodeFieldKind.text,
    section: NodeSection.transport,
    types: _transportTypes,
    networks: {'ws'},
  ),
  NodeField(
    'wsHost',
    ['ws-opts', 'headers', 'Host'],
    kind: NodeFieldKind.text,
    section: NodeSection.transport,
    types: _transportTypes,
    networks: {'ws'},
  ),
  NodeField(
    'grpcService',
    ['grpc-opts', 'grpc-service-name'],
    kind: NodeFieldKind.text,
    section: NodeSection.transport,
    types: _transportTypes,
    networks: {'grpc'},
  ),
  NodeField(
    'h2Path',
    ['h2-opts', 'path'],
    kind: NodeFieldKind.text,
    section: NodeSection.transport,
    types: _transportTypes,
    networks: {'h2'},
  ),
  NodeField(
    'h2Host',
    ['h2-opts', 'host'],
    kind: NodeFieldKind.list,
    section: NodeSection.transport,
    types: _transportTypes,
    networks: {'h2'},
  ),
  NodeField(
    'httpPath',
    ['http-opts', 'path'],
    kind: NodeFieldKind.list,
    section: NodeSection.transport,
    types: _transportTypes,
    networks: {'http'},
  ),
  NodeField(
    'xhttpPath',
    ['xhttp-opts', 'path'],
    kind: NodeFieldKind.text,
    section: NodeSection.transport,
    types: _transportTypes,
    networks: {'xhttp'},
  ),
  NodeField(
    'xhttpHost',
    ['xhttp-opts', 'host'],
    kind: NodeFieldKind.text,
    section: NodeSection.transport,
    types: _transportTypes,
    networks: {'xhttp'},
  ),
  NodeField(
    'xhttpMode',
    ['xhttp-opts', 'mode'],
    kind: NodeFieldKind.choice,
    section: NodeSection.transport,
    types: _transportTypes,
    networks: {'xhttp'},
    choices: ['auto', 'stream-one', 'stream-up', 'packet-up'],
  ),
  NodeField(
    'udp',
    ['udp'],
    kind: NodeFieldKind.toggle,
    section: NodeSection.extra,
    types: {'vless', 'vmess', 'trojan', 'ss'},
  ),
  NodeField(
    'packetEncoding',
    ['packet-encoding'],
    kind: NodeFieldKind.choice,
    section: NodeSection.extra,
    types: {'vless', 'vmess'},
    choices: ['xudp', 'packetaddr'],
  ),
  NodeField(
    'flow',
    ['flow'],
    kind: NodeFieldKind.choice,
    section: NodeSection.extra,
    types: {'vless'},
    choices: ['xtls-rprx-vision'],
  ),
  NodeField(
    'alterId',
    ['alterId'],
    kind: NodeFieldKind.number,
    section: NodeSection.extra,
    types: {'vmess'},
  ),
  NodeField(
    'vmessCipher',
    ['cipher'],
    kind: NodeFieldKind.choice,
    section: NodeSection.extra,
    types: {'vmess'},
    choices: ['auto', 'none', 'zero', 'aes-128-gcm', 'chacha20-poly1305'],
  ),
  NodeField(
    'alpn',
    ['alpn'],
    kind: NodeFieldKind.list,
    section: NodeSection.extra,
    types: _tlsTypes,
  ),
  NodeField(
    'skipCertVerify',
    ['skip-cert-verify'],
    kind: NodeFieldKind.toggle,
    section: NodeSection.extra,
    types: _tlsTypes,
  ),
  NodeField(
    'obfs',
    ['obfs'],
    kind: NodeFieldKind.choice,
    section: NodeSection.extra,
    types: {'hysteria2'},
    choices: ['salamander'],
  ),
  NodeField(
    'obfsPassword',
    ['obfs-password'],
    kind: NodeFieldKind.secret,
    section: NodeSection.extra,
    types: {'hysteria2'},
  ),
  NodeField(
    'up',
    ['up'],
    kind: NodeFieldKind.text,
    section: NodeSection.extra,
    types: {'hysteria2'},
  ),
  NodeField(
    'down',
    ['down'],
    kind: NodeFieldKind.text,
    section: NodeSection.extra,
    types: {'hysteria2'},
  ),
  NodeField(
    'congestion',
    ['congestion-controller'],
    kind: NodeFieldKind.choice,
    section: NodeSection.extra,
    types: {'tuic'},
    choices: ['cubic', 'new_reno', 'bbr'],
  ),
  NodeField(
    'udpRelay',
    ['udp-relay-mode'],
    kind: NodeFieldKind.choice,
    section: NodeSection.extra,
    types: {'tuic'},
    choices: ['native', 'quic'],
  ),
];

NodeField nodeField(String id) => nodeFields.firstWhere((f) => f.id == id);

/// A form draft over one proxy map. Field values are kept in their edit
/// form (text, bool, list of strings); [toProxy] writes back only what the
/// person changed, onto a copy of the original map, so keys the form does
/// not know and untouched values keep their exact shape.
class NodeDraft {
  final Map<String, dynamic> original;
  final Map<String, Object?> _initial;
  final Map<String, Object?> _values;

  NodeDraft._(this.original, this._initial)
    : _values = Map<String, Object?>.of(_initial);

  factory NodeDraft.fromProxy(Map<String, dynamic> proxy) {
    final copy = deepCopyMap(proxy);
    return NodeDraft._(copy, {
      for (final f in nodeFields) f.id: _read(copy, f),
    });
  }

  /// A blank node of [type] for the manual form.
  factory NodeDraft.blank({String type = 'vless'}) => NodeDraft.fromProxy({
    'name': '',
    'type': type,
    'server': '',
    'port': 443,
  });

  /// The value as edited: a string, a bool or a list of strings.
  Object? operator [](String id) => _values[id];

  void operator []=(String id, Object? value) => _values[id] = value;

  /// The value of a text, number, secret or choice field; '' otherwise.
  String text(String id) => switch (_values[id]) {
    final String v => v,
    _ => '',
  };

  bool flag(String id) => _values[id] == true;

  String get type => text('type');

  String get network {
    final n = text('network');
    return n.isEmpty ? 'tcp' : n;
  }

  /// The fields of the current type (and transport) in [section].
  List<NodeField> fieldsIn(NodeSection section) => [
    for (final f in nodeFields)
      if (f.section == section && f.appliesTo(type, network)) f,
  ];

  bool isChanged(String id) =>
      !const DeepCollectionEquality().equals(_values[id], _initial[id]);

  bool get isDirty => nodeFields.any((f) => isChanged(f.id));

  /// The edited proxy: the original map with every changed field of the
  /// current type written or, when emptied, removed.
  Map<String, dynamic> toProxy() => applyTo(original);

  /// [base] with only the fields changed here written onto it: a node that
  /// changed since the form opened (a subscription update) keeps its new
  /// keys and credentials, and gets just what the person edited.
  Map<String, dynamic> applyTo(Map<String, dynamic> base) {
    final out = deepCopyMap(base);
    for (final f in nodeFields) {
      if (f.id != 'type' && !f.appliesTo(type, network)) continue;
      if (!isChanged(f.id)) continue;
      final v = _encode(f, _values[f.id]);
      if (v == null) {
        _remove(out, f.path);
      } else {
        _put(out, f.path, v);
      }
    }
    // The core refuses a VMess node without these two keys.
    if (type == 'vmess' && isDirty) {
      out.putIfAbsent('alterId', () => 0);
      out.putIfAbsent('cipher', () => 'auto');
    }
    return out;
  }

  static Object? _read(Map<String, dynamic> proxy, NodeField f) {
    Object? v = proxy;
    for (final k in f.path) {
      if (v is! Map) return _empty(f);
      v = v[k];
    }
    if (v == null) return _empty(f);
    return switch (f.kind) {
      NodeFieldKind.toggle => v == true || v.toString() == 'true',
      NodeFieldKind.list => [
        if (v is List)
          for (final e in v) e.toString()
        else
          v.toString(),
      ],
      _ => v.toString(),
    };
  }

  static Object? _empty(NodeField f) => switch (f.kind) {
    NodeFieldKind.toggle => false,
    NodeFieldKind.list => const <String>[],
    _ => '',
  };

  static Object? _encode(NodeField f, Object? v) {
    switch (f.kind) {
      case NodeFieldKind.toggle:
        return v == true;
      case NodeFieldKind.list:
        final items = [
          for (final e in (v as List?) ?? const [])
            if (e.toString().trim().isNotEmpty) e.toString().trim(),
        ];
        return items.isEmpty ? null : items;
      case NodeFieldKind.number:
        final s = (v as String?)?.trim() ?? '';
        if (s.isEmpty) return null;
        return int.tryParse(s) ?? s;
      default:
        final s = (v as String?)?.trim() ?? '';
        return s.isEmpty ? null : s;
    }
  }
}

/// Splits a comma list typed by a person («h2, http/1.1»).
List<String> splitList(String text) => [
  for (final p in text.split(','))
    if (p.trim().isNotEmpty) p.trim(),
];

void _put(Map<String, dynamic> map, List<String> path, Object value) {
  var m = map;
  for (final k in path.take(path.length - 1)) {
    final next = m[k];
    if (next is Map<String, dynamic>) {
      m = next;
    } else {
      final created = <String, dynamic>{};
      m[k] = created;
      m = created;
    }
  }
  m[path.last] = value;
}

// Removes the leaf and any parent map it leaves empty.
void _remove(Map<String, dynamic> map, List<String> path) {
  final chain = <Map<String, dynamic>>[map];
  var m = map;
  for (final k in path.take(path.length - 1)) {
    final next = m[k];
    if (next is! Map<String, dynamic>) return;
    m = next;
    chain.add(m);
  }
  m.remove(path.last);
  for (var i = chain.length - 1; i > 0; i--) {
    if (chain[i].isNotEmpty) break;
    chain[i - 1].remove(path[i - 1]);
  }
}

/// A deep copy with string keys, so edits never touch the source map.
Map<String, dynamic> deepCopyMap(Map<dynamic, dynamic> source) => {
  for (final e in source.entries) e.key.toString(): _deepCopy(e.value),
};

Object? _deepCopy(Object? v) => switch (v) {
  Map() => deepCopyMap(v),
  List() => [for (final e in v) _deepCopy(e)],
  _ => v,
};

/// «VLESS», «Trojan»: the protocol as people know it.
String nodeTypeLabel(String type) => switch (type.toLowerCase()) {
  'vless' => 'VLESS',
  'vmess' => 'VMess',
  'trojan' => 'Trojan',
  'ss' || 'shadowsocks' => 'Shadowsocks',
  'ssr' || 'shadowsocksr' => 'ShadowsocksR',
  'hysteria2' => 'Hysteria2',
  'hysteria' => 'Hysteria',
  'tuic' => 'TUIC',
  'wireguard' => 'WireGuard',
  'socks5' => 'SOCKS5',
  'http' => 'HTTP',
  'ssh' => 'SSH',
  'anytls' => 'AnyTLS',
  '' => '',
  // The core's own names («Snell», «Direct») have their case already.
  final lower => type == lower ? type.toUpperCase() : type,
};

/// «VLESS · 45.142.164.71»: a node's protocol and address.
String nodeSummary(Map<String, dynamic> proxy) {
  final type = nodeTypeLabel((proxy['type'] ?? '').toString());
  final server = proxy['server']?.toString() ?? '';
  if (server.isEmpty) return type;
  if (type.isEmpty) return server;
  return '$type · $server';
}

/// The Shadowsocks ciphers the core can create (sing-shadowsocks2's AEAD,
/// 2022 and stream methods, and `none`).
const ssCiphers = {
  'none',
  'aes-128-gcm',
  'aes-192-gcm',
  'aes-256-gcm',
  'chacha20-ietf-poly1305',
  'xchacha20-ietf-poly1305',
  'chacha8-ietf-poly1305',
  'xchacha8-ietf-poly1305',
  'rabbit128-poly1305',
  'aes-128-ccm',
  'aes-192-ccm',
  'aes-256-ccm',
  'aes-128-gcm-siv',
  'aes-256-gcm-siv',
  'aegis-128l',
  'aegis-256',
  'aez-384',
  'deoxys-ii-256-128',
  'lea-128-gcm',
  'lea-192-gcm',
  'lea-256-gcm',
  'ascon128',
  'ascon128a',
  '2022-blake3-aes-128-gcm',
  '2022-blake3-aes-256-gcm',
  '2022-blake3-chacha20-poly1305',
  '2022-blake3-chacha8-poly1305',
  '2022-blake3-aes-128-ccm',
  '2022-blake3-aes-256-ccm',
  'aes-128-ctr',
  'aes-192-ctr',
  'aes-256-ctr',
  'aes-128-cfb',
  'aes-192-cfb',
  'aes-256-cfb',
  'rc4-md5',
  'chacha20-ietf',
  'xchacha20',
  'chacha20',
};

const _vmessCiphers = {
  'auto',
  'none',
  'zero',
  'aes-128-cfb',
  'aes-128-gcm',
  'chacha20-poly1305',
};

/// Why a field keeps a node from working: it is empty, the core does not
/// know its value, the key does not fit the Shadowsocks 2022 cipher, or a
/// Reality key or short id is malformed.
enum NodeProblem { required, unsupported, key, realityKey, shortId }

/// What keeps a node of the form's protocols from loading in the core or
/// from ever connecting, by field id, as the core's adapters read it: a
/// Shadowsocks cipher it knows and a password that fits it; a VLESS / VMess
/// UUID; a Trojan or Hysteria2 password, and an obfuscation password with
/// obfuscation; a TUIC token, or UUID and password. Other protocols are not
/// checked.
Map<String, NodeProblem> nodeProblems(NodeDraft d) {
  final out = <String, NodeProblem>{};
  bool need(String id) {
    if (d.text(id).trim().isNotEmpty) return true;
    out[id] = NodeProblem.required;
    return false;
  }

  void among(String id, Set<String> known) {
    if (!known.contains(d.text(id).trim())) out[id] = NodeProblem.unsupported;
  }

  switch (d.type) {
    case 'ss':
      if (need('ssCipher')) among('ssCipher', ssCiphers);
      // `none` takes an empty password, but the key has to be there.
      final cipher = d.text('ssCipher').trim();
      final blankAllowed =
          cipher == 'none' &&
          d.original['password'] != null &&
          !d.isChanged('password');
      if (!blankAllowed &&
          need('password') &&
          !_fits2022(cipher, d.text('password').trim())) {
        out['password'] = NodeProblem.key;
      }
    case 'vless':
      need('uuid');
    case 'vmess':
      need('uuid');
      // An empty one is saved as `auto`.
      final cipher = d.text('vmessCipher').trim().toLowerCase();
      if (cipher.isNotEmpty && !_vmessCiphers.contains(cipher)) {
        out['vmessCipher'] = NodeProblem.unsupported;
      }
    case 'trojan':
      need('password');
    case 'hysteria2':
      need('password');
      if (d.text('obfs').trim().isNotEmpty) {
        among('obfs', const {'salamander', 'gecko'});
        need('obfsPassword');
      }
    case 'tuic':
      if ('${d.original['token'] ?? ''}'.isEmpty) {
        need('uuid');
        need('password');
      }
  }
  if (_transportTypes.contains(d.type)) _realityProblems(d, out);
  return out;
}

// The public key is 32 bytes in unpadded base64url; the short id, up to 8
// bytes in hex. An empty key turns Reality off, a missing one is refused.
void _realityProblems(NodeDraft d, Map<String, NodeProblem> out) {
  final reality = d.toProxy()['reality-opts'];
  if (reality is! Map) return;
  if (!reality.containsKey('public-key')) {
    out['realityKey'] = NodeProblem.required;
    return;
  }
  final key = '${reality['public-key'] ?? ''}';
  if (key.isEmpty) return;
  if (!RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(key)) {
    out['realityKey'] = NodeProblem.realityKey;
  }
  // One YAML reads as a number (`0012`) has lost its digits here.
  final shortId = reality['short-id'];
  if (shortId is String &&
      !RegExp(r'^([0-9A-Fa-f]{2}){0,8}$').hasMatch(shortId)) {
    out['realityShortId'] = NodeProblem.shortId;
  }
}

/// The first problem of a node as a profile file has it, by its key there,
/// or null: [nodeProblems] plus the keys the core insists on and the form
/// fills in. A Hysteria2 server may take no password, so a file may have
/// none.
({String key, NodeProblem problem})? storedNodeProblem(
  Map<String, dynamic> proxy,
) {
  final type = proxy['type'];
  if (!nodeFormTypes.contains(type)) return null;
  bool blank(String key) => '${proxy[key] ?? ''}'.trim().isEmpty;
  for (final key in [
    'server',
    if (type != 'hysteria2' || blank('ports')) 'port',
    if (type == 'vmess') ...['alterId', 'cipher'],
  ]) {
    if (blank(key)) return (key: key, problem: NodeProblem.required);
  }
  for (final e in nodeProblems(NodeDraft.fromProxy(proxy)).entries) {
    if (type == 'hysteria2' && e.key == 'password') continue;
    return (key: nodeField(e.key).path.join('.'), problem: e.value);
  }
  return null;
}

// A 2022 cipher takes base64 keys of its exact length, several (`:`) only
// with AES.
bool _fits2022(String cipher, String password) {
  if (!cipher.startsWith('2022-blake3-') || !ssCiphers.contains(cipher)) {
    return true;
  }
  final keys = password.split(':');
  if (keys.length > 1 && cipher.contains('chacha')) return false;
  // 16 or 32 bytes.
  final key = cipher.contains('aes-128')
      ? RegExp(r'^[A-Za-z0-9+/]{22}==$')
      : RegExp(r'^[A-Za-z0-9+/]{43}=$');
  return keys.every(key.hasMatch);
}
