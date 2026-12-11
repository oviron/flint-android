// What the core runs and what a start without the app runs with it have one
// owner, the config coordinator of the Android side (ConfigCoordinator.kt).
// The app hands it whole transactions and reads one outcome of each; it holds
// nothing of the coordinator between calls.

import 'package:flint/common/accepted.dart';
import 'package:flint/common/start_config.dart';
import 'package:flint/common/task.dart';
import 'package:flint/core/port_gate.dart';
import 'package:flint/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:yaml/yaml.dart';

/// How one transaction ended, as the coordinator settled it.
@immutable
sealed class ConfigOutcome {
  const ConfigOutcome();

  factory ConfigOutcome.fromMap(Map<Object?, Object?> map) {
    int number(String key) => (map[key] as num?)?.toInt() ?? 0;
    return switch (map['outcome']) {
      'accepted' => ConfigAccepted(number('generation')),
      'refused' => ConfigRefused(map['reason'] as String? ?? ''),
      'unknown' => ConfigUnknown(number('op')),
      'stale' => ConfigStale(number('generation')),
      'unresolved' => ConfigUnresolved(number('op')),
      _ => const ConfigNotSent(),
    };
  }
}

/// The core took it; [generation] names the accepted config it left.
final class ConfigAccepted extends ConfigOutcome {
  final int generation;

  const ConfigAccepted(this.generation);

  @override
  bool operator ==(Object other) =>
      other is ConfigAccepted && other.generation == generation;

  @override
  int get hashCode => generation.hashCode;
}

/// The core said no, and runs what it ran.
final class ConfigRefused extends ConfigOutcome {
  final String reason;

  const ConfigRefused(this.reason);

  @override
  bool operator ==(Object other) =>
      other is ConfigRefused && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;
}

/// The ask never reached the core: nothing changed.
final class ConfigNotSent extends ConfigOutcome {
  const ConfigNotSent();

  @override
  bool operator ==(Object other) => other is ConfigNotSent;

  @override
  int get hashCode => 0;
}

/// No answer to the apply numbered [op]. It is never sent again: the next
/// transaction first fences the core past it, which says whether it ran, and
/// the coordinator keeps or puts back its config accordingly.
final class ConfigUnknown extends ConfigOutcome {
  final int op;

  const ConfigUnknown(this.op);

  @override
  bool operator ==(Object other) => other is ConfigUnknown && other.op == op;

  @override
  int get hashCode => op.hashCode;
}

/// Built on a config replaced since ([generation] is in place now): nothing
/// was asked.
final class ConfigStale extends ConfigOutcome {
  final int generation;

  const ConfigStale(this.generation);

  @override
  bool operator ==(Object other) =>
      other is ConfigStale && other.generation == generation;

  @override
  int get hashCode => generation.hashCode;
}

/// The apply numbered [op] is still in doubt: the core did not answer the
/// fence either, so nothing was asked of it.
final class ConfigUnresolved extends ConfigOutcome {
  final int op;

  const ConfigUnresolved(this.op);

  @override
  bool operator ==(Object other) => other is ConfigUnresolved && other.op == op;

  @override
  int get hashCode => op.hashCode;
}

/// The accepted config as its owner holds it: its [generation], the config
/// ([yaml]) and the snapshot accepted with it, none before the first; and
/// the apply that left what runs not known ([unknownOp]), if any.
@immutable
class AcceptedConfig {
  final int generation;
  final String? yaml;
  final AcceptedSnapshot? snapshot;
  final int? unknownOp;

  const AcceptedConfig({
    required this.generation,
    required this.yaml,
    required this.snapshot,
    required this.unknownOp,
  });
}

/// The coordinator's transactions, as the app submits them.
abstract interface class ConfigTransactions {
  /// A profile's built config ([yaml]) in place while the core decides on
  /// it with [setup], kept with [snapshot] once it takes it. Says which
  /// profile the core ran before, when that was known. [portsIfRan]: the
  /// port claim it leaves ([throughPortGate]), recorded should the core turn
  /// out to have taken it after its answer was lost.
  Future<({ConfigOutcome outcome, int? previousProfileId})> apply({
    required String yaml,
    required AcceptedSnapshot snapshot,
    required SetupParams setup,
    Set<int>? portsIfRan,
  });

  /// A hot update built on generation [base]: the core takes [params], and
  /// the config it then runs ([yaml]) is kept with [snapshot]; without them
  /// nothing is kept. [portsIfRan] as for [apply].
  Future<ConfigOutcome> update({
    required int base,
    required UpdateParams params,
    String? yaml,
    AcceptedSnapshot? snapshot,
    Set<int>? portsIfRan,
  });

  Future<AcceptedConfig> accepted();

  /// A new version of the snapshot for the config in place, made on
  /// generation [base]; with [onlyIfAbsent], only when none was accepted.
  Future<ConfigOutcome> writeAccepted(
    AcceptedSnapshot snapshot, {
    int? base,
    bool onlyIfAbsent = false,
  });

  /// Deletes the network rules' bundles not in [keep], in a turn of its own
  /// so no switch reads one meanwhile.
  Future<void> pruneNetworkRulesBundles(Set<String> keep);
}

/// One apply of a built config: through the port gate, one transaction and
/// its one outcome. The gate tries the port first and keeps the claim the
/// outcome leaves.
Future<({ConfigOutcome outcome, int? previousProfileId, bool taken})>
applyBuiltConfig(
  ConfigTransactions transactions, {
  required String yaml,
  required AcceptedSnapshot snapshot,
  required SetupParams setup,
  required PortUse port,
}) async {
  final (:result, :taken, lost: _) = await throughPortGate(
    port,
    call: (portsIfRan) => transactions.apply(
      yaml: yaml,
      snapshot: snapshot,
      setup: setup,
      portsIfRan: portsIfRan,
    ),
    ok: (applied) => applied.outcome is ConfigAccepted,
    tries: 1,
  );
  // Never refused by the gate: an apply goes on with the port taken.
  final applied = result!;
  return (
    outcome: applied.outcome,
    previousProfileId: applied.previousProfileId,
    taken: taken,
  );
}

/// Runs [attempt] on the accepted config as its owner holds it now, and
/// again on the newer one while it comes back stale: a change built on a
/// config replaced meanwhile was not made, so making it again is safe. Null
/// when [attempt] sent nothing.
Future<ConfigOutcome?> onCurrentAccepted(
  ConfigTransactions transactions,
  Future<ConfigOutcome?> Function(AcceptedConfig base) attempt, {
  int tries = 3,
}) async {
  ConfigOutcome? outcome;
  for (var i = 0; i < tries; i++) {
    outcome = await attempt(await transactions.accepted());
    if (outcome is! ConfigStale) return outcome;
  }
  return outcome;
}

/// What a hot update with [params] leaves for a start without the app, built
/// on [base], the accepted config its owner holds: the config the core runs
/// once it takes it, as a map and as written, and the snapshot that goes
/// with it ([settings] of the accepted one). None before a config was
/// accepted.
Future<
  ({Map<String, dynamic>? config, String? yaml, AcceptedSnapshot? snapshot})
>
hotUpdateOn(
  AcceptedConfig base,
  UpdateParams params,
  AcceptedSnapshot Function(AcceptedSnapshot accepted) settings,
) async {
  final yaml = base.yaml;
  final snapshot = base.snapshot;
  if (yaml == null || snapshot == null) {
    return (config: null, yaml: null, snapshot: null);
  }
  final config = withHotChanges(decodeYamlMap(yaml), params);
  return (
    config: config,
    yaml: await encodeYamlTask(config),
    snapshot: settings(snapshot),
  );
}

/// [yaml] as plain maps and lists, as the app builds a config.
Map<String, dynamic> decodeYamlMap(String yaml) =>
    switch (_plain(loadYaml(yaml))) {
      final Map<String, dynamic> map => map,
      _ => <String, dynamic>{},
    };

Object? _plain(Object? node) => switch (node) {
  final YamlMap map => <String, dynamic>{
    for (final entry in map.entries) '${entry.key}': _plain(entry.value),
  },
  final YamlList list => [for (final item in list) _plain(item)],
  _ => node,
};
