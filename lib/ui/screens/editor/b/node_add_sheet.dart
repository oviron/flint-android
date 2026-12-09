import 'package:flint/ingest/normalize.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// What the add sheet ended with: the link was added inside it, or the
/// caller opens the QR scanner or the manual form.
enum NodeAddChoice { added, qr, manual }

/// «Добавить узел»: a link or subscription URL, a QR code or the manual
/// form. [onLink] imports a link and returns an error to show, or null.
Future<NodeAddChoice?> showNodeAddSheet(
  BuildContext context, {
  required String profileLabel,
  required Future<String?> Function(String input) onLink,
}) {
  final l10n = AppLocalizations.of(context);
  return showIskraSheet<NodeAddChoice>(
    context: context,
    title: l10n.edBAddNode,
    crumb: l10n.edBNodeAddCrumb(profileLabel),
    builder: (sheetContext) => _Ways(onLink: onLink),
  );
}

class _Ways extends StatelessWidget {
  final Future<String?> Function(String input) onLink;

  const _Ways({required this.onLink});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sheet = IskraSheet.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IskraRow(
          icon: IskraIcons.clipboard,
          iconStyle: IskraRowIcon.accent,
          title: l10n.edBAddByLink,
          subtitle: l10n.edBAddByLinkSub,
          onTap: () => sheet.push(
            IskraSheetPage(
              title: l10n.edBAddByLink,
              builder: (_) => _LinkPage(onLink: onLink),
            ),
          ),
        ),
        IskraRow(
          icon: IskraIcons.qr,
          title: l10n.edBAddByQr,
          subtitle: l10n.edBAddByQrSub,
          onTap: () => Navigator.of(context).pop(NodeAddChoice.qr),
        ),
        IskraRow(
          icon: IskraIcons.edit,
          title: l10n.edBAddManually,
          subtitle: l10n.edBAddManuallySub,
          onTap: () => Navigator.of(context).pop(NodeAddChoice.manual),
        ),
      ],
    );
  }
}

class _LinkPage extends StatefulWidget {
  final Future<String?> Function(String input) onLink;

  const _LinkPage({required this.onLink});

  @override
  State<_LinkPage> createState() => _LinkPageState();
}

class _LinkPageState extends State<_LinkPage> {
  final _controller = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _pasteClipboard();
  }

  // The clipboard is read once, when the page opens, and only used when it
  // holds something the pipeline can take.
  Future<void> _pasteClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (!mounted || _controller.text.isNotEmpty) return;
    if (text.isNotEmpty && isIngestable(text)) {
      setState(() => _controller.text = text);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onLink(text);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(NodeAddChoice.added);
    } else {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: IskraSpace.s4,
      children: [
        IskraTextField(
          label: l10n.edBLinkField,
          controller: _controller,
          hint: 'vless://…',
          error: _error,
          mono: true,
          maxLines: 4,
          autofocus: _controller.text.isEmpty,
          keyboardType: TextInputType.url,
        ),
        IskraButton.primary(
          label: l10n.edBAdd,
          expand: true,
          busy: _busy,
          onPressed: _busy ? null : _add,
        ),
      ],
    );
  }
}
