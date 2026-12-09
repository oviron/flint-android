import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/init_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../iskra/iskra_host.dart';

void main() {
  testWidgets('a failed start shows the error and copies it whole', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final stack = StackTrace.fromString('#0 main (file:///main.dart:1:1)');
    await tester.pumpWidget(
      iskraHost(
        InitErrorScreen(error: StateError('no database'), stack: stack),
      ),
    );
    expect(find.text('Init Failed'), findsOneWidget);
    expect(find.byType(EventCard), findsOneWidget);
    expect(find.textContaining('no database'), findsOneWidget);
    expect(find.textContaining('main.dart:1:1'), findsOneWidget);

    await tester.tap(find.text('Copy Details'));
    await tester.pump();
    expect(copied, startsWith('=== ERROR ===\n'));
    expect(copied, contains('no database'));
    expect(copied, endsWith('=== STACK TRACE ===\n$stack'));
    expect(find.text('Error details copied to clipboard'), findsOneWidget);
  });
}
