import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stored settings of the removed «Вид» sheet still load', () {
    // Written by the old proxies view: style, layout, icons and card size are
    // gone, the order the core sorts by stays.
    final props = ProxiesStyleProps.fromJson({
      'type': 'list',
      'sortType': 'delay',
      'layout': 'tight',
      'iconStyle': 'icon',
      'cardType': 'min',
    });
    expect(props.sortType, ProxiesSortType.delay);
    expect(props.toJson(), {'sortType': 'delay'});
  });

  test('a config without them sorts as in the profile', () {
    expect(ProxiesStyleProps.fromJson(null).sortType, ProxiesSortType.none);
    expect(
      Config.fromJson(const {}).proxiesStyleProps.sortType,
      ProxiesSortType.none,
    );
  });
}
