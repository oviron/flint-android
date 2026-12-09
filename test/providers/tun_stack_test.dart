import 'package:flint/enum/enum.dart';
import 'package:flint/providers/tun_stack.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mips arrived with libmihomo-android v0.3.4', () {
    expect(coreHasMips('v0.3.3'), isFalse);
    expect(coreHasMips('0.2.9'), isFalse);
    expect(coreHasMips('v0.3.4'), isTrue);
    expect(coreHasMips('0.3.16'), isTrue);
    expect(coreHasMips('v0.3.14-compat.2'), isTrue);
    expect(coreHasMips('v1.0.0'), isTrue);
  });

  test('a version that does not read as one is taken as new', () {
    expect(coreHasMips(null), isTrue);
    expect(coreHasMips(''), isTrue);
    expect(coreHasMips('libclash'), isTrue);
  });

  test('a core without mips runs the default stack instead', () {
    expect(
      effectiveTunStack(TunStack.mips, libVersion: 'v0.3.3'),
      TunStack.mixed,
    );
    expect(
      effectiveTunStack(TunStack.mips, libVersion: 'v0.3.16'),
      TunStack.mips,
    );
    expect(
      effectiveTunStack(TunStack.gvisor, libVersion: 'v0.3.3'),
      TunStack.gvisor,
    );
  });
}
