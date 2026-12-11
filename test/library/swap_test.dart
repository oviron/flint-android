import 'package:flint/common/constant.dart';
import 'package:flint/library/swap.dart';
import 'package:flint/plugins/service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const library = MethodChannel('$packageName/library');
  const serviceChannel = MethodChannel('$packageName/service');

  tearDown(() {
    messenger.setMockMethodCallHandler(library, null);
    messenger.setMockMethodCallHandler(serviceChannel, null);
  });

  group('gcInstalledLibraries', () {
    late List<String> deleted;

    void installed(List<(String, String)> versions, {String? active}) {
      deleted = [];
      messenger.setMockMethodCallHandler(library, (call) async {
        switch (call.method) {
          case 'listInstalled':
            return [
              for (final (label, version) in versions)
                {
                  'label': label,
                  'version': version,
                  'dir': '/libs/$label-$version',
                  'sizeBytes': 1,
                },
            ];
          case 'activeDirs':
            return {'compat': active};
          case 'deleteInstalled':
            deleted.add((call.arguments as Map)['dir'] as String);
            return true;
        }
        return null;
      });
    }

    test('keeps the two newest of a label and deletes the rest', () async {
      installed([
        ('compat', '0.3.18'),
        ('compat', '0.3.20'),
        ('compat', '0.3.9'),
        ('compat', '0.3.19'),
        ('full', '0.3.1'),
      ]);
      await gcInstalledLibraries('compat');
      expect(
        deleted,
        unorderedEquals(['/libs/compat-0.3.18', '/libs/compat-0.3.9']),
      );
    });

    test('the active version is kept even when it is old', () async {
      installed([
        ('compat', '0.3.18'),
        ('compat', '0.3.20'),
        ('compat', '0.3.9'),
      ], active: '/libs/compat-0.3.9');
      await gcInstalledLibraries('compat');
      expect(deleted, ['/libs/compat-0.3.18']);
    });
  });

  group('recycleRemote', () {
    late List<String> steps;
    late Service svc;

    setUp(() {
      steps = [];
      svc = Service();
      messenger.setMockMethodCallHandler(serviceChannel, (call) async {
        if (call.method == 'requestStop') {
          steps.add('kill, deliberate: ${svc.swapInProgress}');
          return true;
        }
        return null;
      });
    });

    CoreRecycle recycle() => (
      stop: () async => steps.add('stop'),
      restartCore: (start) async => steps.add('restart, start: $start'),
    );

    test('a running tunnel is stopped first and started again', () async {
      await recycleRemote(wasRunning: true, recycle: recycle(), via: svc);
      expect(steps, ['stop', 'kill, deliberate: true', 'restart, start: true']);
      expect(svc.swapInProgress, isFalse);
    });

    test('a stopped one is not started', () async {
      await recycleRemote(wasRunning: false, recycle: recycle(), via: svc);
      expect(steps, ['kill, deliberate: true', 'restart, start: false']);
    });

    test('a kill that fails still clears the deliberate mark', () async {
      messenger.setMockMethodCallHandler(serviceChannel, (call) async {
        throw PlatformException(code: 'gone');
      });
      await expectLater(
        recycleRemote(wasRunning: false, recycle: recycle(), via: svc),
        throwsA(isA<PlatformException>()),
      );
      expect(svc.swapInProgress, isFalse);
      expect(steps, isEmpty);
    });

    test('off Android nothing is recycled', () async {
      await recycleRemote(wasRunning: true, recycle: recycle());
      expect(steps, isEmpty);
    });
  });
}
