import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter/foundation.dart';

abstract mixin class CoreEventListener {
  void onLog(Log log) {}

  void onCrash(String message) {}

  void onConnections(List<TrackerInfo> trackers) {}

  void onGroupDelay(List<Delay> delays) {}
}

class CoreEventManager {
  final _controller = StreamController<CoreEvent>();
  late final StreamSubscription<CoreEvent> _subscription;

  CoreEventManager._() {
    _subscription = _controller.stream.listen((event) {
      for (final CoreEventListener listener in _listeners) {
        switch (event.type) {
          case CoreEventType.log:
            listener.onLog(Log.fromJson(event.data));
            break;
          case CoreEventType.crash:
            listener.onCrash(event.data);
            break;
          case CoreEventType.connections:
            final raw = event.data as Map<String, dynamic>;
            final connections = raw['connections'];
            if (connections is! List) break;
            listener.onConnections(
              connections
                  .whereType<Map<String, dynamic>>()
                  .map(TrackerInfo.fromJson)
                  .toList(),
            );
            break;
          case CoreEventType.groupDelay:
            final raw = event.data;
            if (raw is! List) break;
            listener.onGroupDelay(
              raw
                  .whereType<Map<String, dynamic>>()
                  .map((e) => Delay.fromJson(e))
                  .toList(),
            );
            break;
        }
      }
    });
  }

  static final CoreEventManager instance = CoreEventManager._();

  final ObserverList<CoreEventListener> _listeners =
      ObserverList<CoreEventListener>();

  bool get hasListeners {
    return _listeners.isNotEmpty;
  }

  void sendEvent(CoreEvent event) {
    _controller.add(event);
  }

  void addListener(CoreEventListener listener) {
    _listeners.add(listener);
  }

  void removeListener(CoreEventListener listener) {
    _listeners.remove(listener);
  }

  Future<void> dispose() async {
    await _subscription.cancel();
    _listeners.clear();
    await _controller.close();
  }
}

final coreEventManager = CoreEventManager.instance;

/// Whether a core error line is one of the delay probes url-test and
/// fallback groups run, which fail by the dozen while the network changes:
/// kept in the Logs, not shown as an error. The core gives a log line its
/// level and text only, no kind, so the text is all there is to go by.
bool isProbeNoise(String payload) =>
    payload.contains('generate_204') ||
    payload.contains('failed to get the second response');
