import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flint/network_rules/probe.dart';
import 'package:flint/providers/location_permission.dart';
import 'package:flint/providers/network_rules.dart';
import 'package:flint/providers/network_state.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/recent_ssids.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'net_rule_draft.dart';
import 'net_rules_permission.dart';

/// A profile's name, or `#id` when it has none or is gone.
String profileName(List<Profile> profiles, int id) {
  final profile = profiles.where((p) => p.id == id).firstOrNull;
  return profile == null || profile.label.isEmpty ? '#$id' : profile.label;
}

/// A condition in words: «AZATOTH HOME», «Мобильная сеть», «не Любая Wi-Fi».
String conditionLabel(
  AppLocalizations l,
  NetworkCondition c,
  List<Profile> profiles,
) => switch (c) {
  Not(:final inner) => l.setNetNot(conditionLabel(l, inner, profiles)),
  WifiNamed(:final ssid, :final match) => switch (match) {
    WifiMatch.exact => ssid,
    WifiMatch.prefix => '$ssid…',
    WifiMatch.contains => '…$ssid…',
  },
  AnyWifi() => l.networkRulesConditionAnyWifi,
  AnyCellular() => l.networkRulesConditionAnyCellular,
  AnyEthernet() => l.networkRulesConditionAnyEthernet,
  ProfileIs(:final profileId) => l.setNetProfileIs(
    profileName(profiles, profileId),
  ),
};

IskraIcons conditionIcon(NetworkCondition c) => switch (c) {
  Not(:final inner) => conditionIcon(inner),
  WifiNamed() || AnyWifi() => IskraIcons.wifi,
  AnyCellular() => IskraIcons.cellular,
  AnyEthernet() => IskraIcons.link,
  ProfileIs() => IskraIcons.layers,
};

/// Opens the rule editor; [initial] edits a stored rule.
Future<void> showNetRuleSheet(
  BuildContext context, {
  NetworkRule? initial,
  int? number,
}) async {
  final l = AppLocalizations.of(context);
  // The draft lives outside the sheet: a nested page replaces the form, and
  // what was entered must be there when the form comes back.
  // Shared by every page of the sheet: while the rule is written nothing in
  // the sheet can save it again or open another page.
  final saving = ValueNotifier(false);
  final draft = ValueNotifier(
    initial == null
        ? const NetRuleDraft()
        : NetRuleDraft.of(
            initial,
            profiles: ProviderScope.containerOf(
              context,
              listen: false,
            ).read(profilesProvider),
          ),
  );
  try {
    await showIskraSheet<void>(
      context: context,
      title: initial == null ? l.setNetRuleNew : l.setNetRuleN(number ?? 0),
      builder: (_) =>
          NetRuleForm(initial: initial, draft: draft, saving: saving),
    );
  } finally {
    draft.dispose();
    saving.dispose();
  }
}

/// The body of the rule sheet: name, conditions, VPN and profile.
class NetRuleForm extends ConsumerStatefulWidget {
  final NetworkRule? initial;
  final ValueNotifier<NetRuleDraft> draft;
  final ValueNotifier<bool> saving;

  const NetRuleForm({
    super.key,
    this.initial,
    required this.draft,
    required this.saving,
  });

  @override
  ConsumerState<NetRuleForm> createState() => _NetRuleFormState();
}

class _NetRuleFormState extends ConsumerState<NetRuleForm> {
  late final ValueNotifier<NetRuleDraft> _holder = widget.draft;
  late final _name = TextEditingController(text: _draft.name);

  NetRuleDraft get _draft => _holder.value;

  late final ValueNotifier<bool> _savingHolder = widget.saving;

  bool get _saving => _savingHolder.value;

  @override
  void initState() {
    super.initState();
    _holder.addListener(_changed);
    _savingHolder.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _holder.removeListener(_changed);
    _savingHolder.removeListener(_changed);
    _name.dispose();
    super.dispose();
  }

  void _set(NetRuleDraft next) => _holder.value = next;

  Future<void> _save() async {
    if (_saving) return;
    final saving = _savingHolder;
    saving.value = true;
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    final rule = _draft.toRule(
      initial: widget.initial,
      profiles: ref.read(profilesProvider),
    );
    final repo = ref.read(networkRulesRepoProvider.notifier);
    try {
      if (widget.initial == null) {
        await repo.add(rule);
      } else {
        await repo.update(rule);
      }
    } catch (_) {
      saving.value = false;
      rethrow;
    }
    // Closed from here even if this page is gone; only if the sheet is still
    // the top route, so a sheet dismissed meanwhile does not take the page.
    if (route?.isCurrent ?? false) navigator.pop();
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await showIskraDialog(
      context: context,
      icon: IskraIcons.trash,
      title: l.networkRulesConfirmDelete,
      confirmLabel: l.setDelete,
      danger: true,
    );
    if (!ok || !mounted) return;
    await ref
        .read(networkRulesRepoProvider.notifier)
        .delete(widget.initial!.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _addWifi(NetworkCondition condition) async {
    if (_saving) return;
    if (!await ensureLocationForSsid(context, ref) || !mounted) return;
    _set(_draft.add(condition));
  }

  void _openCondition([int? index]) {
    if (_saving) return;
    final l = AppLocalizations.of(context);
    final sheet = IskraSheet.of(context);
    final current = index == null ? null : _draft.conditions[index];
    void done(NetworkCondition c) {
      final list = [..._draft.conditions];
      if (index == null) {
        if (!list.contains(c)) list.add(c);
      } else {
        list[index] = c;
      }
      _set(_draft.copyWith(conditions: list));
      sheet.pop<void>();
    }

    final inner = current is Not ? current.inner : current;
    if (inner is WifiNamed) {
      sheet.push(
        IskraSheetPage(
          title: l.setNetKindWifiNamed,
          builder: (_) => _WifiPage(initial: current, onDone: done),
        ),
      );
      return;
    }
    sheet.push(
      IskraSheetPage(
        title: l.setNetConditionTitle,
        builder: (_) => _ConditionPage(initial: current, onDone: done),
      ),
    );
  }

  Future<void> _pickProfile() async {
    if (_saving) return;
    final l = AppLocalizations.of(context);
    IskraSheet.of(context).push(
      IskraSheetPage(
        title: l.setNetProfile,
        builder: (ctx) => _ProfilePicker(
          selected: _draft.profileId,
          withKeep: true,
          onPick: (id) {
            _set(_draft.copyWith(profileId: () => id));
            IskraSheet.of(ctx).pop<void>();
          },
        ),
      ),
    );
  }

  String? _problemText(AppLocalizations l, NetRuleProblem? problem) =>
      switch (problem) {
        null => null,
        NetRuleProblem.noConditions => l.setNetProblemNoConditions,
        NetRuleProblem.emptySsid => l.setNetProblemNoConditions,
        NetRuleProblem.noop => l.setNetProblemNoop,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.iskra;
    final profiles = ref.watch(profilesProvider);
    final hasLocation =
        ref.watch(locationPermissionProvider) ==
        LocationPermissionState.granted;
    final here = conditionForNetwork(ref.watch(currentNetworkSnapshotProvider));
    final problem = _draft.problem;
    final profileId = validProfileId(_draft.profileId, profiles);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: IskraSpace.s3,
      children: [
        IskraTextField(
          label: l.setNetRuleName,
          hint: l.setNetRuleNameHint,
          controller: _name,
          onChanged: (v) => _set(_draft.copyWith(name: v)),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                IskraType.upper(l.setNetIf),
                style: IskraType.label.copyWith(color: t.text2),
              ),
            ),
            SizedBox(
              width: 148,
              child: IskraSegmented<NetworkMatchMode>(
                segments: [
                  IskraSegment(value: NetworkMatchMode.any, label: l.setNetOr),
                  IskraSegment(value: NetworkMatchMode.all, label: l.setNetAnd),
                ],
                value: _draft.matchMode,
                onChanged: (m) => _set(_draft.copyWith(matchMode: m)),
              ),
            ),
          ],
        ),
        Wrap(
          spacing: IskraSpace.s2,
          runSpacing: IskraSpace.s2,
          children: [
            for (var i = 0; i < _draft.conditions.length; i++)
              IskraChip.removable(
                label: conditionLabel(l, _draft.conditions[i], profiles),
                icon: _isWifi(_draft.conditions[i]) && !hasLocation
                    ? IskraIcons.warning
                    : conditionIcon(_draft.conditions[i]),
                onTap: () => _openCondition(i),
                onRemove: () => _set(
                  _draft.copyWith(
                    conditions: [..._draft.conditions]..removeAt(i),
                  ),
                ),
              ),
            IskraChip.add(
              label: l.setNetAddCondition,
              onTap: () => _openCondition(),
            ),
            if (here != null && !_draft.conditions.contains(here))
              IskraChip.add(
                label: l.setNetThisNetwork(conditionLabel(l, here, profiles)),
                onTap: () =>
                    here is WifiNamed ? _addWifi(here) : _set(_draft.add(here)),
              ),
          ],
        ),
        SetHintText(l.setNetMatchHint),
        Text(
          IskraType.upper(l.setNetVpn),
          style: IskraType.label.copyWith(color: t.text2),
        ),
        IskraSegmented<NetworkVpnMode>(
          segments: [
            IskraSegment(value: NetworkVpnMode.turnOn, label: l.setNetTurnOn),
            IskraSegment(value: NetworkVpnMode.turnOff, label: l.setNetTurnOff),
            IskraSegment(value: NetworkVpnMode.leave, label: l.setNetLeave),
          ],
          value: _draft.vpn,
          onChanged: (v) => _set(_draft.copyWith(vpn: v)),
        ),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setNetProfile,
              trailing: IskraTrailing.value(
                profileId == null
                    ? l.setNetProfileKeep
                    : profileName(profiles, profileId),
              ),
              onTap: _pickProfile,
            ),
          ],
        ),
        if (problem != null && _draft.conditions.isNotEmpty)
          Text(
            _problemText(l, problem)!,
            style: IskraType.caption.copyWith(color: t.warn),
          ),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: IskraSpace.s2,
          runSpacing: IskraSpace.s2,
          children: [
            if (widget.initial != null)
              IskraButton.text(
                label: l.setDelete,
                icon: IskraIcons.trash,
                onPressed: _saving ? null : _delete,
              ),
            IskraButton.text(
              label: l.actionCancel,
              onPressed: () => Navigator.of(context).pop(),
            ),
            IskraButton.primary(
              label: l.actionSave,
              busy: _saving,
              onPressed: problem == null && !_saving ? _save : null,
            ),
          ],
        ),
      ],
    );
  }

  // Only a Wi-Fi name needs location access; «any Wi-Fi» does not.
  bool _isWifi(NetworkCondition c) {
    final inner = c is Not ? c.inner : c;
    return inner is WifiNamed;
  }
}

/// A hint line inside a sheet.
class SetHintText extends StatelessWidget {
  final String text;

  const SetHintText(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: IskraSpace.s1),
    child: Text(
      text,
      style: IskraType.caption.copyWith(color: context.iskra.text2),
    ),
  );
}

enum _Kind { wifiNamed, anyWifi, cellular, ethernet, profile }

/// Picks a kind of condition, or edits one that is not a named Wi-Fi.
class _ConditionPage extends ConsumerStatefulWidget {
  final NetworkCondition? initial;
  final ValueChanged<NetworkCondition> onDone;

  const _ConditionPage({required this.initial, required this.onDone});

  @override
  ConsumerState<_ConditionPage> createState() => _ConditionPageState();
}

class _ConditionPageState extends ConsumerState<_ConditionPage> {
  late bool _negated = widget.initial is Not;

  NetworkCondition get _inner {
    final c = widget.initial!;
    return c is Not ? c.inner : c;
  }

  NetworkCondition _wrap(NetworkCondition c) => _negated ? Not(c) : c;

  void _pick(_Kind kind) {
    final l = AppLocalizations.of(context);
    final sheet = IskraSheet.of(context);
    // A nested page replaces this one, so what it needs is taken now.
    final onDone = widget.onDone;
    final negated = _negated;
    NetworkCondition wrap(NetworkCondition c) => negated ? Not(c) : c;
    switch (kind) {
      case _Kind.wifiNamed:
        sheet.push(
          IskraSheetPage(
            title: l.setNetKindWifiNamed,
            builder: (_) => _WifiPage(
              initial: null,
              initialNegated: negated,
              onDone: (c) {
                sheet.pop<void>();
                onDone(c);
              },
            ),
          ),
        );
      case _Kind.anyWifi:
        widget.onDone(_wrap(const AnyWifi()));
      case _Kind.cellular:
        widget.onDone(_wrap(const AnyCellular()));
      case _Kind.ethernet:
        widget.onDone(_wrap(const AnyEthernet()));
      case _Kind.profile:
        sheet.push(
          IskraSheetPage(
            title: l.setNetKindProfile,
            builder: (_) => _ProfilePicker(
              selected: null,
              withKeep: false,
              onPick: (id) {
                sheet.pop<void>();
                onDone(wrap(ProfileIs(id!)));
              },
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final profiles = ref.watch(profilesProvider);
    final negate = IskraRow(
      title: l.setNetNegate,
      subtitle: l.setNetNegateDesc,
      trailing: IskraTrailing.switcher(
        value: _negated,
        onChanged: (v) => setState(() => _negated = v),
      ),
    );
    if (widget.initial != null) {
      final inner = _inner;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: IskraSpace.s3,
        children: [
          IskraCardList(
            children: [
              IskraRow(
                title: conditionLabel(l, inner, profiles),
                icon: conditionIcon(inner),
                trailing: inner is ProfileIs
                    ? const IskraTrailing.chevron()
                    : null,
                onTap: inner is ProfileIs ? () => _pick(_Kind.profile) : null,
              ),
              negate,
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IskraButton.primary(
              label: l.actionDone,
              onPressed: () => widget.onDone(_wrap(inner)),
            ),
          ),
        ],
      );
    }
    final kinds = {
      _Kind.wifiNamed: (l.setNetKindWifiNamed, IskraIcons.wifi),
      _Kind.anyWifi: (l.networkRulesConditionAnyWifi, IskraIcons.wifi),
      _Kind.cellular: (l.networkRulesConditionAnyCellular, IskraIcons.cellular),
      _Kind.ethernet: (l.networkRulesConditionAnyEthernet, IskraIcons.link),
      if (profiles.isNotEmpty)
        _Kind.profile: (l.setNetKindProfile, IskraIcons.layers),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: IskraSpace.s3,
      children: [
        IskraCardList(
          children: [
            for (final e in kinds.entries)
              IskraRow(
                title: e.value.$1,
                icon: e.value.$2,
                trailing: e.key == _Kind.wifiNamed || e.key == _Kind.profile
                    ? const IskraTrailing.chevron()
                    : null,
                onTap: () => _pick(e.key),
              ),
          ],
        ),
        IskraCardList(children: [negate]),
      ],
    );
  }
}

/// A Wi-Fi by name: the SSID, how it matches, and recent networks.
class _WifiPage extends ConsumerStatefulWidget {
  final NetworkCondition? initial;
  final bool initialNegated;
  final ValueChanged<NetworkCondition> onDone;

  const _WifiPage({
    required this.initial,
    this.initialNegated = false,
    required this.onDone,
  });

  @override
  ConsumerState<_WifiPage> createState() => _WifiPageState();
}

class _WifiPageState extends ConsumerState<_WifiPage> {
  late bool _negated = widget.initial is Not || widget.initialNegated;
  late final WifiNamed? _wifi = () {
    final c = widget.initial;
    final inner = c is Not ? c.inner : c;
    return inner is WifiNamed ? inner : null;
  }();
  late final _ssid = TextEditingController(text: _wifi?.ssid ?? '');
  late WifiMatch _match = _wifi?.match ?? WifiMatch.exact;

  @override
  void dispose() {
    _ssid.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    // The same cleaning the service applies, so a pasted `"home"` matches.
    final ssid = sanitizeSsid(_ssid.text.trim());
    if (ssid == null || ssid.isEmpty) return;
    final onDone = widget.onDone;
    final negated = _negated;
    final NetworkCondition base = WifiNamed(ssid, match: _match);
    if (!await ensureLocationForSsid(context, ref) || !mounted) return;
    onDone(negated ? Not(base) : base);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final recent = ref.watch(recentSsidsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: IskraSpace.s3,
      children: [
        IskraTextField(
          label: l.setNetSsid,
          controller: _ssid,
          autofocus: widget.initial == null,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _done(),
        ),
        IskraSegmented<WifiMatch>(
          segments: [
            IskraSegment(value: WifiMatch.exact, label: l.setNetMatchExact),
            IskraSegment(value: WifiMatch.prefix, label: l.setNetMatchPrefix),
            IskraSegment(
              value: WifiMatch.contains,
              label: l.setNetMatchContains,
            ),
          ],
          value: _match,
          onChanged: (m) => setState(() => _match = m),
        ),
        if (recent.isNotEmpty)
          Wrap(
            spacing: IskraSpace.s2,
            runSpacing: IskraSpace.s2,
            children: [
              for (final ssid in recent)
                IskraChip.choice(
                  label: ssid,
                  icon: IskraIcons.history,
                  selected: _ssid.text.trim() == ssid,
                  onTap: () => setState(() => _ssid.text = ssid),
                ),
            ],
          ),
        IskraCardList(
          children: [
            IskraRow(
              title: l.setNetNegate,
              subtitle: l.setNetNegateDesc,
              trailing: IskraTrailing.switcher(
                value: _negated,
                onChanged: (v) => setState(() => _negated = v),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: IskraButton.primary(
            label: l.actionDone,
            onPressed: _ssid.text.trim().isEmpty ? null : _done,
          ),
        ),
      ],
    );
  }
}

class _ProfilePicker extends ConsumerWidget {
  final int? selected;
  final bool withKeep;
  final ValueChanged<int?> onPick;

  const _ProfilePicker({
    required this.selected,
    required this.withKeep,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profiles = ref.watch(profilesProvider);
    return IskraCardList(
      children: [
        if (withKeep)
          IskraRow(
            title: l.setNetProfileKeep,
            trailing: IskraTrailing.radio(selected == null),
            onTap: () => onPick(null),
          ),
        for (final p in profiles)
          IskraRow(
            title: p.realLabel,
            trailing: IskraTrailing.radio(selected == p.id),
            onTap: () => onPick(p.id),
          ),
      ],
    );
  }
}
