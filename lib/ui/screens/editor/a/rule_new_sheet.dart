import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flint/profile_routing/rule_input.dart';
import 'package:flint/profile_routing/rule_source.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/services/routing_edits.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/services/routing_rule_presets.dart';
import 'package:flint/services/rule_draft.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/a/common.dart';
import 'package:flint/ui/screens/editor/a/labels.dart';
import 'package:flint/ui/screens/editor/a/rule_list.dart';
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
  final routing = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(profileRoutingProvider(profileId).notifier);
  var added = const <ScenarioRule>[];
  await applyWithUndo(
    context,
    routing,
    change: (m) {
      final r = m.withPreset(preset);
      added = r.added;
      return r.model;
    },
    undo: (m) =>
        added.fold<RoutingModel>(m, (acc, r) => acc.withoutRule(null, r)),
    message: l10n.edAPresetAdded(presetLabel(l10n, preset)),
  );
}

String presetLabel(AppLocalizations l10n, RulePreset p) => switch (p) {
  RulePreset.lanDirect => l10n.edAPresetLan,
  RulePreset.bittorrentDirect => l10n.edAPresetTorrent,
  RulePreset.systemServicesDirect => l10n.edAPresetSystem,
  RulePreset.blockQuicStunDot => l10n.edAPresetQuic,
};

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
  // the value.
  RuleAction? get _type {
    final source = _source;
    final types = ruleSourceTypes[source]!;
    if (types.isEmpty) return null;
    if (_pinnedType case final t? when types.contains(t)) {
      return normalizeRuleValue(t, _input.text) == null ? null : t;
    }
    final guess = _guess.type;
    if (guess != null && types.contains(guess)) return guess;
    // Without a source picked by hand the guess decides: falling back to a
    // looser type would take what the classifier refused.
    if (_pinnedSource == null) return null;
    for (final t in types) {
      if (normalizeRuleValue(t, _input.text) != null) return t;
    }
    return null;
  }

  RuleDraft get _draft => RuleDraft(
    source: _source,
    type: _type,
    input: _input.text,
    listId: _listId,
    op: _op,
    clauses: List.of(_clauses),
    port: _more ? _port.text : '',
    network: _more ? _network : null,
    noResolve: _noResolve,
    dest: _dest,
  );

  bool get _dirty =>
      _input.text.trim().isNotEmpty || _clauses.isNotEmpty || _listId != null;

  RoutingModel? _saved(RoutingModel m) =>
      withRuleDraft(m, _draft, scenario: widget.scenario);

  Future<void> _save() async {
    final routing = ref.read(profileRoutingProvider(widget.profileId).notifier);
    setState(() => _busy = true);
    final error = await routing.apply(_saved);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _error = AppLocalizations.of(context).edASaveFailed(error);
    });
  }

  Future<void> _leave() async {
    final choice = await showSaveChangesDialog(context);
    if (!mounted) return;
    switch (choice) {
      case SaveChoice.save:
        await _save();
      case SaveChoice.discard:
        Navigator.of(context).pop();
      case null:
        break;
    }
  }

  void _pickSource(RuleSource s) => setState(() {
    _pinnedSource = s;
    _pinnedType = null;
  });

  Future<void> _pickType() async {
    final l10n = AppLocalizations.of(context);
    final alternatives = _guess.alternatives;
    final box = _fieldKey.currentContext?.findRenderObject();
    if (alternatives.length < 2 || box is! RenderBox) return;
    final at = box.localToGlobal(Offset(box.size.width, 0));
    final picked = await showIskraMenu<RuleAction>(
      context: context,
      position: RelativeRect.fromLTRB(at.dx, at.dy, at.dx, at.dy),
      items: [
        for (final t in alternatives)
          IskraMenuItem(
            value: t,
            label: ruleTypeLabel(l10n, t),
            selected: t == _type,
          ),
      ],
    );
    if (picked == null) return;
    setState(() {
      _pinnedType = picked;
      _pinnedSource = ruleSourceOf(picked);
    });
  }

  void _addClause() {
    final clause = ruleClause(
      _input.text,
      type: _pinnedType,
      installedPackages: _packages,
    );
    if (clause == null) return;
    setState(() {
      if (_op == RuleAction.NOT) _clauses.clear();
      _clauses.add(clause);
      _input.clear();
      _pinnedType = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = ref.watch(profileRoutingProvider(widget.profileId)).value;
    if (model == null) return const Center(child: IskraSpinner());
    final source = _source;
    final draft = _draft;
    final canSave = !_busy && _saved(model) != null;
    final dests = ruleDestinations(
      model,
      scenario: widget.scenario,
      logic: draft.isLogic,
    );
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
                      onTap: () => Navigator.of(context).pop(p),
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
                    selected: s == source,
                    onTap: () => _pickSource(s),
                  ),
              ],
            ),
            aside: l10n.edAWhatHint,
          ),
          ...switch (source) {
            RuleSource.list => [_lists(l10n, model)],
            RuleSource.composite => _composite(l10n),
            _ => [
              _valueField(l10n, model),
              if (source == RuleSource.app) _appSuggestions(),
            ],
          },
          _labelled(
            l10n.edAWhere,
            Wrap(
              spacing: 8,
              children: [
                for (final d in dests)
                  IskraChip.choice(
                    label: routeLabel(l10n, d),
                    selected: d == _dest,
                    onTap: () => setState(() => _dest = d),
                  ),
              ],
            ),
          ),
          if (draft.isLogic &&
              widget.scenario == null &&
              model.scenarios.isNotEmpty)
            EditorHint(l10n.edANoScenarioForCombined),
          if (source == RuleSource.address || source == RuleSource.ip)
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

  Widget _valueField(AppLocalizations l10n, RoutingModel model) {
    final type = _type;
    final text = _input.text.trim();
    String? error;
    String? helper;
    if (text.isNotEmpty) {
      if (type == null) {
        error = _pinnedSource == null
            ? l10n.edAValueInvalid
            : l10n.edAValueNotType(_sourceLabel(l10n, _source));
      } else {
        helper = _helper(l10n, model, type);
      }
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
        helper: helper,
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.done,
        typeChip: type == null ? null : _chipLabel(l10n, type),
        onTypeChipTap: _guess.alternatives.length < 2 ? null : _pickType,
      ),
    );
  }

  String _chipLabel(AppLocalizations l10n, RuleAction type) =>
      ruleSourceOf(type) == RuleSource.address && type != RuleAction.GEOSITE
      ? l10n.edATypeDomain
      : ruleTypeLabel(l10n, type);

  String _sourceLabel(AppLocalizations l10n, RuleSource s) => switch (s) {
    RuleSource.address => l10n.edASrcAddress,
    RuleSource.ip => 'IP',
    RuleSource.list => l10n.edASrcList,
    RuleSource.app => l10n.edATypeApp,
    RuleSource.composite => l10n.edATypeComposite,
  };

  // One line on what the rule will match.
  String _helper(AppLocalizations l10n, RoutingModel model, RuleAction type) {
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
      case RuleAction.GEOIP:
        return countryLabel(value, localeCode(context));
      case RuleAction.PROCESS_NAME:
        final labels = appLabels(ref);
        return labels[value] ?? ruleTypeLabel(l10n, type);
      default:
        return ruleTypeLabel(l10n, type);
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
            onTap: () => setState(() {
              _input.text = p.packageName;
              _pinnedSource = RuleSource.app;
              _pinnedType = RuleAction.PROCESS_NAME;
            }),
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

  List<Widget> _composite(AppLocalizations l10n) {
    final canAdd =
        ruleClause(
          _input.text,
          type: _pinnedType,
          installedPackages: _packages,
        ) !=
        null;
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
      IskraTextField(
        label: l10n.edAValueLabel,
        controller: _input,
        autofocus: true,
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.done,
        typeChip: _guess.type == null
            ? null
            : ruleTypeLabel(l10n, _pinnedType ?? _guess.type!),
        onSubmitted: (_) => _addClause(),
      ),
      IskraButton.secondary(
        label: l10n.edAAddCondition,
        icon: IskraIcons.plus,
        onPressed: canAdd ? _addClause : null,
      ),
    ];
  }

  Widget _moreRow(AppLocalizations l10n) => IskraRow(
    title: l10n.edAMoreExact,
    subtitle: l10n.edAMoreExactHint,
    trailing: IskraTrailing.widget(
      IskraIcon(IskraIcons.chevronDown, color: context.iskra.text3),
    ),
    onTap: () => setState(() => _more = true),
  );

  Widget _moreCard(AppLocalizations l10n) {
    final type = _type;
    final domainTypes = [
      for (final t in domainMatchTypes)
        if (normalizeRuleValue(t, _input.text) != null) t,
    ];
    final isPort = type == RuleAction.DST_PORT || type == RuleAction.SRC_PORT;
    return IskraCard(
      padding: const EdgeInsets.all(IskraSpace.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: IskraSpace.s3,
        children: [
          Text(
            l10n.edAMoreExact,
            style: IskraType.bodyL
                .weight(FontWeight.w500)
                .copyWith(color: context.iskra.text),
          ),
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
          if (!isPort)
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
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9,/\-]')),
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
    );
  }
}
