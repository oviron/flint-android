import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/clash_config.dart';
import 'package:flint/profile_routing/override_targets.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/b/common.dart';
import 'package:flutter/material.dart';

/// A rule type in words («Суффикс домена»), or its mihomo name.
String ruleTypeLabel(AppLocalizations l10n, RuleAction a) => switch (a) {
  RuleAction.DOMAIN => l10n.routingMatcherDomain,
  RuleAction.DOMAIN_SUFFIX => l10n.routingMatcherDomainSuffix,
  RuleAction.DOMAIN_KEYWORD => l10n.routingMatcherDomainKeyword,
  RuleAction.DOMAIN_WILDCARD => l10n.routingMatcherDomainWildcard,
  RuleAction.DOMAIN_REGEX => l10n.routingMatcherDomainRegex,
  RuleAction.GEOSITE => l10n.routingMatcherGeosite,
  RuleAction.IP_CIDR => l10n.routingMatcherIp,
  RuleAction.IP_CIDR6 => l10n.routingMatcherIpV6,
  RuleAction.IP_SUFFIX => l10n.routingMatcherIpSuffix,
  RuleAction.IP_ASN => l10n.routingMatcherAsn,
  RuleAction.GEOIP => l10n.routingMatcherGeoip,
  RuleAction.DST_PORT => l10n.routingMatcherDstPort,
  RuleAction.SRC_IP_CIDR => l10n.routingMatcherSrcIp,
  RuleAction.SRC_IP_SUFFIX => l10n.routingMatcherSrcIpSuffix,
  RuleAction.SRC_IP_ASN => l10n.routingMatcherSrcAsn,
  RuleAction.SRC_GEOIP => l10n.routingMatcherSrcGeoip,
  RuleAction.SRC_PORT => l10n.routingMatcherSrcPort,
  RuleAction.PROCESS_NAME => l10n.routingMatcherApp,
  RuleAction.PROCESS_NAME_WILDCARD => l10n.routingMatcherAppWildcard,
  RuleAction.PROCESS_NAME_REGEX => l10n.routingMatcherAppRegex,
  RuleAction.PROCESS_PATH => l10n.routingMatcherAppPath,
  RuleAction.PROCESS_PATH_WILDCARD => l10n.routingMatcherAppPathWildcard,
  RuleAction.PROCESS_PATH_REGEX => l10n.routingMatcherAppPathRegex,
  RuleAction.UID => l10n.routingMatcherUid,
  RuleAction.NETWORK => l10n.routingMatcherNetwork,
  _ => a.value,
};

/// Where an override rule sends traffic, in words: [overrideVpnTarget] is
/// «Через VPN»; any other policy keeps its name.
String overrideTargetLabel(AppLocalizations l10n, String target) =>
    switch (target) {
      overrideVpnTarget => l10n.routeViaVpn,
      'DIRECT' => l10n.routeDirect,
      'REJECT' => l10n.routeBlock,
      _ => target,
    };

/// «Новое правило» for the override: the value picks its type, which can
/// be changed; «Куда» is a chip. «Через VPN» is offered when the profile
/// has a group to resolve it to. [onSave] stores the rule and returns the
/// core's refusal, shown in the sheet, or null; returns the saved rule.
Future<Rule?> showOverrideRuleSheet(
  BuildContext context, {
  Rule? rule,
  required bool hasGroups,
  required Future<String?> Function(Rule rule) onSave,
}) {
  final l10n = AppLocalizations.of(context);
  return showIskraSheet<Rule>(
    context: context,
    title: rule == null ? l10n.edBRuleNew : l10n.edBRuleEdit,
    builder: (_) => _RuleForm(rule: rule, hasGroups: hasGroups, onSave: onSave),
  );
}

class _RuleForm extends StatefulWidget {
  final Rule? rule;
  final bool hasGroups;
  final Future<String?> Function(Rule rule) onSave;

  const _RuleForm({
    required this.rule,
    required this.hasGroups,
    required this.onSave,
  });

  @override
  State<_RuleForm> createState() => _RuleFormState();
}

class _RuleFormState extends State<_RuleForm> {
  final _value = TextEditingController();
  RuleAction? _type;
  RuleInputGuess _guess = RuleInputGuess.invalid;
  List<RuleAction> _alternatives = const [];
  bool _typePicked = false;
  late String _target;
  bool _noResolve = false;
  bool _src = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final rule = widget.rule;
    if (rule == null) {
      _target = widget.hasGroups ? overrideVpnTarget : 'DIRECT';
      return;
    }
    final parsed = ParsedRule.parseString(rule.value);
    _type = parsed.ruleAction;
    _typePicked = true;
    _value.text =
        (parsed.ruleAction == RuleAction.RULE_SET
            ? parsed.ruleProvider
            : parsed.content) ??
        '';
    _target = parsed.ruleTarget ?? 'DIRECT';
    _noResolve = parsed.noResolve;
    _src = parsed.src;
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _onValue(String text) {
    final guess = classifyRuleInput(text);
    setState(() {
      _guess = guess;
      _error = null;
      _alternatives = guess.alternatives;
      if (!_typePicked) _type = guess.type;
    });
  }

  // A sheet of its own: a page inside this sheet would rebuild the form
  // and lose what was typed.
  Future<void> _pickType(AppLocalizations l10n) async {
    final ordered = [
      ..._alternatives,
      for (final a in RuleAction.addedRuleActions)
        if (!_alternatives.contains(a)) a,
    ];
    final picked = await showChoiceSheet<RuleAction>(
      context,
      title: l10n.edBRuleType,
      options: [for (final a in ordered) (a, ruleTypeLabel(l10n, a))],
      selected: _type,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _type = picked;
      _typePicked = true;
      _error = null;
    });
  }

  Future<void> _save(AppLocalizations l10n) async {
    final type = _type;
    final raw = _value.text.trim();
    if (type == null || raw.isEmpty) {
      setState(() => _error = l10n.edBRuleBadValue);
      return;
    }
    // A SUB-RULE condition and a composite carry commas of their own and are
    // kept as typed (a composite must parse); anything else must fit its
    // type, a pasted URL being read for its host.
    final value = switch (type) {
      RuleAction.SUB_RULE => raw,
      RuleAction.AND || RuleAction.OR || RuleAction.NOT =>
        RoutingRule.parse('${type.value},$raw,DIRECT') is LogicalRule
            ? raw
            : null,
      _ when !_typePicked && _guess.type == type => _guess.value,
      _ => normalizeRuleValue(type, _hostOf(raw)),
    };
    if (value == null || value.isEmpty) {
      setState(() => _error = l10n.edBRuleBadValue);
      return;
    }
    final original = widget.rule == null
        ? null
        : ParsedRule.parseString(widget.rule!.value);
    final parsed = ParsedRule(
      ruleAction: type,
      content: type == RuleAction.RULE_SET ? null : value,
      ruleProvider: type == RuleAction.RULE_SET ? value : null,
      ruleTarget: type == RuleAction.SUB_RULE ? null : _target,
      subRule: type == RuleAction.SUB_RULE ? original?.subRule : null,
      noResolve: _noResolve,
      src: _src,
    );
    final rule = widget.rule;
    final saved = rule == null
        ? Rule.value(parsed.value)
        : rule.copyWith(value: parsed.value);
    setState(() => _busy = true);
    final error = await widget.onSave(saved);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(saved);
    } else {
      setState(() {
        _busy = false;
        _error = l10n.edBCoreRefused(error);
      });
    }
  }

  // A pasted URL stands for its host.
  String _hostOf(String raw) {
    if (!raw.contains('://')) return raw;
    final guess = classifyRuleInput(raw);
    return guess.isValid ? guess.value : raw;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = _type;
    final targets = <String>{
      if (widget.hasGroups) overrideVpnTarget,
      'DIRECT',
      'REJECT',
      _target,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IskraTextField(
          label: l10n.edBRuleValue,
          controller: _value,
          autofocus: widget.rule == null,
          mono: true,
          error: _error,
          typeChip: type == null ? null : ruleTypeLabel(l10n, type),
          onTypeChipTap: () => _pickType(l10n),
          onChanged: _onValue,
        ),
        if (type == null)
          Align(
            alignment: Alignment.centerLeft,
            child: IskraButton.text(
              label: l10n.edBRuleType,
              icon: IskraIcons.unfold,
              onPressed: () => _pickType(l10n),
            ),
          ),
        if (type != RuleAction.SUB_RULE) ...[
          SectionHeader(l10n.edBRuleWhere),
          Wrap(
            spacing: IskraSpace.s2,
            runSpacing: IskraSpace.s2,
            children: [
              for (final target in targets)
                IskraChip.choice(
                  label: overrideTargetLabel(l10n, target),
                  selected: target == _target,
                  onTap: () => setState(() => _target = target),
                ),
            ],
          ),
        ],
        if (type != null && type.hasParams) ...[
          SectionHeader(l10n.edBFineTune),
          Wrap(
            spacing: IskraSpace.s2,
            runSpacing: IskraSpace.s2,
            children: [
              IskraChip.filter(
                label: l10n.noResolve,
                selected: _noResolve,
                onTap: () => setState(() => _noResolve = !_noResolve),
              ),
              IskraChip.filter(
                label: l10n.sourceIp,
                selected: _src,
                onTap: () => setState(() => _src = !_src),
              ),
            ],
          ),
        ],
        const SizedBox(height: IskraSpace.s6),
        IskraButton.primary(
          label: l10n.actionSave,
          expand: true,
          large: true,
          busy: _busy,
          onPressed: _busy ? null : () => _save(l10n),
        ),
      ],
    );
  }
}
