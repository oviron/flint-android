import 'package:flint/l10n/l10n.dart';
import 'package:flint/common/print.dart';
import 'package:flint/models/state.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';

extension BuildContextExtension on BuildContext {
  /// Queues [text] as a toast; [actionState] adds its button.
  void showNotifier(String text, {MessageActionState? actionState}) {
    commonPrint.log('message: $text');
    queueIskraToast(
      this,
      text,
      actionLabel: actionState?.actionText,
      onAction: actionState?.action,
    );
  }

  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  AppLocalizations get appLocalizations => AppLocalizations.of(this);
}
