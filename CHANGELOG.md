# Changelog

## v0.2.0 - 2026-11-28

- In-app auto-update from GitHub Releases for signed release builds (`io.github.oviron.flint`), with daily background checks, manual check and opt-out toggle in About, a dismissible Dashboard update banner, and a release-notes/progress dialog.
- Verifies GitHub SHA-256 asset digest, trusted HTTPS hosts across redirects, matching APK ABI, package name, version name, monotonic version code, and signing certificate before installing through Android `PackageInstaller`.
- Downloads directly first and automatically falls back to the active local proxy when the tunnel is running.

## v0.1.0 - 2026-11-28

First release of Flint for Android (`io.github.oviron.flint`).

- Independent Android client rebranded from the `oviron/FlClash` fork (based on `chen08209/FlClash`, GPL-3.0) with new Flint identity, adaptive/monochrome icons, and `flint://` deep link.
- Optional Captain Flint pirate launcher icon toggle in Theme settings.
- Updated About and legal notice screens for GNU GPL-3.0 compliance and attribution.
- Ships with `libmihomo-android v0.3.14` (`mihomo v1.19.34`), per-profile routing constructor, per-profile app routing, Network Rules, DNS query history, IP quality check, and Android 17 (`targetSdk 37`) support.
