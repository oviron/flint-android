import 'package:drift/native.dart';
import 'package:flint/database/database.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

Profile _profile(int id) => Profile(
  id: id,
  label: 'p$id',
  url: '',
  autoUpdateDuration: const Duration(hours: 1),
);

Rule _rule(int id) => Rule(id: id, value: 'DOMAIN,r$id.example,DIRECT');

Future<Set<String>> _linkIds(Database db) async {
  final rows = await db.select(db.profileRuleLinks).get();
  return rows.map((row) => row.id).toSet();
}

Future<Set<int>> _ruleIds(Database db) async {
  final rows = await db.select(db.rules).get();
  return rows.map((row) => row.id).toSet();
}

Future<void> _insertLink(Database db, ProfileRuleLink link) {
  return db.into(db.profileRuleLinks).insert(link.toCompanion());
}

void main() {
  const globalLink = ProfileRuleLink(ruleId: 10);
  const profileLink = ProfileRuleLink(
    profileId: 1,
    ruleId: 11,
    scene: RuleScene.added,
  );
  const missingProfileLink = ProfileRuleLink(
    profileId: 99,
    ruleId: 12,
    scene: RuleScene.added,
  );
  const missingRuleLink = ProfileRuleLink(ruleId: 999);
  const secondProfileLink = ProfileRuleLink(
    profileId: 2,
    ruleId: 12,
    scene: RuleScene.added,
  );

  group('with foreign keys enforced', () {
    late Database db;

    setUp(() async {
      db = Database(NativeDatabase.memory());
      await db.profiles.put(_profile(1).toCompanion());
      await db.rulesDao.putGlobalRule(_rule(10));
      await db.rulesDao.putProfileAddedRule(1, _rule(11));
    });

    tearDown(() => db.close());

    test('a link to a missing profile is rejected', () async {
      await expectLater(
        _insertLink(db, missingProfileLink),
        throwsA(isA<SqliteException>()),
      );
    });

    test(
      'deleting a profile drops its links and the rules only it used',
      () async {
        await db.deleteProfile(1);

        expect(await _linkIds(db), {globalLink.key});
        expect(await _ruleIds(db), {10});
      },
    );

    for (final isOverride in [true, false]) {
      test('restore (isOverride: $isOverride) drops orphans from a backup '
          'instead of failing', () async {
        await db.restore(
          [_profile(1), _profile(2)],
          const [],
          [_rule(10), _rule(11), _rule(12)],
          [
            globalLink,
            profileLink,
            missingProfileLink,
            secondProfileLink,
            missingRuleLink,
          ],
          isOverride: isOverride,
        );

        expect(await _linkIds(db), {
          globalLink.key,
          profileLink.key,
          secondProfileLink.key,
        });
        expect(await _ruleIds(db), {10, 11, 12});
      });
    }
  });
}
