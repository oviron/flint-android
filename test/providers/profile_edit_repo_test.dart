import 'dart:async';

import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/profile_edit.dart';
import 'package:flint/profile_routing/routing_edits.dart';
import 'package:flint/profile_routing/routing_model.dart';
import 'package:flint/profile_routing/rule_codec.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/screens/editor/profile/fakes.dart';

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
      final undone = await repo.undo(sampleProfileId, edit);
      expect(undone.error, isNull);
      expect(undone.stale, isFalse);
      expect(repo.yaml, sampleProfile);
    });

    test('after another change keeps that change', () async {
      final edit = await portEdit();
      await repo.edit(
        sampleProfileId,
        (yaml) => yaml.replaceFirst('mode: rule', 'mode: global'),
      );
      final now = repo.yaml;
      final undone = await repo.undo(sampleProfileId, edit);
      expect(undone.stale, isTrue);
      expect(repo.yaml, now);
    });

    test('the core refuses says so and keeps the file', () async {
      final edit = await portEdit();
      repo.refusal = 'bad';
      final undone = await repo.undo(sampleProfileId, edit);
      expect(undone.error, 'bad');
      expect(undone.byCore, isTrue);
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
      final undo = repo.undo(sampleProfileId, dup);
      repo.gate!.complete();
      await other;
      expect((await undo).stale, isTrue);
      expect(repo.yaml, contains('mode: global'));
    });
  });

  group('a tunnel mode switch', () {
    // Only the apps listed enter the tunnel.
    const file = '''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]}
tun:
  include-package:
    - org.example.chat
rules:
  - PROCESS-NAME,org.example.chat,VPN
  - MATCH,VPN
''';

    setUp(() => repo.yaml = file);

    test('keeps an edit queued before it', () async {
      repo.gate = Completer<void>();
      final route = editModel(
        repo,
        sampleProfileId,
        (m) => m.withAppRoute('org.example.new', toBlock),
      );
      final mode = repo.switchTunnelMode(sampleProfileId, TunnelMode.all);
      repo.gate!.complete();
      await route;
      final (:done, :error) = await mode;
      expect(error, isNull);
      expect(done!.before.appRoute('org.example.new'), toBlock);
      expect(repo.model.tunnelMode, TunnelMode.all);
      expect(repo.model.appRoute('org.example.new'), toBlock);
    });

    test('keeps the app lists of the mode it leaves', () async {
      final (:done, :error) = await repo.switchTunnelMode(
        sampleProfileId,
        TunnelMode.all,
      );
      expect(error, isNull);
      expect(repo.stash?.include, ['org.example.chat']);
      expect((await repo.undoTunnelMode(sampleProfileId, done!)).error, isNull);
      expect(repo.yaml, file);
      expect(repo.stash, isNull);
    });

    test('the core refuses keeps the mode and its lists', () async {
      repo.refusal = 'bad';
      final (:done, :error) = await repo.switchTunnelMode(
        sampleProfileId,
        TunnelMode.all,
      );
      expect(error, 'bad');
      expect(done, isNull);
      expect(repo.yaml, file);
      expect(repo.stash, isNull);
    });
  });

  group('an Override rule', () {
    const global = Rule(id: 1, value: 'DOMAIN,global.example,DIRECT');
    const own = Rule(id: 2, value: 'DOMAIN,own.example,DIRECT');
    const added = Rule(id: 3, value: 'DOMAIN,new.example,REJECT');

    setUp(() {
      repo.globalRules = [global];
      repo.overrideRules = [own];
    });

    // The rules of the config the check saw, the Override's first.
    Future<(String?, List<String>)> put(Rule rule, {Rule? replaces}) async {
      var seen = <String>[];
      final error = await repo.putOverrideRule(
        sampleProfileId,
        rule,
        replaces: replaces,
        check: (rules, exitGroup) {
          seen = rules.take(3).toList();
          return null;
        },
      );
      return (error, seen);
    }

    test(
      'goes first among the profile\'s own, after every profile\'s',
      () async {
        final (error, seen) = await put(added);
        expect(error, isNull);
        expect(seen, [global.value, added.value, own.value]);
        expect(repo.overrideRules, [added, own]);
        expect(repo.applies, 1);
      },
    );

    test('in place of another keeps its place', () async {
      const edited = Rule(id: 9, value: 'DOMAIN,own.example,REJECT');
      repo.overrideRules = [added, own];
      final (error, seen) = await put(edited, replaces: own);
      expect(error, isNull);
      expect(seen, [global.value, added.value, edited.value]);
      expect(repo.overrideRules.map((r) => (r.id, r.value)), [
        (added.id, added.value),
        (own.id, edited.value),
      ]);
    });

    test('refused by the check is not stored', () async {
      final error = await repo.putOverrideRule(
        sampleProfileId,
        added,
        check: (rules, exitGroup) => 'shadowed',
      );
      expect(error, 'shadowed');
      expect(repo.overrideRules, [own]);
      expect(repo.applies, 0);
    });

    test('refused by the core is not stored', () async {
      repo.overrideRefusal = 'bad rule';
      expect(await repo.saveOverrideRule(sampleProfileId, added), 'bad rule');
      expect(repo.overrideRules, [own]);
    });

    test('the running core does not start is taken back', () async {
      repo.startRefusal = 'did not start';
      expect(
        await repo.saveOverrideRule(sampleProfileId, added),
        'did not start',
      );
      expect(repo.overrideRules, [own]);
      final edited = own.copyWith(value: 'DOMAIN,own.example,REJECT');
      expect(
        await repo.saveOverrideRule(sampleProfileId, edited),
        'did not start',
      );
      expect(repo.overrideRules, [own]);
    });

    test('taken back puts the one it replaced back', () async {
      final edited = own.copyWith(value: 'DOMAIN,own.example,REJECT');
      await repo.putOverrideRule(sampleProfileId, added);
      await repo.putOverrideRule(sampleProfileId, edited, replaces: own);
      await repo.takeBackOverrideRule(sampleProfileId, edited, replaced: own);
      expect(repo.overrideRules, [added, own]);
      await repo.takeBackOverrideRule(sampleProfileId, added);
      expect(repo.overrideRules, [own]);
    });

    test('deleted comes back on undo at its place, checked first', () async {
      repo.overrideRules = [added, own];
      await repo.deleteOverrideRules(sampleProfileId, [added.id]);
      expect(repo.overrideRules, [own]);
      var seen = <String>[];
      repo.overrideCheck = (config) =>
          seen = [for (final r in config['rules'] as List) '$r'];
      expect(
        await repo.restoreOverrideRules(sampleProfileId, [
          (rule: added, index: 0),
        ]),
        isNull,
      );
      expect(repo.overrideRules, [added, own]);
      expect(seen.take(3), [global.value, added.value, own.value]);
    });

    test('a deleted one the core now refuses stays deleted on undo', () async {
      repo.overrideRules = [added, own];
      await repo.deleteOverrideRules(sampleProfileId, [added.id]);
      repo.overrideRefusal = 'bad rule';
      expect(
        await repo.restoreOverrideRules(sampleProfileId, [
          (rule: added, index: 0),
        ]),
        'bad rule',
      );
      expect(repo.overrideRules, [own]);
    });

    test(
      'a deleted one the running core does not start is deleted again',
      () async {
        repo.overrideRules = [added, own];
        await repo.deleteOverrideRules(sampleProfileId, [added.id]);
        repo.startRefusal = 'did not start';
        expect(
          await repo.restoreOverrideRules(sampleProfileId, [
            (rule: added, index: 0),
          ]),
          'did not start',
        );
        expect(repo.overrideRules, [own]);
      },
    );

    test(
      'taken back, the replaced one is checked before it is stored',
      () async {
        const edited = Rule(id: 2, value: 'DOMAIN,own.example,REJECT');
        await repo.putOverrideRule(sampleProfileId, edited, replaces: own);
        repo.overrideRefusal = 'bad rule';
        expect(
          await repo.takeBackOverrideRule(
            sampleProfileId,
            edited,
            replaced: own,
          ),
          'bad rule',
        );
        expect(repo.overrideRules, [edited]);
      },
    );
  });

  group('an edit of the rules in place', () {
    test('is checked on the config the new file builds', () async {
      List<String>? seen;
      final done = await repo.editRules(
        sampleProfileId,
        (rules) => [rules.last],
        check: (rules, exitGroup) {
          seen = rules;
          return exitGroup == 'VPN' ? 'no' : null;
        },
      );
      expect(seen, ['MATCH,VPN']);
      expect(done.error, 'no');
      expect(repo.yaml, sampleProfile);
    });

    test(
      'changes only the lines it changes; undo gives the file back',
      () async {
        final done = await repo.editRules(
          sampleProfileId,
          (rules) => [
            rules.first,
            RoutingRule.parse('DOMAIN,a.example,DIRECT'),
            ...rules.skip(1),
          ],
        );
        expect(done.error, isNull);
        final lines = repo.yaml.split('\n');
        expect(lines.where((l) => l.contains('a.example')), hasLength(1));
        expect(
          lines.where((l) => !l.contains('a.example')).join('\n'),
          sampleProfile,
        );
        expect((await repo.undo(sampleProfileId, done)).error, isNull);
        expect(repo.yaml, sampleProfile);
      },
    );

    test('a line it takes out goes alone', () async {
      final done = await repo.editRules(
        sampleProfileId,
        (rules) => rules.skip(1).toList(),
      );
      expect(done.error, isNull);
      expect(
        repo.yaml,
        sampleProfile.replaceFirst('  - RULE-SET,ru-blocked,VPN\n', ''),
      );
    });
  });
}
