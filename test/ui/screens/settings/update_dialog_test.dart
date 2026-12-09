import 'package:flint/state.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/settings/update_dialog.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../iskra/iskra_host.dart';

const _release = AppRelease(
  version: '0.3.0',
  tagName: 'v0.3.0',
  htmlUrl: 'https://github.com/oviron/flint-android/releases/tag/v0.3.0',
  notes: 'Faster start.',
  assetName: 'Flint-0.3.0-android-arm64-v8a.apk',
  downloadUrl: 'https://example.invalid/Flint-0.3.0-android-arm64-v8a.apk',
  size: 52428800,
  sha256: '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
);

class _Update extends AppUpdateNotifier {
  final UpdateState initial;
  final calls = <String>[];

  _Update(this.initial);

  @override
  UpdateState build() => initial;

  @override
  Future<AppRelease?> checkForUpdates({bool manual = true}) async {
    calls.add('check');
    return null;
  }

  @override
  void cancelDownload() => calls.add('cancel');

  @override
  Future<void> startInstall({
    required Future<bool> Function() confirmInstallPermission,
  }) async {
    calls.add('install ${await confirmInstallPermission()}');
  }
}

void main() {
  setUpAll(() {
    globalState.packageInfo = PackageInfo(
      appName: 'Flint',
      packageName: 'io.github.oviron.flint',
      version: '0.2.7',
      buildNumber: '1',
    );
  });

  Future<_Update> pump(WidgetTester tester, UpdateState state) async {
    final update = _Update(state);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appUpdateProvider.overrideWith(() => update)],
        child: iskraHost(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showUpdateDialog(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return update;
  }

  testWidgets('a new version: what changed, later or install', (tester) async {
    final update = await pump(
      tester,
      const UpdateState(enabled: true, latest: _release),
    );
    expect(find.byType(IskraDialog), findsOneWidget);
    expect(find.text('0.2.7 → 0.3.0 · 50 MB'), findsOneWidget);
    expect(find.text('Faster start.'), findsOneWidget);
    await tester.tap(find.text('Install'));
    await tester.pumpAndSettle();
    // Android asks for the right to install first.
    expect(find.text('Open settings'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(update.calls, ['install true']);

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.byType(IskraDialog), findsNothing);
  });

  testWidgets('a download in progress can only be cancelled', (tester) async {
    final update = await pump(
      tester,
      const UpdateState(
        enabled: true,
        stage: UpdateStage.downloading,
        latest: _release,
        downloadReceived: 26214400,
        downloadTotal: 52428800,
      ),
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.textContaining('25 MB / 50 MB'), findsOneWidget);
    expect(find.text('Install'), findsNothing);
    await tester.tap(find.text('Cancel'));
    expect(update.calls, ['cancel']);
  });

  testWidgets('no new version: up to date', (tester) async {
    await pump(tester, const UpdateState(enabled: true));
    expect(find.text('Check for updates'), findsNothing);
    expect(find.text('Up to date'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.byType(IskraDialog), findsNothing);
  });

  testWidgets('a failed check says why and can try again', (tester) async {
    final update = await pump(
      tester,
      const UpdateState(enabled: true, error: 'HTTP 503'),
    );
    expect(find.text('HTTP 503'), findsOneWidget);
    await tester.tap(find.text('Check for updates'));
    expect(update.calls, ['check']);
  });
}
