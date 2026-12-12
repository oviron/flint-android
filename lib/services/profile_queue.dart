import 'package:flint/common/future.dart';
import 'package:flint/common/string.dart';
import 'package:flint/models/models.dart';
import 'package:flint/services/profile_write.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The one lane for what reads, writes or applies a profile: config applies,
// the edits of the editor and of Diagnostics, subscription updates, whoever
// asked for them, and the Network Rules bake. A slower apply cannot land
// after a newer one, an edit never puts a file back over one saved
// meanwhile, and an apply that updates its subscription on the way runs that
// inside its own turn. Model code takes it as an argument.
final profileQueueProvider = Provider<SerialQueue>((_) => SerialQueue());

// The profile after a download that started from [asked] and made [updated]
// of it: what the download brought, and for the rest what the profile is
// [now], as it may have been renamed or set up differently meanwhile. The
// download's name ([subscriptionLabel]) holds unless the person renamed it.
Profile updatedProfile({
  required Profile asked,
  required Profile updated,
  required Profile now,
}) => now.copyWith(
  url: updated.url,
  label: now.label == asked.label
      ? updated.label.takeFirstValid([now.label])
      : now.label,
  lastUpdateDate: updated.lastUpdateDate,
  subscriptionInfo: updated.subscriptionInfo,
  autoUpdateDuration: updated.autoUpdateDuration == asked.autoUpdateDuration
      ? now.autoUpdateDuration
      : updated.autoUpdateDuration,
);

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
  // The label the download replaced and the one stored for it (the store
  // may number a taken name), to put back on a refusal.
  ({String from, String to})? renamed;
  void change(Profile Function(Profile now) to) {
    if (stored() case final now?) put(to(now));
  }

  return save(
    write: () async {
      updated = await download(asked);
      return stored() == null ? gone : null;
    },
    onWritten: () {
      final from = stored()?.label;
      change((now) => updatedProfile(asked: asked, updated: updated, now: now));
      final to = stored()?.label;
      if (from != null && to != null && to != from) {
        renamed = (from: from, to: to);
      }
    },
    onPutBack: () => change(
      (now) => now.copyWith(
        url: before.url,
        label: switch (renamed) {
          (:final from, :final to) when now.label == to => from,
          _ => now.label,
        },
        lastUpdateDate: before.lastUpdateDate,
        subscriptionInfo: before.subscriptionInfo,
        autoUpdateDuration: before.autoUpdateDuration,
      ),
    ),
  );
}
