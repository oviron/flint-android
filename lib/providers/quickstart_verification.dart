import 'package:flint/common/http.dart';
import 'package:flint/common/request.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// [tunnelBroken]: the core reaches out, the app's request through the
/// tunnel does not.
/// [around]: the page loaded, by another way than the tunnel.
enum QuickStartVerifyStatus {
  idle,
  verifying,
  verified,
  failed,
  tunnelBroken,
  around,
}

// Verified only when a real page loaded: a null probe (nothing reachable) or a
// REJECT default route is an honest failure, never a false green. With the
// tunnel up the app's answer has to have come by it ([route]), as on Home: a
// tunnel that passes nothing, or an answer that went around it, is no
// working VPN.
QuickStartVerifyStatus decideVerifyStatus(
  Result<IpInfo?> probe, {
  CheckRoute route = CheckRoute.none,
  bool tunnel = false,
}) {
  final info = probe.data;
  if (probe.isError || info == null || info.isRejected) {
    return QuickStartVerifyStatus.failed;
  }
  if (tunnel && route == CheckRoute.tunnelBroken) {
    return QuickStartVerifyStatus.tunnelBroken;
  }
  if (tunnel && route == CheckRoute.around) {
    return QuickStartVerifyStatus.around;
  }
  // Sent out directly by the profile's rules, or by a route not confirmed,
  // the answer still came by the tunnel: it works.
  if (tunnel && !route.works) {
    return QuickStartVerifyStatus.failed;
  }
  return QuickStartVerifyStatus.verified;
}

/// The check Home makes ([Request.checkRoute]); tests pass their own.
final quickStartProbeProvider =
    Provider<Future<({Result<IpInfo?> result, CheckRoute route})> Function()>(
      (_) => request.checkRoute,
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
    final (result: probe, :route) = await ref.read(quickStartProbeProvider)();
    final verdict = decideVerifyStatus(
      probe,
      route: route,
      tunnel: OwnRoute.tunnel,
    );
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
