import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The core refused a newly selected profile and the app went back to [kept].
class ProfileRefusal {
  final String reason;

  /// The name of the profile that stayed active.
  final String kept;

  const ProfileRefusal({required this.reason, required this.kept});
}

/// The last refused switch; cleared when the next switch starts.
class ProfileRefusalNotifier extends Notifier<ProfileRefusal?> {
  @override
  ProfileRefusal? build() => null;

  void report(ProfileRefusal refusal) => state = refusal;

  void clear() => state = null;
}

final profileRefusalProvider =
    NotifierProvider<ProfileRefusalNotifier, ProfileRefusal?>(
      ProfileRefusalNotifier.new,
    );
