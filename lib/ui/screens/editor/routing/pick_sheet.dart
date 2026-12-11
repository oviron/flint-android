import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/editor/routing/routing_pieces.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

typedef PickOption = ({String value, String label});

// One value out of many, with a search; null when the sheet is closed.
Future<String?> showPickSheet(
  BuildContext context, {
  required String title,
  required List<PickOption> options,
}) => showIskraSheet<String>(
  context: context,
  title: title,
  builder: (_) => _PickList(options),
);

class _PickList extends StatefulWidget {
  final List<PickOption> options;

  const _PickList(this.options);

  @override
  State<_PickList> createState() => _PickListState();
}

class _PickListState extends State<_PickList> {
  // A sheet's content is not lazy; past this the search narrows it down.
  static const _most = 60;

  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final q = _query.trim().toLowerCase();
    final hits = widget.options
        .where(
          (o) =>
              o.label.toLowerCase().contains(q) ||
              o.value.toLowerCase().contains(q),
        )
        .take(_most)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IskraSearchField(
          hint: l10n.edASearch,
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: IskraSpace.s3),
        if (hits.isEmpty) EditorHint(l10n.edANothingFound),
        for (final o in hits)
          IskraRow(
            title: o.label,
            subtitle: o.label == o.value ? null : o.value,
            onTap: () => Navigator.of(context).pop(o.value),
          ),
      ],
    );
  }
}
