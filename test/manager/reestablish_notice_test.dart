import 'package:flint/l10n/l10n.dart';
import 'package:flint/manager/vpn_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a dead tunnel set up again is restored, not a change applied',
    () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      expect(
        reestablishNotice(l10n, recreate: true),
        'Восстанавливаем туннель…',
      );
      expect(
        reestablishNotice(l10n, recreate: false),
        startsWith('Переподключение для применения изменения'),
      );
    },
  );
}
