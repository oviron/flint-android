import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:flint/ui/screens/editor/profile/override_rule_sheet.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/ui/screens/editor/profile/yaml_screen.dart';
import 'package:flint/common/navigator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flint/ui/screens/editor/common/edit_feedback.dart';

enum _RuleMenu { edit, up, down, delete }

/// «Override»: rules of one's own that are added on top of the
/// profile and survive a subscription update, or a script; with an honest
/// card of what an update keeps and what it replaces.
class OverrideScreen extends ConsumerStatefulWidget {
  final int profileId;

  const OverrideScreen({super.key, required this.profileId});

  @override
  ConsumerState<OverrideScreen> createState() => _OverrideScreenState();
}

class _OverrideScreenState extends ConsumerState<OverrideScreen> {
  /// Whether the profile has a group for «Via VPN»; null until read.
  bool? _hasGroups;
  final _selected = <int>{};
  bool _selecting = false;

  /// «Script» was picked but the script chosen earlier does not work: the
  /// scripts are shown to pick another, which turns the mode on.
  bool _pickingScript = false;
  late final ProfileEditRepo _repo;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(profileEditRepoProvider);
    _repo.readModel(widget.profileId).then((m) {
      if (mounted) setState(() => _hasGroups = m.groups.isNotEmpty);
    });
  }

  /// Shows [message] with «Undo», which runs [undo] through the repo,
  /// so it works after the screen is gone, and says why it took nothing
  /// back, on the app's navigator.
  void _offerUndo(
    String message,
    Future<String?> Function(ProfileEditRepo) undo,
  ) {
    final repo = _repo;
    final host = Navigator.of(context).context;
    final profileId = widget.profileId;
    showUndoSnackBar(
      context,
      message: message,
      onUndo: () async {
        final error = await undo(repo);
        if (error != null && host.mounted) {
          showEditError(host, profileId, error);
        }
      },
    );
  }

  /// Changes the override setting through the core: checked first, kept
  /// and applied, and put back if the core cannot run it.
  Future<bool> _change({
    required SetupState Function(SetupState current) candidate,
    required Profile Function(Profile profile) apply,
    required Profile Function(Profile profile) undo,
  }) async {
    final profiles = ref.read(profilesProvider.notifier);
    final profileId = widget.profileId;
    final error = await _repo.changeOverride(
      profileId,
      candidate: candidate,
      store: () async => profiles.updateProfile(profileId, apply),
      revert: () async => profiles.updateProfile(profileId, undo),
    );
    if (error != null && mounted) {
      showEditError(context, widget.profileId, error);
    }
    return error == null;
  }

  Future<void> _setMode(OverwriteType type) async {
    final previous =
        ref.read(profileProvider(widget.profileId))?.overwriteType ??
        OverwriteType.standard;
    if (type == previous) return setState(() => _pickingScript = false);
    final kept = await _change(
      candidate: (s) => s.copyWith(overwriteType: type),
      apply: (p) => p.copyWith(overwriteType: type),
      undo: (p) => p.copyWith(overwriteType: previous),
    );
    if (!mounted) return;
    setState(() => _pickingScript = !kept && type == OverwriteType.script);
  }

  Future<void> _setScript(Script script) async {
    final profile = ref.read(profileProvider(widget.profileId));
    final previous = profile?.scriptId;
    final mode = profile?.overwriteType ?? OverwriteType.standard;
    final next = previous == script.id ? null : script;
    final kept = await _change(
      candidate: (s) =>
          s.copyWith(overwriteType: OverwriteType.script, script: next),
      apply: (p) =>
          p.copyWith(overwriteType: OverwriteType.script, scriptId: next?.id),
      undo: (p) => p.copyWith(overwriteType: mode, scriptId: previous),
    );
    if (kept && mounted) setState(() => _pickingScript = false);
  }

  Future<void> _editRule([Rule? rule]) async {
    final hasGroups = _hasGroups;
    if (hasGroups == null) return;
    final repo = _repo;
    final profileId = widget.profileId;
    // The sheet stays open with the core's refusal; nothing is stored then.
    await showOverrideRuleSheet(
      context,
      rule: rule,
      hasGroups: hasGroups,
      onSave: (saved) => repo.saveOverrideRule(profileId, saved),
    );
  }

  Future<void> _delete(List<Rule> rules, Set<int> ids) async {
    final removed = [
      for (var i = 0; i < rules.length; i++)
        if (ids.contains(rules[i].id)) (rule: rules[i], index: i),
    ];
    if (removed.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final profileId = widget.profileId;
    setState(() {
      _selected.clear();
      _selecting = false;
    });
    await _repo.deleteOverrideRules(profileId, [
      for (final r in removed) r.rule.id,
    ]);
    if (!mounted) return;
    _offerUndo(
      removed.length == 1
          ? l10n.edBRuleDeleted
          : l10n.edBRulesDeleted(removed.length),
      (repo) => repo.restoreOverrideRules(profileId, removed),
    );
  }

  Future<void> _move(List<Rule> rules, int from, int to) async {
    final profileId = widget.profileId;
    final ruleId = rules[from].id;
    await _repo.placeOverrideRule(profileId, ruleId, to);
    if (!mounted) return;
    // Undo moves the same rule (by id) back to where it was.
    _offerUndo(AppLocalizations.of(context).edBRuleMoved, (repo) async {
      await repo.placeOverrideRule(profileId, ruleId, from);
      return null;
    });
  }

  void _onRuleMenu(List<Rule> rules, int index, _RuleMenu item) {
    switch (item) {
      case _RuleMenu.edit:
        _editRule(rules[index]);
      case _RuleMenu.up:
        _move(rules, index, index - 1);
      case _RuleMenu.down:
        _move(rules, index, index + 1);
      case _RuleMenu.delete:
        _delete(rules, {rules[index].id});
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider(widget.profileId));
    final mode = _pickingScript
        ? OverwriteType.script
        : profile?.overwriteType ?? OverwriteType.standard;
    final scaffold = IskraScaffold(
      appBar: IskraAppBar(
        title: l10n.edBOverride,
        subtitle: profile?.realLabel ?? '',
        actions: [
          IskraButton.text(
            label: l10n.edBResult,
            icon: IskraIcons.eye,
            onPressed: () => BaseNavigator.push(
              context,
              CompiledYamlScreen(profileId: widget.profileId),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          IskraSpace.pageX,
          IskraSpace.s1,
          IskraSpace.pageX,
          IskraSpace.s8,
        ),
        children: [
          IskraSegmented<OverwriteType>(
            segments: [
              IskraSegment(
                value: OverwriteType.standard,
                label: l10n.edBModeStandard,
              ),
              IskraSegment(
                value: OverwriteType.script,
                label: l10n.edBModeScript,
              ),
            ],
            value: mode,
            onChanged: _setMode,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, IskraSpace.s2, 8, 0),
            child: Text(
              mode == OverwriteType.standard
                  ? l10n.edBStandardHint
                  : _pickingScript
                  ? l10n.edBScriptPickAnother
                  : l10n.edBScriptHint,
              style: IskraType.bodyS.copyWith(color: context.iskra.text2),
            ),
          ),
          if (profile?.type == ProfileType.url) ...[
            const SizedBox(height: IskraSpace.s4),
            CheckListCard(
              title: l10n.edBOnUpdateTitle,
              items: [
                CheckItem(
                  title: l10n.edBOnUpdateRules,
                  value: l10n.edBOnUpdateStay,
                  state: CheckState.ok,
                ),
                CheckItem(
                  title: l10n.edBOnUpdateApps,
                  value: l10n.edBOnUpdateStay,
                  state: CheckState.ok,
                ),
                CheckItem(
                  title: l10n.edBOnUpdateReplaced,
                  value: l10n.edBOnUpdateReplace,
                  state: CheckState.warn,
                ),
              ],
            ),
          ],
          if (mode == OverwriteType.standard)
            ..._standard(l10n)
          else
            ..._script(l10n, profile?.scriptId),
        ],
      ),
    );
    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _selecting = false);
      },
      child: scaffold,
    );
  }

  List<Widget> _standard(AppLocalizations l10n) {
    final t = context.iskra;
    final rules =
        ref.watch(profileAddedRulesProvider(widget.profileId)).value ??
        const <Rule>[];
    return [
      SectionHeader(
        l10n.edBOwnRules,
        aside: rules.length < 2
            ? Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  rules.isEmpty ? l10n.edBNoneYet : '${rules.length}',
                  style: IskraType.caption.copyWith(color: t.text3),
                ),
              )
            : IskraButton.text(
                label: _selecting ? l10n.actionDone : l10n.edBSelect,
                accent: true,
                onPressed: () => setState(() {
                  _selecting = !_selecting;
                  _selected.clear();
                }),
              ),
      ),
      // What to do with the selection, on a line of its own so long labels
      // fit next to each other.
      if (_selecting)
        Wrap(
          spacing: IskraSpace.s2,
          children: [
            IskraButton.text(
              label: l10n.edBSelectAll,
              onPressed: () => setState(
                () => _selected.length == rules.length
                    ? _selected.clear()
                    : _selected.addAll([for (final r in rules) r.id]),
              ),
            ),
            IskraButton.text(
              label: l10n.edBDeleteSelected(_selected.length),
              onPressed: _selected.isEmpty
                  ? null
                  : () => _delete(rules, {..._selected}),
            ),
          ],
        ),
      if (rules.isNotEmpty) ...[
        IskraCardList(
          children: [
            for (var i = 0; i < rules.length; i++) _ruleRow(l10n, rules, i),
          ],
        ),
        const SizedBox(height: IskraSpace.s3),
      ],
      IskraButton(
        label: l10n.addRule,
        icon: IskraIcons.plus,
        variant: IskraButtonVariant.dashed,
        expand: true,
        onPressed: _hasGroups == null ? null : _editRule,
      ),
      const SizedBox(height: IskraSpace.s3),
      IskraCardList(
        children: [
          IskraRow(
            icon: IskraIcons.globe,
            title: l10n.edBGlobalRules,
            subtitle: l10n.edBGlobalRulesSubtitle,
            trailing: const IskraTrailing.chevron(),
            onTap: () => BaseNavigator.push(
              context,
              GlobalRulesForProfileScreen(profileId: widget.profileId),
            ),
          ),
        ],
      ),
    ];
  }

  Widget _ruleRow(AppLocalizations l10n, List<Rule> rules, int i) {
    final parsed = ParsedRule.parseString(rules[i].value);
    final content = parsed.ruleAction == RuleAction.RULE_SET
        ? parsed.ruleProvider
        : parsed.content;
    return IskraRow(
      title: content?.isNotEmpty == true ? content! : rules[i].value,
      subtitle:
          '${ruleTypeLabel(l10n, parsed.ruleAction)} → '
          '${overrideTargetLabel(l10n, parsed.ruleTarget ?? parsed.subRule ?? '')}',
      wrapTitle: false,
      onTap: _selecting
          ? () => setState(
              () => _selected.contains(rules[i].id)
                  ? _selected.remove(rules[i].id)
                  : _selected.add(rules[i].id),
            )
          : () => _editRule(rules[i]),
      trailing: _selecting
          ? IskraTrailing.checkbox(_selected.contains(rules[i].id))
          : IskraTrailing.widget(
              IskraMenuButton<_RuleMenu>(
                tooltip: l10n.edBMoreFor(content ?? ''),
                items: [
                  IskraMenuItem(
                    value: _RuleMenu.edit,
                    label: l10n.edBEdit,
                    icon: IskraIcons.edit,
                  ),
                  IskraMenuItem(
                    value: _RuleMenu.up,
                    label: l10n.edBMoveUp,
                    icon: IskraIcons.arrowUp,
                    enabled: i > 0,
                  ),
                  IskraMenuItem(
                    value: _RuleMenu.down,
                    label: l10n.edBMoveDown,
                    icon: IskraIcons.arrowDown,
                    enabled: i < rules.length - 1,
                  ),
                  IskraMenuItem(
                    value: _RuleMenu.delete,
                    label: l10n.edBDelete,
                    icon: IskraIcons.trash,
                    danger: true,
                  ),
                ],
                onSelected: (item) => _onRuleMenu(rules, i, item),
              ),
            ),
    );
  }

  List<Widget> _script(AppLocalizations l10n, int? scriptId) {
    final scripts = ref.watch(scriptsProvider).value ?? const <Script>[];
    return [
      SectionHeader(l10n.edBScripts),
      if (scripts.isEmpty)
        EmptyState(title: l10n.edBScriptsEmpty)
      else
        IskraCardList(
          children: [
            for (final s in scripts)
              IskraRow(
                title: s.label,
                selected: s.id == scriptId,
                trailing: IskraTrailing.radio(s.id == scriptId),
                onTap: () => _setScript(s),
              ),
          ],
        ),
      const SizedBox(height: IskraSpace.s3),
      IskraCardList(
        children: [
          IskraRow(
            icon: IskraIcons.terminal,
            title: l10n.edBScriptsManage,
            subtitle: l10n.edBGlobalRulesSubtitle,
            trailing: const IskraTrailing.chevron(),
            onTap: () => IskraRoutes.openScripts(context),
          ),
        ],
      ),
    ];
  }
}

/// The rules every profile gets, each with a switch for this profile.
class GlobalRulesForProfileScreen extends ConsumerStatefulWidget {
  final int profileId;

  const GlobalRulesForProfileScreen({super.key, required this.profileId});

  @override
  ConsumerState<GlobalRulesForProfileScreen> createState() =>
      _GlobalRulesForProfileScreenState();
}

class _GlobalRulesForProfileScreenState
    extends ConsumerState<GlobalRulesForProfileScreen> {
  late final ProfileEditRepo _repo;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(profileEditRepoProvider);
  }

  Future<void> _setEnabled(Rule rule, bool on) async {
    final error = await _repo.setGlobalRuleEnabled(widget.profileId, rule, on);
    if (error != null && mounted) {
      showEditError(context, widget.profileId, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rules = ref.watch(globalRulesProvider).value ?? const <Rule>[];
    final disabled =
        ref.watch(profileDisabledRuleIdsProvider(widget.profileId)).value ??
        const <int>[];
    return IskraScaffold(
      appBar: IskraAppBar(
        title: l10n.edBGlobalRules,
        subtitle: l10n.edBForThisProfile(profileLabel(ref, widget.profileId)),
      ),
      body: rules.isEmpty
          ? EmptyState(icon: IskraIcons.globe, title: l10n.edBGlobalRulesEmpty)
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                IskraSpace.pageX,
                IskraSpace.s1,
                IskraSpace.pageX,
                IskraSpace.s8,
              ),
              children: [
                IskraCardList(
                  children: [
                    for (final r in rules)
                      IskraRow(
                        title: overrideRuleText(l10n, r.value),
                        trailing: IskraTrailing.switcher(
                          value: !disabled.contains(r.id),
                          onChanged: (on) => _setEnabled(r, on),
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
