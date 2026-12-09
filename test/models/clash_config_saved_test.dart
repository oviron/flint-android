import 'dart:convert';

import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a config saved with keep-alive-interval still reads', () {
    final saved =
        jsonDecode(jsonEncode(defaultClashConfig.copyWith(mixedPort: 7891)))
            as Map<String, Object?>;
    saved['keep-alive-interval'] = 30;

    final config = ClashConfig.fromJson(saved);

    expect(config.mixedPort, 7891);
    expect(config.toJson().containsKey('keep-alive-interval'), isFalse);
  });
}
