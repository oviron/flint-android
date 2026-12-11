import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';

// The tunnel's app set must never fall back to "every app" because the core
// could not be asked: a whitelist profile then sends apps it routes around the
// tunnel into it, where its catch-all rule drops them.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory home;
  const profile = Profile(
    id: 1,
    label: 'Mobile',
    autoUpdateDuration: Duration.zero,
  );

  // AppPath keeps the first directory it is given, so one for the file.
  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('flint_acl');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => home.path,
        );
    await Directory(join(home.path, profilesDirectoryName)).create();
  });
  tearDownAll(() => home.delete(recursive: true));

  ProviderContainer containerFor({required int? id, List<Profile>? list}) {
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWithBuild((_, _) => list ?? const [profile]),
        currentProfileIdProvider.overrideWithBuild((_, _) => id),
        patchClashConfigProvider.overrideWithBuild(
          (_, _) => const ClashConfig(mode: Mode.rule),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> writeProfile(String text) => File(
    join(home.path, profilesDirectoryName, '${profile.id}.yaml'),
  ).writeAsString(text);

  test('without the core, the apps come from the profile file', () async {
    await writeProfile('''
tun:
  include-package:
    - org.example.bank
    - org.example.maps
rules:
  - MATCH,REJECT
''');
    final container = containerFor(id: profile.id);

    final acl = await container.read(effectiveAccessControlProvider.future);

    expect(acl.enable, isTrue);
    expect(acl.mode, AccessControlMode.acceptSelected);
    expect(acl.acceptList, ['org.example.bank', 'org.example.maps']);
  });

  test('a file that cannot be read is an error, not every app', () async {
    await writeProfile('tun: [not, a, map');
    final container = containerFor(id: profile.id);

    await expectLater(
      container.read(effectiveAccessControlProvider.future),
      throwsA(isA<StateError>()),
    );
  });

  test('a chosen profile not loaded yet is an error, not every app', () async {
    final container = containerFor(id: profile.id, list: const []);

    await expectLater(
      container.read(effectiveAccessControlProvider.future),
      throwsA(isA<StateError>()),
    );
  });

  test('a profile without app lists tunnels every app', () async {
    await writeProfile('rules:\n  - MATCH,DIRECT\n');
    final container = containerFor(id: profile.id);

    final acl = await container.read(effectiveAccessControlProvider.future);

    expect(acl.enable, isFalse);
  });

  group('the set an apply is built with', () {
    test('is read for the profile it applies, and a file that cannot be '
        'read refuses it rather than take a set read before', () async {
      await writeProfile('tun:\n  include-package:\n    - org.example.bank\n');
      final first = await accessControlFor(
        profile,
        isGlobalMode: false,
        core: coreController,
      );
      expect(first.acceptList, ['org.example.bank']);

      await writeProfile('tun: [not, a, map');
      await expectLater(
        accessControlFor(profile, isGlobalMode: false, core: coreController),
        throwsA(isA<StateError>()),
      );
    });

    test('global mode tunnels every app without reading the profile', () async {
      await writeProfile('tun: [not, a, map');

      final acl = await accessControlFor(
        profile,
        isGlobalMode: true,
        core: coreController,
      );

      expect(acl.enable, isFalse);
    });
  });
}
