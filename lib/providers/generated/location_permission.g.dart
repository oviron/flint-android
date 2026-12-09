// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../location_permission.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LocationPermission)
final locationPermissionProvider = LocationPermissionProvider._();

final class LocationPermissionProvider
    extends $NotifierProvider<LocationPermission, LocationPermissionState> {
  LocationPermissionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationPermissionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationPermissionHash();

  @$internal
  @override
  LocationPermission create() => LocationPermission();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocationPermissionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocationPermissionState>(value),
    );
  }
}

String _$locationPermissionHash() =>
    r'6b6e0d01921f393d0c35c3f9ff6bba9ad3530e05';

abstract class _$LocationPermission extends $Notifier<LocationPermissionState> {
  LocationPermissionState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<LocationPermissionState, LocationPermissionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LocationPermissionState, LocationPermissionState>,
              LocationPermissionState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
