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

// How a download gets kept: it runs [write], and [onWritten] once that holds
// or [onPutBack] once it was taken back. Returns why it was, or null.
typedef SaveProfile =
    Future<String?> Function({
      required Future<String?> Function() write,
      required void Function() onWritten,
      required void Function() onPutBack,
    });

// Downloads a subscription again, from [url] when it is a new link, and keeps
// it and the link once [save] does. Returns why it did not, or null. A
// profile deleted meanwhile stays deleted.
Future<String?> updateStoredProfile({
  String? url,
  required Profile? Function() stored,
  required void Function(Profile) put,
  required Future<Profile> Function(Profile) download,
  required SaveProfile save,
  required String gone,
}) async {
  final before = stored();
  if (before == null) return gone;
  final asked = before.copyWith(url: url ?? before.url);
  late Profile updated;
  void change(Profile Function(Profile now) to) {
    if (stored() case final now?) put(to(now));
  }

  return save(
    write: () async {
      updated = await download(asked);
      return stored() == null ? gone : null;
    },
    onWritten: () => change(
      (now) => updatedProfile(asked: asked, updated: updated, now: now),
    ),
    onPutBack: () => change(
      (now) => now.copyWith(
        url: before.url,
        lastUpdateDate: before.lastUpdateDate,
        subscriptionInfo: before.subscriptionInfo,
        autoUpdateDuration: before.autoUpdateDuration,
      ),
    ),
  );
}
