import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/routing_rule_presets.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/routing/routing_pieces.dart';
import 'package:flutter/widgets.dart';

// The presets of the «new rule» sheet: rules added at once, with «Undo».

const rulePresetOrder = [
  RulePreset.lanDirect,
  RulePreset.bittorrentDirect,
  RulePreset.systemServicesDirect,
  RulePreset.blockQuicStunDot,
];

String presetLabel(AppLocalizations l10n, RulePreset p) => switch (p) {
  RulePreset.lanDirect => l10n.edAPresetLan,
  RulePreset.bittorrentDirect => l10n.edAPresetTorrent,
  RulePreset.systemServicesDirect => l10n.edAPresetSystem,
  RulePreset.blockQuicStunDot => l10n.edAPresetQuic,
};

IskraIcons presetIcon(RulePreset p) => switch (p) {
  RulePreset.blockQuicStunDot => IskraIcons.block,
  _ => IskraIcons.direct,
};

Future<void> applyRulePreset(
  BuildContext context,
  int profileId,
  RulePreset preset,
) async {
  final l10n = AppLocalizations.of(context);
  var added = const <ScenarioRule>[];
  await applyWithUndo(
    context,
    profileId,
    change: (m) {
      final r = m.withPreset(preset);
      added = r.added;
      return r.model;
    },
    undo: (m) => added.fold<RoutingModel>(
      m,
      (acc, r) => acc.withoutRule(null, (rule: r, nth: 0)),
    ),
    message: l10n.edAPresetAdded(presetLabel(l10n, preset)),
  );
}
