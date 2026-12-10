import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/ui/screens/home/profile_actions.dart';
import 'package:flint/ui/screens/editor/common/labels.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flint/ui/screens/editor/common/common.dart';

// The profile editor: where the profile comes from, then its five parts.
// There is no save button here: quick actions apply at once and each form
// saves itself.
class ProfileEditorPage extends ConsumerStatefulWidget {
  final int profileId;

  const ProfileEditorPage({super.key, required this.profileId});

  @override
  ConsumerState<ProfileEditorPage> createState() => _ProfileEditorPageState();
}

class _ProfileEditorPageState extends ConsumerState<ProfileEditorPage> {
  bool _warningSeen = true;

  ProfileEditorIo get _io => ref.read(profileEditorIoProvider);

  ProfileRouting get _routing =>
      ref.read(profileRoutingProvider(widget.profileId).notifier);

  @override
  void initState() {
    super.initState();
    _io.urlWarningSeen().then((seen) {
      if (mounted && !seen) setState(() => _warningSeen = false);
    });
  }

  Future<void> _dismissWarning() async {
    setState(() => _warningSeen = true);
    await _io.markUrlWarningSeen();
  }

  Future<void> _open(
    Future<void> Function(BuildContext, int) destination,
  ) async {
    await destination(context, widget.profileId);
    // The node, group and more pages write the profile on their own.
    await _reload();
  }

  Future<void> _reload() async {
    if (!mounted) return;
    await _routing.reload();
  }

  Future<void> _rename(Profile profile) async {
    final l10n = AppLocalizations.of(context);
    final name = (await showTextSheet(
      context,
      title: l10n.edARename,
      label: l10n.edAProfileName,
      confirmLabel: l10n.actionSave,
      initial: profile.label,
    ))?.trim();
    if (name == null || name.isEmpty || name == profile.label) return;
    _io.putProfile(profile.copyWith(label: name));
  }

  Future<void> _updateNow() async {
    final error = await _routing.updateSubscription();
    if (error == null || !mounted) return;
    showIskraToast(
      context,
      AppLocalizations.of(context).edAUpdateFailed(error),
      icon: IskraIcons.error,
      tone: IskraTone.danger,
    );
  }

  Future<void> _replaceFile(Profile profile) async {
    final l10n = AppLocalizations.of(context);
    final result = await _routing.replaceFile(profile);
    if (!mounted) return;
    if (result.error case final error?) {
      return showEditError(context, widget.profileId, error);
    }
    if (!result.replaced || !profile.realAutoUpdate) return;
    final off = await showIskraDialog(
      context: context,
      title: l10n.edAKeepFileTitle,
      text: l10n.edAKeepFileText,
      confirmLabel: l10n.edATurnOff,
    );
    if (!off || !mounted) return;
    final now = ref.read(profilesProvider).getProfile(widget.profileId);
    if (now != null) _io.putProfile(now.copyWith(autoUpdate: false));
  }

  Future<void> _editUrl(Profile profile) async {
    final replace = await showIskraSheet<bool>(
      context: context,
      title: AppLocalizations.of(context).edASubscriptionUrl,
      guarded: true,
      builder: (_) => _UrlForm(
        profile: profile,
        update: (url) => _routing.updateSubscription(url: url),
      ),
    );
    if (replace == true && mounted) await _replaceFile(profile);
  }

  void _setInterval(Profile profile, int? minutes) => _io.putProfile(
    minutes == null
        ? profile.copyWith(autoUpdate: false)
        : profile.copyWith(
            autoUpdate: true,
            autoUpdateDuration: Duration(minutes: minutes),
          ),
  );

  Future<void> _typeInterval(Profile profile) async {
    final l10n = AppLocalizations.of(context);
    final typed = await showTextSheet(
      context,
      title: l10n.edAAutoUpdate,
      label: l10n.edAMinutes,
      confirmLabel: l10n.actionSave,
      initial: '${profile.autoUpdateDuration.inMinutes}',
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
    final minutes = int.tryParse(typed?.trim() ?? '') ?? 0;
    if (minutes > 0) _setInterval(profile, minutes);
  }

  Future<void> _pickInterval(Profile profile) => showIskraSheet<void>(
    context: context,
    title: AppLocalizations.of(context).edAAutoUpdate,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final current = profile.autoUpdate
          ? profile.autoUpdateDuration.inMinutes
          : null;
      final choices = <int?>[
        null,
        ...autoUpdateChoices,
        if (current != null && !autoUpdateChoices.contains(current)) current,
      ];
      return Column(
        children: [
          for (final minutes in choices)
            IskraRow(
              title: autoUpdateLabel(
                AppLocalizations.of(sheetContext),
                minutes,
              ),
              leading: IskraRadio(selected: minutes == current),
              selected: minutes == current,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _setInterval(profile, minutes);
              },
            ),
          IskraRow(
            title: l10n.edACustomInterval,
            trailing: const IskraTrailing.chevron(),
            onTap: () {
              Navigator.of(sheetContext).pop();
              _typeInterval(profile);
            },
          ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(
      profilesProvider.select((p) => p.getProfile(widget.profileId)),
    );
    if (profile == null) {
      return IskraScaffold(
        appBar: IskraAppBar(title: l10n.profile),
        body: EmptyState(icon: IskraIcons.info, title: l10n.edANotFound),
      );
    }
    final isUrl = profile.type == ProfileType.url;
    final routing = ref.watch(profileRoutingProvider(widget.profileId)).value;
    return IskraScaffold(
      appBar: IskraAppBar(
        title: profile.realLabel,
        subtitle: isUrl
            ? l10n.edAEditorSubtitleUrl
            : l10n.edAEditorSubtitleFile,
        actions: [
          IskraIconButton(
            icon: IskraIcons.edit,
            tooltip: l10n.edARename,
            onPressed: () => _rename(profile),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          IskraSpace.pageX,
          4,
          IskraSpace.pageX,
          IskraSpace.s8,
        ),
        children: [
          IskraCardList(
            children: isUrl
                ? [_subscriptionRow(l10n, profile), _intervalRow(l10n, profile)]
                : [_fileRow(l10n, profile)],
          ),
          if (isUrl && !_warningSeen) ...[
            const SizedBox(height: IskraSpace.s4),
            EventCard(
              kind: EventKind.info,
              title: l10n.edAUrlWarnTitle,
              text: l10n.edAUrlWarnText,
              actions: [
                EventAction(label: l10n.edAGotIt, onPressed: _dismissWarning),
                EventAction(
                  label: l10n.edAOverride,
                  variant: IskraButtonVariant.textAccent,
                  onPressed: () => _open(IskraRoutes.openOverride),
                ),
              ],
            ),
          ],
          const SizedBox(height: IskraSpace.s4),
          IskraCardList(children: _sections(l10n, routing)),
        ],
      ),
    );
  }

  Widget _subscriptionRow(AppLocalizations l10n, Profile profile) {
    final updating = ref.watch(isUpdatingProvider(profile.updatingKey));
    final updated = profile.lastUpdateDate;
    // The last try that did not work, until one does.
    final failed = ref.watch(
      profileUpdateErrorsProvider.select((e) => e[profile.id]),
    );
    return IskraRow(
      icon: IskraIcons.link,
      title: l10n.edASubscription,
      subtitle: switch ((failed, updated)) {
        (final String why, final DateTime at) => l10n.edANotUpdatedLast(
          why,
          at.lastUpdateTimeDesc,
        ),
        (final String why, null) => l10n.edANotUpdated(why),
        (null, final DateTime at) => l10n.edAUpdatedAgo(at.lastUpdateTimeDesc),
        (null, null) => l10n.edANeverUpdated,
      },
      onTap: () => _editUrl(profile),
      trailing: IskraTrailing.widget(
        updating
            ? const SizedBox.square(
                dimension: 48,
                child: Center(child: IskraSpinner(small: true)),
              )
            : IskraIconButton(
                icon: IskraIcons.refresh,
                tooltip: l10n.edAUpdateNow,
                onPressed: () => _updateNow(),
              ),
      ),
    );
  }

  Widget _intervalRow(AppLocalizations l10n, Profile profile) => IskraRow(
    icon: IskraIcons.clock,
    title: l10n.edAAutoUpdate,
    trailing: IskraTrailing.value(
      autoUpdateLabel(
        l10n,
        profile.autoUpdate ? profile.autoUpdateDuration.inMinutes : null,
      ),
    ),
    onTap: () => _pickInterval(profile),
  );

  Widget _fileRow(AppLocalizations l10n, Profile profile) {
    final updated = profile.lastUpdateDate;
    return IskraRow(
      icon: IskraIcons.file,
      title: l10n.edAFile,
      subtitle: updated == null
          ? null
          : l10n.edAFileChanged(updated.lastUpdateTimeDesc),
      trailing: IskraTrailing.widget(
        IskraIconButton(
          icon: IskraIcons.upload,
          tooltip: l10n.edAReplaceFile,
          onPressed: () => _replaceFile(profile),
        ),
      ),
    );
  }

  List<Widget> _sections(AppLocalizations l10n, RoutingModel? m) => [
    IskraRow(
      icon: IskraIcons.apps,
      title: l10n.edAApps,
      subtitle: m == null
          ? null
          : l10n.edAAppsSummary(
              tunnelModeLabel(l10n, m.tunnelMode),
              m.apps.length,
            ),
      trailing: const IskraTrailing.chevron(),
      onTap: () => _open(IskraRoutes.openAppsRouting),
    ),
    IskraRow(
      icon: IskraIcons.rules,
      title: l10n.edARules,
      subtitle: m == null
          ? null
          : [
              l10n.edARulesCount(m.globalRules.length),
              l10n.edAScenariosCount(m.scenarios.length),
              l10n.edAListsCount(m.lists.length),
            ].join(' · '),
      trailing: const IskraTrailing.chevron(),
      onTap: () => _open(IskraRoutes.openRulesEditor),
    ),
    IskraRow(
      icon: IskraIcons.server,
      title: l10n.edANodes,
      subtitle: m == null ? null : _nodesSummary(l10n, m),
      trailing: const IskraTrailing.chevron(),
      onTap: () => _open(IskraRoutes.openNodes),
    ),
    IskraRow(
      icon: IskraIcons.route,
      title: l10n.edAGroups,
      subtitle: m == null ? null : l10n.edAGroupsCount(m.groups.length),
      trailing: const IskraTrailing.chevron(),
      onTap: () => _open(IskraRoutes.openGroups),
    ),
    IskraRow(
      icon: IskraIcons.layers,
      title: l10n.edAMore,
      subtitle: l10n.edAMoreSubtitle,
      trailing: const IskraTrailing.chevron(),
      onTap: () => _open(IskraRoutes.openEditorMore),
    ),
  ];

  String _nodesSummary(AppLocalizations l10n, RoutingModel m) {
    final nodes = m.servers.whereType<NodeSource>().length;
    final subs = m.servers.whereType<SubscriptionSource>().length;
    return [
      l10n.edANodesCount(nodes),
      if (subs > 0) l10n.edASubscriptionsCount(subs),
    ].join(' · ');
  }
}

// The auto-update intervals offered, in minutes.
const autoUpdateChoices = [60, 360, 1440, 10080];

String autoUpdateLabel(AppLocalizations l10n, int? minutes) =>
    switch (minutes) {
      null => l10n.edAAutoUpdateOff,
      60 => l10n.edAEveryHour,
      360 => l10n.edAEvery6Hours,
      1440 => l10n.edAEveryDay,
      10080 => l10n.edAEveryWeek,
      _ => l10n.edAEveryMinutes(minutes),
    };

// Changes the subscription link. The link is kept once the core runs what it
// leads to; otherwise nothing changes and the typed link stays. Closes with
// true to replace the file instead.
class _UrlForm extends StatefulWidget {
  final Profile profile;
  final Future<String?> Function(String url) update;

  const _UrlForm({required this.profile, required this.update});

  @override
  State<_UrlForm> createState() => _UrlFormState();
}

class _UrlFormState extends State<_UrlForm> {
  late final _controller = TextEditingController(text: widget.profile.url);
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _dirty => _controller.text.trim() != widget.profile.url;

  // Asks before a typed link is dropped, then closes with [result].
  Future<void> _leave([bool? result]) async {
    if (_busy) return;
    if (!_dirty) return Navigator.of(context).pop(result);
    final choice = await showSaveChangesDialog(context);
    if (!mounted) return;
    switch (choice) {
      case SaveChoice.save:
        await _save();
      case SaveChoice.discard:
        Navigator.of(context).pop(result);
      case null:
        break;
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final url = _controller.text.trim();
    if (!url.isUrl) {
      setState(() => _error = l10n.edAUrlInvalid);
      return;
    }
    if (url == widget.profile.url) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.update(url);
    if (!mounted) return;
    if (error == null) return Navigator.of(context).pop();
    setState(() {
      _busy = false;
      _error = l10n.edAUpdateFailed(error);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: IskraSpace.s4,
        children: [
          IskraTextField(
            label: l10n.edASubscriptionUrl,
            controller: _controller,
            error: _error,
            mono: true,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _save(),
          ),
          IskraButton.primary(
            label: l10n.actionSave,
            expand: true,
            busy: _busy,
            onPressed: _busy ? null : _save,
          ),
          IskraButton.text(
            label: l10n.edAReplaceFile,
            icon: IskraIcons.upload,
            onPressed: _busy ? null : () => _leave(true),
          ),
        ],
      ),
    );
  }
}
