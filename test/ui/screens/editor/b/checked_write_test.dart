import 'package:flint/profile_routing/checked_write.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> writes;
  Future<void> write(String text) async => writes.add(text);

  setUp(() => writes = []);

  test('a file the core refuses is not written', () async {
    final error = await checkedProfileWrite(
      previous: 'old',
      next: 'new',
      validate: (_) async => 'bad file',
      write: write,
      validateBuilt: () async => fail('not built'),
    );
    expect(error, 'bad file');
    expect(writes, isEmpty);
  });

  test('a file whose built config the core refuses is put back', () async {
    final error = await checkedProfileWrite(
      previous: 'old',
      next: 'new',
      validate: (_) async => '',
      write: write,
      validateBuilt: () async => 'proxy group not found: VPN',
    );
    expect(error, 'proxy group not found: VPN');
    expect(writes, ['new', 'old']);
  });

  test('a file the core takes, built and all, is written once', () async {
    final error = await checkedProfileWrite(
      previous: 'old',
      next: 'new',
      validate: (_) async => '',
      write: write,
      validateBuilt: () async => '',
    );
    expect(error, isNull);
    expect(writes, ['new']);
  });
}
