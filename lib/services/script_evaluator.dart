import 'dart:convert';
// dart:ffi only to type-check flutter_js's `rawResult`, which is a native
// Pointer on some platforms.
import 'dart:ffi' as ffi;

import 'package:flint/common/app_localizations.dart';
import 'package:flutter_js/flutter_js.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A profile's override script failed: it threw ([thrown], what its runtime
/// said), or its `main` returned no config.
class ScriptError implements Exception {
  final String? thrown;

  const ScriptError(this.thrown);

  @override
  String toString() => thrown ?? appLocalizations.setScriptNoConfig;
}

/// Runs a profile's override script: its `main` takes the config and returns
/// the one the core gets.
class ScriptEvaluator {
  const ScriptEvaluator({this.runtime = getJavascriptRuntime});

  /// A fresh JavaScript runtime for one run; disposed after it.
  final JavascriptRuntime Function() runtime;

  /// The config [scriptContent]'s `main` returns for [config], which is left
  /// as it is. Throws [ScriptError] when the script throws or returns no
  /// config: running the profile without the script's changes would be a
  /// profile the person did not set up.
  Future<Map<String, dynamic>> evaluate(
    String scriptContent,
    Map<String, dynamic> config,
  ) async {
    // Scripts written for FlClash read the key without checking it.
    final input = {...config};
    input['proxy-providers'] ??= <String, dynamic>{};
    final js = runtime();
    try {
      final res = await js.evaluateAsync('''
        $scriptContent
        main(${json.encode(input)})
      ''');
      if (res.isError) throw ScriptError(res.stringResult);
      final raw = res.rawResult;
      final value = raw is ffi.Pointer
          ? js.convertValue<Map<String, dynamic>>(res)
          : raw is Map
          ? Map<String, dynamic>.from(raw)
          : null;
      if (value == null) throw const ScriptError(null);
      return value;
    } finally {
      js.dispose();
    }
  }
}

final scriptEvaluatorProvider = Provider<ScriptEvaluator>(
  (_) => const ScriptEvaluator(),
);
