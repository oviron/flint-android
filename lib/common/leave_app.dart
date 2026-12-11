import 'dart:async';
import 'dart:ui' show FlutterView;

import 'package:flutter/widgets.dart';
import 'package:permission_handler/permission_handler.dart';

/// Runs [open], which brings a system dialog or another app's screen over
/// Flint, with the keyboard closed first.
///
/// A keyboard still opening when Flint's window loses focus leaves Flutter
/// with its height after Flint comes back, though none is shown: pages then
/// lay out around a keyboard that is not there (Home drops its cards, the
/// bottom bar slides under the gesture bar). A dialog that has just closed
/// gives the focus back to the field under it, which opens the keyboard
/// again, so the field is let go after that frame, and [open] waits until
/// the keyboard is down, or for [wait] at most. A keyboard just asked for may
/// not have a height yet: after a field let go, [open] waits a couple of
/// frames even with none.
Future<T> overFlint<T>(
  Future<T> Function() open, {
  Duration wait = const Duration(milliseconds: 600),
}) async {
  final binding = WidgetsBinding.instance;
  // The frame a closing dialog has asked for gives the focus back; none
  // comes while Flint is in the background.
  if (binding.hasScheduledFrame && binding.framesEnabled) {
    await binding.endOfFrame;
  }
  final focused = FocusManager.instance.primaryFocus;
  focused?.unfocus();
  // The focus change, and with it the keyboard's hide, goes out after the
  // microtasks of this turn: before [open], not after it.
  await Future<void>.delayed(Duration.zero);
  // A scope holds the focus when no field does. Nothing tells that a
  // keyboard a field just asked for is on its way, so after one let go a
  // couple of frames are the only wait for it to show a height.
  var left = wait;
  if (focused != null && focused is! FocusScopeNode) {
    final settle = _settle < wait ? _settle : wait;
    await Future<void>.delayed(settle);
    left -= settle;
  }
  final view = binding.platformDispatcher.implicitView;
  if (view != null && view.viewInsets.bottom > 0 && left > Duration.zero) {
    await _keyboardDown(binding, view, within: left);
  }
  return open();
}

const _settle = Duration(milliseconds: 32);

// Until [view] has no keyboard over it, which the system tells as a change
// of its metrics, or for [within] at most.
Future<void> _keyboardDown(
  WidgetsBinding binding,
  FlutterView view, {
  required Duration within,
}) {
  final down = Completer<void>();
  final watcher = _MetricsWatcher(() {
    if (view.viewInsets.bottom == 0 && !down.isCompleted) down.complete();
  });
  binding.addObserver(watcher);
  return down.future
      .timeout(within, onTimeout: () {})
      .whenComplete(() => binding.removeObserver(watcher));
}

class _MetricsWatcher with WidgetsBindingObserver {
  _MetricsWatcher(this.changed);

  final VoidCallback changed;

  @override
  void didChangeMetrics() => changed();
}

/// Flint's page in Android's settings, opened as [overFlint] says.
Future<bool> openFlintSettings() => overFlint(openAppSettings);

/// Asks Android for [permission] in its own dialog, as [overFlint] says.
Future<PermissionStatus> requestOverFlint(Permission permission) =>
    overFlint(permission.request);
