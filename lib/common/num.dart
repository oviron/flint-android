import 'package:flint/enum/enum.dart';
import 'package:flint/common/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

extension NumExt on num {
  String fixed({int decimals = 2}) {
    String formatted = toStringAsFixed(decimals);
    if (formatted.contains('.')) {
      formatted = formatted.replaceAll(RegExp(r'0*$'), '');
      if (formatted.endsWith('.')) {
        formatted = formatted.substring(0, formatted.length - 1);
      }
    }
    return formatted;
  }

  TrafficShow get traffic {
    const units = TrafficUnit.values;
    var size = toDouble();
    var unitIndex = 0;
    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }
    return TrafficShow(
      value: size.fixed(decimals: 1),
      unit: units[unitIndex].name,
    );
  }
}

extension DoubleExt on double {}

extension OffsetExt on Offset {
  bool less(Offset offset) {
    if (dy < offset.dy) {
      return true;
    }
    if (dy == offset.dy && dx < offset.dx) {
      return true;
    }
    return false;
  }
}

extension RectExt on Rect {}

final class TrafficShow {
  final String value;
  final String unit;

  const TrafficShow({required this.value, required this.unit});

  @override
  bool operator ==(Object other) =>
      other is TrafficShow && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);
}

extension TrafficShowExt on TrafficShow {
  /// "4.2 MB": the number and the unit as the app's language writes them.
  String get show {
    final label = switch (unit.trim()) {
      'B' => appLocalizations.sizeUnitB,
      'KB' => appLocalizations.sizeUnitKb,
      'MB' => appLocalizations.sizeUnitMb,
      'GB' => appLocalizations.sizeUnitGb,
      _ => appLocalizations.sizeUnitTb,
    };
    final number = NumberFormat(
      '0.#',
      Intl.getCurrentLocale(),
    ).format(double.parse(value));
    return '$number $label';
  }
}
