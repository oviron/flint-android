import 'package:drift/native.dart';
import 'package:flint/database/database.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the stored lists read and write the database the graph is '
      'given', () async {
    final db = Database(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(scriptsProvider, (_, _) {});
    addTearDown(sub.close);

    container
        .read(scriptsProvider.notifier)
        .put(Script(id: 3, label: 'ads', lastUpdateTime: DateTime.utc(2026)));
    await pumpEventQueue();

    expect((await db.scriptsDao.all().get()).map((s) => s.label), ['ads']);
  });
}
