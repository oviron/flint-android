import 'package:flint/providers/location_permission.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');

// permission_handler's status codes.
const _denied = 0;
const _granted = 1;
const _permanentlyDenied = 4;

/// Android as permission_handler 14 reports it: [answer] to a request, and
/// [status] when only read, which never says permanently denied.
class _FakeAndroid {
  int answer = _denied;
  int status = _denied;

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_permissions, (call) async {
          switch (call.method) {
            case 'requestPermissions':
              return {
                for (final p in call.arguments as List<Object?>) p: answer,
              };
            case 'checkPermissionStatus':
              return status;
            case 'checkServiceStatus':
              return 1; // enabled
          }
          return null;
        });
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeAndroid android;
  late ProviderContainer container;

  setUp(() async {
    android = _FakeAndroid()..install();
    container = ProviderContainer();
    container.read(locationPermissionProvider);
    await Future<void>.delayed(Duration.zero);
  });

  tearDown(() {
    container.dispose();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_permissions, null);
  });

  LocationPermission notifier() =>
      container.read(locationPermissionProvider.notifier);
  LocationPermissionState state() => container.read(locationPermissionProvider);

  test('a plain denial can be asked again', () async {
    expect(await notifier().request(), LocationPermissionState.denied);
    await notifier().refresh();
    expect(state(), LocationPermissionState.denied);
  });

  test(
    'a refusal for good outlives the status reads that say denied',
    () async {
      android.answer = _permanentlyDenied;
      expect(
        await notifier().request(),
        LocationPermissionState.permanentlyDenied,
      );
      await notifier().refresh();
      expect(state(), LocationPermissionState.permanentlyDenied);

      // Allowed in Android's settings meanwhile.
      android.status = _granted;
      await notifier().refresh();
      expect(state(), LocationPermissionState.granted);

      // Taken back there again: denied, and may be asked for once more.
      android.status = _denied;
      await notifier().refresh();
      expect(state(), LocationPermissionState.denied);
    },
  );
}
