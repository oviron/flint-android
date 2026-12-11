import 'dart:async';

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/clock.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/screens/home/onboarding_controller.dart';
import 'package:flint/ui/screens/home/tunnel_control.dart';
import 'package:flint/update/model.dart';
import 'package:flutter_test/flutter_test.dart';

// States and fakes the Home tests share.

const verifiedCheck = NetworkDetectionState(
  isLoading: false,
  ipInfo: IpInfo(ip: '45.142.164.71', countryCode: 'NL'),
  route: CheckRoute.viaCore,
);

class SetClock extends Clock {
  DateTime time;

  SetClock(this.time);

  @override
  DateTime now() => time;
}

const failedCheck = NetworkDetectionState(isLoading: false, ipInfo: null);

const testRelease = AppRelease(
  version: '0.2.0',
  tagName: 'v0.2.0',
  htmlUrl: 'https://github.com/oviron/flint-android/releases/tag/v0.2.0',
  notes: '',
  assetName: 'Flint-0.2.0-android-arm64-v8a.apk',
  downloadUrl: 'https://example.invalid/Flint-0.2.0-android-arm64-v8a.apk',
  size: 52428800,
  sha256: '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
);

class FixedOnboarding extends Onboarding {
  final OnboardingState fixed;

  FixedOnboarding(this.fixed);

  @override
  OnboardingState build() => fixed;
}

/// Each start waits for its [answer].
class HeldControl implements TunnelControl {
  int starts = 0;
  var answer = Completer<bool>();

  @override
  bool get isStart => false;

  @override
  bool get vpnEnabled => true;

  @override
  Future<bool> start() {
    starts++;
    answer = Completer();
    return answer.future;
  }

  @override
  Future<void> stop() async {}
}

PowerButton powerOf(WidgetTester tester) =>
    tester.widget<PowerButton>(find.byType(PowerButton));

class CountingPortTaken extends PortTaken {
  final int initial;
  int rechecks = 0;

  CountingPortTaken(this.initial);

  @override
  int? build() {
    super.build();
    return initial;
  }

  @override
  Future<void> recheck({bool lan = false, String bindAddress = '*'}) async =>
      rechecks++;
}
