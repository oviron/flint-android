import 'dart:async';

import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  test('undo waits for a write in progress and then keeps it', () async {
    final repo = FakeProfileEditRepo();
    final dup = await editModel(repo, sampleProfileId, (m) {
      final node = m.servers.whereType<NodeSource>().last;
      return m.updateNode(node.name, {...node.proxy, 'port': 444});
    });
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
}
