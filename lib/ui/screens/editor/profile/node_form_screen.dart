import 'package:flint/l10n/l10n.dart';
import 'package:flint/profile_routing/model_edits.dart';
import 'package:flint/profile_routing/node_draft.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/profile_problem.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/profile/profile_edits.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/ui/screens/editor/profile/yaml_screen.dart';
import 'package:flint/common/navigator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flint/ui/screens/editor/common/edit_feedback.dart';
import 'package:flint/ui/screens/editor/common/text_sheet.dart';

/// The fields typed straight into the form; the rest open a sheet.
const _inlineFields = {'name', 'server', 'port', 'uuid', 'password'};

/// A node as a form: name, address, type, port and its secret up top,
/// encryption as rows, transport and rare options folded. «YAML» opens
/// every field. Saving keeps keys the form does not know.
class NodeFormScreen extends ConsumerStatefulWidget {
  final int profileId;

  /// The node to edit; null makes a new one.
  final String? nodeName;

  const NodeFormScreen({super.key, required this.profileId, this.nodeName});

  @override
  ConsumerState<NodeFormScreen> createState() => _NodeFormScreenState();
}

class _NodeFormScreenState extends ConsumerState<NodeFormScreen> with FormSave {
  RoutingModel? _model;
  NodeDraft? _draft;
  String? _original;
  final _controllers = <String, TextEditingController>{};
  final _revealed = <String>{};
  final _errors = <String, String>{};
  final _touched = <String>{};
  bool _tried = false;
  bool _transportOpen = false;
  bool _extraOpen = false;

  ProfileEditRepo get _repo => ref.read(profileEditRepoProvider);

  @override
  void initState() {
    super.initState();
    _original = widget.nodeName;
    _load();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final model = await _repo.readModel(widget.profileId);
    if (!mounted) return;
    final node = model.servers.whereType<NodeSource>().where(
      (s) => s.name == _original,
    );
    _reset(
      model,
      node.isEmpty ? NodeDraft.blank() : NodeDraft.fromProxy(node.first.proxy),
    );
  }

  void _reset(RoutingModel model, NodeDraft draft) {
    for (final id in _inlineFields) {
      final c = _controllers.putIfAbsent(id, TextEditingController.new);
      c.text = draft.text(id);
    }
    setState(() {
      _model = model;
      _draft = draft;
      _errors.clear();
      // What a stored node lacks is said at once.
      _touched
        ..clear()
        ..addAll(_original == null ? const [] : nodeProblems(draft).keys);
      _tried = false;
    });
  }

  // What to say is wrong. A field not filled in yet is not a mistake until
  // it was edited or the node was to be saved.
  Map<String, NodeProblem> _problems(NodeDraft d) => {
    for (final MapEntry(key: id, value: problem) in nodeProblems(d).entries)
      if (_tried || problem != NodeProblem.required || _touched.contains(id))
        id: problem,
  };

  void _set(String id, Object? value) {
    setState(() {
      _draft![id] = value;
      _errors.remove(id);
      _touched.add(id);
    });
  }

  bool get _dirty => _draft?.isDirty ?? false;

  bool _validate(AppLocalizations l10n, NodeDraft d) {
    _errors.clear();
    final name = d.text('name').trim();
    if (name.isEmpty) {
      _errors['name'] = l10n.edBErrName;
    } else if (takenNames(_model!, except: _original).contains(name)) {
      _errors['name'] = l10n.edBErrNameTaken;
    }
    if (d.text('server').trim().isEmpty) _errors['server'] = l10n.edBErrServer;
    final port = int.tryParse(d.text('port').trim());
    // Hysteria2 may have a range of ports (`ports`) instead.
    final portless =
        d.text('port').trim().isEmpty && d.original['ports'] != null;
    if (!portless && (port == null || port < 1 || port > 65535)) {
      _errors['port'] = l10n.edBErrPort;
    }
    setState(() => _tried = true);
    return _errors.isEmpty && nodeProblems(d).isEmpty;
  }

  Future<bool> _save() async {
    final l10n = AppLocalizations.of(context);
    final d = _draft;
    final m = _model;
    if (d == null || m == null || !_validate(l10n, d)) return false;
    final name = d.text('name').trim();
    final original = _original;
    // Saved onto the profile as it is at write time: the edited fields go
    // onto the node as it is now, so whatever changed meanwhile (a
    // subscription update) is kept; the name is checked against it again.
    return saveEdit(
      () => editModel(_repo, widget.profileId, (current) {
        if (takenNames(current, except: original).contains(name)) {
          throw EditRefused(l10n.edBErrNameTaken);
        }
        final now = current.servers.whereType<NodeSource>().where(
          (s) => s.name == original,
        );
        // Gone since the form opened (a subscription update renamed or
        // dropped it): saved as new, it would bring the old server back.
        if (original != null && now.isEmpty) {
          throw EditRefused(l10n.edBNodeChangedMeanwhile);
        }
        if (original == null) {
          return current.copyWith(
            servers: [
              ...current.servers,
              ServerSource.node(name: name, proxy: d.toProxy()),
            ],
          );
        }
        return current.updateNode(original, d.applyTo(now.first.proxy));
      }, renamed: {if (original != null && original != name) original: name}),
    );
  }

  Future<void> _openYaml() async {
    final d = _draft;
    if (d == null) return;
    final saved = await BaseNavigator.push<Map<String, dynamic>>(
      context,
      NodeYamlScreen(
        profileId: widget.profileId,
        nodeName: _original,
        proxy: d.toProxy(),
        stored: d.original,
      ),
    );
    if (saved == null || !mounted) return;
    // The YAML screen wrote the node: the form now edits the saved copy.
    final model = await _repo.readModel(widget.profileId);
    if (!mounted) return;
    _original = saved['name'].toString();
    _reset(model, NodeDraft.fromProxy(saved));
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

  String _label(AppLocalizations l10n, String id) => switch (id) {
    'name' => l10n.edBFieldName,
    'server' => l10n.edBFieldServer,
    'type' => l10n.edBFieldType,
    'port' => l10n.edBFieldPort,
    'uuid' => 'UUID',
    'password' => l10n.edBFieldPassword,
    'ssCipher' || 'vmessCipher' => l10n.edBFieldCipher,
    'tls' => 'TLS',
    'servername' || 'sni' => l10n.edBFieldSni,
    'realityKey' => l10n.edBFieldRealityKey,
    'realityShortId' => 'short-id',
    'fingerprint' => l10n.edBFieldFingerprint,
    'network' => l10n.edBFieldNetwork,
    'wsPath' || 'h2Path' || 'httpPath' || 'xhttpPath' => l10n.edBFieldPath,
    'wsHost' || 'h2Host' || 'xhttpHost' => 'Host',
    'grpcService' => l10n.edBFieldServiceName,
    'xhttpMode' => l10n.edBFieldMode,
    'udp' => 'UDP',
    'packetEncoding' => l10n.edBFieldPacketEncoding,
    'flow' => 'Flow',
    'alterId' => 'Alter ID',
    'alpn' => 'ALPN',
    'skipCertVerify' => l10n.edBFieldSkipCert,
    'obfs' => l10n.edBFieldObfs,
    'obfsPassword' => l10n.edBFieldObfsPassword,
    'up' => l10n.edBFieldUp,
    'down' => l10n.edBFieldDown,
    'congestion' => l10n.edBFieldCongestion,
    'udpRelay' => l10n.edBFieldUdpRelay,
    _ => id,
  };

  String _display(NodeDraft d, NodeField f) => switch (f.kind) {
    NodeFieldKind.list => ((d[f.id] as List?) ?? const []).join(', '),
    NodeFieldKind.toggle => '',
    _ => d.text(f.id),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final d = _draft;
    final name = d?.text('name').trim() ?? '';
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: IskraScaffold(
        appBar: IskraAppBar(
          title: name.isNotEmpty ? name : (_original ?? l10n.edBNewNode),
          subtitle: l10n.edBNodeSubtitle(profileLabel(ref, widget.profileId)),
          actions: [
            Tooltip(
              message: l10n.edBOpenNodeYaml,
              excludeFromSemantics: true,
              child: IskraButton.text(
                label: l10n.edBYaml,
                icon: IskraIcons.code,
                onPressed: d == null ? null : _openYaml,
              ),
            ),
          ],
        ),
        bottom: IskraDock(
          children: [
            IskraButton.primary(
              label: l10n.actionSave,
              large: true,
              busy: saving,
              // A node the core would refuse is not saved: the fields
              // that keep it say why.
              onPressed: d == null || saving || _problems(d).isNotEmpty
                  ? null
                  : _save,
            ),
          ],
        ),
        body: d == null ? const EditorLoading() : _form(l10n, d),
      ),
    );
  }

  Widget _form(AppLocalizations l10n, NodeDraft d) {
    final known = nodeFormTypes.contains(d.type);
    final main = d.fieldsIn(NodeSection.main);
    final tls = d.fieldsIn(NodeSection.tls);
    final transport = d.fieldsIn(NodeSection.transport);
    final extra = d.fieldsIn(NodeSection.extra);
    // A problem keeps the section open: it says why saving is off.
    final problems = _problems(d);
    final extraOpen = _extraOpen || extra.any((f) => problems[f.id] != null);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        IskraSpace.pageX,
        IskraSpace.s1,
        IskraSpace.pageX,
        IskraSpace.s6,
      ),
      children: [
        SaveErrorCard(saveError, profileId: widget.profileId),
        _textField(l10n, d, 'name'),
        const SizedBox(height: IskraSpace.s3),
        _textField(l10n, d, 'server', mono: true),
        const SizedBox(height: IskraSpace.s3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: IskraSpace.s3,
          children: [
            Expanded(
              child: SelectField(
                label: _label(l10n, 'type'),
                value: nodeTypeLabel(d.type),
                onTap: known
                    ? () => _pickChoice(l10n, d, nodeField('type'))
                    : null,
              ),
            ),
            Expanded(
              child: _textField(
                l10n,
                d,
                'port',
                mono: true,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        for (final f in main)
          if (!const {'name', 'server', 'port', 'type'}.contains(f.id)) ...[
            const SizedBox(height: IskraSpace.s3),
            if (_inlineFields.contains(f.id))
              _textField(l10n, d, f.id, mono: true)
            else
              SelectField(
                label: _label(l10n, f.id),
                value: _display(d, f),
                error: _problemText(l10n, problems[f.id]),
                onTap: () => _pickChoice(l10n, d, f),
              ),
          ],
        if (tls.isNotEmpty) ...[
          SectionHeader(l10n.edBSectionTls),
          IskraCardList(children: _tlsRows(l10n, d, tls)),
        ],
        if (transport.isNotEmpty || extra.isNotEmpty)
          const SizedBox(height: IskraSpace.s3),
        if (transport.isNotEmpty || extra.isNotEmpty)
          IskraCardList(
            children: [
              if (transport.isNotEmpty) ...[
                _foldRow(
                  title: l10n.edBTransport,
                  summary: _transportSummary(l10n, d),
                  open: _transportOpen,
                  onTap: () => setState(() => _transportOpen = !_transportOpen),
                ),
                if (_transportOpen)
                  for (final f in transport) _fieldRow(l10n, d, f),
              ],
              if (extra.isNotEmpty) ...[
                _foldRow(
                  title: l10n.edBMoreOptions,
                  summary: _extraSummary(d, extra),
                  open: extraOpen,
                  onTap: () => setState(() => _extraOpen = !_extraOpen),
                ),
                if (extraOpen)
                  for (final f in extra) _fieldRow(l10n, d, f),
              ],
            ],
          ),
        if (!known) ...[
          const SizedBox(height: IskraSpace.s4),
          Text(
            l10n.edBUnknownType,
            style: IskraType.caption.copyWith(color: context.iskra.text2),
          ),
        ],
      ],
    );
  }

  Widget _textField(
    AppLocalizations l10n,
    NodeDraft d,
    String id, {
    bool mono = false,
    TextInputType? keyboardType,
  }) {
    final f = nodeField(id);
    final secret = f.kind == NodeFieldKind.secret;
    final shown = _revealed.contains(id);
    final label = _label(l10n, id);
    return IskraTextField(
      label: label,
      controller: _controllers[id],
      mono: mono,
      obscure: secret && !shown,
      error: _errors[id] ?? _problemText(l10n, _problems(d)[id]),
      keyboardType: keyboardType,
      inputFormatters: keyboardType == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      onChanged: (v) => _set(id, v),
      trailing: secret
          ? IskraIconButton(
              icon: shown ? IskraIcons.eyeOff : IskraIcons.eye,
              tooltip: shown
                  ? l10n.edBHideField(label)
                  : l10n.edBShowField(label),
              variant: IskraIconButtonVariant.muted,
              onPressed: () => setState(
                () => shown ? _revealed.remove(id) : _revealed.add(id),
              ),
            )
          : null,
    );
  }

  List<Widget> _tlsRows(
    AppLocalizations l10n,
    NodeDraft d,
    List<NodeField> tls,
  ) {
    final problems = _problems(d);
    final rows = <Widget>[];
    for (final f in tls) {
      if (f.id == 'realityShortId') continue;
      if (f.id == 'realityKey') {
        final on =
            d.text('realityKey').isNotEmpty ||
            d.text('realityShortId').isNotEmpty;
        rows.add(
          IskraRow(
            title: 'Reality',
            subtitle:
                _problemText(
                  l10n,
                  problems['realityKey'] ?? problems['realityShortId'],
                ) ??
                (on ? l10n.edBRealitySubtitle(secretMask) : l10n.edBNotSet),
            trailing: IskraTrailing.widget(
              IskraIcon(IskraIcons.lock, size: 16, color: context.iskra.text2),
            ),
            onTap: () => _editReality(l10n, d),
          ),
        );
        continue;
      }
      rows.add(_fieldRow(l10n, d, f));
    }
    return rows;
  }

  Widget _foldRow({
    required String title,
    required String summary,
    required bool open,
    required VoidCallback onTap,
  }) {
    return IskraRow(
      title: title,
      subtitle: summary,
      onTap: onTap,
      trailing: IskraTrailing.widget(
        IskraIcon(
          open ? IskraIcons.chevronUp : IskraIcons.chevronDown,
          size: 20,
          color: context.iskra.text3,
        ),
      ),
    );
  }

  Widget _fieldRow(AppLocalizations l10n, NodeDraft d, NodeField f) {
    final label = _label(l10n, f.id);
    if (f.kind == NodeFieldKind.toggle) {
      return IskraRow(
        title: label,
        trailing: IskraTrailing.switcher(
          value: d.flag(f.id),
          onChanged: (v) => _set(f.id, v),
        ),
      );
    }
    final value = _display(d, f);
    final secret = f.kind == NodeFieldKind.secret;
    return IskraRow(
      title: label,
      subtitle: _problemText(l10n, _problems(d)[f.id]),
      trailing: IskraTrailing.value(
        value.isEmpty
            ? l10n.edBNotSet
            : secret
            ? secretMask
            : value,
        chevron: false,
      ),
      onTap: () => f.kind == NodeFieldKind.choice
          ? _pickChoice(l10n, d, f)
          : _editText(l10n, d, f),
    );
  }

  String? _problemText(AppLocalizations l10n, NodeProblem? problem) =>
      problem == null ? null : nodeProblemText(l10n, problem);

  Future<void> _pickChoice(
    AppLocalizations l10n,
    NodeDraft d,
    NodeField f,
  ) async {
    final current = d.text(f.id);
    final options = <(String, String)>[
      if (f.id != 'type') ('', l10n.edBNotSet),
      for (final c in f.choices) (c, f.id == 'type' ? nodeTypeLabel(c) : c),
      if (current.isNotEmpty && !f.choices.contains(current))
        (current, current),
    ];
    final picked = await showChoiceSheet<String>(
      context,
      title: _label(l10n, f.id),
      options: options,
      selected: current,
    );
    if (picked != null) _set(f.id, picked);
  }

  Future<void> _editText(
    AppLocalizations l10n,
    NodeDraft d,
    NodeField f,
  ) async {
    final value = await showTextSheet(
      context,
      title: _label(l10n, f.id),
      label: _label(l10n, f.id),
      initial: _display(d, f),
      mono: true,
      helper: f.kind == NodeFieldKind.list ? l10n.edBCommaList : null,
      secret: f.kind == NodeFieldKind.secret,
      keyboardType: f.kind == NodeFieldKind.number
          ? TextInputType.number
          : null,
    );
    if (value == null) return;
    _set(f.id, f.kind == NodeFieldKind.list ? splitList(value) : value.trim());
  }

  Future<void> _editReality(AppLocalizations l10n, NodeDraft d) async {
    final key = await showTextSheet(
      context,
      title: 'Reality',
      label: l10n.edBFieldRealityKey,
      initial: d.text('realityKey'),
      mono: true,
      secret: true,
    );
    if (key == null || !mounted) return;
    _set('realityKey', key.trim());
    final shortId = await showTextSheet(
      context,
      title: 'Reality',
      label: 'short-id',
      initial: d.text('realityShortId'),
      mono: true,
      secret: true,
    );
    if (shortId != null) _set('realityShortId', shortId.trim());
  }

  String _transportSummary(AppLocalizations l10n, NodeDraft d) {
    final parts = <String>[d.network];
    for (final f in d.fieldsIn(NodeSection.transport)) {
      if (f.id == 'network') continue;
      final v = _display(d, f);
      if (v.isEmpty) continue;
      if (f.id.endsWith('Path')) parts.add(l10n.edBPathValue(v));
      if (f.id == 'xhttpMode') parts.add(l10n.edBModeValue(v));
      if (f.id == 'grpcService') parts.add(v);
    }
    return parts.join(' · ');
  }

  String _extraSummary(NodeDraft d, List<NodeField> extra) {
    final l10n = AppLocalizations.of(context);
    final parts = <String>[
      for (final f in extra)
        if (f.kind == NodeFieldKind.toggle && d.flag(f.id))
          _label(l10n, f.id)
        else if (f.kind == NodeFieldKind.choice && d.text(f.id).isNotEmpty)
          d.text(f.id)
        else if (f.kind == NodeFieldKind.list && _display(d, f).isNotEmpty)
          '${_label(l10n, f.id)} ${_display(d, f)}',
    ];
    return parts.isEmpty ? l10n.edBNotSet : parts.join(' · ');
  }
}

/// A form field that opens a picker instead of a keyboard («Type ⇅»).
class SelectField extends StatelessWidget {
  final String label;
  final String value;

  /// Red line under the box, like a text field's error.
  final String? error;
  final VoidCallback? onTap;

  const SelectField({
    super.key,
    required this.label,
    required this.value,
    this.error,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    final message = error;
    if (message == null) return _box(t);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _box(t),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(
            message,
            style: IskraType.caption.copyWith(color: t.danger),
          ),
        ),
      ],
    );
  }

  Widget _box(IskraTokens t) {
    return Semantics(
      container: true,
      button: onTap != null,
      label: label,
      value: value,
      onTap: onTap,
      // The label and the value are drawn inside too.
      excludeSemantics: true,
      child: Material(
        color: t.surface,
        shape: RoundedRectangleBorder(
          borderRadius: IskraRadius.all(IskraRadius.m),
          side: BorderSide(color: t.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: IskraType.label.copyWith(
                            letterSpacing: 0,
                            color: t.text2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IskraType.body
                              .weight(FontWeight.w500)
                              .copyWith(
                                fontSize: 17,
                                height: 24 / 17,
                                color: t.text,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (onTap != null)
                    IskraIcon(IskraIcons.unfold, size: 20, color: t.text3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
