import 'package:flint/controller.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter/material.dart';

class CommonPrint {
  static CommonPrint? _instance;

  CommonPrint._internal();

  factory CommonPrint() {
    _instance ??= CommonPrint._internal();
    return _instance!;
  }

  void log(String? text, {LogLevel logLevel = LogLevel.info}) {
    final payload = '[APP] $text';
    debugPrint(payload);
    if (!appController.isAttach) {
      return;
    }
    appController.addLog(Log.app(payload).copyWith(logLevel: logLevel));
    // Skip if core not connected; logcat + ring buffer already captured it.
    try {
      if (coreController.isCompleted) {
        coreController.forwardHostLog(
          level: logLevel,
          tag: 'dart',
          payload: payload,
        );
      }
    } catch (_) {}
  }
}

final commonPrint = CommonPrint();
