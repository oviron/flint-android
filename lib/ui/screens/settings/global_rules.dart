import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/cold_config.dart';
import 'package:flint/providers/config.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/profile_routing/override_targets.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/profile/override_rule_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logic.dart';
import 'widgets.dart';

/// Rules for all profiles deleted on screen and kept in the database until
/// «Отменить» runs out: deleting there also drops each rule's profile
/// exclusions and order, which putting it back could not restore. Kept
/// here, not in the page, so leaving and coming back shows the same.
final pendingRuleDeletesProvider =
    NotifierProvider<PendingRuleDeletes, Set<int>>(PendingRuleDeletes.new);

class PendingRuleDeletes extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  void add(Iterable<int> ids) => state = {...state, ...ids};

  void remove(Iterable<int> ids) => state = {...state}..removeAll(ids);
}

/// Saves [rule] and records how to take it back should the core refuse the
/// config it makes.
void putGlobalRule(ProviderContainer container, Rule rule) {
  final notifier = container.read(globalRulesProvider.notifier);
  final before = (container.read(globalRulesProvider).value ?? const <Rule>[])
      .where((r) => r.id == rule.id)
      .firstOrNull;
  // Saved as it was, the rule changes nothing to take back or apply.
  if (before == rule) return;
  // A new rule goes into every profile, the one in use included. Taken
  // back only while the rule is still this save: a later save stays.
  container
      .read(settingsUndoJournalProvider)
      .record(
        () async {
          if (before == null) {
            notifier.delAll([rule.id]);
          } else {
            notifier.put(before);
          }
        },
        rules: {rule.id},
        adds: before == null,
        written: () async => _stored(container, rule.id) == rule,
      );
  notifier.put(rule);
}

/// Deletes [ids] and records how to put them back after a refusal. Their
/// exclusions in profiles go with them, as with any delete.
void deleteGlobalRules(ProviderContainer container, Set<int> ids) {
  final notifier = container.read(globalRulesProvider.notifier);
  final removed = [
    for (final r in container.read(globalRulesProvider).value ?? const <Rule>[])
      if (ids.contains(r.id)) r,
  ];
  // Put back only while none of them was saved again since.
  container
      .read(settingsUndoJournalProvider)
      .record(
        () async {
          for (final rule in removed) {
            notifier.put(rule);
          }
        },
        rules: ids,
        written: () async => ids.every((id) => _stored(container, id) == null),
      );
  notifier.delAll(ids);
}

Rule? _stored(ProviderContainer container, int id) =>
    (container.read(globalRulesProvider).value ?? const <Rule>[])
        .where((r) => r.id == id)
        .firstOrNull;

/// Rules added over every profile; they survive subscription updates.
class GlobalRulesView extends ConsumerStatefulWidget {
  const GlobalRulesView({super.key});

  @override
  ConsumerState<GlobalRulesView> createState() => _GlobalRulesViewState();
}

class _GlobalRulesViewState extends ConsumerState<GlobalRulesView> {
  /// Picked for deleting together; null outside «Выбрать».
  Set<int>? _picked;

  // The same rule sheet as a profile's override; «Через VPN» goes to each
  // profile's own exit group.
  Future<void> _edit([Rule? rule]) async {
    final l = AppLocalizations.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    await showOverrideRuleSheet(
      context,
      rule: rule,
      hasGroups: true,
      // As before: a rule of every profile goes around the VPN unless told.
      initialTarget: 'DIRECT',
      check: (res) async {
        if (!ruleValueValid(res.value)) return l.setRuleContentInvalid;
        if (ParsedRule.parseString(res.value).ruleTarget != overrideVpnTarget) {
          return null;
        }
        final without = await profilesWithoutGroups(
          [
            for (final p in container.read(profilesProvider))
              (name: p.realLabel, id: p.id),
          ],
          (id) async {
            final file = File(await appPath.getProfilePath('$id'));
            return await file.exists() ? file.readAsString() : null;
          },
        );
        return without.isEmpty
            ? null
            : l.setGlobalVpnNoGroups(without.join(', '));
      },
      onSave: (res) async {
        putGlobalRule(container, res);
        return null;
      },
    );
  }

  void _delete(Set<int> ids) {
    final l = AppLocalizations.of(context);
    // Works on the container: the toast outlives this page.
    final container = ProviderScope.containerOf(context, listen: false);
    container.read(pendingRuleDeletesProvider.notifier).add(ids);
    final toast = showUndoSnackBar(
      context,
      message: ids.length == 1
          ? l.setRuleDeleted
          : l.setRulesDeleted(ids.length),
      onUndo: () {},
    );
    toast.closed.then((reason) {
      if (reason != SnackBarClosedReason.action) {
        deleteGlobalRules(container, ids);
      }
      container.read(pendingRuleDeletesProvider.notifier).remove(ids);
    });
  }

  Future<void> _deletePicked() async {
    final picked = _picked;
    if (picked == null || picked.isEmpty) return;
    final l = AppLocalizations.of(context);
    final ok = await showIskraDialog(
      context: context,
      icon: IskraIcons.trash,
      title: l.setRulesDeleteConfirm(picked.length),
      confirmLabel: l.setDelete,
      danger: true,
    );
    if (!ok || !mounted) return;
    setState(() => _picked = null);
    _delete(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(globalRulesProvider).value ?? const <Rule>[];
    final pending = ref.watch(pendingRuleDeletesProvider);
    final rules = [
      for (final r in all)
        if (!pending.contains(r.id)) r,
    ];
    final notifier = ref.read(globalRulesProvider.notifier);
    final picked = _picked;
    return PopScope(
      canPop: picked == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _picked = null);
      },
      child: IskraScaffold(
        appBar: IskraAppBar(
          title: picked != null
              ? l.setPicked(picked.length)
              : rules.isEmpty
              ? ''
              : l.setGlobalRules,
          onBack: picked == null ? null : () => setState(() => _picked = null),
          actions: [
            if (picked != null) ...[
              IskraButton.text(
                label: l.setSelectAll,
                onPressed: () => setState(
                  () => picked.length == rules.length
                      ? picked.clear()
                      : picked.addAll(rules.map((r) => r.id)),
                ),
              ),
              IskraIconButton(
                icon: IskraIcons.trash,
                tooltip: l.setDeletePicked,
                variant: IskraIconButtonVariant.danger,
                onPressed: picked.isEmpty ? null : _deletePicked,
              ),
            ] else ...[
              if (rules.length > 1)
                IskraButton.text(
                  label: l.setPick,
                  onPressed: () => setState(() => _picked = {}),
                ),
              IskraResetMenuButton(
                confirmText: l.setGlobalRulesResetText,
                onReset: () => deleteGlobalRules(
                  ProviderScope.containerOf(context, listen: false),
                  {for (final r in rules) r.id},
                ),
              ),
            ],
          ],
        ),
        fab: rules.isEmpty || picked != null
            ? null
            : IskraFab(
                label: l.setGlobalRulesAdd,
                icon: IskraIcons.plus,
                onPressed: _edit,
              ),
        body: rules.isEmpty
            ? ListView(
                children: [
                  IskraLargeTitle(l.setGlobalRules),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: IskraSpace.pageX),
                    child: OnDemandListsCard(),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: IskraSpace.s12),
                    child: EmptyState(
                      icon: IskraIcons.rules,
                      title: l.setGlobalRulesEmpty,
                      text: l.setGlobalRulesEmptyText,
                      actions: [
                        IskraButton.primary(
                          label: l.setGlobalRulesAdd,
                          icon: IskraIcons.plus,
                          onPressed: _edit,
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  IskraSpace.pageX,
                  IskraSpace.s1,
                  IskraSpace.pageX,
                  IskraSize.fabClearance,
                ),
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const OnDemandListsCard(),
                    SetHint(
                      l.setGlobalRulesHint,
                      padding: const EdgeInsets.fromLTRB(
                        IskraSpace.s1,
                        IskraSpace.s3,
                        IskraSpace.s1,
                        IskraSpace.s3,
                      ),
                    ),
                  ],
                ),
                buildDefaultDragHandles: false,
                itemCount: rules.length,
                // Indexes of what is shown, mapped onto the stored list:
                // the place the rule ends up, as the index of the rule it
                // goes before.
                onReorderItem: (from, to) {
                  final before = to > from ? to + 1 : to;
                  notifier.order(
                    all.indexOf(rules[from]),
                    before < rules.length
                        ? all.indexOf(rules[before])
                        : all.length,
                  );
                },
                itemBuilder: (_, i) {
                  final rule = rules[i];
                  return Padding(
                    key: ValueKey(rule.id),
                    padding: const EdgeInsets.only(bottom: IskraSpace.s2),
                    child: IskraCard(
                      child: picked != null
                          ? IskraRow(
                              title: overrideRuleText(l, rule.value),
                              trailing: IskraTrailing.checkbox(
                                picked.contains(rule.id),
                              ),
                              onTap: () => setState(
                                () => picked.contains(rule.id)
                                    ? picked.remove(rule.id)
                                    : picked.add(rule.id),
                              ),
                            )
                          : IskraRow(
                              leading: ReorderableDragStartListener(
                                index: i,
                                child: SizedBox.square(
                                  dimension: IskraSize.touch,
                                  child: Center(
                                    child: IskraIcon(
                                      IskraIcons.drag,
                                      color: context.iskra.text3,
                                    ),
                                  ),
                                ),
                              ),
                              title: overrideRuleText(l, rule.value),
                              onTap: () => _edit(rule),
                              trailing: IskraTrailing.widget(
                                IskraIconButton(
                                  icon: IskraIcons.trash,
                                  tooltip: l.setDelete,
                                  variant: IskraIconButtonVariant.muted,
                                  onPressed: () => _delete({rule.id}),
                                ),
                              ),
                            ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

/// «Lists on demand»: the user's GEOSITE and GEOIP rules read small lists of
/// the catalogue instead of the geo databases (rule_lists.dart).
class OnDemandListsCard extends ConsumerWidget {
  const OnDemandListsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final on = ref.watch(
      patchClashConfigProvider.select((c) => c.onDemandLists),
    );
    return IskraCard(
      child: IskraRow(
        title: l.setOnDemandLists,
        subtitle: l.setOnDemandListsDesc,
        trailing: IskraTrailing.switcher(
          value: on,
          onChanged: (v) => ref
              .read(patchClashConfigProvider.notifier)
              .update((s) => s.copyWith(onDemandLists: v)),
        ),
      ),
    );
  }
}
