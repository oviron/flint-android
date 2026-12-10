import 'dart:async';

import 'package:flint/core/interface.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/node_draft.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/profile/common.dart';
import 'package:flint/ui/screens/editor/profile/profile_edit_repo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flint/ui/screens/editor/common/common.dart';

enum _GroupMenu { duplicate, delete }

/// A group as a form: name, how it picks a node, where the nodes come from,
/// the members, and «Точнее» (health check). ⋮ holds Дублировать and
/// Удалить; a group something still points to is not deleted.
class GroupFormScreen extends ConsumerStatefulWidget {
  final int profileId;

  /// The group to edit; null makes a new one.
  final String? groupName;

  const GroupFormScreen({super.key, required this.profileId, this.groupName});

  @override
  ConsumerState<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends ConsumerState<GroupFormScreen>
    with FormSave {
  RoutingModel? _model;
  SmartGroup? _initial;
  final _name = TextEditingController();
  final _filter = TextEditingController();
  final _interval = TextEditingController();
  final _url = TextEditingController();
  final _tolerance = TextEditingController();
  GroupBehavior _behavior = GroupBehavior.autoFastest;
  bool _fromSub = false;

  /// The source when the form opened. A group can take both picked nodes
  /// and a subscription; only switching the source drops the other one.
  bool _initialFromSub = false;
  List<String> _members = [];
  List<String> _use = [];
  bool? _lazy;
  bool _hidden = false;
  bool _fineOpen = false;
  bool _dirty = false;
  String? _nameError;

  /// The group as the file had it when the form opened.
  Map<String, dynamic>? _entry;

  /// The core's verdicts on the filters typed, by text: '' when it compiles
  /// one, [coreNoReply] when it did not answer.
  final _filterVerdicts = <String, String>{};
  Timer? _filterCheck;
  static const _filterPause = Duration(milliseconds: 400);

  ProfileEditRepo get _repo => ref.read(profileEditRepoProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _filterCheck?.cancel();
    for (final c in [_name, _filter, _interval, _url, _tolerance]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final yaml = await _repo.readYaml(widget.profileId);
    final model = RoutingModel.fromYaml(yaml);
    if (!mounted) return;
    final name = widget.groupName;
    _entry = name == null ? null : groupEntry(yaml, name);
    final found = model.groups.whereType<SmartGroup>().where(
      (g) => g.name == widget.groupName,
    );
    // A new group starts with every node; the person removes what does not
    // belong.
    final g = found.isNotEmpty
        ? found.first
        : SmartGroup(
            name: '',
            behavior: GroupBehavior.autoFastest,
            members: [
              for (final s in model.servers)
                if (s is NodeSource) s.name,
            ],
          );
    _name.text = g.name;
    _filter.text = g.filter ?? '';
    _interval.text = g.interval?.toString() ?? '';
    _url.text = g.url ?? '';
    _tolerance.text = g.tolerance?.toString() ?? '';
    setState(() {
      _model = model;
      _initial = found.isNotEmpty ? g : null;
      _behavior = g.behavior;
      _members = List.of(g.members);
      _use = List.of(g.use);
      _fromSub = g.use.isNotEmpty;
      _initialFromSub = _fromSub;
      _lazy = g.lazy;
      _hidden = g.hidden;
    });
    unawaited(_checkFilter());
  }

  void _touch(VoidCallback change) => setState(() {
    change();
    _dirty = true;
  });

  bool get _switched => _fromSub != _initialFromSub;

  /// A group that takes every proxy by itself (`include-all*`, usually with
  /// a filter): it needs no listed nodes and keeps its filter.
  bool get _takesAll => _initial != null && groupIncludesAll(_initial!);

  /// Whether the group keeps its filter.
  bool get _keepsFilter => _fromSub || _takesAll;

  /// What the core said of the filter as typed: null while it is asked.
  String? get _filterVerdict {
    final filter = _filter.text.trim();
    return filter.isEmpty ? '' : _filterVerdicts[filter];
  }

  /// The filter is saved and the core said it does not compile it. One it
  /// did not answer about leaves «Сохранить» on: that asks it again.
  bool get _badFilter =>
      _keepsFilter &&
      _filterVerdict != null &&
      _filterVerdict != '' &&
      _filterVerdict != coreNoReply;

  String? _filterError(AppLocalizations l10n) => !_keepsFilter
      ? null
      : switch (_filterVerdict) {
          null || '' => null,
          coreNoReply => l10n.edBErrFilterUnchecked,
          _ => l10n.edBErrFilter,
        };

  // The core is asked once typing pauses; the field says what it answered.
  void _filterTyped() {
    _touch(() {});
    _filterCheck?.cancel();
    _filterCheck = Timer(_filterPause, () => unawaited(_checkFilter()));
  }

  // The core's verdict on the filter as typed, asked again after no reply.
  Future<String> _checkFilter() async {
    final filter = _filter.text.trim();
    if (filter.isEmpty) return '';
    final known = _filterVerdicts[filter];
    if (known != null && known != coreNoReply) return known;
    final verdict = await _repo.validateFilter(filter);
    if (mounted) setState(() => _filterVerdicts[filter] = verdict);
    return verdict;
  }

  SmartGroup _build(String name) {
    final filter = _filter.text.trim();
    final url = _url.text.trim();
    final healthCheck = _behavior != GroupBehavior.manual;
    return SmartGroup(
      name: name,
      behavior: _behavior,
      members: _fromSub && _switched ? const [] : List.of(_members),
      use: !_fromSub && _switched ? const [] : List.of(_use),
      filter: (_fromSub || _takesAll) && filter.isNotEmpty ? filter : null,
      interval: int.tryParse(_interval.text.trim()),
      lazy: _lazy,
      url: healthCheck && url.isNotEmpty ? url : null,
      hidden: _hidden,
      tolerance: _behavior == GroupBehavior.autoFastest
          ? int.tryParse(_tolerance.text.trim())
          : null,
      extra: _initial?.extra ?? const {},
    );
  }

  Future<bool> _save() async {
    final l10n = AppLocalizations.of(context);
    final m = _model;
    if (m == null) return false;
    // A filter the core did not take is not saved: a bad one ends it.
    _filterCheck?.cancel();
    if (_keepsFilter && await _checkFilter() != '') return false;
    if (!mounted) return false;
    final name = _name.text.trim();
    final original = _initial?.name;
    String? nameError;
    if (name.isEmpty) {
      nameError = l10n.edBErrName;
    } else if (takenNames(m, except: original).contains(name)) {
      nameError = l10n.edBErrNameTaken;
    }
    setState(() => _nameError = nameError);
    if (nameError != null) return false;
    // A group that takes every proxy by itself (`include-all*`) needs no
    // listed nodes or subscription.
    if (!_takesAll && (_fromSub ? _use.isEmpty : _members.isEmpty)) {
      showIskraToast(
        context,
        _fromSub ? l10n.edBErrNoSubscription : l10n.edBErrNoMembers,
        icon: IskraIcons.warning,
        tone: IskraTone.warn,
      );
      return false;
    }
    final group = _build(name);
    // Saved onto the profile as it is at write time, so changes made
    // elsewhere meanwhile are kept; the name is checked against it again.
    final entry = _entry;
    return saveEdit(
      () => editModel(
        _repo,
        widget.profileId,
        (current) {
          if (takenNames(current, except: original).contains(name)) {
            throw EditRefused(l10n.edBErrNameTaken);
          }
          return saveGroup(current, group, original: original);
        },
        check: (yaml) {
          // The form holds the whole group: a group a subscription update
          // changed since it opened is not written over.
          if (original != null &&
              !sameEntry(entry, groupEntry(yaml, original))) {
            throw EditRefused(l10n.edBGroupChangedMeanwhile);
          }
        },
        renamed: {if (original != null && original != name) original: name},
      ),
    );
  }

  Future<void> _onMenu(_GroupMenu item) async {
    final l10n = AppLocalizations.of(context);
    final name = _initial?.name;
    if (name == null) return;
    final repo = _repo;
    switch (item) {
      case _GroupMenu.duplicate:
        String? copyName;
        await writeUndoable(
          context,
          repo,
          widget.profileId,
          change: (m, _) {
            final copy = duplicateGroup(m, name);
            copyName = copy?.name;
            return copy?.model;
          },
          message: () => l10n.edBDuplicated(copyName ?? name),
        );
      case _GroupMenu.delete:
        final deleted = await deleteFromProfile(
          context,
          repo,
          widget.profileId,
          name: name,
          group: true,
        );
        if (deleted && mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _leave() async {
    final choice = await showSaveChangesDialog(context);
    if (!mounted || choice == null) return;
    if (choice == SaveChoice.save) {
      await _save();
    } else {
      Navigator.of(context).pop();
    }
  }

  // What a member is: a node by its type, a group, or a built-in way out.
  String? _memberHint(AppLocalizations l10n, RoutingModel m, String name) {
    final node = m.servers.whereType<NodeSource>().where((s) => s.name == name);
    if (node.isNotEmpty) return nodeSummary(node.first.proxy);
    if (m.groups.any((g) => g.name == name)) return l10n.edBGroupMember;
    return switch (name) {
      'DIRECT' => l10n.routeDirect,
      'REJECT' || 'REJECT-DROP' => l10n.routeBlock,
      _ => null,
    };
  }

  Future<void> _addMember(AppLocalizations l10n, RoutingModel m) async {
    final self = _initial?.name;
    final circular = self == null
        ? const <String>{}
        : groupsContaining(m, self);
    final options = <(String, String)>[
      for (final s in m.servers)
        if (s is NodeSource && !_members.contains(s.name)) (s.name, s.name),
      for (final g in m.groups)
        if (g.name != self &&
            !circular.contains(g.name) &&
            !_members.contains(g.name))
          (g.name, '${g.name} · ${l10n.edBGroupMember}'),
    ];
    if (options.isEmpty) {
      showIskraToast(context, l10n.edBNothingToAdd, icon: IskraIcons.info);
      return;
    }
    final picked = await showChoiceSheet<String>(
      context,
      title: l10n.edBAddToGroup,
      options: options,
    );
    if (picked != null) _touch(() => _members.add(picked));
  }

  Future<void> _addSubscription(AppLocalizations l10n, RoutingModel m) async {
    final options = <(String, String)>[
      for (final s in m.servers)
        if (s is SubscriptionSource && !_use.contains(s.name)) (s.name, s.name),
    ];
    if (options.isEmpty) {
      showIskraToast(context, l10n.edBNoSubscriptions, icon: IskraIcons.info);
      return;
    }
    final picked = await showChoiceSheet<String>(
      context,
      title: l10n.edBAddSubscription,
      options: options,
    );
    if (picked != null) _touch(() => _use.add(picked));
  }

  String _modeHint(AppLocalizations l10n) => switch (_behavior) {
    GroupBehavior.autoFastest => l10n.edBModeAutoHint,
    GroupBehavior.failover => l10n.edBModeFallbackHint,
    GroupBehavior.manual => l10n.edBModeManualHint,
  };

  String? _fineSummary(AppLocalizations l10n) {
    if (_behavior == GroupBehavior.manual) {
      return _hidden ? l10n.routingGroupHidden : null;
    }
    final seconds = int.tryParse(_interval.text.trim());
    return seconds == null ? l10n.edBCheckDefault : l10n.edBCheckEvery(seconds);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = _model;
    final title = _name.text.trim().isNotEmpty
        ? _name.text.trim()
        : (widget.groupName ?? l10n.edBNewGroup);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: IskraScaffold(
        appBar: IskraAppBar(
          title: title,
          subtitle: l10n.edBGroupSubtitle(profileLabel(ref, widget.profileId)),
          actions: [
            if (_initial != null)
              IskraMenuButton<_GroupMenu>(
                tooltip: l10n.edBGroupMenu,
                items: [
                  IskraMenuItem(
                    value: _GroupMenu.duplicate,
                    label: l10n.edBDuplicate,
                    icon: IskraIcons.copy,
                  ),
                  IskraMenuItem(
                    value: _GroupMenu.delete,
                    label: l10n.edBDelete,
                    icon: IskraIcons.trash,
                    danger: true,
                  ),
                ],
                onSelected: _onMenu,
              ),
          ],
        ),
        bottom: IskraDock(
          children: [
            IskraButton.primary(
              label: l10n.actionSave,
              large: true,
              busy: saving,
              onPressed: m == null || saving || _badFilter ? null : _save,
            ),
          ],
        ),
        body: m == null ? const EditorLoading() : _form(l10n, m),
      ),
    );
  }

  Widget _form(AppLocalizations l10n, RoutingModel m) {
    final t = context.iskra;
    final healthCheck = _behavior != GroupBehavior.manual;
    final fine = _fineSummary(l10n);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        IskraSpace.s1,
        IskraSpace.pageX,
        IskraSpace.s6,
      ),
      children: [
        SaveErrorCard(saveError, profileId: widget.profileId),
        IskraTextField(
          label: l10n.edBFieldName,
          controller: _name,
          error: _nameError,
          onChanged: (_) => _touch(() => _nameError = null),
        ),
        SectionHeader(l10n.edBHowToPick),
        IskraSegmented<GroupBehavior>(
          segments: [
            IskraSegment(
              value: GroupBehavior.autoFastest,
              label: l10n.edBModeAuto,
            ),
            IskraSegment(
              value: GroupBehavior.failover,
              label: l10n.edBModeFallback,
            ),
            IskraSegment(
              value: GroupBehavior.manual,
              label: l10n.edBModeManual,
            ),
          ],
          value: _behavior,
          hint: _modeHint(l10n),
          onChanged: (b) => _touch(() => _behavior = b),
        ),
        SectionHeader(l10n.edBNodesTitle),
        IskraSegmented<bool>(
          segments: [
            IskraSegment(value: false, label: l10n.edBSourcePick),
            IskraSegment(value: true, label: l10n.edBSourceSubscription),
          ],
          value: _fromSub,
          onChanged: (v) => _touch(() => _fromSub = v),
        ),
        const SizedBox(height: IskraSpace.s3),
        if (!_fromSub)
          IskraCardList(
            children: [
              for (final name in _members)
                IskraRow(
                  title: name,
                  subtitle: _memberHint(l10n, m, name),
                  wrapTitle: false,
                  trailing: IskraTrailing.widget(
                    IskraIconButton(
                      icon: IskraIcons.close,
                      tooltip: l10n.edBRemoveFromGroup(name),
                      variant: IskraIconButtonVariant.muted,
                      onPressed: () => _touch(() => _members.remove(name)),
                    ),
                  ),
                ),
              IskraRow(
                leading: IskraIcon(IskraIcons.plus, color: t.accentText),
                title: l10n.edBAddNode,
                onTap: () => _addMember(l10n, m),
              ),
            ],
          ),
        if (!_fromSub && _takesAll) ...[
          const SizedBox(height: IskraSpace.s3),
          IskraTextField(
            label: l10n.routingGroupFilter,
            hint: l10n.routingGroupFilterHint,
            controller: _filter,
            mono: true,
            error: _filterError(l10n),
            onChanged: (_) => _filterTyped(),
          ),
        ],
        if (_fromSub) ...[
          IskraCardList(
            children: [
              for (final name in _use)
                IskraRow(
                  title: name,
                  wrapTitle: false,
                  trailing: IskraTrailing.widget(
                    IskraIconButton(
                      icon: IskraIcons.close,
                      tooltip: l10n.edBRemoveFromGroup(name),
                      variant: IskraIconButtonVariant.muted,
                      onPressed: () => _touch(() => _use.remove(name)),
                    ),
                  ),
                ),
              IskraRow(
                leading: IskraIcon(IskraIcons.plus, color: t.accentText),
                title: l10n.edBAddSubscription,
                onTap: () => _addSubscription(l10n, m),
              ),
            ],
          ),
          // A group with both sources keeps its picked nodes too.
          if (!_switched && _members.isNotEmpty) ...[
            SectionHeader(l10n.edBAlsoNodes),
            IskraCardList(
              children: [
                for (final name in _members)
                  IskraRow(
                    title: name,
                    subtitle: _memberHint(l10n, m, name),
                    wrapTitle: false,
                    trailing: IskraTrailing.widget(
                      IskraIconButton(
                        icon: IskraIcons.close,
                        tooltip: l10n.edBRemoveFromGroup(name),
                        variant: IskraIconButtonVariant.muted,
                        onPressed: () => _touch(() => _members.remove(name)),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: IskraSpace.s3),
          IskraTextField(
            label: l10n.routingGroupFilter,
            hint: l10n.routingGroupFilterHint,
            controller: _filter,
            mono: true,
            error: _filterError(l10n),
            onChanged: (_) => _filterTyped(),
          ),
        ],
        const SizedBox(height: IskraSpace.s3),
        IskraCardList(
          children: [
            IskraRow(
              title: l10n.edBFineTune,
              subtitle: fine,
              onTap: () => setState(() => _fineOpen = !_fineOpen),
              trailing: IskraTrailing.widget(
                IskraIcon(
                  _fineOpen ? IskraIcons.chevronUp : IskraIcons.chevronDown,
                  size: 20,
                  color: t.text3,
                ),
              ),
            ),
            if (_fineOpen) ...[
              if (healthCheck) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Column(
                    spacing: IskraSpace.s3,
                    children: [
                      IskraTextField(
                        label: l10n.routingGroupInterval,
                        controller: _interval,
                        mono: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => _touch(() {}),
                      ),
                      IskraTextField(
                        label: l10n.routingGroupTestUrl,
                        hint: defaultGroupTestUrl,
                        controller: _url,
                        mono: true,
                        keyboardType: TextInputType.url,
                        onChanged: (_) => _touch(() {}),
                      ),
                      if (_behavior == GroupBehavior.autoFastest)
                        IskraTextField(
                          label: l10n.routingGroupTolerance,
                          controller: _tolerance,
                          mono: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (_) => _touch(() {}),
                        ),
                    ],
                  ),
                ),
                IskraRow(
                  title: l10n.routingGroupLazy,
                  trailing: IskraTrailing.switcher(
                    value: _lazy ?? true,
                    onChanged: (v) => _touch(() => _lazy = v),
                  ),
                ),
              ],
              IskraRow(
                title: l10n.routingGroupHidden,
                trailing: IskraTrailing.switcher(
                  value: _hidden,
                  onChanged: (v) => _touch(() => _hidden = v),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
