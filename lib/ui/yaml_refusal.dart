import 'dart:async';

import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/yaml_guard.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// What the app's editors cannot write, only the profile's YAML can change:
// every place that tells of it offers to open the YAML there.

String yamlRefusalText(AppLocalizations l10n, YamlSectionException refusal) =>
    switch (refusal) {
      YamlSectionException(anchors: true, section: 'sub-rules') =>
        l10n.edAScenarioAnchors,
      YamlSectionException(anchors: true, :final section) =>
        l10n.edASectionAnchors(section),
      YamlSectionException(:final section) => l10n.edASectionNotWritten(
        section,
      ),
    };

/// Tells of [error] if it is such a refusal; false when it is another one.
bool showYamlRefusal(BuildContext context, int profileId, String? error) {
  final refusal = YamlSectionException.of(error);
  if (refusal == null) return false;
  final l10n = AppLocalizations.of(context);
  // The page may be gone by the time of the tap.
  final app = Navigator.of(context).context;
  showIskraActionToast(
    context,
    yamlRefusalText(l10n, refusal),
    actionLabel: l10n.edAOpenYaml,
    onAction: () {
      if (app.mounted) {
        unawaited(openYamlSection(app, profileId, refusal.section));
      }
    },
  );
  return true;
}

/// The profile's YAML at [section]; the editor then shows what changed there.
Future<void> openYamlSection(
  BuildContext context,
  int profileId,
  String section,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  await IskraRoutes.openProfileYaml(context, profileId, section: section);
  await container.read(profileRoutingProvider(profileId).notifier).reload();
}
