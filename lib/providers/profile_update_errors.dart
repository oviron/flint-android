import 'package:flint/common/common.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
