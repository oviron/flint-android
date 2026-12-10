import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a config without them sorts as in the profile', () {
    expect(ProxiesStyleProps.fromJson(null).sortType, ProxiesSortType.none);
    expect(
      Config.fromJson(const {}).proxiesStyleProps.sortType,
      ProxiesSortType.none,
    );
  });
}
