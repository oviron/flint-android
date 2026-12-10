import 'dart:async';

import 'package:flint/library/providers.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/script_rollbacks.dart';

// Fakes the settings tests that apply changes share.

class FakeScripts extends Scripts {
  final List<Script> initial;
  final List<int> deleted;

  FakeScripts(this.initial, this.deleted);

  @override
  Stream<List<Script>> build() => Stream.value(initial);

  @override
  void put(Script script) => value = [...value, script];

  @override
  void del(int id) {
    deleted.add(id);
    value = [
      for (final s in value)
        if (s.id != id) s,
    ];
  }
}

class MemoryRollbackStore implements ScriptRollbackStore {
  Map<int, ScriptRollback> records;

  MemoryRollbackStore([this.records = const {}]);

  @override
  Future<Map<int, ScriptRollback>> load() async => records;

  @override
  Future<void> save(Map<int, ScriptRollback> records) async =>
      this.records = records;
}

class FakeLibrary extends LibraryController {
  final resets = <String>[];

  @override
  Future<void> resetToBundled(String label, {required bool wasRunning}) async {
    resets.add(label);
  }
}
