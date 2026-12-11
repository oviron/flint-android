import 'dart:convert';
// dart:ffi only to type-check flutter_js's `rawResult`, which is a native
// Pointer on some platforms.
import 'dart:ffi' as ffi;

import 'package:flutter_js/flutter_js.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runs a profile's override script: its `main` takes the config and returns
/// the one the core gets.
class ScriptEvaluator {
  const ScriptEvaluator();

  Future<Map<String, dynamic>> evaluate(
    String scriptContent,
    Map<String, dynamic> config,
  ) async {
    if (config['proxy-providers'] == null) {
      config['proxy-providers'] = {};
    }
    final configJs = json.encode(config);
    final runtime = getJavascriptRuntime();
    try {
      final res = await runtime.evaluateAsync('''
        $scriptContent
        main($configJs)
      ''');
      if (res.isError) {
        throw res.stringResult;
      }
      final value = switch (res.rawResult is ffi.Pointer) {
        true => runtime.convertValue<Map<String, dynamic>>(res),
        false => Map<String, dynamic>.from(res.rawResult),
      };
      return value ?? config;
    } finally {
      runtime.dispose();
    }
  }
}

final scriptEvaluatorProvider = Provider<ScriptEvaluator>(
  (_) => const ScriptEvaluator(),
);
