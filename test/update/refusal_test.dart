import 'package:flint/update/model.dart';
import 'package:flutter_test/flutter_test.dart';

AppRelease _release(String version) => AppRelease(
  version: version,
  tagName: 'v$version',
  htmlUrl: 'https://github.com/oviron/flint-android/releases/tag/v$version',
  notes: '',
  assetName: 'Flint-$version-android-arm64-v8a.apk',
  downloadUrl:
      'https://github.com/oviron/flint-android/releases/download/v$version/a.apk',
  size: 1,
  sha256: '0' * 64,
);

void main() {
  test('API levels read as Android versions', () {
    expect(androidVersionName(29), '10');
    expect(androidVersionName(32), '12L');
    expect(androidVersionName(37), '17');
    expect(androidVersionName(28), '9');
    expect(androidVersionName(40), 'API 40');
  });

  test('the installer\'s refusal for a newer Android is read', () {
    final refusal = UpdateRefusal.fromInstallError(
      '0.4.0',
      'needs_newer_android',
      {'minSdk': 31, 'deviceSdk': 29},
    );
    expect(refusal?.version, '0.4.0');
    expect(refusal?.minSdk, 31);
    expect(refusal?.deviceSdk, 29);
    expect(
      UpdateRefusal.fromInstallError('0.4.0', 'verification_failed', null),
      isNull,
    );
    expect(
      UpdateRefusal.fromInstallError('0.4.0', 'needs_newer_android', null),
      isNull,
    );
  });

  test('a refusal survives the cache', () {
    const refusal = UpdateRefusal(version: '0.4.0', minSdk: 31, deviceSdk: 29);
    final back = UpdateRefusal.tryFromJson(refusal.toJson());
    expect(back?.version, '0.4.0');
    expect(back?.minSdk, 31);
    expect(back?.deviceSdk, 29);
    expect(UpdateRefusal.tryFromJson({'version': '0.4.0'}), isNull);
    expect(UpdateRefusal.tryFromJson(null), isNull);
  });

  group('after a check', () {
    const refused = UpdateRefusal(version: '0.4.0', minSdk: 31, deviceSdk: 29);

    test('the refused release is not offered again', () {
      final next = offerAfterCheck(_release('0.4.0'), refused);
      expect(next.offer, isNull);
      expect(next.refused, same(refused));
    });

    test('a newer release is offered and the refusal goes', () {
      final release = _release('0.4.1');
      final next = offerAfterCheck(release, refused);
      expect(next.offer, same(release));
      expect(next.refused, isNull);
    });

    test('no newer release: nothing offered, the refusal kept', () {
      final next = offerAfterCheck(null, refused);
      expect(next.offer, isNull);
      expect(next.refused, same(refused));
      expect(offerAfterCheck(null, null).refused, isNull);
    });
  });
}
