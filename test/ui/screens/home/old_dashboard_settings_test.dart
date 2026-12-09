import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The widget grid is gone; settings saved with it must still load.
  test('settings saved with the old dashboard grid still load', () {
    final settings = AppSettingProps.safeFromJson({
      'dashboardWidgets': ['networkSpeed', 'memoryInfo', 'removedOne'],
      'testUrl': 'https://example.com/generate_204',
    });
    expect(settings.testUrl, 'https://example.com/generate_204');
    expect(settings.toJson().containsKey('dashboardWidgets'), isFalse);
  });
}
