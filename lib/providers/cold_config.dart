// The settings a running core takes only with a full apply of the profile.
// The hot ones (`updateParamsProvider`: tunnel, LAN, process lookup, mode,
// log level, IPv6, TCP concurrency, mixed port) go through `updateConfig`;
// everything else that shapes the built config is gathered here, so one
// listener can re-apply the profile when any of it changes.

import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the built config depends on beyond the hot parameters, with the
/// profile it was built for.
typedef ColdConfigInputs = ({int? profileId, Object inputs});

final coldConfigInputsProvider = Provider<ColdConfigInputs>((ref) {
  final patch = ref.watch(patchClashConfigProvider);
  final setup = ref.watch(currentSetupStateProvider);
  return (
    profileId: setup?.profileId,
    inputs: (
      // The hot fields are set to their defaults, so changing them alone
      // does not count here.
      patch.copyWith(
        tun: defaultTun,
        allowLan: false,
        findProcessMode: defaultClashConfig.findProcessMode,
        mode: defaultClashConfig.mode,
        logLevel: defaultClashConfig.logLevel,
        ipv6: false,
        tcpConcurrent: defaultClashConfig.tcpConcurrent,
        mixedPort: defaultClashConfig.mixedPort,
      ),
      setup,
      ref.watch(overrideDnsProvider),
      ref.watch(networkSettingProvider.select((s) => s.appendSystemDns)),
      ref.watch(vpnSettingProvider.select((s) => s.systemProxy)),
      ref.watch(appSettingProvider.select((s) => s.userAgent)),
      ref.watch(appSettingProvider.select((s) => s.geoUpdateInterval)),
    ),
  );
});

/// Whether a change of [coldConfigInputsProvider] calls for a re-apply: the
/// same profile with other inputs. A new profile is applied by its own
/// switch (`fullSetup`).
bool needsColdApply(ColdConfigInputs? previous, ColdConfigInputs next) =>
    previous != null &&
    previous.profileId != null &&
    previous.profileId == next.profileId &&
    previous.inputs != next.inputs;
