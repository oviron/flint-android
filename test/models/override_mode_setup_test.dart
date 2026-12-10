import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

SetupState _state(OverwriteType type) => SetupState(
  profileId: 7,
  profileLastUpdateDate: 1,
  overwriteType: type,
  addedRules: const [Rule(id: 1, value: 'DOMAIN,ads.example,REJECT')],
  script: null,
  overrideDns: false,
  dns: defaultDns,
  dnsOverrideKeys: const {},
);

void main() {
  test('switching the override mode rebuilds with the same rules', () {
    final standard = _state(OverwriteType.standard);
    final script = _state(OverwriteType.script);
    // To script: the own rules must leave the running config.
    expect(script.needSetup(standard), isTrue);
    // Back to standard: they must come back.
    expect(standard.needSetup(script), isTrue);
    expect(standard.needSetup(standard), isFalse);
  });
}
