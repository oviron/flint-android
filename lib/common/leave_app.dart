import 'dart:async';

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
  final view = binding.platformDispatcher.implicitView;
  const step = Duration(milliseconds: 16);
  // A scope holds the focus when no field does.
  final settle = focused == null || focused is FocusScopeNode
      ? Duration.zero
      : step * 2;
  for (
    var waited = Duration.zero;
    waited < wait && (waited < settle || (view?.viewInsets.bottom ?? 0) > 0);
    waited += step
  ) {
    await Future<void>.delayed(step);
  }
  return open();
}

/// Flint's page in Android's settings, opened as [overFlint] says.
Future<bool> openFlintSettings() => overFlint(openAppSettings);

/// Asks Android for [permission] in its own dialog, as [overFlint] says.
Future<PermissionStatus> requestOverFlint(Permission permission) =>
    overFlint(permission.request);
