import 'dart:convert';

import 'package:flint/common/common.dart';

extension StringExtension on String {
  bool get isUrl {
    return RegExp(r'^(http|https|ftp)://').hasMatch(this);
  }

  dynamic get splitByMultipleSeparators {
    final parts = split(
      RegExp(r'[, ;]+'),
    ).where((part) => part.isNotEmpty).toList();

    return parts.length > 1 ? parts : this;
  }

  int compareToLower(String other) {
    return toLowerCase().compareTo(other.toLowerCase());
  }

  Future<T> commonToJSON<T>() async {
    const thresholdLimit = 51200;
    if (length < thresholdLimit) {
      return json.decode(this);
    } else {
      return await decodeJSONTask<T>(this);
    }
  }
}

// ISO-3166 alpha-2 code to a flag emoji (regional indicator pair). Null for
// anything that isn't exactly two letters, e.g. the core's REJECT sentinel.
String? countryCodeToEmoji(String countryCode) {
  final code = countryCode.toUpperCase();
  if (code.length != 2) return null;
  final units = code.codeUnits;
  if (units.any((c) => c < 0x41 || c > 0x5A)) return null;
  return String.fromCharCodes(units.map((c) => c - 0x41 + 0x1F1E6));
}

extension StringNullExt on String? {
  String takeFirstValid(List<String?> others, {String defaultValue = ''}) {
    if (this != null && this!.trim().isNotEmpty) return this!.trim();

    for (final s in others) {
      if (s != null && s.trim().isNotEmpty) {
        return s.trim();
      }
    }
    return defaultValue;
  }
}
