import 'package:flint/state.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/settings/update_dialog.dart';
import 'package:flint/update/model.dart';
import 'package:flint/update/providers.dart';
import 'package:material_ui/material_ui.dart';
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
    appBuild = AppBuild(
      packageInfo: PackageInfo(
        appName: 'Flint',
        packageName: 'io.github.oviron.flint',
        version: '0.2.7',
        buildNumber: '1',
      ),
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

  for (final stage in [UpdateStage.idle, UpdateStage.downloading]) {
    testWidgets(
      'a phone on its side keeps the buttons in sight (${stage.name})',
      (tester) async {
        tester.view.physicalSize = const Size(780, 360) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await pump(
          tester,
          UpdateState(
            enabled: true,
            stage: stage,
            latest: AppRelease(
              version: _release.version,
              tagName: _release.tagName,
              htmlUrl: _release.htmlUrl,
              notes: [for (var i = 1; i <= 40; i++) '- change $i'].join('\n'),
              assetName: _release.assetName,
              downloadUrl: _release.downloadUrl,
              size: _release.size,
              sha256: _release.sha256,
            ),
            downloadReceived: 1,
            downloadTotal: 2,
          ),
        );
        expect(tester.takeException(), isNull);
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        final dialog = tester.getRect(find.byType(IskraDialog));
        expect(dialog.bottom, lessThanOrEqualTo(screen.height));
        for (final label
            in stage == UpdateStage.idle ? ['Later', 'Install'] : ['Cancel']) {
          final button = tester.getRect(find.text(label));
          expect(
            button.bottom,
            lessThanOrEqualTo(dialog.bottom),
            reason: label,
          );
          expect(find.text(label).hitTestable(), findsOneWidget, reason: label);
        }
      },
    );
  }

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
