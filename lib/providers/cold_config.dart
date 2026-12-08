// The settings a running core takes only with a full apply of the profile.
// The hot ones (`updateParamsProvider`: tunnel, LAN, process lookup, mode,
// log level, IPv6, TCP concurrency, mixed port) go through `updateConfig`;
// everything else that shapes the built config is gathered here, so one
// listener can re-apply the profile when any of it changes.

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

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
  return !emptyDnsServerKeys(dns).any(keys.contains);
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
      _cold(patch),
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

/// How an apply started for a settings change reports back.
class ApplyGuard {
  /// Called with whether the core took the config.
  final void Function(bool applied) onResult;

  /// Takes the change back after a refusal; false when there is nothing to
  /// take back, so the usual handling (stopping the tunnel) runs.
  final bool Function() rollBack;

  const ApplyGuard({required this.onResult, required this.rollBack});
}

typedef ProviderReader = T Function<T>(ProviderListenable<T> provider);

/// The cold settings as they are, to put back after the core refuses a
/// change of them. Rules and scripts live in the database and are not
/// taken back here.
class ColdSettings {
  final ClashConfig patch;
  final bool overrideDns;
  final bool appendSystemDns;
  final bool systemProxy;
  final String userAgent;
  final GeoUpdateInterval geoUpdateInterval;

  const ColdSettings({
    required this.patch,
    required this.overrideDns,
    required this.appendSystemDns,
    required this.systemProxy,
    required this.userAgent,
    required this.geoUpdateInterval,
  });

  factory ColdSettings.read(ProviderReader read) => ColdSettings(
    patch: read(patchClashConfigProvider),
    overrideDns: read(overrideDnsProvider),
    appendSystemDns: read(networkSettingProvider).appendSystemDns,
    systemProxy: read(vpnSettingProvider).systemProxy,
    userAgent: read(appSettingProvider).userAgent,
    geoUpdateInterval: read(appSettingProvider).geoUpdateInterval,
  );

  /// Whether the cold parts equal [other]'s; the hot ones may differ.
  bool sameAs(ColdSettings other) =>
      _cold(patch) == _cold(other.patch) &&
      overrideDns == other.overrideDns &&
      appendSystemDns == other.appendSystemDns &&
      systemProxy == other.systemProxy &&
      userAgent == other.userAgent &&
      geoUpdateInterval == other.geoUpdateInterval;

  /// Puts these values back, keeping the hot settings as they are now.
  void restore(ProviderReader read) {
    read(patchClashConfigProvider.notifier).update(
      (now) => patch.copyWith(
        tun: now.tun,
        allowLan: now.allowLan,
        findProcessMode: now.findProcessMode,
        mode: now.mode,
        logLevel: now.logLevel,
        ipv6: now.ipv6,
        tcpConcurrent: now.tcpConcurrent,
        mixedPort: now.mixedPort,
      ),
    );
    read(overrideDnsProvider.notifier).value = overrideDns;
    read(
      networkSettingProvider.notifier,
    ).update((s) => s.copyWith(appendSystemDns: appendSystemDns));
    read(
      vpnSettingProvider.notifier,
    ).update((s) => s.copyWith(systemProxy: systemProxy));
    read(appSettingProvider.notifier).update(
      (s) => s.copyWith(
        userAgent: userAgent,
        geoUpdateInterval: geoUpdateInterval,
      ),
    );
  }
}

ClashConfig _cold(ClashConfig patch) => patch.copyWith(
  tun: defaultTun,
  allowLan: false,
  findProcessMode: defaultClashConfig.findProcessMode,
  mode: defaultClashConfig.mode,
  logLevel: defaultClashConfig.logLevel,
  ipv6: false,
  tcpConcurrent: defaultClashConfig.tcpConcurrent,
  mixedPort: defaultClashConfig.mixedPort,
);

/// The guard for a settings re-apply: [good] is the last state the core
/// took. On success the current state becomes the good one; on a refusal
/// the good one is put back.
ApplyGuard coldApplyGuard({
  required ProviderReader read,
  required ColdSettings? Function() good,
  required void Function(ColdSettings) setGood,
  required void Function() onRolledBack,
}) => ApplyGuard(
  onResult: (applied) {
    if (applied) setGood(ColdSettings.read(read));
  },
  rollBack: () {
    final last = good();
    if (last == null || last.sameAs(ColdSettings.read(read))) return false;
    last.restore(read);
    onRolledBack();
    return true;
  },
);
