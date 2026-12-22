<div align="center">

<img src="assets/images/icon.png" alt="Flint for Android" width="128" height="128">

# Flint for Android

**Open-source Android proxy client powered by mihomo via native JNI — no ads, nothing sent without your consent.** Crash reports and usage statistics are opt-in and go to our own server; see [PRIVACY.md](PRIVACY.md).

**English** · [Русский](README.ru.md)

<p>
  <a href="https://github.com/oviron/flint-android/releases/latest"><img src="https://img.shields.io/github/v/release/oviron/flint-android?style=flat-square&color=FF6B00&logo=github" alt="Latest Release"></a>
  <a href="https://github.com/oviron/flint-android/actions/workflows/build.yaml"><img src="https://img.shields.io/github/actions/workflow/status/oviron/flint-android/build.yaml?branch=main&style=flat-square&logo=githubactions&logoColor=white&label=CI" alt="CI Status"></a>
  <a href="https://github.com/oviron/flint-android/releases/latest"><img src="https://img.shields.io/badge/Android-10%2B%20(API%2029%E2%80%9337)-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Android 10+"></a>
  <a href="https://github.com/oviron/libmihomo-android"><img src="https://img.shields.io/badge/core-mihomo%20JNI-162B3D?style=flat-square" alt="mihomo JNI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/oviron/flint-android?style=flat-square&color=2B6CB0" alt="GPL-3.0 License"></a>
</p>

<p>
  <a href="#screenshots">Screenshots</a> ·
  <a href="#features">Features</a> ·
  <a href="#install">Install</a> ·
  <a href="#building-from-source">Build</a> ·
  <a href="#license--acknowledgements">License</a> ·
  <a href="https://github.com/oviron/flint">Desktop App</a>
</p>

</div>

---

Flint runs [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) directly inside Android via **100% native JNI** — no local REST controller overhead. The native bridge lives in [oviron/libmihomo-android](https://github.com/oviron/libmihomo-android) and is downloaded at build time as a SHA-256, OpenPGP (`.aar.asc`), and hybrid Ed25519 + ML-DSA-65 (`.aar.sig`) verified `.aar`, keeping this repository free of C/C++/Go build chains.

Looking for macOS, Windows, or Linux? See the companion desktop client: **[oviron/flint](https://github.com/oviron/flint)**.

## Screenshots

<div align="center">
<table>
  <tr>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/android-dashboard-dark.png">
        <source media="(prefers-color-scheme: light)" srcset="docs/screenshots/android-dashboard-light.png">
        <img src="docs/screenshots/android-dashboard-dark.png" alt="Home" width="240">
      </picture>
      <br><sub><b>Home</b> — connection status, exit &amp; profile</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/android-proxies-dark.png" alt="Servers" width="240">
      <br><sub><b>Servers</b> — groups, protocols &amp; latency test</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/android-theme-dark.png" alt="Appearance" width="240">
      <br><sub><b>Appearance</b> — Material You &amp; Captain Flint icon</sub>
    </td>
  </tr>
</table>
</div>

## Features

- **Paste-and-go onboarding:** paste a share link (`VLESS` including `XHTTP`, `Hysteria2`, `TUIC`, `Trojan`, `Shadowsocks`, `VMess`), base64 subscription, URL, or scan a QR code via CameraX + zxing-cpp. Flint generates a leak-hardened full-tunnel profile and verifies connectivity with an HTTP-204 probe before showing *Connected*.
- **Unified interface & in-place editor:** Home, Servers, Editor, Settings, and Diagnostics on one design system. Edit Lists, Scenarios, per-app rules, nodes, groups, overrides, and raw YAML in place over a lossless round-trip, with core validation before saving.
- **Per-profile app routing & atomic VPN rebuilds:** *All*, *Selected*, or *Except* modes applied by Android itself, with atomic VPN-to-VPN tunnel rebuilds (no traffic leak window when rules or options change).
- **Network Rules & Live Updates:** a background observer that automatically toggles VPN or switches profiles based on your current network (*Named Wi-Fi*, *Any Wi-Fi*, *Any Cellular*), plus Android 16+ Live Updates in the status bar chip and on the lock screen.
- **On-device core swaps & bundled GeoSite:** runs the `oviron/mihomo` `compat` build of mihomo out of the box (Xray-style fingerprints such as `chrome155`) and supports swapping to the upstream or `full` build directly in Settings. Ships with a bundled GeoSite baseline + background auto-update so the first connection never stalls when GitHub is blocked.
- **Subscriptions & quotas:** Xray/V2Ray, sing-box, SIP008, and `proxies:`-only Clash YAML subscription ingest with per-group organization and traffic/expiry quota display, plus passthrough for full Clash configs.
- **Built-in diagnostics:** live history of resolved DNS queries, on-demand IP quality & exit check over HTTPS-only sources (works even on strict `MATCH,REJECT` profiles), a configurable tunnel MTU, and support for the Android 17 local-network permission.
- **Encrypted backups & transport hardening:** WebDAV backups are encrypted client-side with `AES-256-GCM` + `Argon2id` (with full backward compatibility for legacy plaintext `backup.zip` archives), release builds trust system CAs only, VLESS REALITY uses post-quantum key exchange where the fingerprint supports it, and WireGuard profiles without `pre-shared-key` emit a non-blocking warning recommending a 256-bit PSK.
- **In-app auto-updates:** stable builds check GitHub Releases daily and canary builds hourly, each only within its own channel (or manually in *General Settings*). Updates download directly over the physical network with automatic local-proxy fallback when the VPN is active, and are checked against the GitHub SHA-256 digest, matching ABI, monotonic version code, package and signing certificate before installing via Android `PackageInstaller`.
- **Material You & Captain Flint icon:** adaptive light/dark/AMOLED themes, dynamic colors, multi-language localization (`en`, `ru`, `ja`, `zh_CN`), and an optional **Captain Flint** pirate icon in *Theme* settings applied across the launcher (including Material You monochrome), splash screen, Quick Settings tile, widget, shortcut, Recents, and notifications where supported by the OS.

## Install

Flint needs Android 10 (API 29) or newer; Android 7–9 devices stay on the last release that supported them (see the [changelog](CHANGELOG.md)).

Download the APK matching your device ABI from [GitHub Releases](https://github.com/oviron/flint-android/releases/latest) (subsequent releases update in-app automatically):

| File | Devices |
| :--- | :--- |
| `Flint-<version>-android-arm64-v8a.apk` | Most modern Android phones & tablets *(recommended)* |
| `Flint-<version>-android-armeabi-v7a.apk` | Older 32-bit ARM devices |
| `Flint-<version>-android-x86_64.apk` | Android emulators & x86_64 tablets |

Or install via ADB:

```bash
adb install -r Flint-<version>-android-arm64-v8a.apk
```

### Release channels

| Channel | App | Package ID | Where it comes from | Updates |
| :--- | :--- | :--- | :--- | :--- |
| **Stable** | Flint | `io.github.oviron.flint` | [Latest release](https://github.com/oviron/flint-android/releases/latest) (`vX.Y.Z`) | in-app, to newer stable releases only |
| **Canary** | Flint Canary | `io.github.oviron.flint.canary` | prereleases `canary-<N>` on the [Releases](https://github.com/oviron/flint-android/releases) page | in-app, to newer canary builds only |
| **Dev** | Flint Dev | `io.github.oviron.flint.dev` | local builds from source | none |

The channels are separate apps: they install side by side, each with its own profiles and settings. Android runs one VPN at a time, so turning one on turns the other off.

Canary builds carry the newest work, often several times a day, and may break. Their APKs are named `Flint-<X.Y.Z>-canary.<N>-android-<abi>.apk`, and only the last 50 are kept. Stable Flint never offers a canary; to leave the canary channel, uninstall Flint Canary.

## Building from Source

<details>
<summary><b>Build & development setup</b></summary>

Requires **Flutter**, **Android SDK platform 37**, and **NDK 28**. `./gradlew` is not invoked directly — use `setup.dart`:

```bash
git clone https://github.com/oviron/flint-android.git
cd flint-android
dart setup.dart android          # all 3 ABIs; add --arch arm64 for a single ABI
```

The script downloads the pinned `libmihomo-android-<version>.aar` into `android/core/libs/`, verifies its SHA-256 checksum, OpenPGP signature (`android/app/src/main/assets/oviron-signing.pub.asc`) and hybrid Ed25519 + ML-DSA-65 signature (`android/app/src/main/assets/oviron-signing-hybrid.pub`), and builds split APKs into `dist/`. Without the release signing key these are **Flint Dev** (`io.github.oviron.flint.dev`) builds.

**Pre-commit hook** (runs `dart format` and `flutter analyze --fatal-infos` on staged Dart files):

```bash
ln -s ../../scripts/pre-commit.sh .git/hooks/pre-commit
```

CI (`build.yaml`) runs formatting, static analysis, unit & widget tests, DCM dead-code checks, Kotlin `detekt`, locale key parity, `shellcheck`, `gitleaks`, 16-KB native library page-size verification, and an Android emulator boot/launch smoke test on release tags. Canary builds come from `canary.yaml` on each push to the `canary` branch: analysis and tests, then package, version, signature, alignment and size checks of every APK before the prerelease is published.

</details>

## Flint Ecosystem

Flint is a small set of focused repositories. The apps and Android JNI bridge are standalone projects; the `mihomo` and `utls` forks are **temporary patchsets** maintained only while upstream catches up on specific features (current browser TLS fingerprints and Xray-core 26.12.22 interoperability), and their patches are dropped as upstream merges them.

```mermaid
flowchart LR
  FD["<b>oviron/flint</b><br/>macOS · Windows · Linux"] --> MH
  FA["<b>oviron/flint-android</b><br/>Android app"] --> LM["<b>oviron/libmihomo-android</b><br/>Android JNI .aar"]
  LM -. "stable: upstream" .-> UP["MetaCubeX/mihomo"]
  LM -. "compat/full builds" .-> MH["<b>oviron/mihomo</b><br/>temporary patchset"]
  MH --> UT["<b>oviron/utls</b><br/>temporary patchset"]
  MH -. "rebased onto" .-> UP
```

| Repository | Role | Lifecycle |
| :--- | :--- | :--- |
| **[oviron/flint](https://github.com/oviron/flint)** | Native desktop client (macOS AppKit, Windows WPF, Linux GTK 4) | Standalone app |
| **[oviron/flint-android](https://github.com/oviron/flint-android)** | Android client (Flutter + Kotlin Material 3) | Standalone app |
| **[oviron/libmihomo-android](https://github.com/oviron/libmihomo-android)** | Standalone Android JNI `.aar` library wrapping mihomo | Standalone library |
| **[oviron/mihomo](https://github.com/oviron/mihomo)** | Layered patchset on `MetaCubeX/mihomo` (`utls` / `compat` / `full`) | Temporary upstream bridge |
| **[oviron/utls](https://github.com/oviron/utls)** | Firefox 158, Chrome 155, P-256 key-share & zstd CVE fixes | Temporary upstream bridge |

## Contributing & Security

- See [CONTRIBUTING.md](CONTRIBUTING.md) for development setup, CI checks, and the **Developer Certificate of Origin (DCO)** (`git commit -s`) requirement.
- See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) for community standards.
- See [SECURITY.md](SECURITY.md) for reporting security vulnerabilities privately via GitHub Security Advisories.

## License & Acknowledgements

Released under the **GNU General Public License v3.0 (GPL-3.0)**. See [LICENSE](LICENSE). Bundled fonts, geo data and other third-party work are listed in [NOTICE.md](NOTICE.md).

Flint for Android is a modified derivative work originally based on [chen08209/FlClash](https://github.com/chen08209/FlClash) (GPL-3.0), independently developed and maintained since May 2026.

- [chen08209/FlClash](https://github.com/chen08209/FlClash) — original application codebase (GPL-3.0).
- [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) — proxy core (GPL-3.0).
- [oviron/libmihomo-android](https://github.com/oviron/libmihomo-android) — native JNI bridge `.aar` (GPL-3.0).
- [kr328/ClashMetaForAndroid](https://github.com/kr328/ClashMetaForAndroid) — reference patterns for the Android JNI bridge.
