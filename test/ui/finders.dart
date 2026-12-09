import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// [CommonFinders.byTooltip] for the app's tooltips.
///
/// The SDK finder checks a tooltip kept out of semantics against the SDK's
/// own Tooltip, while the app's comes from material_ui; this one checks that
/// one, and a RawTooltip by its semantics, as the SDK finder does.
Finder findTooltip(Pattern message, {bool skipOffstage = true}) {
  bool matches(String text) =>
      message is RegExp ? message.hasMatch(text) : text == message;
  return find.byWidgetPredicate((widget) {
    if (widget is Tooltip) {
      final text = widget.message ?? widget.richMessage!.toPlainText();
      if ((widget.excludeFromSemantics ?? false) || text.isEmpty) {
        return matches(text);
      }
    }
    return widget is RawTooltip && matches(widget.semanticsTooltip ?? '');
  }, skipOffstage: skipOffstage);
}
