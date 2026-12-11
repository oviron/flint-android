import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// permission_handler's status codes.
const permissionDenied = 0;
const permissionGranted = 1;
const permissionPermanentlyDenied = 4;

/// Android as permission_handler 14 reports it: [answer] to a request, for
/// every permission asked, and [status] when only read; without a [status]
/// a read gives the last answer, except that it never says permanently
/// denied, as on Android 11 and newer. The services are on. Counts the
/// requests in [asked]; with [holdAnswer] a request waits for it.
class FakePermissions {
  static const _channel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );

  int answer;
  int? status;
  int asked = 0;
  Completer<void>? holdAnswer;

  FakePermissions({this.answer = permissionGranted, this.status});

  /// Answers the plugin's calls until the test ends.
  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_channel, (call) async {
      switch (call.method) {
        case 'requestPermissions':
          asked++;
          await holdAnswer?.future;
          return {for (final p in call.arguments as List<Object?>) p: answer};
        case 'checkPermissionStatus':
          return status ??
              (answer == permissionPermanentlyDenied
                  ? permissionDenied
                  : answer);
        case 'checkServiceStatus':
          return 1; // enabled
        case 'openAppSettings':
          return true;
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  }
}
