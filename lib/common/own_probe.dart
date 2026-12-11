import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/common/error_text.dart';
import 'package:flint/models/models.dart';

/// An answer of the app's own probe, and the connection it came by: the
/// local address and port the phone gave it and the port it went to, which
/// the core lists for a connection that came in by the tunnel.
typedef OwnProbe = ({
  IpInfo info,
  String localAddress,
  int localPort,
  int remotePort,
  void Function() close,
});

/// What [ownCheck] found: the app's probe, whether the core listed its
/// connection, and the core's record of it ([listed]: where the core sent
/// it), when it did.
typedef OwnCheck = ({OwnProbe? probe, bool? seen, TrackerInfo? listed});

/// A proxy the core runs: its adapter type and the provider it came from
/// (empty for one of the profile itself, a built-in one or a group).
typedef CoreProxy = ({String type, String provider});

/// Asks [sources] (a URL and how to read its JSON) for the exit IP, each on
/// a connection of its own, and returns the first answer with its connection,
/// left open for the core to list until the caller closes it ([OwnProbe.close]);
/// null when none answers within [timeout]. [context] is for TLS. [failed]
/// hears the kind of each failure ([failureKind]), nothing of where.
Future<OwnProbe?> probeOwnExit(
  Map<String, IpInfo Function(Map<String, dynamic>)> sources, {
  Duration timeout = const Duration(seconds: 10),
  SecurityContext? context,
  void Function(String kind)? failed,
}) {
  final first = Completer<OwnProbe?>();
  var left = sources.length;
  if (left == 0) return Future.value();
  for (final MapEntry(key: url, value: read) in sources.entries) {
    unawaited(
      _probe(
        url,
        read,
        timeout: timeout,
        context: context,
        failed: failed,
      ).then((answer) {
        left--;
        if (answer != null && !first.isCompleted) {
          first.complete(answer);
        } else {
          answer?.close();
          if (left == 0 && !first.isCompleted) first.complete(null);
        }
      }),
    );
  }
  return first.future;
}

Future<OwnProbe?> _probe(
  String url,
  IpInfo Function(Map<String, dynamic>) read, {
  required Duration timeout,
  SecurityContext? context,
  void Function(String kind)? failed,
}) async {
  final client = HttpClient(context: context)..connectionTimeout = timeout;
  ({String address, int local, int remote})? ports;
  // Opened here, so the probe knows its connection, read as soon as it is
  // connected, before anything of it is read; by the phone's route.
  client
    ..findProxy = ((_) => 'DIRECT')
    ..connectionFactory = (uri, _, _) async {
      final task = uri.isScheme('https')
          ? await SecureSocket.startConnect(
              uri.host,
              uri.port,
              context: context,
            )
          : await Socket.startConnect(uri.host, uri.port);
      return ConnectionTask.fromSocket(
        task.socket.then((s) {
          ports = (
            address: s.address.address,
            local: s.port,
            remote: s.remotePort,
          );
          return s;
        }),
        task.cancel,
      );
    };
  try {
    final request = await client.getUrl(Uri.parse(url)).timeout(timeout);
    request
      ..followRedirects = false
      ..headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close().timeout(timeout);
    final open = ports;
    if (response.statusCode != HttpStatus.ok || open == null) {
      failed?.call('status ${response.statusCode}');
      client.close(force: true);
      return null;
    }
    final info = read(await _jsonOf(response, timeout));
    return (
      info: info,
      localAddress: open.address,
      localPort: open.local,
      remotePort: open.remote,
      close: () => client.close(force: true),
    );
  } on Object catch (e) {
    failed?.call(failureKind(e));
    client.close(force: true);
    return null;
  }
}

// The answer's JSON: a site that closes the connection early on its answer
// leaves a whole answer all the same.
Future<Map<String, dynamic>> _jsonOf(
  HttpClientResponse response,
  Duration timeout,
) async {
  final bytes = <int>[];
  try {
    await response.forEach(bytes.addAll).timeout(timeout);
  } on Object {
    if (bytes.isEmpty) rethrow;
  }
  return (json.decode(utf8.decode(bytes)) as Map).cast<String, dynamic>();
}

/// The kind of a probe's failure, nothing of where it went.
String failureKind(Object error) => switch (error) {
  TimeoutException() => 'timeout',
  TlsException() => 'tls',
  SocketException(:final osError?) => 'socket ${osError.errorCode}',
  SocketException() => 'socket',
  HttpException() => 'http',
  FormatException() || TypeError() => 'answer',
  _ => 'other',
};

/// Runs IP checks one at a time, in the order they came: a check that reads
/// the core's connections while it runs (Diagnostics, without the tunnel)
/// then sees no other check's probe.
class CheckTurns {
  Future<void> _last = Future.value();

  /// Runs [check] once every check taken before it has ended.
  Future<T> take<T>(Future<T> Function() check) {
    final previous = _last;
    final done = Completer<void>();
    _last = done.future;
    return previous.then((_) => check()).whenComplete(done.complete);
  }

  /// Runs [check] in its turn for the route [now] reads as it is taken: one
  /// whose route changed before its turn, or while it ran, answers [stale]
  /// instead, never an answer for another route.
  Future<T> takeFor<R, T>(
    R Function() now,
    Future<T> Function() check, {
    required T Function() stale,
  }) {
    final route = now();
    return take(() async {
      if (now() != route) return stale();
      final result = await check();
      return now() == route ? result : stale();
    });
  }
}

/// The core's record of [probe]'s own connection among [connections]: from
/// the tunnel's address with the same local port, to the same port; null
/// when it is not listed. Any other connection, a parallel probe's or one to
/// the same site, proves nothing.
TrackerInfo? listedProbe(List<TrackerInfo> connections, OwnProbe probe) {
  for (final c in connections) {
    final m = c.metadata;
    if (m.sourcePort == '${probe.localPort}' &&
        m.destinationPort == '${probe.remotePort}' &&
        inTunnelSubnet(m.sourceIP)) {
      return c;
    }
  }
  return null;
}

// The tunnel's addresses (VpnService): 172.19.0.1/30 and fdfe:dcba:9876::1/126.
final _tunnel4 = InternetAddress('172.19.0.0');
final _tunnel6 = InternetAddress('fdfe:dcba:9876::');

/// Whether [ip] is in the tunnel's subnet, so a connection from it came in
/// by the tunnel.
bool inTunnelSubnet(String ip) {
  final address = InternetAddress.tryParse(ip);
  if (address == null) return false;
  final (net, prefix) = address.type == InternetAddressType.IPv4
      ? (_tunnel4, 30)
      : (_tunnel6, 126);
  if (address.type != net.type) return false;
  final a = address.rawAddress;
  final b = net.rawAddress;
  for (var bit = 0; bit < prefix; bit++) {
    final mask = 0x80 >> (bit % 8);
    if ((a[bit ~/ 8] & mask) != (b[bit ~/ 8] & mask)) return false;
  }
  return true;
}

/// The app's own probe ([probe]), by the tunnel, and whether the core
/// listed its very connection ([listedProbe]), which is what proves the
/// tunnel carried it; null when the list could not be read.
/// [OwnCheck.listed] is the core's record of that connection, with where
/// the core sent it by the person's rules (null unless it was listed).
///
/// The core lists open connections only, so the list ([connections]) is
/// read while the probe runs, and again once it has answered, its
/// connection kept open until then. [log] hears what was not found, by
/// ports only.
///
/// Reading the list on a timer is the only way: the core sends no event
/// when a connection opens or closes, only a snapshot each second
/// (`subscribeConnections`), and a site may close the probe's connection
/// right after its answer. Hence a read every [every] while the probe runs,
/// and three reads 100 ms apart after it for a list that lags the answer.
Future<OwnCheck> ownCheck({
  required Future<OwnProbe?> Function(void Function(String kind) failed) probe,
  required Future<List<TrackerInfo>> Function() connections,
  required void Function(String line) log,
  Duration every = const Duration(milliseconds: 40),
}) async {
  var probing = true;
  var listed = true;
  final seenSoFar = <String, TrackerInfo>{};
  Future<void> read() async {
    for (final c in await connections()) {
      seenSoFar[c.id] = c;
    }
  }

  final watching = () async {
    while (probing && listed) {
      try {
        await read();
      } catch (e) {
        log('checkIp connections unreadable: ${errorText(e)}');
        listed = false;
      }
      await Future<void>.delayed(every);
    }
  }();
  final failures = <String>[];
  final answer = await probe(failures.add).whenComplete(() => probing = false);
  await watching;
  if (answer == null) {
    // What kind of failure, not where: diagnosable, and the person's own.
    log('checkIp own probe failed: ${failureCounts(failures)}');
    return (probe: null, seen: null, listed: null);
  }
  bool? seen;
  TrackerInfo? record;
  try {
    if (listed) {
      for (var tries = 0; ; tries++) {
        await read();
        if (listedProbe(seenSoFar.values.toList(), answer) case final c?) {
          seen = true;
          record = c;
          break;
        }
        if (tries == 2) {
          seen = false;
          log(
            'checkIp probe not listed: port ${answer.localPort}, '
            '${tunnelPortsTo(seenSoFar.values, answer.remotePort)}',
          );
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  } catch (e) {
    log('checkIp connections unreadable: ${errorText(e)}');
    seen = null;
    record = null;
  } finally {
    answer.close();
  }
  return (probe: answer, seen: seen, listed: record);
}

/// «core tunnel connections to :443 ×2 from ports 53600, 53602»: what the
/// core listed by the tunnel to [port], by ports only.
String tunnelPortsTo(Iterable<TrackerInfo> connections, int port) {
  final from = [
    for (final c in connections)
      if (c.metadata.destinationPort == '$port' &&
          inTunnelSubnet(c.metadata.sourceIP))
        c.metadata.sourcePort,
  ];
  return 'core tunnel connections to :$port ×${from.length}'
      '${from.isEmpty ? '' : ' from ports ${from.take(10).join(', ')}'}';
}

/// «timeout ×3, status 429 ×1»: the kinds of [failures], counted.
String failureCounts(List<String> failures) {
  if (failures.isEmpty) return 'none';
  final counts = <String, int>{};
  for (final f in failures) {
    counts[f] = (counts[f] ?? 0) + 1;
  }
  return [for (final e in counts.entries) '${e.key} ×${e.value}'].join(', ');
}

/// Where a connection finally left the core.
enum ChainExit { proxy, direct, block }

/// Where [connection] finally left, by the adapter type of its chain's first
/// link (the node the core used), as the core lists it in [types]: a node of
/// `type: direct` under any name is direct. The core lists one proxy per
/// name, so the type counts only for the very node the connection used, from
/// the same provider ([TrackerInfo.providerChains]); a node of the profile
/// and a provider's, or two providers', under one name are not told apart by
/// a guess. A name the core does not list is read only when it is a built-in
/// one; null when not known.
ChainExit? chainExit(TrackerInfo connection, Map<String, CoreProxy> types) {
  final chains = connection.chains;
  if (chains.isEmpty) return null;
  final node = chains.first;
  final provider = connection.providerChains.firstOrNull ?? '';
  final listed = types[node];
  if (listed != null && listed.provider != provider) return null;
  final type = listed?.type ?? (provider.isEmpty ? _builtInType(node) : null);
  return switch (type) {
    null || '' => null,
    // An empty group runs COMPATIBLE, which goes out as DIRECT does.
    'Direct' || 'Compatible' => ChainExit.direct,
    'Reject' || 'RejectDrop' => ChainExit.block,
    _ => ChainExit.proxy,
  };
}

String? _builtInType(String name) => switch (name.toUpperCase()) {
  'DIRECT' => 'Direct',
  'REJECT' => 'Reject',
  'REJECT-DROP' => 'RejectDrop',
  _ => null,
};
