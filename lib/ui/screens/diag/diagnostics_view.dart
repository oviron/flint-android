import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:flint/common/active_polling.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'conn_detail.dart';
import 'diag_check.dart';
import 'diag_logic.dart';
import 'diag_rows.dart';
import 'diag_source.dart';
import 'resources_view.dart';

enum _LogAction { debugLog, shown, logging }

/// Diagnostics: the check on top, then open connections, their history, DNS
/// answers and the core's log, and the core's own controls. Works with the
/// VPN off too.
class DiagnosticsView extends ConsumerStatefulWidget {
  final DiagSegment initialSegment;

  const DiagnosticsView({
    super.key,
    this.initialSegment = DiagSegment.connections,
  });

  @override
  ConsumerState<DiagnosticsView> createState() => _DiagnosticsViewState();
}

class _DiagnosticsViewState extends ConsumerState<DiagnosticsView>
    with WidgetsBindingObserver, ActivePollingMixin<DiagnosticsView> {
  static const _allLevels = '';

  late DiagSegment _segment = widget.initialSegment;
  final _scroll = ScrollController();
  final _search = {
    for (final segment in DiagSegment.values) segment: TextEditingController(),
  };

  TrackerInfosState _active = const TrackerInfosState();
  bool _activeLoaded = false;
  Map<String, ({int upload, int download})> _prevBytes = {};
  DateTime? _lastUpdate;

  TrackerInfosState _history = const TrackerInfosState();

  // The core adds a request per connection and a line per log event; the
  // screen follows them through throttled copies, not on every event.
  late List<TrackerInfo> _requests;
  late List<Log> _logs;
  Timer? _followTimer;

  List<DnsQuery> _dns = const [];
  bool _dnsLoaded = false;

  String _logLevel = _allLevels;
  bool _autoScroll = true;

  int? _memory;
  int _ticks = 0;

  // History scrolled well past its newest entries.
  bool _awayFromNewest = false;

  DiagSource get _source => ref.read(diagSourceProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(isStartProvider)) {
        unawaited(ref.read(diagCheckProvider.notifier).run());
      }
    });
    // What the check reached depends on the mode; a new mode, a new check.
    ref.listenManual(patchClashConfigProvider.select((c) => c.mode), (
      prev,
      next,
    ) {
      if (prev != next && ref.read(isStartProvider)) {
        unawaited(ref.read(diagCheckProvider.notifier).run());
      }
    });
    ref.listenManual(isStartProvider, (prev, next) {
      if (prev == next) return;
      final check = ref.read(diagCheckProvider.notifier);
      next ? unawaited(check.run()) : check.reset();
    });
    _scroll.addListener(_onScroll);
    _requests = ref.read(requestsProvider).list;
    _logs = ref.read(logsProvider).list;
    // Opened on Logs (from Logging): show the latest lines, not the oldest.
    if (_segment == DiagSegment.logs) unawaited(_scrollToEnd());
    // Turned on here, the lines there already are shown from the latest too.
    ref.listenManual(appSettingProvider.select((s) => s.inAppLogsEnabled), (
      _,
      on,
    ) {
      if (on) unawaited(_scrollToEnd());
    });
    ref.listenManual(requestsProvider, (_, _) => _follow());
    ref.listenManual(logsProvider, (_, _) => _follow());
  }

  // At most one refresh per [commonDuration], with this screen's own timer:
  // two Diagnostics in the stack never hold back each other's updates.
  void _follow() {
    _followTimer ??= Timer(commonDuration, () {
      _followTimer = null;
      if (!mounted) return;
      final requests = ref.read(requestsProvider).list;
      final logs = ref.read(logsProvider).list;
      final newLogs = !logListEquality.equals(logs, _logs);
      if (!newLogs && trackerInfoListEquality.equals(requests, _requests)) {
        return;
      }
      setState(() {
        _requests = requests;
        _logs = logs;
      });
      if (newLogs && _segment == DiagSegment.logs && _autoScroll) {
        unawaited(_scrollToEnd());
      }
    });
  }

  @override
  void dispose() {
    _followTimer?.cancel();
    _scroll.dispose();
    for (final controller in _search.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Duration get pollInterval => const Duration(seconds: 1);

  @override
  String get pollName => 'Diagnostics';

  @override
  Future<void> poll() async {
    // Memory shows under Connections only; elsewhere it is not read.
    if (_segment == DiagSegment.connections && _ticks++ % 2 == 0) {
      final memory = await _source.memory();
      if (mounted && memory != _memory) setState(() => _memory = memory);
    }
    await _refresh();
  }

  Future<void> _refresh() async {
    switch (_segment) {
      case DiagSegment.connections:
        await _loadConnections();
      case DiagSegment.dns:
        await _loadDns();
      case DiagSegment.history || DiagSegment.logs:
        break;
    }
  }

  Future<void> _loadConnections() async {
    final raw = await _source.connections();
    if (!mounted) return;
    final now = DateTime.now();
    final last = _lastUpdate;
    final interval = last == null
        ? 0.0
        : now.difference(last).inMilliseconds / 1000.0;
    final withSpeed = computeConnectionSpeeds(raw, _prevBytes, interval);
    _prevBytes = {
      for (final info in raw)
        info.id: (upload: info.upload, download: info.download),
    };
    _lastUpdate = now;
    setState(() {
      _activeLoaded = true;
      _active = _active.copyWith(trackerInfos: withSpeed);
    });
  }

  Future<void> _loadDns() async {
    final queries = await _source.dnsQueries();
    if (!mounted) return;
    setState(() {
      _dnsLoaded = true;
      _dns = queries;
    });
  }

  void _onScroll() {
    final away =
        _segment == DiagSegment.history &&
        _history.sortType == ConnectionsSortType.none &&
        _scroll.offset > 600;
    if (away != _awayFromNewest) setState(() => _awayFromNewest = away);
  }

  void _select(DiagSegment segment) {
    if (segment == _segment) return;
    setState(() {
      _segment = segment;
      _awayFromNewest = false;
    });
    if (segment == DiagSegment.logs) unawaited(_scrollToEnd());
    unawaited(_refresh());
  }

  // The rows are built as they come into view, so where the list ends is a
  // guess until they are: jumps again until it is there.
  Future<void> _scrollToEnd() async {
    for (var i = 0; i < 10; i++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !_scroll.hasClients) return;
      if (_segment != DiagSegment.logs || !_autoScroll) return;
      final position = _scroll.position;
      if (position.pixels >= position.maxScrollExtent) return;
      _scroll.jumpTo(position.maxScrollExtent);
    }
  }

  Future<void> _closeShown(List<TrackerInfo> shown) async {
    final filtered =
        _active.query.trim().isNotEmpty ||
        _active.resolvedProcessFilter.isNotEmpty;
    if (filtered) {
      for (final info in shown) {
        _source.closeConnection(info.id);
      }
    } else {
      _source.closeAllConnections();
    }
    await _loadConnections();
  }

  Future<void> _clearDns() async {
    await _source.clearDnsQueries();
    await _loadDns();
  }

  Future<void> _restartCore() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showIskraDialog(
      context: context,
      title: l10n.diagRestartTitle,
      text: l10n.diagRestartText,
      icon: IskraIcons.refresh,
      confirmLabel: l10n.diagRestartConfirm,
    );
    if (!confirmed) return;
    await _source.restartCore();
  }

  Future<void> _logAction(_LogAction action, List<Log> shown) async {
    if (action == _LogAction.logging) {
      return IskraRoutes.openLogging(context);
    }
    final l10n = AppLocalizations.of(context);
    bool? saved;
    Object? failure;
    try {
      saved = action == _LogAction.debugLog
          ? await _source.exportDebugLog()
          : await _source.exportLogs(shown);
    } catch (e) {
      failure = e;
    }
    if (!mounted) return;
    if (failure != null) {
      showIskraToast(
        context,
        '$failure',
        icon: IskraIcons.error,
        tone: IskraTone.danger,
      );
    } else if (saved == null) {
      showIskraToast(
        context,
        l10n.diagExportMissing,
        icon: IskraIcons.warning,
        tone: IskraTone.warn,
      );
    } else if (saved) {
      showIskraToast(context, l10n.exportSuccess);
    }
  }

  void _open(TrackerInfo info, {required bool active}) {
    unawaited(
      BaseNavigator.push<void>(
        context,
        DiagConnectionView(info: info, active: active),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    return IskraScaffold(
      appBar: IskraAppBar(title: l10n.diagnostics),
      fab: _awayFromNewest
          ? IskraFab(
              label: l10n.diagToNewest,
              icon: IskraIcons.arrowUp,
              onPressed: () => _scroll.animateTo(
                0,
                duration: IskraMotion.std,
                curve: IskraMotion.ease,
              ),
            )
          : null,
      body: NotificationListener<UserScrollNotification>(
        onNotification: (n) {
          if (_segment == DiagSegment.logs &&
              _autoScroll &&
              n.direction == ScrollDirection.forward) {
            setState(() => _autoScroll = false);
          }
          return false;
        },
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(
                IskraSpace.pageX,
                4,
                IskraSpace.pageX,
                0,
              ),
              sliver: SliverToBoxAdapter(child: DiagCheckCard()),
            ),
            PinnedHeaderSliver(
              child: ColoredBox(
                color: t.bg,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: IskraSpace.pageX,
                    vertical: IskraSpace.s3,
                  ),
                  child: IskraSegmented<DiagSegment>(
                    value: _segment,
                    onChanged: _select,
                    segments: [
                      IskraSegment(
                        value: DiagSegment.connections,
                        label: l10n.connections,
                      ),
                      IskraSegment(
                        value: DiagSegment.history,
                        label: l10n.diagHistory,
                      ),
                      IskraSegment(
                        value: DiagSegment.dns,
                        label: l10n.diagDnsTitle,
                      ),
                      IskraSegment(value: DiagSegment.logs, label: l10n.logs),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                IskraSpace.pageX,
                0,
                IskraSpace.pageX,
                IskraSpace.s8,
              ),
              sliver: SliverMainAxisGroup(
                slivers: switch (_segment) {
                  DiagSegment.connections => _connections(l10n),
                  DiagSegment.history => _historySlivers(l10n),
                  DiagSegment.dns => _dnsSlivers(l10n, t),
                  DiagSegment.logs => _logSlivers(l10n),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(Widget child) => SliverToBoxAdapter(child: child);

  Widget _trackerToolbar(
    AppLocalizations l10n,
    DiagSegment segment,
    TrackerInfosState state,
    void Function(TrackerInfosState Function(TrackerInfosState)) update,
  ) {
    final processes = state.availableProcesses;
    final process = state.resolvedProcessFilter;
    String sortLabel(ConnectionsSortType type) => switch (type) {
      ConnectionsSortType.none => l10n.diagSortTime,
      ConnectionsSortType.traffic => l10n.diagSortTraffic,
      ConnectionsSortType.speed => l10n.diagSortSpeed,
    };
    return Row(
      spacing: 4,
      children: [
        Expanded(
          child: IskraSearchField(
            controller: _search[segment],
            hint: l10n.diagSearchConnections,
            onChanged: (value) => update((s) => s.copyWith(query: value)),
          ),
        ),
        if (processes.isNotEmpty)
          IskraMenuButton<String>(
            icon: IskraIcons.filter,
            tooltip: l10n.diagFilterApp,
            items: [
              IskraMenuItem(
                value: '',
                label: l10n.allApplications,
                selected: process.isEmpty,
              ),
              for (final name in processes)
                IskraMenuItem(
                  value: name,
                  label: name,
                  selected: name == process,
                ),
            ],
            onSelected: (value) =>
                update((s) => s.copyWith(processFilter: value)),
          ),
        IskraMenuButton<ConnectionsSortType>(
          icon: IskraIcons.sort,
          tooltip: l10n.diagSortTooltip(sortLabel(state.sortType)),
          items: [
            // History has no speeds: only open connections are polled.
            for (final type in ConnectionsSortType.values)
              if (segment != DiagSegment.history ||
                  type != ConnectionsSortType.speed)
                IskraMenuItem(
                  value: type,
                  label: sortLabel(type),
                  selected: type == state.sortType,
                ),
          ],
          onSelected: (value) => update((s) => s.copyWith(sortType: value)),
        ),
      ],
    );
  }

  Widget _trackerList(List<TrackerInfo> list, {required bool active}) {
    return DiagCardSliver(
      count: list.length,
      builder: (_, i) => DiagConnectionRow(
        key: ValueKey(list[i].id),
        info: list[i],
        onTap: () => _open(list[i], active: active),
      ),
    );
  }

  Widget _headerAction(String label, VoidCallback onPressed) =>
      IskraButton.text(label: label, accent: true, onPressed: onPressed);

  List<Widget> _connections(AppLocalizations l10n) {
    final isStart = ref.watch(isStartProvider);
    final shown = sortedConnections(_active);
    return [
      if (!_activeLoaded)
        _box(const SizedBox(height: IskraSpace.s4))
      else if (_active.trackerInfos.isEmpty)
        _box(
          EmptyState(
            title: l10n.diagNoActiveTitle,
            text: isStart ? l10n.diagNoActiveOnText : l10n.diagNoActiveOffText,
            actions: [
              IskraButton.secondary(
                label: l10n.diagOpenHistory,
                icon: IskraIcons.history,
                onPressed: () => _select(DiagSegment.history),
              ),
            ],
          ),
        )
      else ...[
        _box(
          _trackerToolbar(
            l10n,
            DiagSegment.connections,
            _active,
            (f) => setState(() => _active = f(_active)),
          ),
        ),
        if (shown.isEmpty)
          _box(EmptyState(title: l10n.diagNothingFound))
        else ...[
          _box(
            SectionHeader(
              l10n.diagActiveCount(shown.length),
              aside: _headerAction(l10n.diagCloseAll, () {
                unawaited(_closeShown(shown));
              }),
            ),
          ),
          _trackerList(shown, active: true),
        ],
      ],
      _box(_coreSection(l10n)),
    ];
  }

  Widget _coreSection(AppLocalizations l10n) {
    final t = context.iskra;
    final localIp = ref.watch(localIpProvider);
    final memory = _memory;
    final ip = localIp == null
        ? '…'
        : localIp.isEmpty
        ? l10n.noNetwork
        : localIp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.core),
        IskraCardList(
          children: [
            IskraRow(
              title: l10n.diagRestartCore,
              subtitle: l10n.diagRestartCoreSub,
              icon: IskraIcons.refresh,
              onTap: () => unawaited(_restartCore()),
            ),
            IskraRow(
              title: l10n.resourceUsageTitle,
              subtitle: l10n.diagResourcesSub,
              icon: IskraIcons.chip,
              trailing: const IskraTrailing.chevron(),
              onTap: () => unawaited(
                BaseNavigator.push<void>(context, const DiagResourcesView()),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(
            l10n.diagMemoryAndIp(memory == null ? '…' : bytesText(memory), ip),
            style: IskraType.caption.copyWith(color: t.text2),
          ),
        ),
      ],
    );
  }

  List<Widget> _historySlivers(AppLocalizations l10n) {
    final requests = _requests;
    final state = _history.copyWith(trackerInfos: requests);
    final shown = sortedConnections(state);
    if (requests.isEmpty) {
      return [
        _box(
          EmptyState(
            title: l10n.diagHistoryEmptyTitle,
            text: l10n.diagHistoryEmptyText,
          ),
        ),
      ];
    }
    return [
      _box(
        _trackerToolbar(
          l10n,
          DiagSegment.history,
          state,
          (f) => setState(() => _history = f(_history)),
        ),
      ),
      if (shown.isEmpty)
        _box(EmptyState(title: l10n.diagNothingFound))
      else ...[
        _box(
          SectionHeader(
            l10n.diagHistoryCount(shown.length),
            aside: _headerAction(l10n.actionClear, () {
              ref.read(requestsProvider.notifier).clear();
              setState(() => _requests = const []);
            }),
          ),
        ),
        _trackerList(shown, active: false),
      ],
    ];
  }

  List<Widget> _dnsSlivers(AppLocalizations l10n, IskraTokens t) {
    final query = _search[DiagSegment.dns]!.text.trim().toLowerCase();
    final shown =
        _dns
            .where(
              (q) =>
                  query.isEmpty ||
                  q.domain.toLowerCase().contains(query) ||
                  q.answers.any((a) => a.toLowerCase().contains(query)),
            )
            .toList()
          ..sort((a, b) => b.time.compareTo(a.time));
    final fakeIp = shown.any((q) => q.answers.any(isFakeIp));
    return [
      _box(
        Row(
          spacing: 4,
          children: [
            Expanded(
              child: IskraSearchField(
                controller: _search[DiagSegment.dns],
                hint: l10n.diagSearchDns,
                onChanged: (_) => setState(() {}),
              ),
            ),
            IskraIconButton(
              icon: IskraIcons.trash,
              tooltip: l10n.diagDnsClear,
              variant: IskraIconButtonVariant.muted,
              onPressed: _dns.isEmpty ? null : () => unawaited(_clearDns()),
            ),
          ],
        ),
      ),
      if (!_dnsLoaded)
        _box(const SizedBox(height: IskraSpace.s4))
      else if (_dns.isEmpty)
        _box(
          EmptyState(
            title: l10n.diagDnsEmptyTitle,
            text: l10n.diagDnsEmptyText,
          ),
        )
      else if (shown.isEmpty)
        _box(EmptyState(title: l10n.diagNothingFound))
      else ...[
        _box(const SizedBox(height: IskraSpace.s3)),
        DiagCardSliver(
          count: shown.length,
          builder: (_, i) => DiagDnsRow(query: shown[i]),
        ),
        if (fakeIp)
          _box(
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
              child: Text(
                l10n.diagFakeIpHint,
                style: IskraType.caption.copyWith(color: t.text2),
              ),
            ),
          ),
      ],
    ];
  }

  List<Widget> _logSlivers(AppLocalizations l10n) {
    final enabled = ref.watch(
      appSettingProvider.select((s) => s.inAppLogsEnabled),
    );
    if (!enabled) {
      return [
        _box(
          EmptyState(
            icon: IskraIcons.terminal,
            title: l10n.diagLogsOffTitle,
            text: l10n.diagLogsOffText,
            actions: [
              IskraButton.primary(
                label: l10n.diagLogsEnable,
                onPressed: () => ref
                    .read(appSettingProvider.notifier)
                    .update((s) => s.copyWith(inAppLogsEnabled: true)),
              ),
              IskraButton.text(
                label: l10n.setLogging,
                onPressed: () => unawaited(IskraRoutes.openLogging(context)),
              ),
            ],
          ),
        ),
      ];
    }
    final logs = _logs;
    final query = _search[DiagSegment.logs]!.text.trim().toLowerCase();
    final shown = logs
        .where(
          (log) =>
              (_logLevel == _allLevels || log.logLevel.name == _logLevel) &&
              (query.isEmpty || log.payload.toLowerCase().contains(query)),
        )
        .toList();
    String levelLabel(String level) =>
        level == _allLevels ? l10n.diagAllLevels : level;
    return [
      _box(
        Row(
          spacing: 4,
          children: [
            Expanded(
              child: IskraSearchField(
                controller: _search[DiagSegment.logs],
                hint: l10n.diagSearchLogs,
                onChanged: (_) => setState(() {}),
              ),
            ),
            IskraMenuButton<String>(
              icon: IskraIcons.filter,
              tooltip: l10n.diagLogLevel(levelLabel(_logLevel)),
              items: [
                for (final level in [
                  _allLevels,
                  for (final l in LogLevel.values)
                    if (l != LogLevel.silent) l.name,
                ])
                  IskraMenuItem(
                    value: level,
                    label: levelLabel(level),
                    selected: level == _logLevel,
                  ),
              ],
              onSelected: (value) => setState(() => _logLevel = value),
            ),
            IskraIconButton(
              icon: IskraIcons.arrowDown,
              tooltip: l10n.diagAutoScroll,
              selected: _autoScroll,
              onPressed: () {
                setState(() => _autoScroll = !_autoScroll);
                unawaited(_scrollToEnd());
              },
            ),
            IskraMenuButton<_LogAction>(
              items: [
                IskraMenuItem(
                  value: _LogAction.debugLog,
                  label: l10n.diagExportDebugLog,
                  icon: IskraIcons.download,
                ),
                IskraMenuItem(
                  value: _LogAction.shown,
                  label: l10n.diagExportShown,
                  icon: IskraIcons.download,
                  enabled: shown.isNotEmpty,
                ),
                const IskraMenuItem.separator(),
                IskraMenuItem(
                  value: _LogAction.logging,
                  label: l10n.setLogging,
                  icon: IskraIcons.settings,
                ),
              ],
              onSelected: (action) => unawaited(_logAction(action, shown)),
            ),
          ],
        ),
      ),
      if (shown.isEmpty)
        _box(
          EmptyState(
            title: logs.isEmpty ? l10n.diagLogsEmpty : l10n.diagNothingFound,
          ),
        )
      else ...[
        _box(const SizedBox(height: IskraSpace.s3)),
        DiagCardSliver(
          count: shown.length,
          builder: (_, i) => DiagLogRow(log: shown[i]),
        ),
      ],
    ];
  }
}
