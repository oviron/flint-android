import 'dart:async';
import 'dart:io';

import 'package:flint/providers/plugins.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/cold_config.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/script_rollbacks.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/services/script_evaluator.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'script_editor.dart';
import 'widgets.dart';

/// Why a script name cannot be used; null when it can.
enum ScriptNameProblem { empty, taken }

ScriptNameProblem? scriptNameProblem(
  String name, {
  required String? current,
  required bool Function(String) exists,
}) {
  if (name.isEmpty) return ScriptNameProblem.empty;
  if (name != current && exists(name)) return ScriptNameProblem.taken;
  return null;
}

/// Deletes [scripts]: every record first, in one go, then their files.
/// Works on [container], so leaving the page midway leaves no script
/// half-deleted. A download still running finds its script gone and stops.
Future<void> deleteScripts(
  ProviderContainer container,
  Iterable<Script> scripts, {
  Future<void> Function(int id) clearFiles = _deleteScriptFiles,
}) async {
  final ids = [for (final s in scripts) s.id];
  final notifier = container.read(scriptsProvider.notifier);
  for (final id in ids) {
    markScriptChanged(container, id);
    notifier.del(id);
  }
  await Future.wait(ids.map(clearFiles));
}

/// Records that script [id] was deleted or saved by hand, so a refresh by
/// link that began earlier drops what it fetched.
void markScriptChanged(ProviderContainer container, int id) {
  // Settled now: no later switch should put an older version back.
  container.read(scriptRollbacksProvider.notifier).clear(id);
  final generations = container.read(scriptGenerationsProvider);
  generations[id] = (generations[id] ?? 0) + 1;
}

/// How a refresh by link ended.
enum ScriptRefresh { noUrl, empty, upToDate, updated, gone, busy, refused }

/// The outcome of [refreshScript], with the check's error when refused.
typedef ScriptRefreshResult = ({ScriptRefresh outcome, String? error});

/// The profiles whose override runs script [scriptId], active or not.
Set<int> scriptUsers(ProviderContainer container, int scriptId) => {
  for (final p in container.read(profilesProvider))
    if (p.overwriteType == OverwriteType.script && p.scriptId == scriptId) p.id,
};

/// Runs [content] the way a profile using [script] would and checks the
/// result: every rule target and group member must exist (the core's own
/// check only parses), the servers it had must not all be gone, then the
/// core must parse it. The error, or null when every such profile builds.
/// A script no profile uses cannot break the running config.
Future<String?> checkScriptForProfiles(
  ProviderContainer container,
  Script script,
  String content, {
  Future<Map<String, dynamic>> Function(int profileId)? loadConfig,
  Future<Map<String, dynamic>> Function(
    String content,
    Map<String, dynamic> config,
  )?
  evaluate,
  Future<String> Function(Map<String, dynamic> config)? validate,
}) async {
  for (final profileId in scriptUsers(container, script.id)) {
    try {
      final raw =
          await (loadConfig ??
              container.read(coreControllerProvider).getConfig)(profileId);
      final built =
          await (evaluate ?? container.read(scriptEvaluatorProvider).evaluate)(
            content,
            raw,
          );
      final problem = await scriptedConfigProblem(
        built,
        before: raw,
        validate:
            validate ??
            (c) async => container
                .read(coreControllerProvider)
                .validateConfigWithData(await encodeYamlTask(c)),
      );
      if (problem != null) return problem;
    } catch (e) {
      return errorText(e);
    }
  }
  return null;
}

/// Downloads [script] again from its link and stores it, unless it was
/// deleted meanwhile. Works on [container], so it outlives the page; the
/// busy mark is held for its whole run.
Future<ScriptRefreshResult> refreshScript(
  ProviderContainer container,
  Script script, {
  Future<String?> Function(Script script, String content)? check,
  Future<String?> Function(Script script)? urlOf,
  Future<String?> Function(String url)? download,
  Future<String?> Function(Script script)? contentOf,
  Future<Script> Function(Script script, String content)? save,
  Future<void> Function(int id) clearFiles = _deleteScriptFiles,
}) async {
  final busy = isUpdatingProvider(script.updatingKey);
  if (container.read(busy)) return (outcome: ScriptRefresh.busy, error: null);
  final lane = container.read(profileQueueProvider);
  final hold = container.listen(busy, (_, _) {});
  container.read(busy.notifier).value = true;
  final generations = container.read(scriptGenerationsProvider);
  final generation = generations[script.id];
  bool gone() => generations[script.id] != generation;
  try {
    final url = await (urlOf ?? (s) => s.remoteUrl)(script);
    if (url == null || url.isEmpty) {
      return (outcome: ScriptRefresh.noUrl, error: null);
    }
    final content =
        await (download ??
            (url) async =>
                (await request.getTextResponseForUrl(url)).data)(url);
    if (gone()) return (outcome: ScriptRefresh.gone, error: null);
    if (content == null) return (outcome: ScriptRefresh.empty, error: null);
    if (await (contentOf ?? (s) => s.content)(script) == content) {
      return (outcome: ScriptRefresh.upToDate, error: null);
    }
    // The new version is tried before it replaces the working one: a
    // refused script keeps the old one and the tunnel running.
    final error =
        await (check ?? (s, c) => checkScriptForProfiles(container, s, c))(
          script,
          content,
        );
    if (gone()) return (outcome: ScriptRefresh.gone, error: null);
    if (error != null) return (outcome: ScriptRefresh.refused, error: error);
    final current = (container.read(scriptsProvider).value ?? const <Script>[])
        .get(script.id);
    if (current == null || gone()) {
      return (outcome: ScriptRefresh.gone, error: null);
    }
    // Kept until the core takes the new version: if it refuses the full
    // apply, the old one comes back and the tunnel stays up.
    final previous = await (contentOf ?? (s) => s.content)(current);
    Future<void> restore() async {
      markScriptChanged(container, script.id);
      container
          .read(scriptsProvider.notifier)
          .put(
            await (save ?? (s, c) => s.save(c, lane: lane))(current, previous!),
          );
    }

    if (previous != null) {
      // For the profile in use, through the settings apply that follows;
      // only while the script still holds this version, not a later one.
      container
          .read(settingsUndoJournalProvider)
          .record(
            restore,
            script: script.id,
            written: () async {
              final stored =
                  (container.read(scriptsProvider).value ?? const <Script>[])
                      .get(script.id);
              return stored != null &&
                  await (contentOf ?? (s) => s.content)(stored) == content;
            },
          );
    }
    // In the profile lane, where a take-back of an earlier version checks
    // and writes as one step: neither lands inside the other.
    final saved = await container
        .read(settingsUndoJournalProvider)
        .lane(
          () => (save ?? (s, c) => s.save(c, lane: lane))(current, content),
        );
    if (gone()) {
      // Deleted while the file was written: take the file back out too.
      // (A manual edit cannot land here: the editor does not open while a
      // refresh runs.)
      if ((container.read(scriptsProvider).value ?? const <Script>[]).get(
            script.id,
          ) ==
          null) {
        await clearFiles(script.id);
      }
      return (outcome: ScriptRefresh.gone, error: null);
    }
    container.read(scriptsProvider.notifier).put(saved);
    if (previous != null) {
      // For every profile that uses it, until each is applied with it: one
      // not in use now meets the new version only when switched to.
      container
          .read(scriptRollbacksProvider.notifier)
          .register(script.id, scriptUsers(container, script.id), previous);
    }
    return (outcome: ScriptRefresh.updated, error: null);
  } finally {
    container.read(busy.notifier).value = false;
    hold.close();
  }
}

Future<void> _deleteScriptFiles(int id) async {
  try {
    await File(await appPath.getScriptPath(id.toString())).safeDelete();
    await File(await getScriptRemoteUrlPath(id)).safeDelete();
  } catch (e) {
    // A file already gone or unreachable is no reason to keep the record;
    // the log says which, since its space is not given back.
    commonPrint.log('script $id files not removed: ${errorText(e)}');
  }
}

/// Override scripts: local or from a link, enabled per profile in the
/// profile editor.
class ScriptsSettingsView extends ConsumerStatefulWidget {
  const ScriptsSettingsView({super.key});

  @override
  ConsumerState<ScriptsSettingsView> createState() =>
      _ScriptsSettingsViewState();
}

class _ScriptsSettingsViewState extends ConsumerState<ScriptsSettingsView> {
  final _urls = <int, Future<String?>>{};
  String? _editingUrl;

  AppLocalizations get _l => AppLocalizations.of(context);

  Future<String?> _urlOf(Script script) =>
      _urls[script.id] ??= script.remoteUrl;

  void _toast(String message, {bool error = false}) {
    if (!mounted) return;
    showIskraToast(
      context,
      message,
      icon: error ? IskraIcons.error : IskraIcons.checkCircle,
      tone: error ? IskraTone.danger : IskraTone.ok,
    );
  }

  Future<void> _delete(Script script) async {
    final l = _l;
    final container = ProviderScope.containerOf(context, listen: false);
    final ok = await showIskraDialog(
      context: context,
      icon: IskraIcons.trash,
      title: l.setScriptDeleteConfirm(script.label),
      confirmLabel: l.setDelete,
      danger: true,
    );
    if (!ok || container.read(isUpdatingProvider(script.updatingKey))) return;
    _urls.remove(script.id)?.ignore();
    await deleteScripts(container, [script]);
  }

  Future<void> _resetAll() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final scripts = container.read(scriptsProvider).value ?? const <Script>[];
    _urls.clear();
    await deleteScripts(container, scripts);
  }

  Future<void> _sync(Script script) async {
    final l = _l;
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      final result = await refreshScript(container, script);
      switch (result.outcome) {
        case ScriptRefresh.refused:
          _toast(l.setScriptRefused(result.error ?? ''), error: true);
        case ScriptRefresh.noUrl:
          _toast(l.setScriptNoUrl, error: true);
        case ScriptRefresh.empty:
          _toast(l.setScriptEmptyDownload, error: true);
        case ScriptRefresh.upToDate:
          _toast(l.setScriptUpToDate);
        case ScriptRefresh.updated:
          _toast(l.setScriptUpdated);
        case ScriptRefresh.gone || ScriptRefresh.busy:
          break;
      }
    } catch (e) {
      _toast(errorText(e), error: true);
    }
  }

  // The name is settled before anything is written, so a refused name
  // leaves no orphan file behind.
  Future<void> _save(String title, String content, Script? script) async {
    final l = _l;
    final container = ProviderScope.containerOf(context, listen: false);
    final notifier = ref.read(scriptsProvider.notifier);
    var name = title.trim();
    if (name.isEmpty) {
      final typed = await showSetInputDialog(
        context,
        title: l.setScriptName,
        field: SetField(
          label: l.setScriptName,
          validator: (v) => switch (scriptNameProblem(
            v,
            current: script?.label,
            exists: notifier.isExits,
          )) {
            ScriptNameProblem.empty => l.setErrorEmpty,
            ScriptNameProblem.taken => l.setScriptNameTaken,
            null => null,
          },
        ),
      );
      if (typed == null) return;
      name = typed;
    }
    if (scriptNameProblem(
          name,
          current: script?.label,
          exists: notifier.isExits,
        ) !=
        null) {
      _toast(l.setScriptNameTaken, error: true);
      return;
    }
    if (script != null) markScriptChanged(container, script.id);
    // Should the core refuse the config this script makes, the script goes
    // back to what it was (or away, if it is new).
    final oldContent = await script?.content;
    var next = script?.copyWith(label: name) ?? Script.create(label: name);
    final saved = next;
    container
        .read(settingsUndoJournalProvider)
        .record(
          () async {
            if (script == null || oldContent == null) {
              await deleteScripts(container, [saved]);
            } else {
              markScriptChanged(container, script.id);
              container
                  .read(scriptsProvider.notifier)
                  .put(
                    await script.save(
                      oldContent,
                      lane: container.read(profileQueueProvider),
                    ),
                  );
            }
          },
          script: saved.id,
          // Only while the script still holds this save, not a later one.
          written: () async {
            final stored =
                (container.read(scriptsProvider).value ?? const <Script>[]).get(
                  saved.id,
                );
            return stored != null && await stored.content == content;
          },
        );
    // In the profile lane, as the take-back of an earlier save runs there.
    final unsaved = next;
    next = await container
        .read(settingsUndoJournalProvider)
        .lane(
          () =>
              unsaved.save(content, lane: container.read(profileQueueProvider)),
        );
    final url = _editingUrl;
    if (url != null) {
      if (url.isEmpty) {
        await next.clearRemoteUrl();
      } else {
        await next.saveRemoteUrl(url);
      }
      _urls[next.id] = Future.value(url.isEmpty ? null : url);
    }
    notifier.put(next);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _open([Script? script]) async {
    _editingUrl = null;
    final raw = (await script?.content) ?? scriptTemplate;
    if (!mounted) return;
    unawaited(
      BaseNavigator.push<void>(
        context,
        ScriptEditorScreen(
          title: script?.label ?? '',
          content: raw,
          onRemoteDownload: (url) => _editingUrl = url,
          onLocalImport: () => _editingUrl = '',
          onSave: (title, content) => _save(title, content, script),
          onLeave: (title, content) async {
            // A rename alone is a change too.
            if (content == raw && title == (script?.label ?? '')) return true;
            final choice = await showSaveChangesDialog(context);
            if (choice == SaveChoice.save) {
              unawaited(_save(title, content, script));
              return false;
            }
            return choice == SaveChoice.discard;
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final scripts = ref.watch(scriptsProvider).value ?? const <Script>[];
    return SettingsPage(
      title: l.setScripts,
      onReset: _resetAll,
      resetText: l.setScriptsResetText,
      fab: scripts.isEmpty
          ? null
          : IskraFab(
              label: l.setScriptsAdd,
              icon: IskraIcons.plus,
              onPressed: _open,
            ),
      children: [
        if (scripts.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: IskraSpace.s20),
            child: EmptyState(
              icon: IskraIcons.code,
              title: l.setScriptsEmpty,
              text: l.setScriptsEmptyText,
              actions: [
                IskraButton.primary(
                  label: l.setScriptsAdd,
                  icon: IskraIcons.plus,
                  onPressed: _open,
                ),
              ],
            ),
          )
        else ...[
          SetHint(
            l.setScriptsHint,
            padding: const EdgeInsets.fromLTRB(
              IskraSpace.s1,
              0,
              IskraSpace.s1,
              IskraSpace.s3,
            ),
          ),
          IskraCardList(
            children: [
              for (final script in scripts)
                FutureBuilder<String?>(
                  future: _urlOf(script),
                  builder: (_, snapshot) {
                    final url = snapshot.data;
                    final busy = ref.watch(
                      isUpdatingProvider(script.updatingKey),
                    );
                    return IskraRow(
                      icon: url == null ? IskraIcons.file : IskraIcons.link,
                      title: script.label,
                      subtitle: url,
                      // Not while a refresh writes the same script.
                      onTap: busy ? null : () => _open(script),
                      trailing: busy
                          ? const IskraTrailing.widget(
                              IskraSpinner(small: true),
                            )
                          : IskraTrailing.widget(
                              IskraMenuButton<_ScriptAction>(
                                items: [
                                  if (url != null)
                                    IskraMenuItem(
                                      value: _ScriptAction.sync,
                                      label: l.setScriptSync,
                                      icon: IskraIcons.refresh,
                                    ),
                                  IskraMenuItem(
                                    value: _ScriptAction.edit,
                                    label: l.setEdit,
                                    icon: IskraIcons.edit,
                                  ),
                                  IskraMenuItem(
                                    value: _ScriptAction.delete,
                                    label: l.setDelete,
                                    icon: IskraIcons.trash,
                                    danger: true,
                                  ),
                                ],
                                onSelected: (action) => switch (action) {
                                  _ScriptAction.sync => _sync(script),
                                  _ScriptAction.edit => _open(script),
                                  _ScriptAction.delete => _delete(script),
                                },
                              ),
                            ),
                    );
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}

enum _ScriptAction { sync, edit, delete }
