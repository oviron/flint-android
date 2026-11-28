## Flint (Android)

[![License](https://img.shields.io/github/license/oviron/flint-android?style=flat-square)](LICENSE) [![Last Version](https://img.shields.io/github/release/oviron/flint-android/all.svg?style=flat-square)](https://github.com/oviron/flint-android/releases/)

Android `mihomo` proxy client. Open source, no ads, no telemetry.

Desktop companion (macOS & Windows): [oviron/flint](https://github.com/oviron/flint).

Flint for Android runs `metacubex/mihomo v1.19.34` direct via 100% JNI, no REST controller. The mihomo bridge lives in [oviron/libmihomo-android](https://github.com/oviron/libmihomo-android). Flint consumes it as a SHA-256 + GPG-pinned `.aar` download, with no C/C++/Go code in this repository.

## Features

- **Onboarding, paste-and-go:** paste a share link, base64 blob, subscription URL, or QR; the app builds a leak-hardened full-tunnel profile and proves it with a functional HTTP-204 probe before it shows "Connected."
- **Routing constructor:** a plain-language per-profile editor (Lists, Scenarios, Apps, exit) over a lossless YAML round-trip; the raw proxy-group / rule / provider / DNS editors stay under Advanced for power users.
- **Per-profile app routing:** All / Selected / Except tunnel modes via `tun.include-package` / `tun.exclude-package`, honored by `VpnService.Builder` so bank/gov apps stay out of the tunnel, with an automatic re-establish when the set changes.
- **Configurable tunnel MTU** (default 1400).
- **Bundled GeoSite baseline + background auto-update**, so a first connect on a GitHub-blocked network never stalls on a geo-DB download.
- **Subscription support:** xray/v2ray subscription ingest with per-remark grouping and per-provider quota (used / total / expiry).
- **Network Rules:** automatic VPN on/off based on the current network (WifiNamed / AnyWifi / AnyCellular).
- **Diagnostics:** a history of the DNS queries the core resolved, and an on-demand IP quality check against five HTTPS services.
- **Targets Android 17 (API 37):** asks for local network access at VPN start so LAN traffic keeps working.
- **Backend:** `metacubex/mihomo v1.19.34` direct (and optional on-device core swaps to `oviron/mihomo` `compat`/`full` releases), with CMfA-style patterns: type-explicit providers API, async-callback path, push subscription for connections/log, INNER-bypass via Dart pre-process.
- **Dashboard checkIp probe:** JNI `WithSpecialProxy` bypasses user rules so the real exit-IP shows even on whitelist profiles with `MATCH,REJECT`.
- **Stability stack:** wake/Wi-Fi locks, idempotent module loader, defensive Go type-assertions, MATCH-rule guard, Global proxy watchdog.
- **Optional Captain Flint pirate icon** in Theme settings.

## Install

`./gradlew` is not used directly; APKs are produced by the GitHub Actions workflow in this repo.

```bash
adb install -r Flint-<version>-android-arm64-v8a.apk
```

Releases are published under [Releases](https://github.com/oviron/flint-android/releases/). Package ID is `io.github.oviron.flint` (local/dev builds use `io.github.oviron.flint.dev`).

## Build

```bash
git clone https://github.com/oviron/flint-android.git
cd flint-android
dart setup.dart android
```

Requires Flutter, Android SDK platform 37 and NDK 28. The build script downloads `libmihomo-android-<version>.aar` from GitHub Releases into `android/core/libs/`, checks it against the pinned SHA-256 and its GPG signature, and produces split APKs for `arm`, `arm64`, and `x86_64` in `dist/` (`--arch` builds one).

## Development

Pre-commit hook runs `dart format --set-exit-if-changed` and `flutter analyze --fatal-infos` on staged Dart files. Install once after cloning:

```bash
ln -s ../../scripts/pre-commit.sh .git/hooks/pre-commit
```

CI runs the same checks plus `flutter test`, DCM dead-code, `detekt` on Kotlin sources, locale parity, `shellcheck` and a `gitleaks` secret scan on every push and PR to `main`. Pushes to `main` also build the APKs; `v*` tags add an emulator smoke test and publish signed APKs to Releases.

## License

GNU General Public License v3.0 (GPL-3.0). See [LICENSE](LICENSE).

Flint for Android is a modified derivative work originally based on [chen08209/FlClash](https://github.com/chen08209/FlClash) (GPL-3.0), independently developed and modified since May 2026.

## Acknowledgements

- [chen08209/FlClash](https://github.com/chen08209/FlClash) — original application codebase (GPL-3.0).
- [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) — proxy core (GPL-3.0).
- [kr328/ClashMetaForAndroid](https://github.com/MetaCubeX/ClashMetaForAndroid) — reference patterns for the JNI bridge.
