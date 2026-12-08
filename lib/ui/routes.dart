import 'package:flint/enum/enum.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where one group's screen opens another group's destination.
abstract final class IskraRoutes {
  /// The Servers tab, with whatever sheet or page was over it closed.
  static void openServers(BuildContext context) {
    final container = ProviderScope.containerOf(context, listen: false);
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    container.read(currentPageLabelProvider.notifier).value = PageLabel.proxies;
  }
}
