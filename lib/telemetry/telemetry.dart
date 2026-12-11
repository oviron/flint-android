import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/telemetry/scrub.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Where this build reports to, as the native side decides it: nothing for a
/// package that is not ours.
class TelemetryRelease {
  final bool enabled;
  final String release;
  final String environment;
  final String dist;
  final String dsn;

  const TelemetryRelease({
    required this.enabled,
    this.release = '',
    this.environment = '',
    this.dist = '',
    this.dsn = '',
  });

  static const disabled = TelemetryRelease(enabled: false);
}

/// A crash kept on the phone because reports were off when it happened.
class PendingCrash {
  final String id;
  final String process;
  final String kind;
  final DateTime time;
  final String summary;

  const PendingCrash({
    required this.id,
    required this.process,
    required this.kind,
    required this.time,
    required this.summary,
  });

  factory PendingCrash.fromMap(Map<Object?, Object?> map) => PendingCrash(
    id: map['id'] as String? ?? '',
    process: map['process'] as String? ?? '',
    kind: map['kind'] as String? ?? '',
    time: DateTime.fromMillisecondsSinceEpoch(
      (map['time'] as num?)?.toInt() ?? 0,
    ),
    summary: map['summary'] as String? ?? '',
  );
}

/// The answer about reports, each null where the person was not asked.
typedef TelemetryConsent = ({bool? crashes, bool? stats});

/// What waits on the phone to be sent.
class TelemetryQueue {
  final int crashCached;
  final int statsQueued;

  const TelemetryQueue({this.crashCached = 0, this.statsQueued = 0});

  int get total => crashCached + statsQueued;
}

/// Crash reports and usage statistics, both opt-in. The native side
/// (TelemetryPlugin.kt) holds the queues and sends; this side asks, reports
/// Dart errors through Sentry and names the events. What is sent is listed
/// in PRIVACY.md.
class Telemetry {
  Telemetry._({bool Function()? onAndroid})
    : _onAndroid = onAndroid ?? (() => system.isAndroid);

  /// One that talks to the channel on any platform, for tests.
  @visibleForTesting
  Telemetry.forTest() : _onAndroid = (() => true);

  static final Telemetry instance = Telemetry._();

  final bool Function() _onAndroid;

  final MethodChannel _channel = const MethodChannel('$packageName/telemetry');

  TelemetryRelease _release = TelemetryRelease.disabled;
  bool _crashes = false;
  bool _stats = false;
  bool _sentryStarted = false;

  Future<TelemetryRelease>? _loading;

  /// Whether this build reports at all: false for a package that is not
  /// ours, and off Android.
  bool get enabled => _release.enabled;

  Future<bool> available() async {
    _release = await (_loading ??= _releaseInfo());
    return enabled;
  }

  Future<TelemetryRelease> _releaseInfo() async {
    if (!_onAndroid()) return TelemetryRelease.disabled;
    try {
      final map = await _channel.invokeMapMethod<String, Object?>(
        'releaseInfo',
      );
      if (map == null || map['enabled'] != true) {
        return TelemetryRelease.disabled;
      }
      return TelemetryRelease(
        enabled: true,
        release: map['release'] as String? ?? '',
        environment: map['environment'] as String? ?? '',
        dist: map['dist'] as String? ?? '',
        dsn: map['dsn'] as String? ?? '',
      );
    } on PlatformException {
      return TelemetryRelease.disabled;
    } on MissingPluginException {
      return TelemetryRelease.disabled;
    }
  }

  /// Applies the person's answer, null where they have not been asked.
  /// The native side keeps it in the file every process reads at its start,
  /// before Dart runs: that file is the one that counts. Returns the answer
  /// it holds after the call, which is not the one asked for when it could
  /// not be written; this side follows it either way. Called on every change
  /// of the answer; [settled] completes with the last call.
  Future<TelemetryConsent> apply({
    required bool? crashes,
    required bool? stats,
  }) => settled = _apply(crashes: crashes, stats: stats);

  /// The last [apply], for a caller that changed the answer and waits for
  /// the native side to have taken it.
  Future<TelemetryConsent> settled = Future.value((crashes: null, stats: null));

  /// At launch: follows what the native file holds, without writing it.
  /// Every process read that file at its start; settings a process that
  /// died before saving them may be older, and must not undo it. Null in a
  /// build without telemetry, whose settings stay as they are.
  Future<TelemetryConsent?> adopt() async {
    if (!await available()) return null;
    final held = await _heldConsent();
    await _follow(held);
    return held;
  }

  Future<TelemetryConsent> _apply({
    required bool? crashes,
    required bool? stats,
  }) async {
    final asked = (crashes: crashes, stats: stats);
    if (!await available()) return asked;
    TelemetryConsent? written;
    try {
      written = _consentOf(
        await _channel.invokeMapMethod<String, Object?>('applyConsent', {
          'crashes': crashes,
          'stats': stats,
        }),
      );
    } on PlatformException catch (e) {
      commonPrint.log(
        'telemetry consent not written: ${e.code}',
        logLevel: LogLevel.warning,
      );
    } on MissingPluginException {
      // Read back below.
    }
    final held = written == asked ? asked : await _heldConsent();
    await _follow(held);
    return held;
  }

  Future<void> _follow(TelemetryConsent held) async {
    _crashes = held.crashes == true;
    _stats = held.stats == true;
    if (_crashes && !_sentryStarted) {
      await _startSentry();
    } else if (!_crashes && _sentryStarted) {
      _sentryStarted = false;
      await Sentry.close();
    }
  }

  /// Takes back any answer, as if never asked, and drops what waits on the
  /// phone: for a reset of the app's data, whose settings no longer hold
  /// one. Throws when the native file could not be cleared.
  Future<void> revoke() async {
    if (!await available()) return;
    final held = await apply(crashes: null, stats: null);
    if (held.crashes != null || held.stats != null) {
      throw StateError('telemetry consent not cleared');
    }
    await _invoke<void>('discardPendingCrashes');
  }

  // What the native file holds; nothing on when it cannot be read.
  Future<TelemetryConsent> _heldConsent() async =>
      _consentOf(await _invoke<Map<Object?, Object?>>('consent')) ??
      (crashes: null, stats: null);

  static TelemetryConsent? _consentOf(Map<Object?, Object?>? map) {
    if (map == null) return null;
    return (crashes: map['crashes'] as bool?, stats: map['stats'] as bool?);
  }

  Future<void> _startSentry() async {
    final release = _release;
    if (release.dsn.isEmpty) return;
    _sentryStarted = true;
    await SentryFlutter.init((o) {
      o.dsn = release.dsn;
      // Kotlin starts the native SDK in each process, before the engine;
      // starting it again from here would undo that set-up.
      o.autoInitializeNativeSdk = false;
      o.release = release.release;
      o.environment = release.environment;
      o.dist = release.dist;
      o.sendDefaultPii = false;
      o.reportPackages = false;
      o.attachScreenshot = false;
      o.attachViewHierarchy = false;
      o.enableAutoSessionTracking = false;
      o.enableUserInteractionBreadcrumbs = false;
      o.enableAutoNativeBreadcrumbs = false;
      o.enableAutoPerformanceTracing = false;
      o.enableFramesTracking = false;
      o.maxBreadcrumbs = 30;
      o.beforeSend = _beforeSend;
      o.beforeBreadcrumb = _beforeBreadcrumb;
    });
  }

  // Native processors and beforeSend do not see Dart events: they reach the
  // native transport ready-made, so the same cleaning is done here.
  FutureOr<SentryEvent?> _beforeSend(SentryEvent event, Hint hint) =>
      _crashes ? cleanEvent(event) : null;

  Breadcrumb? _beforeBreadcrumb(Breadcrumb? crumb, Hint hint) =>
      cleanBreadcrumb(crumb);

  /// Queues a statistics event; nothing happens without consent. Values are
  /// short labels, never addresses or names: see PRIVACY.md.
  void track(String name, [Map<String, Object?> props = const {}]) {
    if (!enabled || !_stats) return;
    unawaited(
      _invoke<void>(
        'track',
        args: {
          'name': name,
          'props': {
            for (final e in props.entries)
              if (e.value != null) e.key: e.value,
          },
        },
      ),
    );
  }

  Future<List<PendingCrash>> pendingCrashes() async {
    if (!enabled) return const [];
    final list = await _invoke<List<Object?>>('pendingCrashes') ?? const [];
    return [
      for (final item in list)
        if (item is Map) PendingCrash.fromMap(item),
    ];
  }

  /// Sends the crashes kept on the phone that the person was shown, now,
  /// whatever the consent; the number sent.
  Future<int> sendPendingCrashes(List<String> ids) async =>
      await _invoke<int>(
        'sendPendingCrashes',
        args: {'ids': ids},
        rethrow_: true,
      ) ??
      0;

  Future<void> discardPendingCrashes() =>
      _invoke<void>('discardPendingCrashes');

  /// Sends what the person wrote, with the log if they chose to; the id of
  /// the report. Throws when it could not be sent.
  Future<String> sendReport(String message, {String? log}) async =>
      await _invoke<String>(
        'sendReport',
        args: {
          'message': scrubText(message),
          'log': log == null ? null : scrubText(log),
        },
        rethrow_: true,
      ) ??
      '';

  Future<TelemetryQueue> queueState() async {
    if (!enabled) return const TelemetryQueue();
    final map = await _invoke<Map<Object?, Object?>>('queueState');
    return TelemetryQueue(
      crashCached: (map?['crashCached'] as num?)?.toInt() ?? 0,
      statsQueued: (map?['statsQueued'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> clearQueues() => _invoke<void>('clearQueues');

  Future<T?> _invoke<T>(
    String method, {
    Object? args,
    bool rethrow_ = false,
  }) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException catch (e) {
      commonPrint.log(
        'telemetry $method: ${e.code}',
        logLevel: LogLevel.warning,
      );
      if (rethrow_) rethrow;
      return null;
    } on MissingPluginException {
      if (rethrow_) rethrow;
      return null;
    }
  }
}

/// The one [Telemetry] of the process. It stays a single global instance
/// behind the provider: Sentry is set up once per process, and its fields
/// mirror the consent the native side holds for the whole process, so a
/// second instance would disagree with the first. Code with a Ref reads it
/// through [telemetryProvider], so tests can put a fake in its place.
final telemetry = Telemetry.instance;

// Contexts a report keeps; the rest (GPU, the native SDK's extras) is dropped.
const _keptContexts = {'app', 'device', 'os', 'runtime', 'runtimes', 'culture'};

/// [event] without anything that identifies the person or their phone, and
/// with its texts cleaned (see PRIVACY.md). Stack frames stay as they are.
@visibleForTesting
SentryEvent cleanEvent(SentryEvent event) {
  event.user = null;
  event.serverName = null;
  final contexts = event.contexts;
  for (final key in contexts.keys.toList()) {
    if (!_keptContexts.contains(key)) contexts.remove(key);
  }
  // Rebuilt from what may go: the native SDK puts its install id in
  // `device.id`, which the Dart SDK keeps among unknown fields.
  final device = contexts.device;
  if (device != null) {
    contexts.device = SentryDevice(
      manufacturer: device.manufacturer,
      brand: device.brand,
      model: device.model,
      family: device.family,
      arch: device.arch,
      simulator: device.simulator,
    );
  }
  final app = contexts.app;
  if (app != null) {
    contexts.app = SentryApp(
      name: app.name,
      version: app.version,
      identifier: app.identifier,
      build: app.build,
      buildType: app.buildType,
    );
  }
  final message = event.message;
  if (message != null) {
    message.formatted = scrubText(message.formatted);
    message.template = null;
    message.params = null;
  }
  for (final e in event.exceptions ?? const <SentryException>[]) {
    final value = e.value;
    if (value != null) e.value = scrubText(value);
  }
  event.breadcrumbs = [
    for (final b in event.breadcrumbs ?? const <Breadcrumb>[])
      ?cleanBreadcrumb(b),
  ];
  return event;
}

/// A breadcrumb that may go, cleaned; null for one that may not.
@visibleForTesting
Breadcrumb? cleanBreadcrumb(Breadcrumb? crumb) {
  if (crumb == null) return null;
  // HTTP and navigation crumbs carry addresses and profile names.
  if (crumb.type == 'http' || crumb.category == 'navigation') return null;
  final message = crumb.message;
  if (message != null) crumb.message = scrubText(message);
  crumb.data = null;
  return crumb;
}
