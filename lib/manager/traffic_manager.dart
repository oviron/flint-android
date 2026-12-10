import 'package:flint/common/active_polling.dart';
import 'package:flint/controller.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> _updateTraffic() => appController.updateTraffic();

/// Reads the traffic Home's graph and totals show: every second while
/// something runs and the app is in front, at once when either begins.
class TrafficManager extends ConsumerStatefulWidget {
  final Widget child;

  /// What reads it; the core's counters outside tests.
  final Future<void> Function() update;

  const TrafficManager({
    super.key,
    required this.child,
    this.update = _updateTraffic,
  });

  @override
  ConsumerState<TrafficManager> createState() => _TrafficManagerState();
}

class _TrafficManagerState extends ConsumerState<TrafficManager>
    with WidgetsBindingObserver, ActivePollingMixin<TrafficManager> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(isStartProvider, (prev, next) {
      if (prev != next) pollingChanged();
    });
  }

  @override
  Duration get pollInterval => const Duration(seconds: 1);

  @override
  String get pollName => 'Traffic';

  @override
  bool get shouldPoll => ref.read(isStartProvider);

  @override
  Future<void> poll() => widget.update();

  @override
  Widget build(BuildContext context) => widget.child;
}
