import 'dart:io';

import 'package:drift/native.dart';
import 'package:flint/common/constant.dart';
import 'package:flint/common/print.dart';
import 'package:flint/common/path.dart';
import 'package:flint/common/quickstart_repair.dart';
import 'package:flint/common/yaml.dart';
import 'package:flint/database/database.dart';
import 'package:flint/ingest/synthesize.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/reapply.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/quickstart_config_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:yaml/yaml.dart';

String _envelope() => yaml.encode(
  synthesize((
    proxies: [
      {'name': 'n1', 'type': 'vless', 'server': '192.0.2.1', 'port': 443},
    ],
    groups: null,
    skipped: 0,
    refused: const [],
  )),
);

// What quick start wrote before the fix: the model's default mode,
// whitelist, keeps Flint alone in the tunnel.
String _flintAlone(String envelope, {String? sentinel}) {
  final text = const RoutingModel(
    exitGroup: quickStartExitGroup,
    lists: [],
    scenarios: [],
    apps: [],
    defaultRoute: toVpn,
  ).patchOnto(envelope);
  return sentinel == null
      ? text
      : text.replaceAll(runningPackageName, sentinel);
}

final _fetched = DateTime(2026, 12, 1, 12);

Profile _profile(int id, {String url = '', DateTime? editedAt}) => Profile(
  id: id,
  label: 'p$id',
  url: url,
  lastUpdateDate: _fetched,
  editedAt: editedAt,
  autoUpdateDuration: const Duration(hours: 1),
);

void main() {
  group('repairedQuickStartTunnel', () {
    test('a pasted link\'s profile lets every app in, its other lines '
        'untouched', () {
      final envelope = _envelope();
      final before = _flintAlone(envelope);
      expect(before, contains('include-package'));
      final after = repairedQuickStartTunnel(_profile(1), before)!;
      // What quick start writes now, and the old file less its tun lines.
      expect(after, applyQuickStartRouting(envelope));
      expect(
        after,
        before.replaceFirst(
          'tun:\n  include-package:\n    - $runningPackageName\n',
          '',
        ),
      );
      final tun = (loadYaml(after) as Map)['tun'];
      expect(tun, isNull);
      expect(aclFromTunYaml(Map<String, dynamic>.from(loadYaml(after))), null);
    });

    test('takes the sentinel of any Flint build', () {
      for (final pkg in flintPackageNames) {
        final text = _flintAlone(_envelope(), sentinel: pkg);
        expect(repairedQuickStartTunnel(_profile(1), text), isNotNull);
      }
    });

    test('a subscription of links is repaired the same way', () {
      final envelope = _envelope();
      expect(
        repairedQuickStartTunnel(
          _profile(1, url: 'https://sub.example.com/s'),
          _flintAlone(envelope),
        ),
        applyQuickStartRouting(envelope),
      );
    });

    test('leaves what it cannot tell from a choice of the person', () {
      final text = _flintAlone(_envelope());
      // Edited in the app.
      expect(
        repairedQuickStartTunnel(_profile(1, editedAt: _fetched), text),
        isNull,
      );
      final changed = [
        // A Clash document, not one quick start wrote: keys of its own, or
        // another group first.
        'mixed-port: 7890\n$text',
        text.replaceFirst('  - name: "PROXY"\n', '  - name: "Auto"\n'),
        // Rules of the person's own, which older versions kept no edit time
        // for.
        text.replaceFirst(
          '  - "MATCH,PROXY"\n',
          '  - DOMAIN,example.com,DIRECT\n  - "MATCH,PROXY"\n',
        ),
        // Apps the person picked.
        text.replaceFirst(
          '    - $runningPackageName\n',
          '    - $runningPackageName\n    - org.example.browser\n',
        ),
        // Another app alone, or a list kept out.
        text.replaceFirst(runningPackageName, 'org.example.browser'),
        '$text  exclude-package:\n    - org.example.bank\n',
        // Another tun setting of the person's own.
        '$text  stack: gvisor\n',
        // Already every app.
        applyQuickStartRouting(_envelope()),
        // Not YAML.
        'tun: [\n',
      ];
      for (final yaml in changed) {
        expect(yaml, isNot(text));
        expect(repairedQuickStartTunnel(_profile(1), yaml), isNull);
        expect(
          repairedQuickStartTunnel(
            _profile(1, url: 'https://sub.example.com/s'),
            yaml,
          ),
          isNull,
        );
      }
    });
  });

  // An update with no earlier download kept takes the profile until now as
  // the person's: quick start's Flint alone would be carried forward.
  group('profileBeforeUpdate', () {
    final sub = _profile(1, url: 'https://sub.example.com/s');

    List<String> updated(String previous, {required bool synthesized}) {
      final fresh = applyQuickStartRouting(_envelope());
      final result = reapplyAppRouting(
        previous: profileBeforeUpdate(
          sub,
          previous,
          synthesized: synthesized,
          hasOriginal: false,
        ),
        fresh: fresh,
      );
      return ProfileRulesDocument(result.content).includedPackages;
    }

    test('a download of links lets every app in', () {
      expect(updated(_flintAlone(_envelope()), synthesized: true), isEmpty);
    });

    test('a Clash download keeps the profile as it was', () {
      final text = _flintAlone(_envelope());
      expect(
        profileBeforeUpdate(sub, text, synthesized: false, hasOriginal: false),
        text,
      );
      expect(updated(text, synthesized: false), [runningPackageName]);
    });

    test('an earlier download kept decides as it does', () {
      final text = _flintAlone(_envelope());
      expect(
        profileBeforeUpdate(sub, text, synthesized: true, hasOriginal: true),
        text,
      );
    });

    test('an edited one keeps the person\'s choice', () {
      final text = _flintAlone(_envelope());
      expect(
        profileBeforeUpdate(
          sub.copyWith(editedAt: _fetched),
          text,
          synthesized: true,
          hasOriginal: false,
        ),
        text,
      );
    });
  });

  group('repairQuickStartTunnels', () {
    late Database db;
    late Directory dir;
    late List<List<String>> synced;

    String path(int id) => join(dir.path, '$id.yaml');

    Future<bool> repair({bool sync = true}) => repairQuickStartTunnels(
      db.profilesDao,
      profilePath: (id) async => path(id),
      sync: sync ? (paths) async => synced.add(paths) : null,
    );

    Future<Profile> row(int id) async =>
        (await db.profilesDao.all().get()).firstWhere((p) => p.id == id);

    setUp(() async {
      db = Database(NativeDatabase.memory());
      dir = await Directory.systemTemp.createTemp('quickstart_repair');
      synced = [];
    });

    tearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });

    test('repairs the file, moves its revision and marks no edit', () async {
      final text = _flintAlone(_envelope());
      await db.profiles.put(_profile(1).toCompanion());
      File(path(1)).writeAsStringSync(text);

      await repair();
      final repaired = File(path(1)).readAsStringSync();
      expect(repaired, applyQuickStartRouting(_envelope()));
      final profile = await row(1);
      expect(profile.editedAt, isNull);
      expect(profile.lastUpdateDate!.isAfter(_fetched), isTrue);
      expect(synced, [
        [path(1), dir.path],
      ]);

      // Once: a second run finds nothing to do.
      final revision = profile.revision;
      await repair();
      expect(File(path(1)).readAsStringSync(), repaired);
      expect((await row(1)).revision, revision);
      expect(synced, hasLength(1));
    });

    test('leaves the other profiles and a missing file alone', () async {
      final text = _flintAlone(_envelope());
      await db.profiles.put(_profile(1, editedAt: _fetched).toCompanion());
      await db.profiles.put(
        _profile(2, url: 'https://sub.example.com/s').toCompanion(),
      );
      await db.profiles.put(_profile(3).toCompanion());
      File(path(1)).writeAsStringSync(text);
      File(path(2)).writeAsStringSync(text);
      // The last download of 2 was a Clash document, not links.
      File(join(dir.path, originalFileName('2')))
        ..createSync(recursive: true)
        ..writeAsStringSync('mixed-port: 7890\n$text');

      await repair();
      expect(File(path(1)).readAsStringSync(), text);
      expect(File(path(2)).readAsStringSync(), text);
      expect(File(path(3)).existsSync(), isFalse);
      expect((await row(1)).lastUpdateDate, _fetched);
      expect((await row(2)).lastUpdateDate, _fetched);
      expect(synced, isEmpty);
    });

    test('a file that does not read is passed by and logged, the rest '
        'repaired, and the launch goes on', () async {
      final lines = <String>[];
      commonPrint.attach((text, _) => lines.add(text));
      addTearDown(() => commonPrint.attach(null));
      await db.profiles.put(_profile(1).toCompanion());
      await db.profiles.put(_profile(2).toCompanion());
      // Not UTF-8.
      File(path(1)).writeAsBytesSync([0xff, 0xfe, 0x00, 0xc3]);
      File(path(2)).writeAsStringSync(_flintAlone(_envelope()));

      // Left for the next launch to try again.
      expect(await repair(), isFalse);

      expect(File(path(1)).readAsBytesSync(), [0xff, 0xfe, 0x00, 0xc3]);
      expect(
        File(path(2)).readAsStringSync(),
        applyQuickStartRouting(_envelope()),
      );
      expect(lines.single, startsWith('quick start repair: profile 1 unread'));
    });

    test('a profile whose last download does not read is left for the next '
        'launch', () async {
      await db.profiles.put(
        _profile(1, url: 'https://sub.example.com/a').toCompanion(),
      );
      File(path(1)).writeAsStringSync(_flintAlone(_envelope()));
      File(join(dir.path, originalFileName('1')))
        ..createSync(recursive: true)
        ..writeAsBytesSync([0xff, 0xfe]);

      expect(await repair(), isFalse);
      expect(File(path(1)).readAsStringSync(), _flintAlone(_envelope()));
    });

    test('nothing left unread: done', () async {
      await db.profiles.put(_profile(1).toCompanion());
      File(path(1)).writeAsStringSync(_flintAlone(_envelope()));

      expect(await repair(), isTrue);
    });

    test('an edited profile is not read at all', () async {
      await db.profiles.put(_profile(1, editedAt: _fetched).toCompanion());
      // Not UTF-8: a read of it would throw.
      File(path(1)).writeAsBytesSync([0xff, 0xfe]);
      final lines = <String>[];
      commonPrint.attach((text, _) => lines.add(text));
      addTearDown(() => commonPrint.attach(null));

      await repair();
      expect(lines, isEmpty);
    });

    test('repairs a subscription whose last download was links', () async {
      final text = _flintAlone(_envelope());
      await db.profiles.put(
        _profile(1, url: 'https://sub.example.com/a').toCompanion(),
      );
      await db.profiles.put(
        _profile(2, url: 'https://sub.example.com/b').toCompanion(),
      );
      File(path(1)).writeAsStringSync(text);
      File(path(2)).writeAsStringSync(text);
      // 1 kept no download (versions before 0.3); 2 kept the one it had.
      File(join(dir.path, originalFileName('2')))
        ..createSync(recursive: true)
        ..writeAsStringSync(text);

      await repair();
      for (final id in [1, 2]) {
        expect(
          File(path(id)).readAsStringSync(),
          applyQuickStartRouting(_envelope()),
        );
      }
      // The download kept stays as it came.
      expect(
        File(join(dir.path, originalFileName('2'))).readAsStringSync(),
        text,
      );
    });

    test('a revision later than the clock still moves', () async {
      final ahead = DateTime.now().add(const Duration(days: 1));
      await db.profiles.put(
        _profile(1).copyWith(lastUpdateDate: ahead).toCompanion(),
      );
      File(path(1)).writeAsStringSync(_flintAlone(_envelope()));

      await repair(sync: false);
      expect((await row(1)).lastUpdateDate!.isAfter(ahead), isTrue);
    });

    // The revision moves before the file is written: a crash in between
    // leaves a profile that still reads as one to repair, never a repaired
    // file whose readers were not told.
    test('a crash after the revision moved repairs the file at the next '
        'run', () async {
      await db.profiles.put(
        _profile(1).copyWith(lastUpdateDate: DateTime.now()).toCompanion(),
      );
      File(path(1)).writeAsStringSync(_flintAlone(_envelope()));

      await repair();
      expect(
        File(path(1)).readAsStringSync(),
        applyQuickStartRouting(_envelope()),
      );
      expect((await row(1)).editedAt, isNull);
    });
  });
}
