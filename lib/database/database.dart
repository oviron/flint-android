import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/network_rules/model.dart';

part 'generated/database.g.dart';
part 'links.dart';
part 'network_rules.dart';
part 'profiles.dart';
part 'rules.dart';
part 'scripts.dart';

/// Restoring a database written by a newer schema would run migrations backwards.
const databaseSchemaVersion = 13;

/// The schema of the first Flint release; [Database] does not upgrade older.
const oldestDatabaseSchemaVersion = 11;

@DriftDatabase(
  tables: [
    Profiles,
    Scripts,
    Rules,
    ProfileRuleLinks,
    NetworkRules,
    LegacyAccessControls,
  ],
  daos: [ProfilesDao, ScriptsDao, RulesDao, NetworkRulesDao],
)
class Database extends _$Database {
  Database([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => databaseSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // Flint has always created the database at v11 or later; older ones
      // are FlClash's, which Flint does not take over.
      if (from < oldestDatabaseSchemaVersion) {
        throw UnsupportedError('Database schema v$from is not supported');
      }
      // v13: a profile's own app set leaves its row. Taken out first, into a
      // table of its own, for the move into the profile file
      // (moveStoredAccessControl); in the same transaction as the rebuild,
      // so a set is never lost between the two.
      if (from < 13) {
        await m.createTable(legacyAccessControls);
        await customStatement(
          'INSERT INTO legacy_access_controls '
          '(profile_id, access_control_props) '
          'SELECT id, access_control_props FROM profiles '
          'WHERE access_control_props IS NOT NULL',
        );
      }
      // v12: the Servers screen keeps one open group in currentGroupName;
      // the set of unfolded groups of the old proxies tab goes. editedAt
      // keeps an edit apart from the last fetch of the subscription. v13:
      // the app set's column goes. One rebuild for both, as SQLite before
      // 3.35 cannot drop a column in place.
      if (from < 13) {
        await m.alterTable(
          TableMigration(
            profiles,
            newColumns: [if (from < 12) profiles.editedAt],
          ),
        );
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final databaseFile = File(await appPath.databasePath);
      return NativeDatabase.createInBackground(databaseFile);
    });
  }

  Future<void> restore(
    List<Profile> profiles,
    List<Script> scripts,
    List<Rule> rules,
    List<ProfileRuleLink> links, {
    bool isOverride = false,
    List<NetworkRule> networkRules = const [],
  }) async {
    // Nothing to merge; an override with nothing still empties the tables,
    // as the files of the rows it drops go too.
    if (!isOverride &&
        profiles.isEmpty &&
        scripts.isEmpty &&
        rules.isEmpty &&
        links.isEmpty &&
        networkRules.isEmpty) {
      return;
    }
    await transaction(() async {
      // A backup taken before enforcement may carry orphaned links; checking at
      // commit lets the purge below drop them instead of failing the restore.
      await customStatement('PRAGMA defer_foreign_keys = ON');
      await batch((b) {
        isOverride
            ? profilesDao.setAllWithBatch(b, profiles)
            : profilesDao.putAllWithBatch(
                b,
                profiles.map((item) => item.toCompanion()),
              );
        isOverride
            ? scriptsDao.setAllWithBatch(b, scripts)
            : scriptsDao.putAllWithBatch(b, scripts);
        isOverride
            ? rulesDao.setAllWithBatch(b, rules, links)
            : rulesDao.putAllWithBatch(b, rules, links);
        isOverride
            ? networkRulesDao.setAllWithBatch(b, networkRules)
            : networkRulesDao.putAllWithBatch(b, networkRules);
      });
      await _purgeOrphans();
      await _clearDanglingRefs();
    });
  }

  Future<void> deleteProfile(int profileId) {
    return transaction(() async {
      await profiles.remove((t) => t.id.equals(profileId));
      await rulesDao.delUnlinkedRules();
    });
  }

  Future<void> _purgeOrphans() async {
    final profileIds = selectOnly(profiles)..addColumns([profiles.id]);
    final ruleIds = selectOnly(rules)..addColumns([rules.id]);
    await profileRuleLinks.remove(
      (t) =>
          t.ruleId.isNotInQuery(ruleIds) |
          (t.profileId.isNotNull() & t.profileId.isNotInQuery(profileIds)),
    );
    await rulesDao.delUnlinkedRules();
  }

  Future<void> _clearDanglingRefs() async {
    final scriptIds = selectOnly(scripts)..addColumns([scripts.id]);
    await (update(profiles)..where(
          (t) => t.scriptId.isNotNull() & t.scriptId.isNotInQuery(scriptIds),
        ))
        .write(const ProfilesCompanion(scriptId: Value(null)));
    final profileIds = selectOnly(profiles)..addColumns([profiles.id]);
    await (update(networkRules)..where(
          (t) =>
              t.actionProfileId.isNotNull() &
              t.actionProfileId.isNotInQuery(profileIds),
        ))
        .write(const NetworkRulesCompanion(actionProfileId: Value(null)));
  }
}

extension TableInfoExt<Tbl extends Table, Row> on TableInfo<Tbl, Row> {
  void setAll(
    Batch batch,
    Iterable<Insertable<Row>> items, {
    required Expression<bool> Function(Tbl tbl) deleteFilter,
  }) {
    batch.insertAllOnConflictUpdate(this, items);
    batch.deleteWhere(this, deleteFilter);
  }

  Future<int> remove(Expression<bool> Function(Tbl tbl) filter) async {
    return await (delete()..where(filter)).go();
  }

  Future<int> put(Insertable<Row> item) async {
    return await insertOnConflictUpdate(item);
  }
}

final database = Database();
