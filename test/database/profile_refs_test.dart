import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../generated_migrations/schema.dart';

Future<Map<int, int?>> _scriptIds(Database db) async {
  final rows = await db
      .customSelect('SELECT id, script_id FROM profiles')
      .get();
  return {
    for (final row in rows)
      row.read<int>('id'): row.readNullable<int>('script_id'),
  };
}

Future<Map<int, int?>> _actionProfileIds(Database db) async {
  final rows = await db
      .customSelect('SELECT id, action_profile_id FROM network_rules')
      .get();
  return {
    for (final row in rows)
      row.read<int>('id'): row.readNullable<int>('action_profile_id'),
  };
}

Profile _profile(int id, {int? scriptId}) => Profile(
  id: id,
  label: 'p$id',
  autoUpdateDuration: const Duration(hours: 1),
  scriptId: scriptId,
);

NetworkRule _rule(int id, int? profileId) => NetworkRule(
  id: id,
  action: NetworkAction(vpn: NetworkVpnMode.turnOn, profileId: profileId),
  priority: id,
);

Script _script(int id) =>
    Script(id: id, label: 's$id', lastUpdateTime: DateTime(2026));

void main() {
  test('deleting a script or a profile clears the refs to it', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(oldestDatabaseSchemaVersion);
    schema.rawDatabase.execute('''
      INSERT INTO scripts (id, label, last_update_time) VALUES (5, 's5', 0);
      INSERT INTO profiles (id, label, url, overwrite_type,
        auto_update_duration_millis, auto_update, selected_map, unfold_set,
        script_id)
      VALUES (1, 'p1', '', 'standard', 0, 0, '{}', '[]', 5),
             (2, 'p2', '', 'standard', 0, 0, '{}', '[]', NULL);
      INSERT INTO network_rules (id, conditions, action, priority,
        action_profile_id)
      VALUES (1, '[]', 0, 0, 1), (2, '[]', 0, 1, NULL);
    ''');
    final db = Database(schema.newConnection());
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, databaseSchemaVersion);

    expect(await _scriptIds(db), {1: 5, 2: null});
    expect(await _actionProfileIds(db), {1: 1, 2: null});

    await db.scripts.remove((t) => t.id.equals(5));
    await db.deleteProfile(1);

    expect(await _scriptIds(db), {2: null});
    expect(await _actionProfileIds(db), {1: null, 2: null});
  });

  test('a database older than the first Flint schema is refused', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(oldestDatabaseSchemaVersion);
    schema.rawDatabase.execute('PRAGMA user_version = 10');
    final db = Database(schema.newConnection());
    addTearDown(db.close);

    await expectLater(db.select(db.profiles).get(), throwsUnsupportedError);
  });

  test(
    'v11 -> current drops the unfolded groups and keeps the profile',
    () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final schema = await verifier.schemaAt(11);
      schema.rawDatabase.execute('''
      INSERT INTO profiles (id, label, current_group_name, url,
        overwrite_type, auto_update_duration_millis, auto_update,
        selected_map, unfold_set)
      VALUES (1, 'p1', 'Work', 'https://sub.example', 'standard', 3600000, 1,
        '{"VPN":"Work"}', '["VPN","Work"]');
      INSERT INTO rules (id, value) VALUES (7, 'DOMAIN,a.example,DIRECT');
      INSERT INTO profile_rule_mapping (id, profile_id, rule_id, scene)
      VALUES ('link', 1, 7, 'added');
    ''');
      final db = Database(schema.newConnection());
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, databaseSchemaVersion);

      final columns = await db
          .customSelect('PRAGMA table_info(profiles)')
          .get();
      expect(columns.map((c) => c.read<String>('name')), contains('edited_at'));
      expect(
        columns.map((c) => c.read<String>('name')),
        isNot(contains('unfold_set')),
      );
      final profile = (await db.select(db.profiles).get()).single;
      expect(profile.currentGroupName, 'Work');
      expect(profile.selectedMap, {'VPN': 'Work'});
      expect(profile.url, 'https://sub.example');
      expect(profile.editedAt, isNull);
      // Rebuilding profiles must not cascade into the links that point at it.
      final links = await db.select(db.profileRuleLinks).get();
      expect(links.map((row) => row.id), ['link']);
    },
  );

  test('v12 -> v13 takes the app sets out of the rows, whole, and drops the '
      'column', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(12);
    schema.rawDatabase.execute('''
      INSERT INTO profiles (id, label, url, overwrite_type,
        auto_update_duration_millis, auto_update, selected_map,
        access_control_props)
      VALUES (1, 'p1', '', 'standard', 3600000, 1, '{"VPN":"a"}',
        '{"enable":true,"mode":"acceptSelected","acceptList":["org.example.bank"]}'),
        (2, 'p2', '', 'standard', 3600000, 1, '{}', NULL);
    ''');
    final db = Database(schema.newConnection());
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 13);

    final columns = await db.customSelect('PRAGMA table_info(profiles)').get();
    expect(
      columns.map((c) => c.read<String>('name')),
      isNot(contains('access_control_props')),
    );
    final stored = await db.profilesDao.storedAccessControl();
    expect(stored.map((s) => s.profileId), [1]);
    expect(stored.single.acl.acceptList, ['org.example.bank']);
    expect((await db.select(db.profiles).get()).map((p) => p.id), [1, 2]);

    // Moved: cleared, and the profile's file marked as edited.
    final edited = DateTime(2026, 12, 11);
    await db.profilesDao.clearAccessControl(1, editedAt: edited);
    expect(await db.profilesDao.storedAccessControl(), isEmpty);
    final profile = await (db.select(
      db.profiles,
    )..where((t) => t.id.equals(1))).getSingle();
    expect(profile.editedAt, edited);
  });

  group('with foreign keys enforced', () {
    late Database db;

    setUp(() => db = Database(NativeDatabase.memory()));

    tearDown(() => db.close());

    test('a profile pointing at a missing script is rejected', () async {
      await expectLater(
        db.profiles.put(_profile(1, scriptId: 99).toCompanion()),
        throwsA(isA<SqliteException>()),
      );
    });

    for (final isOverride in [true, false]) {
      test('restore (isOverride: $isOverride) clears dangling script and '
          'profile refs from a backup instead of failing', () async {
        await db.restore(
          [_profile(1, scriptId: 5), _profile(2, scriptId: 99)],
          [_script(5)],
          const [],
          const [],
          networkRules: [_rule(1, 1), _rule(2, 42)],
          isOverride: isOverride,
        );

        expect(await _scriptIds(db), {1: 5, 2: null});
        expect(await _actionProfileIds(db), {1: 1, 2: null});
      });
    }
  });
}
