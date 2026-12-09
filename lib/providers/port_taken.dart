import 'package:flint/providers/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:flint/core/port_gate.dart';

/// The local port another program holds, which «Только порт» could not take;
/// null when there is none. Gone once the port is another.
class PortTaken extends Notifier<int?> {
  @override
  int? build() {
    ref.listen(patchClashConfigProvider.select((c) => c.mixedPort), (a, b) {
      if (a != b) state = null;
    });
    return null;
  }

  void set(int? port) => state = port;

  /// A new [port] for «Только порт» while it runs, which another program
  /// holds: the setting goes back to the port the core listens on
  /// ([listened]), so what is kept and shown is what runs, and [port] is
  /// reported.
  ///
  /// A newer pick made while [port] was being tried is left to its own try.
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

  void refuse(int port, {required int listened}) {
    if (ref.read(patchClashConfigProvider).mixedPort != port) return;
    ref
        .read(patchClashConfigProvider.notifier)
        .update((c) => c.copyWith(mixedPort: listened));
    state = port;
  }
}

final portTakenProvider = NotifierProvider<PortTaken, int?>(PortTaken.new);
