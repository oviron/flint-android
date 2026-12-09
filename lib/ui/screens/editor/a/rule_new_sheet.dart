import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flint/profile_routing/rule_source.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/services/country_codes.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/services/routing_rule_presets.dart';
import 'package:flint/services/rule_draft.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/a/common.dart';
import 'package:flint/ui/screens/editor/a/labels.dart';
import 'package:flint/ui/screens/editor/a/pick_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// «Новое правило»: one sheet for every kind of rule. The value field works
// out what was typed; presets apply at once with «Отменить», the rest saves
// with its own button and stays open when the core refuses it.
Future<void> showNewRuleSheet(
  BuildContext context, {
  required int profileId,
  String? scenario,
}) async {
  final l10n = AppLocalizations.of(context);
  final picked = await showIskraSheet<Object>(
    context: context,
    title: l10n.edANewRule,
    crumb: scenario,
    guarded: true,
    builder: (_) => NewRuleForm(profileId: profileId, scenario: scenario),
  );
  if (!context.mounted) return;
  if (picked is RulePreset) {
    await _applyPreset(context, profileId, picked);
  } else if (picked == true) {
    showIskraToast(context, l10n.edARuleAdded);
  }
}

Future<void> _applyPreset(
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

// The profile's groups a rule may be sent to. The exit group is «Через VPN»
// already, and a hidden group is not for picking.
List<String> _ruleGroups(RoutingModel m) => [
  for (final g in m.groups)
    if (g.name != m.exitGroup &&
        !switch (g) {
          SmartGroup(:final hidden) => hidden,
          RawGroup(:final spec) => spec.hidden,
        })
      g.name,
];

// Past this many groups, they are picked from a list instead of chips.
const _mostGroupChips = 6;

const _presetOrder = [
  RulePreset.lanDirect,
  RulePreset.bittorrentDirect,
  RulePreset.systemServicesDirect,
  RulePreset.blockQuicStunDot,
];

class NewRuleForm extends ConsumerStatefulWidget {
  final int profileId;
  final String? scenario;

  const NewRuleForm({super.key, required this.profileId, this.scenario});

  @override
  ConsumerState<NewRuleForm> createState() => _NewRuleFormState();
}

class _NewRuleFormState extends ConsumerState<NewRuleForm> {
  final _input = TextEditingController();
  final _port = TextEditingController();
  final _fieldKey = GlobalKey();
  RuleSource? _pinnedSource;
  RuleAction? _pinnedType;
  Destination _dest = toVpn;
  String? _listId;
  RuleAction _op = RuleAction.AND;
  final List<LogicalClause> _clauses = [];
  bool _more = false;
  String? _network;
  bool _noResolve = true;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(_changed);
    _port.addListener(_changed);
  }

  void _changed() => setState(() => _error = null);

  @override
  void dispose() {
    _input.dispose();
    _port.dispose();
    super.dispose();
  }

  Set<String> get _packages => {
    for (final p
        in ref.read(installedAppsProvider).value?.apps ?? const <Package>[])
      p.packageName,
  };

  RuleInputGuess get _guess =>
      classifyRuleInput(_input.text, installedPackages: _packages);

  RuleSource get _source {
    if (_pinnedSource case final s?) return s;
    final type = _guess.type;
    return type == null ? RuleSource.address : ruleSourceOf(type);
  }

  // The type the value is saved as: the one picked by hand, else the guess
  // when it fits the source, else the first type of the source that takes
  // the value. Null while the value fits none.
  RuleAction? get _type {
    if (_pinnedType case final t?) {
      return normalizeRuleValue(t, _input.text) == null ? null : t;
    }
    final source = _source;
    final guess = _guess.type;
    // Without a source picked by hand the guess decides: falling back to a
    // looser type would take what the classifier refused. So it does for a
    // condition, which may be of any source.
    if (_pinnedSource == null || source == RuleSource.composite) return guess;
    final types = ruleSourceTypes[source]!;
    if (types.contains(guess)) return guess;
    for (final t in types) {
      if (normalizeRuleValue(t, _input.text) != null) return t;
    }
    return null;
  }

  // The conditions with the one still in the field; none when that one does
  // not fit, so an unfinished condition is never left out unnoticed.
  List<LogicalClause> get _allClauses {
    if (_input.text.trim().isEmpty) return List.of(_clauses);
    final typed = ruleClause(_input.text, type: _type);
    if (_type == null || typed == null) return const [];
    return _op == RuleAction.NOT ? [typed] : [..._clauses, typed];
  }

  RuleDraft get _draft {
    RuleDraft to(Destination dest) => RuleDraft(
      source: _source,
      type: _type,
      input: _input.text,
      listId: _listId,
      op: _op,
      clauses: _allClauses,
      port: _port.text,
      network: _network,
      noResolve: _noResolve,
      dest: dest,
    );
    final draft = to(_dest);
    return draft.isLogic && _dest is ToScenario ? to(toVpn) : draft;
  }

  bool get _dirty =>
      _input.text.trim().isNotEmpty || _clauses.isNotEmpty || _listId != null;

  RoutingModel? _saved(RoutingModel m) =>
      withRuleDraft(m, _draft, scenario: widget.scenario);

  // Closes the sheet with [result] once the rule is saved.
  Future<void> _save([Object result = true]) async {
    final routing = ref.read(profileRoutingProvider(widget.profileId).notifier);
    setState(() => _busy = true);
    final draft = _draft;
    final error = await routing.apply(
      (m) => withRuleDraft(m, draft, scenario: widget.scenario),
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() {
      _busy = false;
      _error = AppLocalizations.of(context).edASaveFailed(error);
    });
  }

  // Closes the sheet, with [preset] when one was picked; a draft is not
  // dropped without asking.
  Future<void> _leave([RulePreset? preset]) async {
    if (_busy) return;
    if (!_dirty) return Navigator.of(context).pop(preset);
    final l10n = AppLocalizations.of(context);
    final model = ref.read(profileRoutingProvider(widget.profileId)).value;
    final complete = model != null && _saved(model) != null;
    final SaveChoice? choice;
    if (complete) {
      choice = await showSaveChangesDialog(context);
    } else {
      final discard = await showIskraDialog(
        context: context,
        title: l10n.edADiscardTitle,
        text: l10n.edADiscardText,
        confirmLabel: l10n.actionDiscard,
      );
      choice = discard ? SaveChoice.discard : null;
    }
    if (!mounted) return;
    switch (choice) {
      case SaveChoice.save:
        await _save(preset ?? true);
      case SaveChoice.discard:
        Navigator.of(context).pop(preset);
      case null:
        break;
    }
  }

  void _pickSource(RuleSource s) => setState(() {
    _pinnedSource = s;
    _pinnedType = null;
  });

  // Offers the types the value fits, and any other one by hand.
  Future<void> _pickType() async {
    final l10n = AppLocalizations.of(context);
    final fitting = {
      ?_type,
      ..._guess.alternatives,
      if (_pinnedSource case final source? when _type != null)
        for (final t in ruleSourceTypes[source]!)
          if (normalizeRuleValue(t, _input.text) != null) t,
    };
    final box = _fieldKey.currentContext?.findRenderObject();
    RuleAction? picked;
    if (fitting.isNotEmpty && box is RenderBox) {
      final at = box.localToGlobal(Offset(box.size.width, 0));
      const other = RuleAction.MATCH;
      picked = await showIskraMenu<RuleAction>(
        context: context,
        position: RelativeRect.fromLTRB(at.dx, at.dy, at.dx, at.dy),
        items: [
          for (final t in fitting)
            IskraMenuItem(
              value: t,
              label: ruleTypeLabel(l10n, t),
              selected: t == _type,
            ),
          const IskraMenuItem.separator(),
          IskraMenuItem(value: other, label: l10n.edAOtherType),
        ],
      );
      if (picked == null || !mounted) return;
      if (picked == other) picked = null;
    }
    picked ??= await _pickAnyType();
    if (picked == null || !mounted) return;
    setState(() {
      _pinnedType = picked;
      if (_source != RuleSource.composite) {
        _pinnedSource = ruleSourceOf(picked!);
      }
    });
  }

  Future<RuleAction?> _pickAnyType() {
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
              _sourceLabel(l10n, source),
              first: source == RuleSource.address,
            ),
            for (final t in allRuleTypes(source))
              IskraRow(
                title: ruleTypeLabel(l10n, t),
                subtitle: t.value,
                selected: t == _pinnedType,
                onTap: () => Navigator.of(sheetContext).pop(t),
              ),
          ],
        ],
      ),
    );
  }

  void _fill(String value, RuleAction type) => setState(() {
    _input.text = value;
    _pinnedType = type;
    if (_source != RuleSource.composite) _pinnedSource = ruleSourceOf(type);
  });

  Future<void> _pickCategory(List<String> categories) async {
    final picked = await showPickSheet(
      context,
      title: AppLocalizations.of(context).edAPickCategory,
      options: [for (final c in categories) (value: c, label: c)],
    );
    if (picked != null && mounted) _fill(picked, RuleAction.GEOSITE);
  }

  Future<void> _pickApp(List<Package> apps) async {
    final picked = await showPickSheet(
      context,
      title: AppLocalizations.of(context).edAPickApp,
      options: [for (final p in apps) (value: p.packageName, label: p.label)],
    );
    if (picked != null && mounted) _fill(picked, RuleAction.PROCESS_NAME);
  }

  Future<void> _pickCountry(RuleAction type) async {
    final locale = localeCode(context);
    final picked = await showPickSheet(
      context,
      title: AppLocalizations.of(context).edAPickCountry,
      options: [
        for (final c in routingCountries)
          (value: c.code, label: countryLabel(c.code, locale)),
      ],
    );
    if (picked != null && mounted) _fill(picked, type);
  }

  Future<void> _pickGroup(List<String> groups) async {
    final picked = await showPickSheet(
      context,
      title: AppLocalizations.of(context).srvGroupsJump,
      options: [for (final g in groups) (value: g, label: g)],
    );
    if (picked != null && mounted) setState(() => _dest = ToGroup(picked));
  }

  // Values to choose from instead of typing, for the types that have them.
  Widget? _choices(AppLocalizations l10n) {
    final type =
        _pinnedType ??
        _type ??
        (_source == RuleSource.app ? RuleAction.PROCESS_NAME : null);
    switch (type) {
      case RuleAction.PROCESS_NAME:
        final apps =
            ref.watch(installedAppsProvider).value?.apps ?? const <Package>[];
        if (apps.isEmpty) return null;
        return IskraButton.secondary(
          label: l10n.edAPickApp,
          icon: IskraIcons.apps,
          onPressed: () => _pickApp(apps),
        );
      case RuleAction.GEOSITE:
        final categories =
            ref.watch(geoCategoriesProvider).value ?? const <String>[];
        if (categories.isEmpty) return null;
        return IskraButton.secondary(
          label: l10n.edAPickCategory,
          icon: IskraIcons.list,
          onPressed: () => _pickCategory(categories),
        );
      case RuleAction.GEOIP || RuleAction.SRC_GEOIP:
        return IskraButton.secondary(
          label: l10n.edAPickCountry,
          icon: IskraIcons.globe,
          onPressed: () => _pickCountry(type!),
        );
      case RuleAction.NETWORK:
        return Wrap(
          spacing: 8,
          children: [
            for (final net in const ['TCP', 'UDP'])
              IskraChip.choice(
                label: net,
                selected: normalizeRuleValue(type!, _input.text) == net,
                onTap: () => _fill(net, RuleAction.NETWORK),
              ),
          ],
        );
      default:
        return null;
    }
  }

  void _addClause() {
    if (_input.text.trim().isEmpty || _allClauses.isEmpty) return;
    setState(() {
      final all = _allClauses;
      _clauses
        ..clear()
        ..addAll(all);
      _input.clear();
      _pinnedType = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = ref.watch(profileRoutingProvider(widget.profileId)).value;
    // The classifier needs the installed apps to tell one from a domain.
    ref.watch(installedAppsProvider);
    if (model == null) return const Center(child: IskraSpinner());
    final source = _source;
    final draft = _draft;
    final canSave = !_busy && _saved(model) != null;
    final groups = _ruleGroups(model);
    final folded = groups.length > _mostGroupChips;
    final dests = [
      toVpn,
      toBypass,
      toBlock,
      if (widget.scenario == null && !draft.isLogic)
        for (final s in model.scenarios) ToScenario(s.name),
      for (final g in groups)
        if (!folded || draft.dest == ToGroup(g)) ToGroup(g),
    ];
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: IskraSpace.s4,
        children: [
          if (widget.scenario == null)
            _labelled(
              l10n.edAPresets,
              Wrap(
                spacing: 8,
                children: [
                  for (final p in _presetOrder)
                    IskraChip(
                      label: presetLabel(l10n, p),
                      icon: presetIcon(p),
                      onTap: () => _leave(p),
                    ),
                ],
              ),
            ),
          _labelled(
            l10n.edAWhat,
            Wrap(
              spacing: 8,
              children: [
                for (final (s, label) in [
                  (RuleSource.address, l10n.edASrcAddress),
                  (RuleSource.ip, 'IP'),
                  (RuleSource.list, l10n.edASrcList),
                  (RuleSource.app, l10n.edATypeApp),
                  (RuleSource.composite, l10n.edATypeComposite),
                ])
                  IskraChip.filter(
                    label: label,
                    icon: s == source ? IskraIcons.check : null,
                    selected: s == source,
                    onTap: () => _pickSource(s),
                  ),
              ],
            ),
            aside: l10n.edAWhatHint,
          ),
          ...switch (source) {
            RuleSource.list => [_lists(l10n, model)],
            RuleSource.composite => _composite(l10n, model),
            _ => [
              _valueField(l10n, model),
              ?_choices(l10n),
              if (source == RuleSource.app &&
                  (_pinnedType ?? RuleAction.PROCESS_NAME) ==
                      RuleAction.PROCESS_NAME)
                _appSuggestions(),
            ],
          },
          _labelled(
            l10n.edAWhere,
            Wrap(
              spacing: 8,
              children: [
                for (final d in dests)
                  IskraChip.choice(
                    // An app's rule in the chain is saved as its route.
                    label:
                        widget.scenario == null &&
                            source == RuleSource.app &&
                            (_pinnedType ?? RuleAction.PROCESS_NAME) ==
                                RuleAction.PROCESS_NAME
                        ? appRouteLabel(l10n, model, d)
                        : routeLabel(l10n, d),
                    selected: d == draft.dest,
                    onTap: () => setState(() => _dest = d),
                  ),
                if (folded)
                  IskraChip(
                    label: l10n.srvGroupsJump,
                    caret: true,
                    onTap: () => _pickGroup(groups),
                  ),
              ],
            ),
          ),
          if (draft.isLogic &&
              widget.scenario == null &&
              model.scenarios.isNotEmpty)
            EditorHint(l10n.edANoScenarioForCombined),
          if ((source == RuleSource.address || source == RuleSource.ip) &&
              ruleTypeRefinable(_pinnedType ?? _type))
            _more ? _moreCard(l10n) : _moreRow(l10n),
          if (_error != null)
            Text(
              _error!,
              style: IskraType.bodyS.copyWith(color: context.iskra.danger),
            ),
          IskraButton.primary(
            label: l10n.actionSave,
            expand: true,
            busy: _busy,
            onPressed: canSave ? _save : null,
          ),
        ],
      ),
    );
  }

  Widget _labelled(String label, Widget child, {String? aside}) {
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

  Widget _valueField(
    AppLocalizations l10n,
    RoutingModel model, {
    VoidCallback? onSubmitted,
  }) {
    final type = _type;
    final shown = _pinnedType ?? type;
    final empty = _input.text.trim().isEmpty;
    final String? error;
    if (empty || type != null) {
      error = null;
    } else if (_pinnedType case final t?) {
      error = l10n.edAValueNotType(ruleTypeLabel(l10n, t));
    } else if (_pinnedSource case final s? when s != RuleSource.composite) {
      error = l10n.edAValueNotType(_sourceLabel(l10n, s));
    } else {
      error = l10n.edAValueInvalid;
    }
    return KeyedSubtree(
      key: _fieldKey,
      child: IskraTextField(
        label: _source == RuleSource.app
            ? l10n.edAAppLabel
            : l10n.edAValueLabel,
        controller: _input,
        autofocus: true,
        error: error,
        helper: empty || type == null ? null : _helper(l10n, model, type),
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.done,
        typeChip: shown == null ? l10n.edATypeChip : _chipLabel(l10n, shown),
        onTypeChipTap: _pickType,
        onSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
      ),
    );
  }

  String _chipLabel(AppLocalizations l10n, RuleAction type) =>
      type == RuleAction.DOMAIN_SUFFIX
      ? l10n.edATypeDomain
      : ruleTypeLabel(l10n, type);

  String _sourceLabel(AppLocalizations l10n, RuleSource s) => switch (s) {
    RuleSource.address => l10n.edASrcAddress,
    RuleSource.ip => 'IP',
    RuleSource.list => l10n.edASrcList,
    RuleSource.app => l10n.edATypeApp,
    RuleSource.composite => l10n.edATypeComposite,
  };

  // One line on what the rule will match, past what the type chip says.
  String? _helper(AppLocalizations l10n, RoutingModel model, RuleAction type) {
    final value = normalizeRuleValue(type, _input.text) ?? '';
    switch (type) {
      case RuleAction.DOMAIN_SUFFIX:
        final known = <String>{
          for (final rules in [
            model.globalRules,
            for (final s in model.scenarios) s.rules,
          ])
            for (final r in rules)
              if (r case MatchRule(value: final v) when v.endsWith('.$value'))
                v,
        }.take(3).toList();
        return known.isEmpty
            ? l10n.edAHelpSuffix
            : l10n.edAHelpSuffixKnown(known.join(', '));
      case RuleAction.DOMAIN:
        return l10n.edAHelpDomain;
      case RuleAction.DOMAIN_KEYWORD:
        return l10n.edAHelpKeyword(value);
      case RuleAction.GEOIP || RuleAction.SRC_GEOIP:
        return countryLabel(value, localeCode(context));
      case RuleAction.PROCESS_NAME:
        final labels = appLabels(ref);
        return labels[value];
      default:
        return null;
    }
  }

  Widget _appSuggestions() {
    final q = _input.text.trim().toLowerCase();
    final apps = ref.watch(installedAppsProvider).value?.apps ?? const [];
    if (q.isEmpty || apps.any((p) => p.packageName == _input.text.trim())) {
      return const SizedBox.shrink();
    }
    final hits = apps
        .where(
          (p) =>
              p.label.toLowerCase().contains(q) ||
              p.packageName.toLowerCase().contains(q),
        )
        .take(5)
        .toList();
    if (hits.isEmpty) return const SizedBox.shrink();
    return IskraCardList(
      children: [
        for (final p in hits)
          IskraRow(
            title: p.label,
            subtitle: p.packageName,
            wrapTitle: false,
            onTap: () => _fill(p.packageName, RuleAction.PROCESS_NAME),
          ),
      ],
    );
  }

  Widget _lists(AppLocalizations l10n, RoutingModel model) {
    if (model.lists.isEmpty) return EditorHint(l10n.edANoLists);
    return Wrap(
      spacing: 8,
      children: [
        for (final l in model.lists)
          IskraChip.choice(
            label: l.name,
            selected: l.id == _listId,
            onTap: () => setState(() => _listId = l.id),
          ),
      ],
    );
  }

  List<Widget> _composite(AppLocalizations l10n, RoutingModel model) {
    return [
      _labelled(
        l10n.edAMatchWhen,
        IskraSegmented<RuleAction>(
          segments: [
            for (final op in const [
              RuleAction.AND,
              RuleAction.OR,
              RuleAction.NOT,
            ])
              IskraSegment(value: op, label: logicOpLabel(l10n, op)),
          ],
          value: _op,
          onChanged: (op) => setState(() {
            _op = op;
            if (op == RuleAction.NOT && _clauses.length > 1) {
              _clauses.removeRange(1, _clauses.length);
            }
          }),
        ),
      ),
      if (_clauses.isNotEmpty)
        Wrap(
          spacing: 8,
          children: [
            for (final c in List.of(_clauses))
              IskraChip.removable(
                label: clauseLabel(l10n, c),
                onRemove: () => setState(() => _clauses.remove(c)),
              ),
          ],
        ),
      _valueField(l10n, model, onSubmitted: _addClause),
      ?_choices(l10n),
      if (_pinnedType == RuleAction.PROCESS_NAME) _appSuggestions(),
      IskraButton.secondary(
        label: l10n.edAAddCondition,
        icon: IskraIcons.plus,
        onPressed: _type == null ? null : _addClause,
      ),
    ];
  }

  String? _portError(AppLocalizations l10n) {
    final port = _port.text.trim();
    return port.isEmpty || normalizeRuleValue(RuleAction.DST_PORT, port) != null
        ? null
        : l10n.edAPortInvalid;
  }

  // «Точнее» folded: what it adds to the rule is still there, and says so.
  Widget _moreRow(AppLocalizations l10n) {
    final port = _port.text.trim();
    final narrowed = [
      ?_network,
      if (port.isNotEmpty)
        '${l10n.edATypePort}: ${[port, ?_portError(l10n)].join(' — ')}',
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
                onPressed: () => setState(() {
                  _port.clear();
                  _network = null;
                }),
              ),
      ),
      onTap: () => setState(() => _more = true),
    );
  }

  Widget _moreCard(AppLocalizations l10n) {
    final type = _type;
    final domainTypes = [
      for (final t in domainMatchTypes)
        if (normalizeRuleValue(t, _input.text) != null) t,
    ];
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
            onTap: () => setState(() => _more = false),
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
                if (_source == RuleSource.address && domainTypes.length > 1)
                  _labelled(
                    l10n.edACompareAs,
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final t in domainTypes)
                          IskraChip.choice(
                            label: switch (t) {
                              RuleAction.DOMAIN => l10n.edACmpDomain,
                              RuleAction.DOMAIN_KEYWORD => l10n.edACmpKeyword,
                              RuleAction.DOMAIN_REGEX => l10n.edACmpRegex,
                              _ => l10n.edACmpSuffix,
                            },
                            selected: t == type,
                            onTap: () => setState(() => _pinnedType = t),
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
                        controller: _port,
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
                      child: _labelled(
                        l10n.edATypeNetwork,
                        IskraSegmented<String>(
                          segments: [
                            IskraSegment(value: '', label: l10n.edANetAny),
                            const IskraSegment(value: 'TCP', label: 'TCP'),
                            const IskraSegment(value: 'UDP', label: 'UDP'),
                          ],
                          value: _network ?? '',
                          onChanged: (v) =>
                              setState(() => _network = v.isEmpty ? null : v),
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
                      value: _noResolve,
                      onChanged: (v) => setState(() => _noResolve = v),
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
