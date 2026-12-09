import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fetched = DateTime(2026, 12, 1);
  final profile = Profile(
    id: 1,
    autoUpdateDuration: const Duration(days: 1),
    lastUpdateDate: fetched,
  );

  test('an edit moves the revision, not the time of the last fetch', () {
    final edited = profile.copyWith(editedAt: DateTime(2026, 12, 2));
    // «Обновлён» and the auto-update schedule read the fetch.
    expect(edited.lastUpdateDate, fetched);
    // A re-apply and the file's readers read the revision.
    expect(edited.revision, DateTime(2026, 12, 2).millisecondsSinceEpoch);
  });

  test('a fetch after an edit is the revision again', () {
    final edited = profile.copyWith(editedAt: DateTime(2026, 12, 2));
    final refetched = edited.copyWith(lastUpdateDate: DateTime(2026, 12, 3));
    expect(refetched.revision, DateTime(2026, 12, 3).millisecondsSinceEpoch);
    expect(
      const Profile(id: 2, autoUpdateDuration: Duration.zero).revision,
      isNull,
    );
  });
}
