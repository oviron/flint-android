import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:flint/common/common.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/method_names.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What a tunnel that is not up yet waits for, as the service reports it.
enum TunnelPhase {
  none,

  /// Android's VPN consent dialog is open.
  consent,

  /// The tunnel died and the service brings it back.
  restoring;

  static TunnelPhase parse(Object? name) =>
      values.where((p) => p.name == name).firstOrNull ?? none;
}

abstract mixin class ServiceListener {
  void onServiceEvent(CoreEvent event) {}

  void onServiceCrash(String message) {}

  /// The service's run state changed under us — a tile toggle, a revoke, a
  /// crash. Null means stopped.
  void onRunStateChanged(DateTime? startTime) {}

  void onTunnelPhaseChanged(TunnelPhase phase) {}

  /// The tunnel did not start, and [error] says why.
  void onStartFailed(String error) {}
}

class Service {
  static Service? _instance;
  late MethodChannel methodChannel;
  ReceivePort? receiver;

  final ObserverList<ServiceListener> _listeners =
      ObserverList<ServiceListener>();

  // While a library hot-swap kills + rebinds :remote, its disconnect arrives as a
  // crash; suppress it so the swap reads as intentional, not a failure.
  bool swapInProgress = false;

  factory Service() {
    _instance ??= Service._internal();
    return _instance!;
  }

  Service._internal() {
    methodChannel = const MethodChannel('$packageName/service');
    methodChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case ServiceMethod.event:
          final data = call.arguments as String? ?? '';
          final result = ActionResult.fromJson(json.decode(data));
          for (final listener in _listeners) {
            listener.onServiceEvent(CoreEvent.fromJson(result.data));
          }
          break;
        case ServiceMethod.crash:
          final message = call.arguments as String? ?? '';
          if (!swapInProgress) {
            for (final listener in _listeners) {
              listener.onServiceCrash(message);
            }
          }
          break;
        case ServiceMethod.runState:
          final args = call.arguments is Map
              ? (call.arguments as Map).cast<String, Object?>()
              : const <String, Object?>{};
          final ms = args['runTime'] as int? ?? 0;
          final request = args['request'] as int?;
          final byStart = args['start'] == true;
          if (!_heard(up: ms != 0, request: request, byStart: byStart)) break;
          final startTime = ms == 0
              ? null
              : DateTime.fromMillisecondsSinceEpoch(ms);
          for (final listener in _listeners) {
            listener.onRunStateChanged(startTime);
          }
          break;
        case ServiceMethod.tunnelPhase:
          final phase = TunnelPhase.parse(call.arguments);
          for (final listener in _listeners) {
            listener.onTunnelPhaseChanged(phase);
          }
          break;
        case ServiceMethod.startFailed:
          final error = call.arguments as String? ?? '';
          for (final listener in _listeners) {
            listener.onStartFailed(error);
          }
          break;
        default:
          throw MissingPluginException();
      }
    });
  }

  Future<ActionResult?> invokeAction(Action action) async {
    final data = await methodChannel.invokeMethod<String>(
      ServiceMethod.invokeAction,
      json.encode(action),
    );
    if (data == null) {
      return null;
    }
    final dataJson = await data.commonToJSON<dynamic>();
    return ActionResult.fromJson(dataJson);
  }

  // The app's own starts and stops are numbered below zero, apart from the
  // requests the service hands over: one it never handed over is the
  // person's.
  int _own = 0;

  // The start asked for last, until the service answers it.
  int? _starting;

  int ownRequest() => --_own;

  /// The start numbered [request] is asked for, from the moment it is
  /// marked; null when it will not be sent after all.
  void awaitStart(int? request) => _starting = request;

  // While a start is awaited, a down that settles an earlier call (the stop
  // before it, say) is late: it would clear the start asked for since. A
  // down no call brought about (the core died) is always heard. Only a start
  // ([byStart]) answers the start: a rebuild's stop shares its number.
  bool _heard({
    required bool up,
    required int? request,
    required bool byStart,
  }) {
    final awaited = _starting;
    if (awaited == null || request == null) return true;
    if (byStart && request == awaited) {
      _starting = null;
      return true;
    }
    if (up) return true;
    commonPrint.log('late down of request $request, awaiting $awaited');
    return false;
  }

  /// Starts the service for the call numbered [request] ([ownRequest], or a
  /// request the service handed over). [rebuild]: replace a running VPN in place.
  Future<bool> start(int request, {bool rebuild = false}) async {
    return await methodChannel.invokeMethod<bool>(
          ServiceMethod.start,
          rebuild ? {'request': request, 'rebuild': true} : request,
        ) ??
        false;
  }

  /// [rebuild]: the app's start follows this stop.
  Future<bool> stop(int request, {bool rebuild = false}) async {
    _starting = null;
    return await methodChannel.invokeMethod<bool>(ServiceMethod.stop, {
          'request': request,
          'rebuild': rebuild,
        }) ??
        false;
  }

  Future<String> init() async {
    return await methodChannel.invokeMethod<String>(ServiceMethod.init) ?? '';
  }

  Future<String> syncState(SharedState state) async {
    return await methodChannel.invokeMethod<String>(
          ServiceMethod.syncState,
          json.encode(state),
        ) ??
        '';
  }

  Future<bool> shutdown() async {
    return await methodChannel.invokeMethod<bool>(ServiceMethod.shutdown) ??
        true;
  }

  Future<DateTime?> getRunTime() async {
    final ms =
        await methodChannel.invokeMethod<int>(ServiceMethod.getRunTime) ?? 0;
    if (ms == 0) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  // Kills the :remote process so the next start reloads the core .so from the
  // active library dir. Caller must stop the VPN first and set swapInProgress.
  Future<bool> requestStop() async {
    return await methodChannel.invokeMethod<bool>(ServiceMethod.requestStop) ??
        false;
  }

  bool get hasListeners {
    return _listeners.isNotEmpty;
  }

  void addListener(ServiceListener listener) {
    _listeners.add(listener);
  }

  void removeListener(ServiceListener listener) {
    _listeners.remove(listener);
  }
}

Service? get service => system.isAndroid ? Service() : null;
