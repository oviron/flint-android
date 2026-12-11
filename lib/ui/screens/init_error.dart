import 'package:flint/common/error_text.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// What a start that failed shows: the error and where it came from, to
/// copy into a report. The app's words are not loaded yet, so it is in
/// English.
class InitErrorScreen extends StatelessWidget {
  final Object error;
  final StackTrace stack;

  const InitErrorScreen({super.key, required this.error, required this.stack});

  String get details =>
      '=== ERROR ===\n${errorText(error)}\n\n=== STACK TRACE ===\n$stack';

  @override
  Widget build(BuildContext context) {
    final t = context.iskra;
    return IskraScaffold(
      appBar: const IskraAppBar(title: 'Init Failed', root: true),
      fab: IskraFab(
        label: 'Copy Details',
        icon: IskraIcons.copy,
        onPressed: () => _copy(context),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          IskraSpace.pageX,
          IskraSpace.s1,
          IskraSpace.pageX,
          IskraSize.fabClearance,
        ),
        children: [
          const EventCard(
            kind: EventKind.error,
            title:
                'The application encountered a critical error during '
                'startup and cannot continue.',
          ),
          const SectionHeader('Error Details'),
          IskraCard(
            padding: const EdgeInsets.all(IskraSpace.card),
            child: SelectableText(
              errorText(error),
              style: IskraType.body
                  .weight(FontWeight.w600)
                  .copyWith(color: t.danger),
            ),
          ),
          const SectionHeader('Stack Trace'),
          CodeBlock(stack.toString(), lineNumbers: false),
        ],
      ),
    );
  }

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: details));
    showIskraToast(context, 'Error details copied to clipboard');
  }
}
