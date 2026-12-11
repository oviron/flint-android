import 'dart:async';

import 'package:flint/common/app_localizations.dart';
import 'package:flint/common/future.dart';
import 'package:flint/common/restore_transaction.dart';
import 'package:flint/core/interface.dart' show coreNoReply;
import 'package:flint/l10n/l10n.dart';
import 'package:flint/network_rules/model.dart';
import 'package:flint/providers/cold_config.dart' show ApplyVerdict;
import 'package:flint/providers/network_rules.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// What runs after a restore commit, and what the person is told.
void main() {
  test('the network rules bake reads the rules in its own turn of the lane: '
      'a restore holding it is seen whole', () async {
    final lane = SerialQueue();
    var rules = <NetworkRule>[];
    final restoring = Completer<void>();
    final restore = lane.run(() async {
      await restoring.future;
      rules = const [
        NetworkRule(
          action: NetworkAction(vpn: NetworkVpnMode.turnOn, profileId: 2),
          priority: 0,
        ),
      ];
    });
    final baked = bakeInTurn<String>(
      lane,
      rules: () async => rules,
      bake: (ids) async => {for (final id in ids) id: 'bundle $id'},
    );
    restoring.complete();
    await restore;

    final bake = await baked;
    expect(bake.rules, rules);
    expect(bake.bundles, {2: 'bundle 2'});
  });

  // One test, in order: the strings are loaded once for the process.
  test('a restore not finished is told in English before the strings load, '
      'in the app\'s language after', () async {
    const stop = RestoreNotFinished('disk full');
    expect('$stop', contains('half restored: disk full'));

    await AppLocalizations.load(const Locale('ru'));
    expect('$stop', appLocalizations.restoreNotFinished('disk full'));
    expect('$stop', isNot(contains('half restored')));
  });

  group('restore awaits the apply of what it restored', () {
    setUpAll(() => AppLocalizations.load(const Locale('en')));

    test('accepted: nothing to tell', () async {
      await applyRestored(
        apply: () async => ApplyVerdict.accepted,
        failure: () => null,
      );
    });

    test('refused: the core\'s reason, the restore kept', () async {
      await expectLater(
        applyRestored(
          apply: () async => ApplyVerdict.refused,
          failure: () => 'bad rule',
        ),
        throwsA(appLocalizations.setRestoreNotApplied('bad rule')),
      );
    });

    final noAnswer = <String, (ApplyVerdict, String?)>{
      'unknown': (ApplyVerdict.unknown, 'bad rule'),
      'refused without a reason': (ApplyVerdict.refused, null),
      'refused on no reply': (ApplyVerdict.refused, coreNoReply),
    };
    for (final MapEntry(key: name, value: (verdict, failure))
        in noAnswer.entries) {
      test('$name: that the core did not answer', () async {
        await expectLater(
          applyRestored(apply: () async => verdict, failure: () => failure),
          throwsA(
            appLocalizations.setRestoreNotApplied(
              appLocalizations.homeErrNoReplyTitle,
            ),
          ),
        );
      });
    }
  });
}
