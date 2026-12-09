// What the profiles sheet does to a profile, apart from drawing it.

import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'home_text.dart';

/// The last failed update of each subscription, shown on its row until the
/// next update works, from wherever it was run: Home, the editor, the
/// automatic one ([clearedOnSuccess]).
class ProfileUpdateErrors extends Notifier<Map<int, String>> {
  @override
  Map<int, String> build() => const {};

  void put(int profileId, String? reason) {
    final next = {...state};
    if (reason == null) {
      next.remove(profileId);
    } else {
      next[profileId] = reason;
    }
    state = next;
  }
}

final profileUpdateErrorsProvider =
    NotifierProvider<ProfileUpdateErrors, Map<int, String>>(
      ProfileUpdateErrors.new,
    );

/// One line of an error, short enough for a row.
String shortReason(Object error) {
  final line = errorText(error).trim().split('\n').first;
  return line.length > 80 ? '${line.substring(0, 80)}…' : line;
}

/// Updates the subscriptions among [profiles] at once; each failure stays
/// on its own row. Local files have nothing to update.
Future<void> updateProfiles(
  ProfileUpdateErrors errors,
  Iterable<Profile> profiles, {
  Future<void> Function(Profile profile)? update,
}) async {
  final run =
      update ?? (p) => appController.updateProfile(p, showLoading: true);
  await Future.wait([
    for (final profile in profiles)
      if (profile.type == ProfileType.url)
        run(profile).then(
          (_) => errors.put(profile.id, null),
          onError: (Object e) => errors.put(profile.id, shortReason(e)),
        ),
  ]);
}

/// The text under a profile's name: groups and nodes, the quota if the
/// provider reports one, when it was updated.
List<String> profileDetails(
  AppLocalizations l10n,
  Profile profile, {
  ({int groups, int nodes, int providers})? stats,
  DateTime? now,
}) {
  final lines = <String>[];
  if (stats != null && (stats.groups > 0 || stats.nodes > 0)) {
    lines.add(
      '${l10n.homeGroups(stats.groups)} · ${l10n.homeNodes(stats.nodes)}',
    );
  }
  final info = profile.subscriptionInfo;
  if (info != null && (info.total > 0 || info.expire > 0)) {
    final parts = <String>[
      if (info.total > 0)
        l10n.homeQuota(_bytes(info.upload + info.download), _bytes(info.total)),
      if (info.expire > 0)
        l10n.homeQuotaUntil(
          DateTime.fromMillisecondsSinceEpoch(info.expire * 1000).show,
        ),
    ];
    lines.add(parts.join(' · '));
  }
  final ago = agoText(l10n, profile.lastUpdateDate, now: now);
  if (ago != null) lines.add(l10n.homeUpdatedAgoTitle(ago));
  return lines;
}

String _bytes(num value) => value.traffic.show;

/// Runs [update] of profile [profileId] and keeps how it went for its row:
/// the failure clears once the whole of it worked (written, and taken by the
/// core when the profile runs); a refusal, put back, is the row's failure,
/// unless it was of a new link ([newLink]), which leaves the profile as it
/// was.
Future<String?> clearedOnSuccess(
  ProfileUpdateErrors errors,
  int profileId,
  Future<String?> Function() update, {
  bool newLink = false,
}) async {
  final refusal = await update();
  if (refusal == null) {
    errors.put(profileId, null);
  } else if (!newLink) {
    errors.put(profileId, shortReason(refusal));
  }
  return refusal;
}
