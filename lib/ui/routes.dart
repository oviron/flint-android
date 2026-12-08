import 'package:flint/common/common.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/ui/screens/diag/diag_logic.dart';
import 'package:flint/ui/screens/diag/diagnostics_view.dart';
import 'package:flint/views/profiles/edit.dart';
import 'package:flint/views/setting/logging.dart';
import 'package:flint/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The destinations one screen opens in another group's part of the app.
abstract final class IskraRoutes {
  /// Diagnostics: the check, connections, history, DNS and logs.
  static Future<void> openDiagnostics(
    BuildContext context, {
    DiagSegment segment = DiagSegment.connections,
  }) => BaseNavigator.push<void>(
    context,
    DiagnosticsView(initialSegment: segment),
  );

  /// Owned by group 3. [app], a package name, is the app to bring into view.
  static Future<void> openAppsRouting(
    BuildContext context,
    int profileId, {
    String? app,
  }) {
    final profile = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(profilesProvider).getProfile(profileId);
    if (profile == null) return Future.value();
    return showExtend<void>(
      context,
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: profile.realLabel,
        body: EditProfileView(profile: profile, context: context),
      ),
    );
  }

  /// Owned by group 5.
  static Future<void> openLogging(BuildContext context) =>
      BaseNavigator.push<void>(context, const LoggingView());
}
