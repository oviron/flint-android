part of 'database.dart';

@DataClassName('RawProfile')
class Profiles extends Table {
  @override
  String get tableName => 'profiles';

  IntColumn get id => integer()();

  TextColumn get label => text()();

  TextColumn get currentGroupName => text().nullable()();

  TextColumn get url => text()();

  DateTimeColumn get lastUpdateDate => dateTime().nullable()();

  DateTimeColumn get editedAt => dateTime().nullable()();

  TextColumn get overwriteType => textEnum<OverwriteType>()();

  IntColumn get scriptId => integer().nullable().references(
    Scripts,
    #id,
    onDelete: KeyAction.setNull,
  )();

  IntColumn get autoUpdateDurationMillis => integer()();

  TextColumn get subscriptionInfo =>
      text().map(const SubscriptionInfoConverter()).nullable()();

  BoolColumn get autoUpdate => boolean()();

  TextColumn get selectedMap => text().map(const StringMapConverter())();

  IntColumn get order => integer().nullable()();

  TextColumn get appFilterStash =>
      text().map(const AppFilterStashConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A profile's own app set as databases before schema v13 kept it in the
/// profile's row, taken out of the row by that migration and kept here until
/// it is moved into the profile file (moveStoredAccessControl): one that
/// cannot be moved yet, its file missing, stays.
@DataClassName('LegacyAccessControl')
class LegacyAccessControls extends Table {
  @override
  String get tableName => 'legacy_access_controls';

  IntColumn get profileId => integer()();

  TextColumn get accessControlProps =>
      text().map(const AccessControlPropsConverter())();

  @override
  Set<Column> get primaryKey => {profileId};
}

class AppFilterStashConverter extends TypeConverter<AppFilterStash?, String?> {
  const AppFilterStashConverter();

  @override
  AppFilterStash? fromSql(String? fromDb) {
    if (fromDb == null) return null;
    return AppFilterStash.fromJson(json.decode(fromDb));
  }

  @override
  String? toSql(AppFilterStash? value) {
    if (value == null) return null;
    return json.encode(value.toJson());
  }
}

class AccessControlPropsConverter
    extends TypeConverter<AccessControlProps?, String?> {
  const AccessControlPropsConverter();

  @override
  AccessControlProps? fromSql(String? fromDb) {
    if (fromDb == null) return null;
    return AccessControlProps.fromJson(json.decode(fromDb));
  }

  @override
  String? toSql(AccessControlProps? value) {
    if (value == null) return null;
    return json.encode(value.toJson());
  }
}

class SubscriptionInfoConverter
    extends TypeConverter<SubscriptionInfo?, String?> {
  const SubscriptionInfoConverter();

  @override
  SubscriptionInfo? fromSql(String? fromDb) {
    if (fromDb == null) return null;
    return SubscriptionInfo.fromJson(json.decode(fromDb));
  }

  @override
  String? toSql(SubscriptionInfo? value) {
    if (value == null) return null;
    return json.encode(value.toJson());
  }
}

@DriftAccessor(tables: [Profiles, LegacyAccessControls])
class ProfilesDao extends DatabaseAccessor<Database> with _$ProfilesDaoMixin {
  ProfilesDao(super.attachedDatabase);

  Selectable<Profile> all() {
    final stmt = profiles.select();
    stmt.orderBy([
      (t) => OrderingTerm(expression: t.order, nulls: NullsOrder.last),
      (t) => OrderingTerm.asc(t.id),
    ]);
    return stmt.map((item) => item.toProfile());
  }

  /// The app sets still kept apart from the profile files.
  Future<List<({int profileId, AccessControlProps acl})>>
  storedAccessControl() async => [
    for (final row in await select(legacyAccessControls).get())
      if (row.accessControlProps case final acl?)
        (profileId: row.profileId, acl: acl),
  ];

  /// Drops the app set kept for [profileId], moved or with nothing to move;
  /// with [editedAt], the profile file changed for it then. One transaction.
  Future<void> clearAccessControl(int profileId, {DateTime? editedAt}) =>
      transaction(() async {
        await (delete(
          legacyAccessControls,
        )..where((t) => t.profileId.equals(profileId))).go();
        if (editedAt != null) {
          await (update(profiles)..where((t) => t.id.equals(profileId))).write(
            ProfilesCompanion(editedAt: Value(editedAt)),
          );
        }
      });

  /// Records that the file of [profileId] was written anew at [at], not
  /// edited by the person: its revision moves, its edit time stays.
  Future<void> setFileWritten(int profileId, DateTime at) =>
      (update(profiles)..where((t) => t.id.equals(profileId))).write(
        ProfilesCompanion(lastUpdateDate: Value(at)),
      );

  Future<void> setAll(Iterable<Profile> profiles) async {
    await batch((b) async {
      setAllWithBatch(b, profiles);
    });
  }

  Future<void> putAll<T extends Table, D extends DataClass>(
    Iterable<Insertable<D>> items,
  ) async {
    await batch((b) async {
      putAllWithBatch(b, items);
    });
  }

  void putAllWithBatch<T extends Table, D extends DataClass>(
    Batch batch,
    Iterable<Insertable<D>> items,
  ) {
    batch.insertAllOnConflictUpdate(profiles, items);
  }

  void setAllWithBatch(Batch batch, Iterable<Profile> profiles) {
    final List<ProfilesCompanion> items = [];
    final List<int> ids = [];
    profiles.forEachIndexed((index, profile) {
      ids.add(profile.id);
      items.add(profile.toCompanion(index));
    });

    this.profiles.setAll(batch, items, deleteFilter: (t) => t.id.isNotIn(ids));
  }
}

class StringMapConverter extends TypeConverter<Map<String, String>, String> {
  const StringMapConverter();

  @override
  Map<String, String> fromSql(String fromDb) {
    return Map<String, String>.from(json.decode(fromDb));
  }

  @override
  String toSql(Map<String, String> value) {
    return json.encode(value);
  }
}

extension RawProfilExt on RawProfile {
  Profile toProfile() {
    return Profile(
      id: id,
      label: label,
      currentGroupName: currentGroupName,
      url: url,
      lastUpdateDate: lastUpdateDate,
      editedAt: editedAt,
      autoUpdateDuration: Duration(milliseconds: autoUpdateDurationMillis),
      subscriptionInfo: subscriptionInfo,
      autoUpdate: autoUpdate,
      selectedMap: selectedMap,
      overwriteType: overwriteType,
      scriptId: scriptId,
      order: order,
      appFilterStash: appFilterStash,
    );
  }
}

extension ProfilesCompanionExt on Profile {
  ProfilesCompanion toCompanion([int? order]) {
    return ProfilesCompanion.insert(
      id: Value(id),
      label: label,
      currentGroupName: Value(currentGroupName),
      url: url,
      lastUpdateDate: Value(lastUpdateDate),
      editedAt: Value(editedAt),
      autoUpdateDurationMillis: autoUpdateDuration.inMilliseconds,
      subscriptionInfo: Value(subscriptionInfo),
      autoUpdate: autoUpdate,
      selectedMap: selectedMap,
      overwriteType: overwriteType,
      scriptId: Value(scriptId),
      order: Value(order ?? this.order),
      appFilterStash: Value(appFilterStash),
    );
  }
}
