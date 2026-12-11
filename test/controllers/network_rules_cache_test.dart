import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controllers/network_rules_cache_controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/mirror.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller_harness.dart';

// The bundles a start without the app switches to for the network rules:
// which profile gets one, and what it says.
void main() {
  setUpHome();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a profile that builds gets its config and what the mirror names it '
      'by', () async {
    final h = harness();

    final bundles = await h
        .read(networkRulesCacheControllerProvider)
        .bakeBundles({first.id});

    final bundle = bundles[first.id]!;
    expect(bundle.refusal, isNull);
    expect(bundle.name, first.label);
    expect(bundle.hasPrevious, isFalse);
    final config = File(
      join(
        await appPath.networkRulesCacheDirPath,
        bundle.dir,
        networkRulesBundleConfigName,
      ),
    ).readAsStringSync();
    expect(config, contains('MATCH,PROXY'));
  });

  test(
    'one the build refuses has its refusal for the resident to show',
    () async {
      // Global mode takes every app without reading the profile.
      final h = harness(patch: const ClashConfig(mode: Mode.global));

      // No profile 9, and no file to build it from.
      final bundles = await h
          .read(networkRulesCacheControllerProvider)
          .bakeBundles({9});

      expect(bundles[9]?.refusal, isNotNull);
      expect(bundles[9]?.name, '9');
      expect(bundles[9]?.dir, isNull);
    },
  );

  test('a deleted profile gets no bundle', () async {
    final h = harness();

    final bundles = await h
        .read(networkRulesCacheControllerProvider)
        .bakeBundles({9});

    expect(bundles, isEmpty);
  });

  test('one whose app set does not read gets no bundle: no start for it '
      'with the wrong apps', () async {
    final file = File(await appPath.getProfilePath('${second.id}'));
    final text = file.readAsStringSync();
    addTearDown(() => file.writeAsStringSync(text));
    file.writeAsStringSync('tun: [not, a, map');
    final h = harness();

    final bundles = await h
        .read(networkRulesCacheControllerProvider)
        .bakeBundles({second.id});

    expect(bundles, isEmpty);
  });
}
