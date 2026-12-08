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
typedef ColdConfigInputs = ({int? profileId, bool complete, Object inputs});

/// False while Flint's DNS would hand the core an empty server list, as in
/// the middle of replacing the last server: the core refuses such a config
/// and the tunnel would stop.
bool dnsComplete({
  required bool overrideDns,
  required Dns dns,
  required Set<String> keys,
}) {
  if (!overrideDns || !dns.enable) return true;
  bool filled(String key, List<String> list) =>
      !keys.contains(key) || list.isNotEmpty;
  return filled('nameserver', dns.nameserver) &&
      filled('default-nameserver', dns.defaultNameserver);
}

final coldConfigInputsProvider = Provider<ColdConfigInputs>((ref) {
  final patch = ref.watch(patchClashConfigProvider);
  final setup = ref.watch(currentSetupStateProvider);
  final overrideDns = ref.watch(overrideDnsProvider);
  return (
    profileId: setup?.profileId,
    complete: dnsComplete(
      overrideDns: overrideDns,
      dns: patch.dns,
      keys: patch.dnsOverrideKeys,
    ),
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
      overrideDns,
      ref.watch(networkSettingProvider.select((s) => s.appendSystemDns)),
      ref.watch(vpnSettingProvider.select((s) => s.systemProxy)),
      ref.watch(appSettingProvider.select((s) => s.userAgent)),
      ref.watch(appSettingProvider.select((s) => s.geoUpdateInterval)),
    ),
  );
});

/// Whether a change of [coldConfigInputsProvider] calls for a re-apply: the
/// same profile with other inputs that make a complete config. A new
/// profile is applied by its own switch (`fullSetup`); an incomplete state
/// waits for the edit that completes it.
bool needsColdApply(ColdConfigInputs? previous, ColdConfigInputs next) =>
    previous != null &&
    previous.profileId != null &&
    previous.profileId == next.profileId &&
    next.complete &&
    previous.inputs != next.inputs;

/// The listener `CoreManager` puts on [coldConfigInputsProvider]: runs
/// [apply] (the debounced full apply) when [needsColdApply] says so.
void reapplyOnColdChange(
  ColdConfigInputs? previous,
  ColdConfigInputs next,
  void Function() apply,
) {
  if (needsColdApply(previous, next)) apply();
}
