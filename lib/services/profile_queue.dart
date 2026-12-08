import 'package:flint/common/string.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Runs what changes a profile's file one at a time per profile: the edits of
// the editor and the updates of a subscription, whoever asked for them. Not
// to be entered again from inside a task.
class ProfileQueue {
  final _last = <int, Future<void>>{};

  Future<T> run<T>(int profileId, Future<T> Function() task) {
    final result = (_last[profileId] ?? Future.value()).then((_) => task());
    _last[profileId] = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  // Downloads a subscription again once nothing else changes the profile,
  // from the link it has by then. Null when the profile is gone or has none.
  Future<Profile?> refresh(
    int profileId, {
    required Profile? Function() stored,
    required Future<Profile> Function(Profile) download,
    required void Function(Profile) put,
  }) => run(profileId, () async {
    final asked = stored();
    if (asked == null || asked.url.isEmpty) return null;
    final updated = await download(asked);
    final now = stored();
    if (now == null) return null;
    final merged = updatedProfile(asked: asked, updated: updated, now: now);
    put(merged);
    return merged;
  });
}

final profileQueueProvider = Provider<ProfileQueue>((_) => ProfileQueue());

// The profile after a download that started from [asked] and made [updated]
// of it: what the download brought, and for the rest what the profile is
// [now], as it may have been renamed or set up differently meanwhile.
Profile updatedProfile({
  required Profile asked,
  required Profile updated,
  required Profile now,
}) => now.copyWith(
  url: updated.url,
  label: now.label.takeFirstValid([updated.label]),
  lastUpdateDate: updated.lastUpdateDate,
  subscriptionInfo: updated.subscriptionInfo,
  autoUpdateDuration: updated.autoUpdateDuration == asked.autoUpdateDuration
      ? now.autoUpdateDuration
      : updated.autoUpdateDuration,
);
