import 'package:flint/l10n/l10n.dart';
import 'package:flint/providers/location_permission.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// Asks for what Android needs before Flint can read the Wi-Fi name: the
/// location permission, the location toggle, and the background grant.
/// True when the name can be read now.
Future<bool> ensureLocationForSsid(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final notifier = ref.read(locationPermissionProvider.notifier);
  // A change made in system settings while Flint was away counts.
  await notifier.refresh();
  if (!context.mounted) return false;
  switch (ref.read(locationPermissionProvider)) {
    case LocationPermissionState.granted:
      await _ensureBackground(context, notifier);
      return true;
    case LocationPermissionState.serviceDisabled:
      await _openSettingsDialog(context, l.locationServicesDisabled);
      return false;
    case LocationPermissionState.notDetermined:
    case LocationPermissionState.denied:
      final agreed = await showIskraDialog(
        context: context,
        icon: IskraIcons.wifi,
        title: l.locationPermissionTitle,
        text: l.locationPermissionExplanation,
        confirmLabel: l.permissionAllow,
        cancelLabel: l.permissionNotNow,
      );
      if (!agreed) return false;
      final result = await notifier.request();
      if (!context.mounted) return false;
      if (result == LocationPermissionState.serviceDisabled) {
        await _openSettingsDialog(context, l.locationServicesDisabled);
        return false;
      }
      // Android will not ask again, and may not have shown anything.
      if (result == LocationPermissionState.permanentlyDenied) {
        await _openSettingsDialog(context, l.locationPermissionExplanation);
        return false;
      }
      if (result != LocationPermissionState.granted) return false;
      await _ensureBackground(context, notifier);
      return true;
    case LocationPermissionState.permanentlyDenied:
      await _openSettingsDialog(context, l.locationPermissionExplanation);
      return false;
  }
}

// The foreground grant reads the name while Flint is open; the background
// one keeps it readable when only the VPN service runs. A refusal here does
// not fail the gate.
Future<void> _ensureBackground(
  BuildContext context,
  LocationPermission notifier,
) async {
  if (await notifier.isBackgroundGranted()) return;
  if (!context.mounted) return;
  final l = AppLocalizations.of(context);
  final agreed = await showIskraDialog(
    context: context,
    icon: IskraIcons.wifi,
    title: l.permissionRequiredHint,
    text: l.backgroundLocationRationale,
    confirmLabel: l.permissionAllow,
    cancelLabel: l.permissionNotNow,
  );
  if (!agreed) return;
  if (await notifier.requestBackground()) return;
  // Android 11+ grants background location only in system settings.
  await openAppSettings();
}

Future<void> _openSettingsDialog(BuildContext context, String text) async {
  final l = AppLocalizations.of(context);
  final open = await showIskraDialog(
    context: context,
    icon: IskraIcons.wifi,
    title: l.permissionRequiredHint,
    text: text,
    confirmLabel: l.openSettings,
    cancelLabel: l.permissionNotNow,
  );
  if (open) await openAppSettings();
}
