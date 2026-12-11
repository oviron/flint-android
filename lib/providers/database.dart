import 'package:collection/collection.dart';
import 'package:flint/common/common.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show Provider;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/database.g.dart';

/// The app's database; a test hands one of its own.
final databaseProvider = Provider<Database>((_) => database);

@riverpod
Stream<List<Profile>> profilesStream(Ref ref) {
  return ref.watch(databaseProvider).profilesDao.all().watch();
}

@riverpod
Stream<List<Rule>> addedRuleStream(Ref ref, int profileId) {
  return ref.watch(databaseProvider).rulesDao.allAddedRules(profileId).watch();
}

@Riverpod(keepAlive: true)
class Profiles extends _$Profiles {
  Database get _db => ref.read(databaseProvider);

  @override
  List<Profile> build() {
    return ref.watch(profilesStreamProvider).value ?? [];
  }

  void put(Profile profile) {
    final vm2 = state.copyAndAddProfile(profile);
    final nextProfiles = vm2.a;
    final newProfile = vm2.b;
    state = nextProfiles;
    _db.profiles.put(newProfile.toCompanion());
  }

  void del(int id) {
    final newProfiles = state.where((element) => element.id != id).toList();
    state = newProfiles;
    _db.deleteProfile(id);
  }

  void updateProfile(int profileId, Profile Function(Profile profile) builder) {
    final index = state.indexWhere((element) => element.id == profileId);
    if (index == -1) {
      return;
    }
    final List<Profile> profilesTemp = List.from(state);
    final newProfile = builder(profilesTemp[index]);
    profilesTemp[index] = newProfile;
    state = profilesTemp;
    _db.profiles.put(newProfile.toCompanion());
  }

  void setAndReorder(List<Profile> profiles) {
    final newProfiles = List<Profile>.from(profiles);
    state = newProfiles;
    _db.profilesDao.setAll(profiles);
  }

  void reorder(List<Profile> profiles) {
    final newProfiles = List<Profile>.from(profiles);
    state = newProfiles;
    final List<ProfilesCompanion> needUpdateProfiles = [];
    newProfiles.forEachIndexed((index, item) {
      if (item.order != index) {
        needUpdateProfiles.add(item.toCompanion(index));
      }
    });
    _db.profilesDao.putAll(needUpdateProfiles);
  }

  @override
  bool updateShouldNotify(List<Profile> previous, List<Profile> next) {
    return !profileListEquality.equals(previous, next);
  }
}

@riverpod
class Scripts extends _$Scripts with AsyncNotifierMixin {
  Database get _db => ref.read(databaseProvider);

  @override
  Stream<List<Script>> build() {
    return ref.watch(databaseProvider).scriptsDao.all().watch();
  }

  @override
  List<Script> get value => state.value ?? [];

  void put(Script script) {
    final list = List<Script>.from(value);
    final index = value.indexWhere((item) => item.id == script.id);
    if (index != -1) {
      list[index] = script;
    } else {
      list.add(script);
    }
    value = list;
    _db.scripts.put(script.toCompanion());
  }

  void del(int id) {
    final index = value.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    final list = List<Script>.from(value);
    list.removeAt(index);
    value = list;
    _db.scripts.remove((t) => t.id.equals(id));
  }

  bool isExits(String label) {
    return value.indexWhere((item) => item.label == label) != -1;
  }

  @override
  bool updateShouldNotify(
    AsyncValue<List<Script>> previous,
    AsyncValue<List<Script>> next,
  ) {
    return !scriptListEquality.equals(previous.value, next.value);
  }
}

@riverpod
class GlobalRules extends _$GlobalRules with AsyncNotifierMixin {
  Database get _db => ref.read(databaseProvider);

  @override
  Stream<List<Rule>> build() {
    return ref.watch(databaseProvider).rulesDao.allGlobalAddedRules().watch();
  }

  @override
  List<Rule> get value => state.value ?? [];

  @override
  bool updateShouldNotify(
    AsyncValue<List<Rule>> previous,
    AsyncValue<List<Rule>> next,
  ) {
    return !ruleListEquality.equals(previous.value, next.value);
  }

  void delAll(Iterable<int> ruleIds) {
    value = List<Rule>.from(value.where((item) => !ruleIds.contains(item.id)));
    _db.rulesDao.delRules(ruleIds);
  }

  void put(Rule rule) {
    value = value.copyAndPut(rule);
    _db.rulesDao.putGlobalRule(rule);
  }

  void order(int oldIndex, int newIndex) {
    int insertIndex = newIndex;
    if (oldIndex < newIndex) {
      insertIndex -= 1;
    }
    final nextItems = List<Rule>.from(value);
    final item = nextItems.removeAt(oldIndex);
    nextItems.insert(insertIndex, item);
    value = nextItems;
    final preOrder = nextItems.safeGet(insertIndex - 1)?.order;
    final nextOrder = nextItems.safeGet(insertIndex + 1)?.order;
    final newOrder = indexing.generateKeyBetween(nextOrder, preOrder)!;
    _db.rulesDao.orderGlobalRule(ruleId: item.id, order: newOrder);
  }
}

@riverpod
class ProfileAddedRules extends _$ProfileAddedRules with AsyncNotifierMixin {
  Database get _db => ref.read(databaseProvider);

  @override
  Stream<List<Rule>> build(int profileId) {
    return ref
        .watch(databaseProvider)
        .rulesDao
        .allProfileAddedRules(profileId)
        .watch();
  }

  @override
  List<Rule> get value => state.value ?? [];

  @override
  bool updateShouldNotify(
    AsyncValue<List<Rule>> previous,
    AsyncValue<List<Rule>> next,
  ) {
    return !ruleListEquality.equals(previous.value, next.value);
  }

  void put(Rule rule) {
    value = value.copyAndPut(rule);
    _db.rulesDao.putProfileAddedRule(profileId, rule);
  }

  void delAll(Iterable<int> ruleIds) {
    value = List<Rule>.from(value.where((item) => !ruleIds.contains(item.id)));
    _db.rulesDao.delRules(ruleIds);
  }
}

@riverpod
class ProfileDisabledRuleIds extends _$ProfileDisabledRuleIds
    with AsyncNotifierMixin {
  Database get _db => ref.read(databaseProvider);

  @override
  List<int> get value => state.value ?? [];

  @override
  Stream<List<int>> build(int profileId) {
    return ref
        .watch(databaseProvider)
        .rulesDao
        .allProfileDisabledRules(profileId)
        .map((item) => item.id)
        .watch();
  }

  void _put(int ruleId) {
    final newList = List<int>.from(value);
    final index = newList.indexWhere((item) => item == ruleId);
    if (index != -1) {
      newList[index] = ruleId;
    } else {
      newList.insert(0, ruleId);
    }
    value = newList;
  }

  void del(int ruleId) {
    List<int> newList = List.from(value);
    newList = newList.where((item) => item != ruleId).toList();
    value = newList;
    _db.rulesDao.delDisabledLink(profileId, ruleId);
  }

  void put(int ruleId) {
    _put(ruleId);
    _db.rulesDao.putDisabledLink(profileId, ruleId);
  }
}
