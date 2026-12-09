import 'package:flint/l10n/l10n.dart';
import 'package:flint/manager/manager.dart';
import 'package:flint/models/state.dart';
import 'package:material_ui/material_ui.dart';

extension BuildContextExtension on BuildContext {
  void showNotifier(String text, {MessageActionState? actionState}) {
    return findAncestorStateOfType<StatusManagerState>()?.message(
      text,
      actionState: actionState,
    );
  }

  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  AppLocalizations get appLocalizations => AppLocalizations.of(this);
}
