import 'package:flint/common/common.dart';
import 'package:flint/controllers/subscription_materializer.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'controller_harness.dart';

void main() {
  setUpHome();

  test(
    'a profile whose file cannot be read says so instead of nothing',
    () async {
      final lines = <(String, LogLevel)>[];
      commonPrint.attach((text, level) => lines.add((text, level)));
      addTearDown(() => commonPrint.attach(null));
      final notices = <String>[];
      final materializer = SubscriptionMaterializer(
        onQuota: (_, _, _) {},
        notify: notices.add,
      );
      final config = <String, dynamic>{
        'proxy-providers': {
          'sub': {'type': 'http', 'url': 'https://sub.example/list'},
        },
      };

      await materializer.materialize(
        config,
        const Profile(id: 9, label: 'Gone', autoUpdateDuration: Duration.zero),
      );

      expect(lines.single.$1, startsWith('profile 9 unread'));
      expect(lines.single.$2, LogLevel.warning);
      expect(config['proxy-providers']['sub']['type'], 'http');
      expect(notices, isEmpty);
    },
  );
}
