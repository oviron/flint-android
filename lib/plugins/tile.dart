import 'dart:async';

import 'package:flint/common/constant.dart';
import 'package:flint/common/system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract mixin class TileListener {
  /// [restoring]: the service brings back a tunnel that died.
  void onStart({bool restoring = false}) {}

  void onStop() {}

  void onDetached() {}
}

class Tile {
  final MethodChannel _channel = const MethodChannel('$packageName/tile');

  Tile._() {
    _channel.setMethodCallHandler(_methodCallHandler);
  }

  static final Tile instance = Tile._();

  final ObserverList<TileListener> _listeners = ObserverList<TileListener>();

  Future<void> _methodCallHandler(MethodCall call) async {
    for (final TileListener listener in _listeners) {
      switch (call.method) {
        case 'start':
          listener.onStart(restoring: call.arguments == true);
          break;
        case 'stop':
          listener.onStop();
          break;
        case 'detached':
          listener.onDetached();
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
