import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/views/profiles/overwrite_rule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets.dart';

/// Rules added over every profile; they survive subscription updates.
class GlobalRulesView extends ConsumerWidget {
  const GlobalRulesView({super.key});

  Future<void> _edit(WidgetRef ref, [Rule? rule]) async {
    final res = await globalState.showCommonDialog<Rule>(
      child: AddOrEditRuleDialog(rule: rule),
    );
    if (res != null) ref.read(globalRulesProvider.notifier).put(res);
  }

  void _delete(BuildContext context, WidgetRef ref, Rule rule) {
    final notifier = ref.read(globalRulesProvider.notifier)..delAll([rule.id]);
    showUndoSnackBar(
      context,
      message: AppLocalizations.of(context).setRuleDeleted,
      onUndo: () => notifier.put(rule),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rules = ref.watch(globalRulesProvider).value ?? const <Rule>[];
    final notifier = ref.read(globalRulesProvider.notifier);
    return IskraScaffold(
      appBar: IskraAppBar(
        title: rules.isEmpty ? '' : l.setGlobalRules,
        actions: [
          IskraResetMenuButton(
            confirmText: l.setGlobalRulesResetText,
            onReset: () => notifier.delAll(rules.map((r) => r.id)),
          ),
        ],
      ),
      fab: rules.isEmpty
          ? null
          : IskraFab(
              label: l.setGlobalRulesAdd,
              icon: IskraIcons.plus,
              onPressed: () => _edit(ref),
            ),
      body: rules.isEmpty
          ? ListView(
              children: [
                IskraLargeTitle(l.setGlobalRules),
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: EmptyState(
                    icon: IskraIcons.rules,
                    title: l.setGlobalRulesEmpty,
                    text: l.setGlobalRulesEmptyText,
                    actions: [
                      IskraButton.primary(
                        label: l.setGlobalRulesAdd,
                        icon: IskraIcons.plus,
                        onPressed: () => _edit(ref),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(
                IskraSpace.pageX,
                4,
                IskraSpace.pageX,
                96,
              ),
              header: SetHint(
                l.setGlobalRulesHint,
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              ),
              buildDefaultDragHandles: false,
              itemCount: rules.length,
              onReorder: notifier.order,
              itemBuilder: (_, i) {
                final rule = rules[i];
                return Padding(
                  key: ValueKey(rule.id),
                  padding: const EdgeInsets.only(bottom: IskraSpace.s2),
                  child: IskraCard(
                    child: IskraRow(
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
                      title: rule.value,
                      onTap: () => _edit(ref, rule),
                      trailing: IskraTrailing.widget(
                        IskraIconButton(
                          icon: IskraIcons.trash,
                          tooltip: l.setDelete,
                          variant: IskraIconButtonVariant.muted,
                          onPressed: () => _delete(context, ref, rule),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
