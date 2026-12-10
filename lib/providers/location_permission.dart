// SSID is location-sensitive: WifiInfo.getSSID() returns "<unknown ssid>"
// without ACCESS_FINE_LOCATION at runtime + the device location toggle on.
// NEARBY_WIFI_DEVICES does not unlock it; locationAlways covers background.

import 'package:flint/common/leave_app.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/location_permission.g.dart';

enum LocationPermissionState {
  granted,
  denied,
  notDetermined,
  permanentlyDenied,

  /// Permission is held but the device-level location toggle is off, so the
  /// SSID still reads back as `<unknown ssid>`. Distinct because the fix is
  /// "turn on location services", not "grant permission".
  serviceDisabled,
}

const _foreground = Permission.locationWhenInUse;
const _background = Permission.locationAlways;

LocationPermissionState _mapDenied(PermissionStatus status) {
  switch (status) {
    case PermissionStatus.permanentlyDenied:
    case PermissionStatus.restricted:
      return LocationPermissionState.permanentlyDenied;
    default:
      return LocationPermissionState.denied;
  }
}

bool _allowed(PermissionStatus status) =>
    status.isGranted || status.isLimited || status.isProvisional;

@Riverpod(keepAlive: true)
class LocationPermission extends _$LocationPermission {
  // Android said it will not ask again. Only the answer to a request says
  // so: a status read reports such a permission as merely denied, so the
  // refusal holds until a read finds the permission granted.
  bool _refused = false;

  @override
  LocationPermissionState build() {
    // Reconcile with the OS as soon as the provider is created so the stored
    // value never lags behind a grant made earlier or in system Settings.
    Future.microtask(refresh);
    return LocationPermissionState.notDetermined;
  }

  /// Re-read the OS status. Call after returning from system Settings or on
  /// app resume; build() already calls it once on creation.
  Future<void> refresh() async {
    final status = await _foreground.status;
    if (!_allowed(status)) {
      state = _refused
          ? LocationPermissionState.permanentlyDenied
          : _mapDenied(status);
      return;
    }
    _refused = false;
    final service = await _foreground.serviceStatus;
    state = service == ServiceStatus.disabled
        ? LocationPermissionState.serviceDisabled
        : LocationPermissionState.granted;
  }

  /// Trigger the system foreground-permission dialog, then re-evaluate
  /// (which also folds in the location-service toggle).
  Future<LocationPermissionState> request() async {
    final answer = await requestOverFlint(_foreground);
    if (!_allowed(answer)) _refused = answer.isPermanentlyDenied;
    await refresh();
    return state;
  }

  Future<bool> isBackgroundGranted() async {
    return (await _background.status).isGranted;
  }

  /// API <= 29 may grant background in the same dialog; API 30+ forces the
  /// user through system Settings ("Allow all the time").
  Future<bool> requestBackground() async {
    final status = await requestOverFlint(_background);
    return status.isGranted;
  }

  bool get isGranted => state == LocationPermissionState.granted;
}
