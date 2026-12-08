import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/editor/b/common.dart';
import 'package:flint/ui/screens/editor/b/override_rule_sheet.dart';
import 'package:flint/ui/screens/editor/b/profile_edit_repo.dart';
import 'package:flint/ui/screens/editor/b/yaml_screen.dart';
import 'package:flint/common/navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _RuleMenu { edit, up, down, delete }

/// «Переопределение»: rules of one's own that are added on top of the
/// profile and survive a subscription update, or a script; with an honest
/// card of what an update keeps and what it replaces.
class OverrideScreen extends ConsumerStatefulWidget {
  final int profileId;

  const OverrideScreen({super.key, required this.profileId});

  @override
  ConsumerState<OverrideScreen> createState() => _OverrideScreenState();
}

class _OverrideScreenState extends ConsumerState<OverrideScreen> {
  String _exitGroup = '';
  late final ProfileEditRepo _repo;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(profileEditRepoProvider);
    _repo.readModel(widget.profileId).then((m) {
      if (mounted) setState(() => _exitGroup = m.exitGroup);
    });
  }

  @override
  void dispose() {
    // The override is applied when the config is built: rebuild on leave.
    _repo.reapply();
    super.dispose();
  }

  void _setMode(OverwriteType type) {
    ref
        .read(profilesProvider.notifier)
        .updateProfile(
          widget.profileId,
          (p) => p.copyWith(overwriteType: type),
        );
  }

  Future<void> _editRule([Rule? rule]) async {
    final saved = await showOverrideRuleSheet(
      context,
      rule: rule,
      exitGroup: _exitGroup,
    );
    if (saved == null) return;
    ref.read(profileAddedRulesProvider(widget.profileId).notifier).put(saved);
  }

  void _onRuleMenu(List<Rule> rules, int index, _RuleMenu item) {
    final notifier = ref.read(
      profileAddedRulesProvider(widget.profileId).notifier,
    );
    final rule = rules[index];
    switch (item) {
      case _RuleMenu.edit:
        _editRule(rule);
      case _RuleMenu.up:
        notifier.order(index, index - 1);
      case _RuleMenu.down:
        notifier.order(index, index + 2);
      case _RuleMenu.delete:
        notifier.delAll([rule.id]);
        showUndoSnackBar(
          context,
          message: AppLocalizations.of(context).edBRuleDeleted,
          onUndo: () => notifier.put(rule),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider(widget.profileId));
    final mode = profile?.overwriteType ?? OverwriteType.standard;
    return IskraScaffold(
      appBar: IskraAppBar(
        title: l10n.edBOverride,
        subtitle: profile?.realLabel ?? '',
        actions: [
          IskraButton.text(
            label: l10n.edBResult,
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
  }

  List<Widget> _standard(AppLocalizations l10n) {
    final t = context.iskra;
    final rules =
        ref.watch(profileAddedRulesProvider(widget.profileId)).value ??
        const <Rule>[];
    return [
      SectionHeader(
        l10n.edBOwnRules,
        aside: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Text(
            rules.isEmpty ? l10n.edBNoneYet : '${rules.length}',
            style: IskraType.caption.copyWith(color: t.text3),
          ),
        ),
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
        label: l10n.routingAddRule,
        icon: IskraIcons.plus,
        variant: IskraButtonVariant.dashed,
        expand: true,
        onPressed: _editRule,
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
          '${overrideTargetLabel(l10n, parsed.ruleTarget ?? parsed.subRule ?? '', _exitGroup)}',
      wrapTitle: false,
      onTap: () => _editRule(rules[i]),
      trailing: IskraTrailing.widget(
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
                onTap: () => ref
                    .read(profilesProvider.notifier)
                    .updateProfile(
                      widget.profileId,
                      (p) => p.copyWith(
                        scriptId: p.scriptId == s.id ? null : s.id,
                      ),
                    ),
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

  @override
  void dispose() {
    _repo.reapply();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rules = ref.watch(globalRulesProvider).value ?? const <Rule>[];
    final disabled =
        ref.watch(profileDisabledRuleIdsProvider(widget.profileId)).value ??
        const <int>[];
    final notifier = ref.read(
      profileDisabledRuleIdsProvider(widget.profileId).notifier,
    );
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
                        title: r.value,
                        trailing: IskraTrailing.switcher(
                          value: !disabled.contains(r.id),
                          onChanged: (on) =>
                              on ? notifier.del(r.id) : notifier.put(r.id),
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
