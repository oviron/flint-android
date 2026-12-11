import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flint/profile_routing/rule_source.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

// Pieces of the «new rule» sheet that hold no state of their own.

// A field of the sheet under its upper-case label; [aside] follows the label
// in a lighter style.
class LabelledField extends StatelessWidget {
  final String label;
  final Widget child;
  final String? aside;

  const LabelledField(this.label, this.child, {super.key, this.aside});

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text.rich(
            TextSpan(
              text: IskraType.upper(label),
              children: [
                if (aside != null)
                  TextSpan(
                    text: aside,
                    style: IskraType.caption
                        .weight(FontWeight.w500)
                        .copyWith(color: t.text3, letterSpacing: 0),
                  ),
              ],
            ),
            style: IskraType.label.copyWith(color: t.text2),
          ),
        ),
        child,
      ],
    );
  }
}

// Every rule type of the sources a value is typed for, to pick one by hand.
Future<RuleAction?> pickAnyRuleType(
  BuildContext context, {
  RuleAction? selected,
}) {
  final l10n = AppLocalizations.of(context);
  return showIskraSheet<RuleAction>(
    context: context,
    title: l10n.edAAllTypes,
    builder: (sheetContext) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final source in const [
          RuleSource.address,
          RuleSource.ip,
          RuleSource.app,
        ]) ...[
          SectionHeader(
            ruleSourceLabel(l10n, source),
            first: source == RuleSource.address,
          ),
          for (final t in allRuleTypes(source))
            IskraRow(
              title: ruleTypeLabel(l10n, t),
              subtitle: t.value,
              selected: t == selected,
              onTap: () => Navigator.of(sheetContext).pop(t),
            ),
        ],
      ],
    ),
  );
}

// «More precise»: a port, a network and, for an address, how it is compared.
// Folded, it still says what it adds to the rule.
class RuleRefinement extends StatelessWidget {
  final bool expanded;
  final ValueChanged<bool> onExpanded;
  final TextEditingController port;
  final String? network;
  final ValueChanged<String?> onNetwork;

  // The type the value is saved as; null while it fits none.
  final RuleAction? type;

  // The ways to compare an address the value fits; offered when there are
  // two or more.
  final List<RuleAction> compareTypes;
  final ValueChanged<RuleAction> onCompare;
  final bool noResolve;
  final ValueChanged<bool> onNoResolve;

  const RuleRefinement({
    super.key,
    required this.expanded,
    required this.onExpanded,
    required this.port,
    required this.network,
    required this.onNetwork,
    required this.type,
    required this.compareTypes,
    required this.onCompare,
    required this.noResolve,
    required this.onNoResolve,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return expanded ? _card(context, l10n) : _row(context, l10n);
  }

  String? _portError(AppLocalizations l10n) {
    final value = port.text.trim();
    return value.isEmpty ||
            normalizeRuleValue(RuleAction.DST_PORT, value) != null
        ? null
        : l10n.edAPortInvalid;
  }

  Widget _row(BuildContext context, AppLocalizations l10n) {
    final value = port.text.trim();
    final narrowed = [
      ?network,
      if (value.isNotEmpty)
        '${l10n.edATypePort}: ${[value, ?_portError(l10n)].join(' — ')}',
    ];
    return IskraRow(
      title: l10n.edAMoreExact,
      subtitle: narrowed.isEmpty ? l10n.edAMoreExactHint : narrowed.join(' · '),
      trailing: IskraTrailing.widget(
        narrowed.isEmpty
            ? IskraIcon(IskraIcons.chevronDown, color: context.iskra.text3)
            : IskraIconButton(
                icon: IskraIcons.close,
                tooltip: l10n.edADropConditions,
                onPressed: () {
                  port.clear();
                  onNetwork(null);
                },
              ),
      ),
      onTap: () => onExpanded(true),
    );
  }

  Widget _card(BuildContext context, AppLocalizations l10n) {
    final type = this.type;
    return IskraCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IskraRow(
            title: l10n.edAMoreExact,
            trailing: IskraTrailing.widget(
              IskraIcon(IskraIcons.chevronUp, color: context.iskra.text3),
            ),
            onTap: () => onExpanded(false),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              IskraSpace.card,
              0,
              IskraSpace.card,
              IskraSpace.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: IskraSpace.s3,
              children: [
                if (compareTypes.length > 1)
                  LabelledField(
                    l10n.edACompareAs,
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final t in compareTypes)
                          IskraChip.choice(
                            label: switch (t) {
                              RuleAction.DOMAIN => l10n.edACmpDomain,
                              RuleAction.DOMAIN_KEYWORD => l10n.edACmpKeyword,
                              RuleAction.DOMAIN_REGEX => l10n.edACmpRegex,
                              _ => l10n.edACmpSuffix,
                            },
                            selected: t == type,
                            onTap: () => onCompare(t),
                          ),
                      ],
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    SizedBox(
                      width: 112,
                      child: IskraTextField(
                        label: l10n.edATypePort,
                        hint: l10n.edAPortAny,
                        controller: port,
                        error: _portError(l10n),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9,/\-]'),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: LabelledField(
                        l10n.edATypeNetwork,
                        IskraSegmented<String>(
                          segments: [
                            IskraSegment(value: '', label: l10n.edANetAny),
                            const IskraSegment(value: 'TCP', label: 'TCP'),
                            const IskraSegment(value: 'UDP', label: 'UDP'),
                          ],
                          value: network ?? '',
                          onChanged: (v) => onNetwork(v.isEmpty ? null : v),
                        ),
                      ),
                    ),
                  ],
                ),
                if (type != null && ipMatchTypes.contains(type))
                  IskraRow(
                    title: l10n.edANoResolve,
                    subtitle: l10n.edANoResolveHint,
                    trailing: IskraTrailing.switcher(
                      value: noResolve,
                      onChanged: onNoResolve,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
