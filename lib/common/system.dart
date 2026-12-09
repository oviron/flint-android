import 'dart:io';

import 'package:flint/plugins/app.dart';
import 'package:flutter/services.dart';

class System {
  static System? _instance;

  System._internal();

  factory System() {
    _instance ??= System._internal();
    return _instance!;
  }

  bool get isAndroid => Platform.isAndroid;

  /// The Android API level; 0 elsewhere.
  Future<int> get version async => await app?.getSdkInt() ?? 0;

  Future<void> back() async {
    await app?.moveTaskToBack();
  }

  Future<void> exit() async {
    if (isAndroid) {
      await SystemNavigator.pop();
    }
  }
}

final system = System();
