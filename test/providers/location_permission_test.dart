import 'package:flint/providers/location_permission.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_permissions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakePermissions android;
  late ProviderContainer container;

  setUp(() async {
    android = FakePermissions(answer: permissionDenied)..install();
    container = ProviderContainer();
    container.read(locationPermissionProvider);
    await Future<void>.delayed(Duration.zero);
  });

  tearDown(() => container.dispose());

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
      android.answer = permissionPermanentlyDenied;
      expect(
        await notifier().request(),
        LocationPermissionState.permanentlyDenied,
      );
      await notifier().refresh();
      expect(state(), LocationPermissionState.permanentlyDenied);

      // Allowed in Android's settings meanwhile.
      android.status = permissionGranted;
      await notifier().refresh();
      expect(state(), LocationPermissionState.granted);

      // Taken back there again: denied, and may be asked for once more.
      android.status = permissionDenied;
      await notifier().refresh();
      expect(state(), LocationPermissionState.denied);
    },
  );
}
