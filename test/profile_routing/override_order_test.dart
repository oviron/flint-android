import 'package:drift/native.dart';
import 'package:flint/common/task.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/override_order.dart';
import 'package:flutter_test/flutter_test.dart';

Rule _rule(int id) => Rule(id: id, value: 'r$id');

void main() {
  late Database db;

  setUp(() async {
    db = Database(NativeDatabase.memory());
    await db.profiles.put(
      const Profile(
        id: 1,
        label: 'p',
        autoUpdateDuration: Duration(hours: 1),
      ).toCompanion(),
    );
  });

  tearDown(() => db.close());

  Future<List<int>> stored() async => [
    for (final r in await db.rulesDao.allProfileAddedRules(1).get()) r.id,
  ];

  // Rules written without a key, as the old editor and imports leave them.
  Future<void> putUnkeyed(List<int> ids) async {
    for (final id in ids) {
      await db.rulesDao.putProfileAddedRule(1, _rule(id));
    }
  }

  test('rules without keys move down to where they were sent', () async {
    await putUnkeyed([1, 2, 3]);
    expect(await stored(), [3, 2, 1]);
    await moveProfileRule(db.rulesDao, 1, 2, 2);
    expect(await stored(), [3, 1, 2]);
    await moveProfileRule(db.rulesDao, 1, 3, 1);
    expect(await stored(), [1, 3, 2]);
  });

  test('moving a rule up and back restores the order', () async {
    await putUnkeyed([1, 2]);
    expect(await stored(), [2, 1]);
    await moveProfileRule(db.rulesDao, 1, 1, 0);
    expect(await stored(), [1, 2]);
    await moveProfileRule(db.rulesDao, 1, 1, 1);
    expect(await stored(), [2, 1]);
  });

  test('deleted rules come back at their places', () async {
    await putUnkeyed([1, 2, 3]);
    await moveProfileRule(db.rulesDao, 1, 1, 0);
    final before = await db.rulesDao.allProfileAddedRules(1).get();
    expect([for (final r in before) r.id], [1, 3, 2]);
    await db.rulesDao.delRules([3, 2]);
    // Restored in index order, as the undo does.
    await putProfileRuleAt(db.rulesDao, 1, before[1], 1);
    await putProfileRuleAt(db.rulesDao, 1, before[2], 2);
    expect(await stored(), [1, 3, 2]);
  });

  test('a new rule goes first; an edited one keeps its place', () async {
    await putUnkeyed([1, 2]);
    await putProfileRuleAt(db.rulesDao, 1, _rule(9), 0);
    expect(await stored(), [9, 2, 1]);
    final edited = (await db.rulesDao.allProfileAddedRules(1).get())[1]
        .copyWith(value: 'changed');
    await putProfileRuleAt(db.rulesDao, 1, edited, 1);
    expect(await stored(), [9, 2, 1]);
  });

  test(
    'the config takes unkeyed rules in the order the editor shows',
    () async {
      // Two rules for one domain, written by an older editor without keys.
      await db.rulesDao.putProfileAddedRule(
        1,
        const Rule(id: 1, value: 'DOMAIN,x.example,DIRECT'),
      );
      await db.rulesDao.putProfileAddedRule(
        1,
        const Rule(id: 2, value: 'DOMAIN,x.example,REJECT'),
      );
      final shown = [
        for (final r in await db.rulesDao.allProfileAddedRules(1).get())
          r.value,
      ];
      final built = await makeRealProfileTask(
        MakeRealProfileState(
          profilesPath: '/profiles',
          rawConfig: const {
            'rules': ['MATCH,DIRECT'],
          },
          realPatchConfig: defaultClashConfig,
          overrideDns: false,
          appendSystemDns: false,
          addedRules: await db.rulesDao.allAddedRules(1).get(),
          defaultUA: 'ua',
        ),
      );
      expect(shown, ['DOMAIN,x.example,REJECT', 'DOMAIN,x.example,DIRECT']);
      expect((built['rules'] as List).take(2), shown);
    },
  );

  group('placeUpdates', () {
    Rule keyed(int id, String? order) =>
        Rule(id: id, value: 'r$id', order: order);

    test('one key between neighbours in order', () {
      final updates = placeUpdates([
        keyed(1, 'a2'),
        keyed(9, null),
        keyed(2, 'a0'),
      ], 1);
      expect(updates, hasLength(1));
      expect(updates.single.id, 9);
      expect(updates.single.order.compareTo('a0'), greaterThan(0));
      expect(updates.single.order.compareTo('a2'), lessThan(0));
    });

    test('neighbours with one key rekey every rule in order', () {
      final updates = placeUpdates([
        keyed(1, 'a1'),
        keyed(9, null),
        keyed(2, 'a1'),
      ], 1);
      expect([for (final u in updates) u.id], [1, 9, 2]);
      final keys = [for (final u in updates) u.order];
      expect(keys[0].compareTo(keys[1]), greaterThan(0));
      expect(keys[1].compareTo(keys[2]), greaterThan(0));
    });
  });
}
