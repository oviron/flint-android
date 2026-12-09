import 'package:flint/core/port_gate.dart';
import 'package:flint/providers/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:flint/core/port_gate.dart';

/// The local port another program holds, which «Только порт» could not take;
/// null when there is none. Gone once the port or the LAN is another, a
/// start or a change on it went through, or it is found free again.
class PortTaken extends Notifier<int?> {
  @override
  int? build() {
    // Another port, or the LAN turned, is another try.
    ref.listen(
      patchClashConfigProvider.select((c) => (c.mixedPort, c.allowLan)),
      (a, b) {
        if (a != b) state = null;
      },
    );
    return null;
  }

  void set(int? port) => state = port;

  /// A port or LAN change the core took while «Только порт» ran, after which
  /// it answered on no port ([port]): the settings go back to the port and
  /// LAN that worked ([listened], [lan]), which the update that follows
  /// hands the core and the file a start without the app loads, and [port]
  /// is reported.
  void lose(int port, {required int listened, required bool lan}) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((c) => c.copyWith(mixedPort: listened, allowLan: lan));
    state = port;
  }

  /// A new [port] for «Только порт» while it runs, which another program
  /// holds: the setting goes back to the port the core listens on
  /// ([listened]), so what is kept and shown is what runs, and [port] is
  /// reported.
  ///
  /// A newer pick made while [port] was being tried is left to its own try.
  void refuse(int port, {required int listened}) {
    if (ref.read(patchClashConfigProvider).mixedPort != port) return;
    ref
        .read(patchClashConfigProvider.notifier)
        .update((c) => c.copyWith(mixedPort: listened));
    state = port;
  }

  /// [port] works now (a start or a change on it went through): its report
  /// goes; another port's stays.
  void worked(int port) {
    if (state == port) state = null;
  }

  /// Tries the reported port again: ours by now, or free everywhere the
  /// core binds it ([portFreeEverywhere], UDP and IPv6 too), the report goes.
  /// Home asks while it shows it. It only ever takes a report away.
  Future<void> recheck({bool lan = false, String bindAddress = '*'}) async {
    final port = state;
    if (port == null) return;
    final gone =
        (await ownedCorePorts()).contains(port) ||
        await portFreeEverywhere(port, lan: lan, bindAddress: bindAddress);
    if (gone && state == port) state = null;
  }
}

final portTakenProvider = NotifierProvider<PortTaken, int?>(PortTaken.new);
