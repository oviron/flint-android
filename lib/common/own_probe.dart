import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flint/models/models.dart';

/// An answer of the app's own probe, and the connection it came by: the
/// local address and port the phone gave it and the port it went to, which
/// the core lists for a connection that came in by the tunnel.
typedef OwnProbe = ({
  IpInfo info,
  String localAddress,
  int localPort,
  int remotePort,
  HttpClient client,
});

/// Asks [sources] (a URL and how to read its JSON) for the exit IP, each on
/// a connection of its own, and returns the first answer with its connection,
/// left open for the core to list until the caller closes [OwnProbe.client];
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
          answer?.client.close(force: true);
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
  Socket? socket;
  // Opened here, so the probe knows its connection; by the phone's route.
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
        task.socket.then((s) => socket = s),
        task.cancel,
      );
    };
  try {
    final request = await client.getUrl(Uri.parse(url)).timeout(timeout);
    request
      ..followRedirects = false
      ..headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close().timeout(timeout);
    final body = await utf8.decodeStream(response).timeout(timeout);
    final open = socket;
    if (response.statusCode != HttpStatus.ok || open == null) {
      failed?.call('status ${response.statusCode}');
      client.close(force: true);
      return null;
    }
    final info = read((json.decode(body) as Map).cast<String, dynamic>());
    return (
      info: info,
      localAddress: open.address.address,
      localPort: open.port,
      remotePort: open.remotePort,
      client: client,
    );
  } on Object catch (e) {
    failed?.call(failureKind(e));
    client.close(force: true);
    return null;
  }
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

/// Whether the core lists [probe]'s own connection among [connections]: the
/// same local address and port it came from, to the same port. Any other
/// connection, a parallel probe's or one to the same site, proves nothing.
bool coreListsProbe(List<TrackerInfo> connections, OwnProbe probe) {
  final from = InternetAddress.tryParse(probe.localAddress);
  if (from == null) return false;
  return connections.any((c) {
    final m = c.metadata;
    final source = InternetAddress.tryParse(m.sourceIP);
    return source != null &&
        source.rawAddress.length == from.rawAddress.length &&
        _same(source.rawAddress, from.rawAddress) &&
        m.sourcePort == '${probe.localPort}' &&
        m.destinationPort == '${probe.remotePort}';
  });
}

bool _same(List<int> a, List<int> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
