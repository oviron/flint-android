import 'package:flint/common/common.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';

/// The person's answer to the one question about reports.
enum TelemetryChoice { all, crashesOnly, none }

/// Asks once whether Flint may send crash reports and statistics. Every
/// answer is a button: nothing is ticked for the person.
Future<TelemetryChoice> showTelemetryConsent() async {
  return await uiHost.showCommonDialog<TelemetryChoice>(
        dismissible: false,
        child: Builder(
          builder: (context) => IskraDialog(
            icon: IskraIcons.bug,
            title: appLocalizations.telemetryConsentTitle,
            text: appLocalizations.telemetryConsentDesc,
            actions: [
              IskraButton.text(
                label: appLocalizations.telemetryConsentNone,
                onPressed: () =>
                    Navigator.of(context).pop(TelemetryChoice.none),
              ),
              IskraButton.secondary(
                label: appLocalizations.telemetryConsentCrashes,
                onPressed: () =>
                    Navigator.of(context).pop(TelemetryChoice.crashesOnly),
              ),
              IskraButton.primary(
                label: appLocalizations.telemetryConsentAll,
                onPressed: () => Navigator.of(context).pop(TelemetryChoice.all),
              ),
            ],
          ),
        ),
      ) ??
      TelemetryChoice.none;
}
