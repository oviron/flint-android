import 'package:flint/update/model.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _releaseJson({
  String tagName = 'v0.2.0',
  bool draft = false,
  bool prerelease = false,
  String htmlUrl =
      'https://github.com/oviron/flint-android/releases/tag/v0.2.0',
  String body = 'Bug fixes and auto-update.',
  List<Map<String, dynamic>>? assets,
}) => {
  'tag_name': tagName,
  'draft': draft,
  'prerelease': prerelease,
  'html_url': htmlUrl,
  'body': body,
  'assets':
      assets ??
      [
        {
          'name': 'Flint-0.2.0-android-arm64-v8a.apk',
          'browser_download_url':
              'https://github.com/oviron/flint-android/releases/download/v0.2.0/Flint-0.2.0-android-arm64-v8a.apk',
          'size': 55000000,
          'digest':
              'sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
        },
        {
          'name': 'Flint-0.2.0-android-armeabi-v7a.apk',
          'browser_download_url':
              'https://github.com/oviron/flint-android/releases/download/v0.2.0/Flint-0.2.0-android-armeabi-v7a.apk',
          'size': 54000000,
          'digest':
              'sha256:fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210',
        },
      ],
};

void main() {
  group('isNewerVersion', () {
    test('compares major, minor, and patch numerically', () {
      expect(isNewerVersion('0.2.0', '0.1.0'), isTrue);
      expect(isNewerVersion('1.0.0', '0.9.9'), isTrue);
      expect(isNewerVersion('0.1.10', '0.1.2'), isTrue);
      expect(isNewerVersion('0.1.0', '0.1.0'), isFalse);
      expect(isNewerVersion('0.1.0', '0.2.0'), isFalse);
    });

    test('orders stable releases after their pre-releases', () {
      expect(isNewerVersion('0.2.0', '0.2.0-rc1'), isTrue);
      expect(isNewerVersion('0.2.0-rc1', '0.2.0'), isFalse);
      expect(isNewerVersion('0.2.0-rc.2', '0.2.0-rc.1'), isTrue);
      expect(isNewerVersion('0.2.0-rc.10', '0.2.0-rc.2'), isTrue);
      expect(isNewerVersion('0.2.0-beta.1', '0.2.0-alpha.1'), isTrue);
      expect(isNewerVersion('0.2.0-alpha', '0.2.0-1'), isTrue);
    });

    test('ignores build metadata and rejects malformed versions', () {
      expect(isNewerVersion('0.2.0+2026112802', '0.1.0+2026112801'), isTrue);
      expect(isNewerVersion('0.1.0+2', '0.1.0+1'), isFalse);
      expect(isNewerVersion('v0.2.0', '0.1.0'), isFalse);
      expect(isNewerVersion('0.02.0', '0.1.0'), isFalse);
      expect(isNewerVersion('0.2', '0.1.0'), isFalse);
      expect(isNewerVersion('0.2.0-', '0.1.0'), isFalse);
    });
  });

  group('isTrustedReleaseUrl', () {
    test('allows https GitHub hosts and rejects everything else', () {
      expect(
        isTrustedReleaseUrl('https://github.com/oviron/flint-android/releases'),
        isTrue,
      );
      expect(
        isTrustedReleaseUrl(
          'https://release-assets.githubusercontent.com/file.apk',
        ),
        isTrue,
      );
      expect(
        isTrustedReleaseUrl('http://github.com/oviron/flint-android/file.apk'),
        isFalse,
      );
      expect(isTrustedReleaseUrl('https://evilgithub.com/file.apk'), isFalse);
      expect(
        isTrustedReleaseUrl('https://githubusercontent.com.evil.test/a.apk'),
        isFalse,
      );
    });
  });

  group('parseLatestRelease', () {
    test('picks the highest-priority supported ABI and parses digest', () {
      final rel = parseLatestRelease(
        _releaseJson(),
        supportedAbis: const ['arm64-v8a', 'armeabi-v7a'],
      );
      expect(rel, isNotNull);
      expect(rel!.version, '0.2.0');
      expect(rel.assetName, 'Flint-0.2.0-android-arm64-v8a.apk');
      expect(rel.size, 55000000);
      expect(
        rel.sha256,
        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
      );
      expect(rel.notes, 'Bug fixes and auto-update.');
    });

    test('falls back to the next supported ABI when primary is absent', () {
      final rel = parseLatestRelease(
        _releaseJson(),
        supportedAbis: const ['riscv64', 'armeabi-v7a'],
      );
      expect(rel?.assetName, 'Flint-0.2.0-android-armeabi-v7a.apk');
      expect(
        rel?.sha256,
        'fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210',
      );
    });

    test('rejects assets without a valid sha256 digest', () {
      expect(
        parseLatestRelease(
          _releaseJson(
            assets: [
              {
                'name': 'Flint-0.2.0-android-arm64-v8a.apk',
                'browser_download_url': 'https://github.com/a/b.apk',
                'size': 1024,
              },
            ],
          ),
          supportedAbis: const ['arm64-v8a'],
        ),
        isNull,
      );
      expect(
        parseLatestRelease(
          _releaseJson(
            assets: [
              {
                'name': 'Flint-0.2.0-android-arm64-v8a.apk',
                'browser_download_url': 'https://github.com/a/b.apk',
                'size': 1024,
                'digest': 'sha256:not-hex',
              },
            ],
          ),
          supportedAbis: const ['arm64-v8a'],
        ),
        isNull,
      );
    });

    test('rejects draft, prerelease, untrusted URL, or oversized asset', () {
      expect(
        parseLatestRelease(
          _releaseJson(draft: true),
          supportedAbis: const ['arm64-v8a'],
        ),
        isNull,
      );
      expect(
        parseLatestRelease(
          _releaseJson(prerelease: true),
          supportedAbis: const ['arm64-v8a'],
        ),
        isNull,
      );
      expect(
        parseLatestRelease(
          _releaseJson(
            assets: [
              {
                'name': 'Flint-0.2.0-android-arm64-v8a.apk',
                'browser_download_url': 'https://evil.example/app.apk',
                'size': 1024,
              },
            ],
          ),
          supportedAbis: const ['arm64-v8a'],
        ),
        isNull,
      );
      expect(
        parseLatestRelease(
          _releaseJson(
            assets: [
              {
                'name': 'Flint-0.2.0-android-arm64-v8a.apk',
                'browser_download_url': 'https://github.com/a/b.apk',
                'size': maxApkDownloadBytes + 1,
              },
            ],
          ),
          supportedAbis: const ['arm64-v8a'],
        ),
        isNull,
      );
    });

    test('round-trips cache JSON and drops untrusted cached URLs', () {
      final rel = parseLatestRelease(
        _releaseJson(),
        supportedAbis: const ['arm64-v8a'],
      )!;
      final restored = AppRelease.tryFromJson(rel.toJson());
      expect(restored?.version, rel.version);
      expect(restored?.sha256, rel.sha256);

      final poisoned = rel.toJson()..['downloadUrl'] = 'http://evil.test/a.apk';
      expect(AppRelease.tryFromJson(poisoned), isNull);
    });
  });

  group('shouldAutoCheckUpdate', () {
    final now = DateTime.utc(2026, 11, 28, 12, 0);

    test('checks when enabled, auto on, and never checked', () {
      expect(
        shouldAutoCheckUpdate(
          enabled: true,
          autoCheck: true,
          lastCheckedAt: null,
          lastAttemptAt: null,
          now: now,
        ),
        isTrue,
      );
    });

    test(
      'respects enabled/auto flags, 24h interval, and 15m retry cooldown',
      () {
        expect(
          shouldAutoCheckUpdate(
            enabled: false,
            autoCheck: true,
            lastCheckedAt: null,
            lastAttemptAt: null,
            now: now,
          ),
          isFalse,
        );
        expect(
          shouldAutoCheckUpdate(
            enabled: true,
            autoCheck: false,
            lastCheckedAt: null,
            lastAttemptAt: null,
            now: now,
          ),
          isFalse,
        );
        expect(
          shouldAutoCheckUpdate(
            enabled: true,
            autoCheck: true,
            lastCheckedAt: now.subtract(const Duration(hours: 23)),
            lastAttemptAt: null,
            now: now,
          ),
          isFalse,
        );
        expect(
          shouldAutoCheckUpdate(
            enabled: true,
            autoCheck: true,
            lastCheckedAt: now.subtract(const Duration(hours: 25)),
            lastAttemptAt: now.subtract(const Duration(minutes: 5)),
            now: now,
          ),
          isFalse,
        );
        expect(
          shouldAutoCheckUpdate(
            enabled: true,
            autoCheck: true,
            lastCheckedAt: now.subtract(const Duration(hours: 25)),
            lastAttemptAt: now.subtract(const Duration(minutes: 20)),
            now: now,
          ),
          isTrue,
        );
      },
    );
  });
}
