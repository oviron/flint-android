import 'package:flint/common/active_polling.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the traffic is read from.
abstract class TrafficSource {
  /// The speed now.
  Future<Traffic> traffic();

  /// The totals of this run.
  Future<Traffic> total();
}

class _CoreTraffic implements TrafficSource {
  const _CoreTraffic();

  @override
  Future<Traffic> traffic() => coreController.getTraffic();

  @override
  Future<Traffic> total() => coreController.getTotalTraffic();
}

/// Reads the traffic Home's graph and totals show: every second while
/// something runs and the app is in front, at once when either begins.
class TrafficManager extends ConsumerStatefulWidget {
  final Widget child;

  /// The core's counters outside tests.
  final TrafficSource source;

  const TrafficManager({
    super.key,
    required this.child,
    this.source = const _CoreTraffic(),
  });

  @override
  ConsumerState<TrafficManager> createState() => _TrafficManagerState();
}

class _TrafficManagerState extends ConsumerState<TrafficManager>
    with WidgetsBindingObserver, ActivePollingMixin<TrafficManager> {
  @override
  void initState() {
    super.initState();
    // A new run is read at once, not after a read of the last one still out.
    // The service confirming a start the app showed is the same run.
    ref.listenManual(runStateProvider.select(_runOf), (prev, next) {
      if (prev != next) pollingChanged(restart: next != null);
    });
  }

  static int? _runOf(RunState s) => s.runningSince == null ? null : s.run;

  @override
  Duration get pollInterval => const Duration(seconds: 1);

  @override
  String get pollName => 'Traffic';

  @override
  bool get shouldPoll => ref.read(isStartProvider);

  int? get _run => _runOf(ref.read(runStateProvider));

  @override
  Future<void> poll() async {
    // An answer belongs to the run it was asked in: after a stop or a
    // reconnect it would draw the last run's speed over the next one.
    final run = _run;
    bool current() => mounted && _run == run;
    final traffic = await widget.source.traffic();
    if (!current()) return;
    ref.read(trafficsProvider.notifier).addTraffic(traffic);
    final total = await widget.source.total();
    if (!current()) return;
    ref.read(totalTrafficProvider.notifier).value = total;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
