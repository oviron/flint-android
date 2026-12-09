import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

typedef ProxyLogin = ({String user, String password});

/// The core's local port and the login it takes there.
typedef LocalPort = ({int port, ProxyLogin? login});

/// The local port as the core last confirmed it: set once the core took a
/// config, so a port typed in a moment ago, which may belong to another
/// program, never gets the login. Null while there is none to use.
class ConfirmedLocalPort {
  static LocalPort? value;

  /// The core took [config]: its `mixed-port` and the first login of its
  /// `authentication` the app can send.
  static void accepted(Map<String, dynamic> config) {
    final port = (config['mixed-port'] as num?)?.toInt() ?? 0;
    final auth = config['authentication'];
    value = port <= 0
        ? null
        : (
            port: port,
            login: auth is Iterable
                ? auth
                      .whereType<String>()
                      .map(parseProxyLogin)
                      .nonNulls
                      .firstOrNull
                : null,
          );
  }

  /// The core moved its listener to [port]: the login stays.
  static void moved(int port) {
    final now = value;
    value = port <= 0 ? null : (port: port, login: now?.login);
  }
}

/// The core's port did not open a tunnel: [status] is its own answer, as
/// 502 when it could not reach the site, not one the site gave.
class LocalPortRefused extends HttpException {
  final int? status;

  LocalPortRefused(this.status)
    : super('The local port refused the tunnel ($status)');

  /// The site could not be reached from the core.
  bool get unreachable => const {502, 503, 504}.contains(status);
}

/// `user:password` as the core's `authentication` lists it; null for one
/// that is not.
ProxyLogin? parseProxyLogin(String entry) {
  final colon = entry.indexOf(':');
  if (colon <= 0 || colon == entry.length - 1) return null;
  return (
    user: entry.substring(0, colon),
    password: entry.substring(colon + 1),
  );
}

/// Makes [client] reach every site through the core's local port when
/// [port] gives one, else directly. The login goes to the port alone, with
/// the CONNECT of a tunnel the request then goes through: HttpClient's own
/// proxy support repeats `Proxy-Authorization` in the request inside an
/// HTTPS tunnel, to the site itself, and on a redirect to another one.
/// [context] is for TLS to a site, as `HttpClient(context:)` has it.
void connectThroughLocalPort(
  HttpClient client,
  LocalPort? Function(Uri url) port, {
  SecurityContext? context,
}) {
  client.findProxy = (_) => 'DIRECT';
  client.connectionFactory = (url, _, _) async {
    final secure = url.isScheme('https');
    final through = port(url);
    if (through == null) {
      return secure
          ? SecureSocket.startConnect(url.host, url.port, context: context)
          : Socket.startConnect(url.host, url.port);
    }
    final task = await Socket.startConnect(
      InternetAddress.loopbackIPv4,
      through.port,
    );
    return ConnectionTask.fromSocket(
      task.socket.then((socket) => _tunnel(socket, url, through, context)),
      task.cancel,
    );
  };
}

// Asks the port for a tunnel to [url]'s host, then gives the tunnel to
// HttpClient: in TLS to the site for https.
Future<Socket> _tunnel(
  Socket socket,
  Uri url,
  LocalPort port,
  SecurityContext? context,
) async {
  final host = url.host.contains(':') ? '[${url.host}]' : url.host;
  final target = '$host:${url.port}';
  final login = port.login;
  socket.write(
    'CONNECT $target HTTP/1.1\r\nHost: $target\r\n'
    '${login == null ? '' : 'Proxy-Authorization: Basic '
              '${base64Encode(utf8.encode('${login.user}:${login.password}'))}\r\n'}'
    '\r\n',
  );
  final head = BytesBuilder(copy: false);
  final rest = StreamController<Uint8List>();
  final replied = Completer<Uint8List>();
  late final StreamSubscription<Uint8List> reading;
  reading = socket.listen(
    (bytes) {
      if (replied.isCompleted) return rest.add(bytes);
      head.add(bytes);
      final all = head.toBytes();
      final end = _headEnd(all);
      if (end == -1) {
        if (all.length > 16 * 1024) {
          replied.completeError(const HttpException('Bad tunnel reply'));
        }
        return;
      }
      replied.complete(Uint8List.sublistView(all, 0, end));
      if (end < all.length) rest.add(Uint8List.sublistView(all, end));
    },
    onError: (Object e, StackTrace s) =>
        replied.isCompleted ? rest.addError(e, s) : replied.completeError(e, s),
    onDone: () {
      if (!replied.isCompleted) {
        replied.completeError(const HttpException('Tunnel closed'));
      }
      rest.close();
    },
  );
  try {
    final reply = latin1.decode(await replied.future);
    final status = int.tryParse(reply.split(' ').elementAtOrNull(1) ?? '');
    if (status != HttpStatus.ok) throw LocalPortRefused(status);
  } catch (_) {
    socket.destroy();
    rethrow;
  }
  if (url.isScheme('https')) {
    // TLS takes the socket over; the site answers nothing before it.
    reading.pause();
    return SecureSocket.secure(socket, host: url.host, context: context);
  }
  rest
    ..onPause = reading.pause
    ..onResume = reading.resume
    ..onCancel = reading.cancel;
  return _TunnelSocket(socket, rest.stream);
}

// The index after the blank line ending a reply's head; -1 before it.
int _headEnd(Uint8List bytes) {
  for (var i = 3; i < bytes.length; i++) {
    if (bytes[i - 3] == 13 &&
        bytes[i - 2] == 10 &&
        bytes[i - 1] == 13 &&
        bytes[i] == 10) {
      return i + 1;
    }
  }
  return -1;
}

// [socket] read from [data]: what came after the tunnel's reply.
class _TunnelSocket extends StreamView<Uint8List> implements Socket {
  final Socket _socket;

  _TunnelSocket(this._socket, super.data);

  @override
  Encoding get encoding => _socket.encoding;

  @override
  set encoding(Encoding value) => _socket.encoding = value;

  @override
  void add(List<int> data) => _socket.add(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      _socket.addError(error, stackTrace);

  @override
  Future<void> addStream(Stream<List<int>> stream) => _socket.addStream(stream);

  @override
  Future<void> close() => _socket.close();

  @override
  Future<void> get done => _socket.done;

  @override
  Future<void> flush() => _socket.flush();

  @override
  void write(Object? object) => _socket.write(object);

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) =>
      _socket.writeAll(objects, separator);

  @override
  void writeCharCode(int charCode) => _socket.writeCharCode(charCode);

  @override
  void writeln([Object? object = '']) => _socket.writeln(object);

  @override
  void destroy() => _socket.destroy();

  @override
  bool setOption(SocketOption option, bool enabled) =>
      _socket.setOption(option, enabled);

  @override
  Uint8List getRawOption(RawSocketOption option) =>
      _socket.getRawOption(option);

  @override
  void setRawOption(RawSocketOption option) => _socket.setRawOption(option);

  @override
  InternetAddress get address => _socket.address;

  @override
  InternetAddress get remoteAddress => _socket.remoteAddress;

  @override
  int get port => _socket.port;

  @override
  int get remotePort => _socket.remotePort;
}
