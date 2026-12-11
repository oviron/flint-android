import 'dart:async';

import 'package:flint/common/constant.dart';
import 'package:flint/common/system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract mixin class TileListener {
  /// [restoring]: the service brings back a tunnel that died. [request]: the
  /// number the start that carries it out echoes to the service.
  /// [decision]: a network rule's start, numbered with its decision.
  void onStart({bool restoring = false, int? request, int? decision}) {}

  void onStop({int? request}) {}
}

class Tile {
  final MethodChannel _channel = const MethodChannel('$packageName/tile');

  Tile._() {
    _channel.setMethodCallHandler(_methodCallHandler);
  }

  static final Tile instance = Tile._();

  final ObserverList<TileListener> _listeners = ObserverList<TileListener>();

  // A start comes as {restoring, request, decision}, a stop as its request.
  Future<void> _methodCallHandler(MethodCall call) async {
    final args = call.arguments is Map
        ? (call.arguments as Map).cast<String, Object?>()
        : const <String, Object?>{};
    for (final TileListener listener in _listeners) {
      switch (call.method) {
        case 'start':
          listener.onStart(
            restoring: args['restoring'] == true,
            request: args['request'] as int?,
            decision: args['decision'] as int?,
          );
          break;
        case 'stop':
          listener.onStop(request: call.arguments as int?);
          break;
      }
    }
  }

  bool get hasListeners {
    return _listeners.isNotEmpty;
  }

  void addListener(TileListener listener) {
    _listeners.add(listener);
  }

  void removeListener(TileListener listener) {
    _listeners.remove(listener);
  }
}

final tile = system.isAndroid ? Tile.instance : null;

/// Whether a start from the service says «Запуск VPN…»: not for a tunnel that
/// runs already, nor for a restore, which Home tells of itself.
bool showsStartTip({
  required bool isStart,
  required bool coreReady,
  required bool restoring,
}) => !restoring && (!isStart || !coreReady);
