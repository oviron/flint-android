import 'package:flint/common/common.dart';
import 'package:flint/core/port_gate.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/plugins/config_transactions.dart';
import 'package:flutter_test/flutter_test.dart';

const _snapshot = AcceptedSnapshot(
  profileId: 3,
  revision: 10,
  profileName: 'Mobile',
  selectedMap: {},
  testUrl: '',
  vpnOptions: null,
);

const _update = UpdateParams(
  tun: Tun(),
  mixedPort: 7891,
  allowLan: true,
  findProcessMode: null,
  mode: Mode.rule,
  logLevel: LogLevel.info,
  ipv6: false,
  tcpConcurrent: false,
);

class _Claim implements CorePortStore {
  Set<int> ports = {};

  @override
  Future<Set<int>> owned() async => ports;

  @override
  Future<void> record(Set<int> ports) async => this.ports = ports;
}

/// The coordinator as the app sees it: what it holds, and what each call is
/// answered with, in order.
class _Coordinator implements ConfigTransactions {
  var generation = 1;
  String? yaml = 'mixed-port: 7890\nallow-lan: false\n';
  AcceptedSnapshot? snapshot = _snapshot;
  final answers = <ConfigOutcome>[];
  final applies = <String>[];
  final portsIfRan = <Set<int>?>[];
  final updates = <({int base, String? yaml, AcceptedSnapshot? snapshot})>[];
  var reads = 0;

  ConfigOutcome _next() =>
      answers.isEmpty ? ConfigAccepted(++generation) : answers.removeAt(0);

  @override
  Future<AcceptedConfig> accepted() async {
    reads++;
    return AcceptedConfig(
      generation: generation,
      yaml: yaml,
      snapshot: snapshot,
      unknownOp: null,
    );
  }

  @override
  Future<({ConfigOutcome outcome, int? previousProfileId})> apply({
    required String yaml,
    required AcceptedSnapshot snapshot,
    required SetupParams setup,
    Set<int>? portsIfRan,
  }) async {
    applies.add(yaml);
    this.portsIfRan.add(portsIfRan);
    return (outcome: _next(), previousProfileId: 3);
  }

  @override
  Future<ConfigOutcome> update({
    required int base,
    required UpdateParams params,
    String? yaml,
    AcceptedSnapshot? snapshot,
    Set<int>? portsIfRan,
  }) async {
    updates.add((base: base, yaml: yaml, snapshot: snapshot));
    return _next();
  }

  @override
  Future<ConfigOutcome> writeAccepted(
    AcceptedSnapshot snapshot, {
    int? base,
    bool onlyIfAbsent = false,
  }) async => _next();

  @override
  Future<void> pruneNetworkRulesBundles(Set<String> keep) async {}
}

void main() {
  late _Coordinator coordinator;

  setUp(() {
    coordinator = _Coordinator();
    corePort = _Claim();
  });

  group('an apply is one transaction with one outcome', () {
    Future<({ConfigOutcome outcome, int? previousProfileId, bool taken})>
    apply() => applyBuiltConfig(
      coordinator,
      yaml: 'mixed-port: 0\n',
      snapshot: _snapshot,
      setup: const SetupParams(selectedMap: {}, testUrl: ''),
      port: const PortUse(0),
    );

    test('a core that does not answer is asked once, and what runs is '
        'unknown', () async {
      coordinator.answers.add(const ConfigUnknown(42));

      final result = await apply();

      expect(result.outcome, const ConfigUnknown(42));
      expect(coordinator.applies, hasLength(1));
    });

    test('a refusal leaves the core on the port it held, still ours', () async {
      final claim = corePort as _Claim..ports = {7890};
      coordinator.answers.add(const ConfigRefused('proxy group missing'));

      await applyBuiltConfig(
        coordinator,
        yaml: 'mixed-port: 7890\n',
        snapshot: _snapshot,
        setup: const SetupParams(selectedMap: {}, testUrl: ''),
        port: const PortUse(7890),
      );

      expect(claim.ports, {7890});
    });

    test(
      'the coordinator hears the claim the apply leaves should it run',
      () async {
        coordinator.answers.add(const ConfigUnknown(42));

        await applyBuiltConfig(
          coordinator,
          yaml: 'mixed-port: 7890\n',
          snapshot: _snapshot,
          setup: const SetupParams(selectedMap: {}, testUrl: ''),
          port: const PortUse(7890),
        );

        // Free, the core opens it; the claim follows once the fence says so.
        expect(coordinator.portsIfRan, [
          {7890},
        ]);
      },
    );

    test('a yes says which profile ran before', () async {
      final result = await apply();

      expect(result.outcome, isA<ConfigAccepted>());
      expect(result.previousProfileId, 3);
    });
  });

  group('a hot update is built on the accepted config its owner holds', () {
    test('kept for a start without the app with no config cached in the '
        'app', () async {
      final base = await coordinator.accepted();

      final next = await hotUpdateOn(base, _update, (s) => s);

      expect(next.config?['mixed-port'], 7891);
      expect(next.config?['allow-lan'], isTrue);
      expect(next.snapshot, _snapshot);
      expect(next.yaml, isNotNull);
    });

    test('nothing accepted yet: the core gets it, nothing is kept', () async {
      coordinator
        ..yaml = null
        ..snapshot = null;

      final next = await hotUpdateOn(
        await coordinator.accepted(),
        _update,
        (s) => s,
      );

      expect(next.config, isNull);
      expect(next.yaml, isNull);
      expect(next.snapshot, isNull);
    });

    test('a stale one is built again on the config that replaced it', () async {
      coordinator.answers.add(const ConfigStale(5));
      final bases = <int>[];

      final outcome = await onCurrentAccepted(coordinator, (base) {
        bases.add(base.generation);
        // The config a switch without the app took meanwhile.
        coordinator.generation = 5;
        return coordinator.update(base: base.generation, params: _update);
      });

      expect(outcome, isA<ConfigAccepted>());
      expect(bases, [1, 5]);
      expect(coordinator.reads, 2);
    });

    test('tries a bounded number of times', () async {
      coordinator.answers.addAll(
        List.filled(5, const ConfigStale(9), growable: true),
      );

      final outcome = await onCurrentAccepted(
        coordinator,
        (base) => coordinator.update(base: base.generation, params: _update),
      );

      expect(outcome, const ConfigStale(9));
      expect(coordinator.updates, hasLength(3));
    });

    test('a step that sends nothing ends it', () async {
      final outcome = await onCurrentAccepted(coordinator, (_) async => null);

      expect(outcome, isNull);
      expect(coordinator.reads, 1);
    });
  });

  test('outcomes read as the Android side sends them', () {
    expect(
      ConfigOutcome.fromMap({'outcome': 'accepted', 'generation': 4}),
      const ConfigAccepted(4),
    );
    expect(
      ConfigOutcome.fromMap({'outcome': 'refused', 'reason': 'bad'}),
      const ConfigRefused('bad'),
    );
    expect(
      ConfigOutcome.fromMap({'outcome': 'unknown', 'op': 7}),
      const ConfigUnknown(7),
    );
    expect(
      ConfigOutcome.fromMap({'outcome': 'stale', 'generation': 2}),
      const ConfigStale(2),
    );
    expect(
      ConfigOutcome.fromMap({'outcome': 'unresolved', 'op': 7}),
      const ConfigUnresolved(7),
    );
    expect(
      ConfigOutcome.fromMap({'outcome': 'notSent'}),
      const ConfigNotSent(),
    );
  });
}
