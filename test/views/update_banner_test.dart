import 'package:flint/l10n/l10n.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/views/update_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeUpdateNotifier extends AppUpdateNotifier {
  final UpdateState initial;
  bool dismissed = false;

  _FakeUpdateNotifier(this.initial);

  @override
  UpdateState build() => initial;

  @override
  Future<void> dismissBanner() async {
    dismissed = true;
    state = state.copyWith(dismissedVersion: state.latest?.version);
  }
}

const _sampleRelease = AppRelease(
  version: '0.2.0',
  tagName: 'v0.2.0',
  htmlUrl: 'https://github.com/oviron/flint-android/releases/tag/v0.2.0',
  notes: 'Auto-update support.',
  assetName: 'Flint-0.2.0-android-arm64-v8a.apk',
  downloadUrl:
      'https://github.com/oviron/flint-android/releases/download/v0.2.0/Flint-0.2.0-android-arm64-v8a.apk',
  size: 52428800,
  sha256: '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
);

Widget _wrap(_FakeUpdateNotifier notifier) {
  return ProviderScope(
    overrides: [appUpdateProvider.overrideWith(() => notifier)],
    child: const MaterialApp(
      localizationsDelegates: [AppLocalizations.delegate],
      supportedLocales: [Locale('en')],
      home: Scaffold(body: UpdateBanner()),
    ),
  );
}

void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  testWidgets('UpdateBanner renders version and dismisses on close tap', (
    tester,
  ) async {
    final notifier = _FakeUpdateNotifier(
      const UpdateState(enabled: true, latest: _sampleRelease),
    );
    await tester.pumpWidget(_wrap(notifier));
    await tester.pumpAndSettle();

    expect(find.text('Flint 0.2.0 available'), findsOneWidget);
    expect(find.textContaining('50.0 MB'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(notifier.dismissed, isTrue);
    expect(find.text('Flint 0.2.0 available'), findsNothing);
  });

  testWidgets('UpdateBanner shows progress bar while downloading', (
    tester,
  ) async {
    final notifier = _FakeUpdateNotifier(
      const UpdateState(
        enabled: true,
        stage: UpdateStage.downloading,
        latest: _sampleRelease,
        downloadReceived: 26214400,
        downloadTotal: 52428800,
      ),
    );
    await tester.pumpWidget(_wrap(notifier));
    await tester.pump();

    expect(find.textContaining('50%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('UpdateBanner stays hidden when disabled', (tester) async {
    final notifier = _FakeUpdateNotifier(
      const UpdateState(enabled: false, latest: _sampleRelease),
    );
    await tester.pumpWidget(_wrap(notifier));
    await tester.pumpAndSettle();

    expect(find.text('Flint 0.2.0 available'), findsNothing);
  });
}
