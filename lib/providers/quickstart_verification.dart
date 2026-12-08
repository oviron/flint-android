import 'package:flint/common/request.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum QuickStartVerifyStatus { idle, verifying, verified, failed }

// Verified only when a real page loaded: a null probe (nothing reachable) or a
// REJECT default route is an honest failure, never a false green.
QuickStartVerifyStatus decideVerifyStatus(Result<IpInfo?> probe) {
  final info = probe.data;
  if (probe.isError || info == null || info.isRejected) {
    return QuickStartVerifyStatus.failed;
  }
  return QuickStartVerifyStatus.verified;
}

/// The probe through the tunnel; tests pass their own.
final quickStartProbeProvider = Provider<Future<Result<IpInfo?>> Function()>(
  (_) => request.checkIp,
);

// Connect-time honesty gate: after a quick-start key connects, probe the tunnel
// and report verifying -> verified / failed.
class QuickStartVerification extends Notifier<QuickStartVerifyStatus> {
  int _run = 0;

  @override
  QuickStartVerifyStatus build() => QuickStartVerifyStatus.idle;

  /// Probes and returns this probe's own verdict. Only the latest run sets
  /// the shared status: a probe a newer run or a dismiss() overtook cannot
  /// write its answer over the newer one.
  Future<QuickStartVerifyStatus> run() async {
    final run = ++_run;
    state = QuickStartVerifyStatus.verifying;
    final probe = await ref.read(quickStartProbeProvider)();
    final verdict = decideVerifyStatus(probe);
    if (run != _run || state != QuickStartVerifyStatus.verifying) {
      return verdict;
    }
    state = verdict;
    if (state == QuickStartVerifyStatus.verified) {
      // Auto-dismiss from the notifier (not a widget ref) so a tab switch during
      // the window can't use a disposed ref.
      Future.delayed(const Duration(seconds: 2), () {
        if (run == _run && state == QuickStartVerifyStatus.verified) {
          dismiss();
        }
      });
    }
    return verdict;
  }

  void dismiss() {
    _run++;
    state = QuickStartVerifyStatus.idle;
  }
}

final quickStartVerificationProvider =
    NotifierProvider<QuickStartVerification, QuickStartVerifyStatus>(
      QuickStartVerification.new,
    );
