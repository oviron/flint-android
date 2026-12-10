import 'dart:async';

import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeProfileEditRepo repo;

  setUp(() => repo = FakeProfileEditRepo());

  Future<ProfileEdit> portEdit() => editModel(repo, sampleProfileId, (m) {
    final node = m.servers.whereType<NodeSource>().last;
    return m.updateNode(node.name, {...node.proxy, 'port': 444});
  });

  group('an edit', () {
    test('writes what it changed and tells the file on both sides', () async {
      final edit = await portEdit();
      expect(edit.written, isTrue);
      expect(edit.error, isNull);
      expect(edit.before, sampleProfile);
      expect(edit.after, repo.yaml);
      expect(repo.yaml, contains('port: 444'));
      expect(repo.writes, 1);
    });

    test('that changes nothing writes nothing', () async {
      final edit = await repo.edit(sampleProfileId, (yaml) => yaml);
      expect(edit.written, isFalse);
      expect(edit.error, isNull);
      expect(repo.writes, 0);
    });

    test('refused by its own change is not refused by the core', () async {
      final edit = await repo.edit(
        sampleProfileId,
        (_) => throw const EditRefused('taken'),
      );
      expect(edit.error, 'taken');
      expect(edit.byCore, isFalse);
      expect(edit.written, isFalse);
      expect(repo.yaml, sampleProfile);
    });

    test('the core refuses leaves the file as it was', () async {
      repo.refusal = 'bad';
      final edit = await portEdit();
      expect(edit.error, 'bad');
      expect(edit.byCore, isTrue);
      expect(edit.after, edit.before);
      expect(repo.yaml, sampleProfile);
    });
  });

  group('undo', () {
    test('right after the edit gives the file back byte for byte', () async {
      final edit = await portEdit();
      final undone = await repo.restore(
        sampleProfileId,
        expected: edit.after,
        previous: edit.before,
      );
      expect(undone, (changed: false, error: null));
      expect(repo.yaml, sampleProfile);
    });

    test('after another change keeps that change', () async {
      final edit = await portEdit();
      await repo.edit(
        sampleProfileId,
        (yaml) => yaml.replaceFirst('mode: rule', 'mode: global'),
      );
      final now = repo.yaml;
      final undone = await repo.restore(
        sampleProfileId,
        expected: edit.after,
        previous: edit.before,
      );
      expect(undone.changed, isTrue);
      expect(repo.yaml, now);
    });

    test('the core refuses says so and keeps the file', () async {
      final edit = await portEdit();
      repo.refusal = 'bad';
      final undone = await repo.restore(
        sampleProfileId,
        expected: edit.after,
        previous: edit.before,
      );
      expect(undone, (changed: false, error: 'bad'));
      expect(repo.yaml, edit.after);
    });

    test('waits for a write in progress and then keeps it', () async {
      final dup = await portEdit();
      expect(dup.written, isTrue);
      // Another edit is being written when undo comes in.
      repo.gate = Completer<void>();
      final other = repo.edit(
        sampleProfileId,
        (yaml) => yaml.replaceFirst('mode: rule', 'mode: global'),
      );
      final undo = repo.restore(
        sampleProfileId,
        expected: dup.after,
        previous: dup.before,
      );
      repo.gate!.complete();
      await other;
      expect((await undo).changed, isTrue);
      expect(repo.yaml, contains('mode: global'));
    });
  });
}
