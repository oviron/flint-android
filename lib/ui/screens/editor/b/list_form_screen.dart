import 'package:flint/common/datetime.dart';
import 'package:flint/common/error_text.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/profile_patch.dart';
import 'package:flint/profile_routing/profile_problem.dart';
import 'package:flint/profile_routing/profile_references.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/editor/b/common.dart';
import 'package:flint/ui/screens/editor/b/profile_edit_repo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaml/yaml.dart';

enum _ListMenu { delete }

const _behaviors = ['domain', 'ipcidr', 'classical'];

/// One rule list: its name, where it comes from (a link or entries of its
/// own), what is inside, how many entries the core loaded and where the
/// list is used. Saved with its own «Сохранить».
class ListFormScreen extends ConsumerStatefulWidget {
  final int profileId;

  /// The list to edit; null makes a new one.
  final String? listId;

  const ListFormScreen({super.key, required this.profileId, this.listId});

  @override
  ConsumerState<ListFormScreen> createState() => _ListFormScreenState();
}

class _ListFormScreenState extends ConsumerState<ListFormScreen> {
  RoutingModel? _model;
  RoutingList? _original;
  final _name = TextEditingController();
  final _url = TextEditingController();
  final _entries = TextEditingController();
  bool _fromLink = true;
  String _behavior = 'domain';
  bool _dirty = false;
  bool _saving = false;
  bool _refreshing = false;
  String? _saveError;

  /// The list as the file had it when the form opened.
  Map<String, dynamic>? _entry;

  /// The profile file as read when the form opened.
  String _yaml = '';
  final _errors = <String, String>{};

  /// Why the picked type does not fit; the list is not saved with it.
  String? _kindError;

  ProfileEditRepo get _repo => ref.read(profileEditRepoProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _entries.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final yaml = await _repo.readYaml(widget.profileId);
    final model = RoutingModel.fromYaml(yaml);
    if (!mounted) return;
    final id = widget.listId;
    _entry = id == null ? null : listEntry(yaml, id);
    _yaml = yaml;
    final found = model.lists.where((l) => l.id == widget.listId);
    final list = found.isEmpty ? null : found.first;
    _name.text = list?.name ?? '';
    _url.text = list?.url ?? '';
    _entries.text = list?.payload.join('\n') ?? '';
    setState(() {
      _model = model;
      _original = list;
      _fromLink = list == null || list.kind != ListKind.paste;
      _behavior = _behaviors.contains(list?.behavior)
          ? list!.behavior!
          : 'domain';
    });
  }

  void _touch([VoidCallback? change]) => setState(() {
    change?.call();
    _dirty = true;
  });

  List<String> get _payload => [
    for (final line in _entries.text.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  /// A list kept in a file of the profile (`type: file`): it has no link
  /// and no entries of its own here; only what is inside can change.
  bool get _isFile =>
      _original != null &&
      _original!.kind == ListKind.url &&
      _original!.url == null;

  /// The format the list is saved with; null for a list of its own entries.
  String? get _format => _isFile
      ? _original?.format
      : _fromLink
      ? listFormatFromUrl(_url.text, previous: _original)
      : null;

  /// An MRS file holds domains or addresses: the core does not read one as
  /// a mixed list.
  bool get _mixedMrs => _format == 'mrs' && _behavior == 'classical';

  /// Why [yaml] cannot take the list with the picked type, or null.
  String? _kindBlocked(AppLocalizations l10n, String yaml) {
    final id = _original?.id;
    if (id == null) return null;
    final Object? doc;
    try {
      doc = loadYaml(yaml);
    } on YamlException {
      return null;
    }
    if (doc is! Map) return null;
    final section = listKindBlocker(doc, id, _behavior);
    return section == null
        ? null
        : l10n.edBListKindBlocked(sectionLabel(section));
  }

  Future<bool> _save() async {
    final l10n = AppLocalizations.of(context);
    final m = _model;
    if (m == null || _mixedMrs) return false;
    final original = _original;
    final name = _name.text.trim();
    final id = name == original?.name ? original!.id : listIdFromName(name);
    final url = _url.text.trim();
    final link = _fromLink || _isFile;
    final yaml = await _repo.readYaml(widget.profileId);
    if (!mounted) return false;
    _errors.clear();
    if (name.isEmpty) {
      _errors['name'] = l10n.edBErrName;
    } else if (m.lists.any((l) => l.id == id && l.id != original?.id)) {
      _errors['name'] = l10n.edBErrNameTaken;
    } else if (original != null && id != original.id) {
      final blocker = listRenameBlocker(yaml, original.id);
      if (blocker != null) {
        _errors['name'] = switch (blocker) {
          ScenarioUse(:final scenario) => l10n.edBListRenameBlockedScenario(
            scenario,
          ),
          RuleUse(:final shown) => l10n.edBListRenameBlockedRule(shown),
          _ => l10n.routingDeleteInUse,
        };
      }
    }
    if (_fromLink && !_isFile && url.isEmpty) _errors['url'] = l10n.edBErrLink;
    if (!link && _payload.isEmpty) _errors['entries'] = l10n.edBErrEntries;
    setState(() {});
    if (_errors.isNotEmpty) return false;
    final list = RoutingList(
      id: id,
      name: id,
      kind: link ? ListKind.url : ListKind.paste,
      url: _isFile ? null : (_fromLink ? url : null),
      behavior: _behavior,
      format: _format,
      payload: link ? const [] : _payload,
    );
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final originalId = original?.id;
    // Saved onto the profile as it is at write time; a rename is checked
    // against it again.
    final entry = _entry;
    final result = await _repo.edit(widget.profileId, (current) {
      // The form holds the whole list: a list a subscription update changed
      // since it opened is not written over.
      if (originalId != null &&
          !sameEntry(entry, listEntry(current, originalId))) {
        throw EditRefused(l10n.edBListChangedMeanwhile);
      }
      // The core refuses the profile if DNS or the sniffer use the list and
      // do not take its new type.
      final blocked = _kindBlocked(l10n, current);
      if (blocked != null) throw EditRefused(blocked);
      if (id != originalId &&
          RoutingModel.fromYaml(current).lists.any((l) => l.id == id)) {
        throw EditRefused(l10n.edBErrNameTaken);
      }
      if (originalId != null && id != originalId) {
        if (listRenameBlocker(current, originalId) != null) {
          throw EditRefused(l10n.routingDeleteInUse);
        }
      }
      // Only the list (and, for a rename, the rule lines naming it) changes.
      return patchProfile(
        current,
        before: RoutingModel.fromYaml(current).sectionsToYaml(current),
        after: saveListYaml(
          current,
          list,
          originalId: originalId,
          sectionsOnly: true,
        ),
        renamedLists: {
          if (originalId != null && originalId != id) originalId: id,
        },
      );
    });
    if (!mounted) return false;
    setState(() {
      _saving = false;
      _saveError = editRefusalText(l10n, result);
    });
    if (result.error != null) return false;
    showIskraToast(context, l10n.edBSaved);
    Navigator.of(context).pop();
    return true;
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final original = _original;
    if (original == null) return;
    final id = original.id;
    // A list a rule still names (plain, composite or sub-rule) is not
    // deleted: the rule would point to nothing.
    final use = listUseIn(await _repo.readYaml(widget.profileId), id);
    if (!mounted) return;
    if (use != null) {
      showIskraActionToast(
        context,
        switch (use) {
          ScenarioUse(:final scenario) => l10n.edBListUsedByScenario(scenario),
          RuleUse(:final shown) => l10n.edBListUsedByRule(shown),
          SectionUse(:final section) => l10n.edBBlockedSection(
            sectionLabel(section),
          ),
          _ => l10n.routingDeleteInUse,
        },
        actionLabel: l10n.edBShow,
        onAction: () => showBlockingUse(context, widget.profileId, use),
      );
      return;
    }
    final ok = await showIskraDialog(
      context: context,
      title: l10n.edBDeleteConfirm(original.name),
      icon: IskraIcons.trash,
      confirmLabel: l10n.edBDelete,
      cancelLabel: l10n.actionCancel,
      danger: true,
    );
    if (!ok || !mounted) return;
    final deleted = await writeUndoableYaml(
      context,
      _repo,
      widget.profileId,
      change: (current) {
        if (listUseIn(current, id) != null) {
          throw EditRefused(l10n.routingDeleteInUse);
        }
        return patchProfile(
          current,
          before: RoutingModel.fromYaml(current).sectionsToYaml(current),
          after: RoutingModel.fromYaml(
            current,
          ).removeList(id).sectionsToYaml(current),
        );
      },
      message: () => l10n.edBDeleted(original.name),
    );
    if (deleted && mounted) Navigator.of(context).pop();
  }

  Future<void> _loadFile() async {
    final String? text;
    try {
      text = await _repo.pickTextFile();
    } catch (e) {
      if (mounted) showIskraToast(context, errorText(e));
      return;
    }
    if (text == null || !mounted) return;
    _entries.text = text.trim();
    _touch(() => _errors.remove('entries'));
  }

  Future<void> _refresh(ExternalProvider provider) async {
    setState(() => _refreshing = true);
    final error = await _repo.updateRuleProvider(provider);
    if (!mounted) return;
    setState(() => _refreshing = false);
    if (error.isNotEmpty) showCoreRefusal(context, error);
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

  String _usage(AppLocalizations l10n, List<ListUse> uses, String id) {
    if (uses.isEmpty) {
      // The same reading as the delete check: rules the model keeps raw
      // (spacing, composites) and DNS or sniffer settings count too.
      return switch (listUseIn(_yaml, id)) {
        RuleUse(:final shown) => l10n.edBUsedInRule(shown),
        ScenarioUse(:final scenario) => l10n.edBDestScenario(scenario),
        SectionUse(:final section) => sectionLabel(section),
        _ => l10n.edBNotUsed,
      };
    }
    final first = uses.first;
    final dest = first.dest == null
        ? first.policy ?? ''
        : destinationLabel(l10n, first.dest!);
    final text = first.scenario == null
        ? l10n.edBUsedInRules(dest)
        : l10n.edBUsedInScenario(first.scenario!, dest);
    return uses.length == 1 ? text : l10n.edBUsedMore(text, uses.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = _model;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: IskraScaffold(
        appBar: IskraAppBar(
          title: _original == null ? l10n.edBNewList : l10n.edBListTitle,
          subtitle: l10n.edBListSubtitle(profileLabel(ref, widget.profileId)),
          actions: [
            if (_original != null)
              IskraMenuButton<_ListMenu>(
                tooltip: l10n.actionMore,
                items: [
                  IskraMenuItem(
                    value: _ListMenu.delete,
                    label: l10n.edBDelete,
                    icon: IskraIcons.trash,
                    danger: true,
                  ),
                ],
                onSelected: (_) => _delete(),
              ),
          ],
        ),
        bottom: IskraDock(
          children: [
            IskraButton.primary(
              label: l10n.actionSave,
              large: true,
              busy: _saving,
              onPressed: m == null || _saving || _kindError != null || _mixedMrs
                  ? null
                  : _save,
            ),
          ],
        ),
        body: m == null ? const EditorLoading() : _form(l10n, m),
      ),
    );
  }

  Widget _form(AppLocalizations l10n, RoutingModel m) {
    final original = _original;
    final hint = switch (_behavior) {
      'ipcidr' => l10n.edBContentsIpHint,
      'classical' => l10n.edBContentsMixedHint,
      _ => l10n.edBContentsDomainsHint,
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        IskraSpace.s1,
        IskraSpace.pageX,
        IskraSpace.s6,
      ),
      children: [
        SaveErrorCard(_saveError, profileId: widget.profileId),
        IskraTextField(
          label: l10n.edBFieldName,
          controller: _name,
          mono: true,
          error: _errors['name'],
          onChanged: (_) => _touch(() => _errors.remove('name')),
        ),
        SectionHeader(l10n.edBListSource),
        if (_isFile)
          IskraCardList(
            children: [
              IskraRow(
                icon: IskraIcons.file,
                title: l10n.edBListLocalFile,
                subtitle: l10n.edBListLocalFileHint,
              ),
            ],
          )
        else
          IskraSegmented<bool>(
            segments: [
              IskraSegment(
                value: true,
                label: l10n.edBListByLink,
                icon: IskraIcons.link,
              ),
              IskraSegment(
                value: false,
                label: l10n.edBListFromFile,
                icon: IskraIcons.file,
              ),
            ],
            value: _fromLink,
            onChanged: (v) => _touch(() => _fromLink = v),
          ),
        const SizedBox(height: IskraSpace.s3),
        if (_isFile)
          const SizedBox.shrink()
        else if (_fromLink)
          IskraTextField(
            label: l10n.edBListLink,
            controller: _url,
            mono: true,
            hint: 'https://',
            error: _errors['url'],
            keyboardType: TextInputType.url,
            onChanged: (_) => _touch(() => _errors.remove('url')),
          )
        else ...[
          IskraTextField(
            label: l10n.edBListEntries,
            controller: _entries,
            mono: true,
            maxLines: 8,
            helper: l10n.edBListEntriesHint,
            error: _errors['entries'],
            onChanged: (_) => _touch(() => _errors.remove('entries')),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: IskraButton.text(
              label: l10n.edBListLoadFile,
              icon: IskraIcons.file,
              onPressed: _loadFile,
            ),
          ),
        ],
        SectionHeader(l10n.edBListContents),
        IskraSegmented<String>(
          segments: [
            IskraSegment(value: 'domain', label: l10n.edBContentsDomains),
            const IskraSegment(value: 'ipcidr', label: 'IP'),
            IskraSegment(value: 'classical', label: l10n.edBContentsMixed),
          ],
          value: _behavior,
          hint: hint,
          onChanged: (v) => _touch(() {
            _behavior = v;
            _kindError = _kindBlocked(l10n, _yaml);
          }),
        ),
        if (_mixedMrs ? l10n.edBListMixedMrs : _kindError case final error?)
          Padding(
            padding: const EdgeInsets.only(top: IskraSpace.s1),
            child: Text(
              error,
              style: IskraType.caption.copyWith(color: context.iskra.danger),
            ),
          ),
        if (original != null) ...[
          const SizedBox(height: IskraSpace.s4),
          IskraCardList(
            children: [
              _statsRow(l10n, original),
              IskraRow(
                icon: IskraIcons.route,
                title: l10n.edBUsed,
                subtitle: _usage(l10n, listUses(m, original.id), original.id),
                trailing: const IskraTrailing.chevron(),
                onTap: () =>
                    IskraRoutes.openRulesEditor(context, widget.profileId),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _statsRow(AppLocalizations l10n, RoutingList list) {
    if (list.kind == ListKind.paste) {
      return IskraRow(
        icon: IskraIcons.list,
        title: l10n.edBEntryCount(list.payload.length),
      );
    }
    final active = ref.watch(currentProfileIdProvider) == widget.profileId;
    final loaded = ref
        .watch(providersProvider)
        .where((p) => p.name == list.id && p.type == 'Rule');
    final provider = active && loaded.isNotEmpty ? loaded.first : null;
    if (provider == null) {
      return IskraRow(icon: IskraIcons.list, title: l10n.edBListNotLoaded);
    }
    return IskraRow(
      icon: IskraIcons.list,
      title: l10n.edBEntryCount(provider.count),
      subtitle: l10n.edBUpdatedAgo(provider.updateAt.lastUpdateTimeDesc),
      trailing: IskraTrailing.widget(
        _refreshing
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: IskraSpinner(small: true),
              )
            : IskraIconButton(
                icon: IskraIcons.refresh,
                tooltip: l10n.edBRefreshList,
                variant: IskraIconButtonVariant.tonal,
                onPressed: () => _refresh(provider),
              ),
      ),
    );
  }
}
