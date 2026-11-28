# Changelog

## v0.2.3 - 2026-11-29

- Preserve the active Captain Flint / default icon in Recents (`Activity.setTaskDescription`) across Flutter title and theme updates by caching the rendered icon bitmap in `MainActivity`, avoiding repeated `PackageManager` queries and redraws during system-bar animations.
- Clarify the Captain Flint icon description across all four locales (`en`, `ru`, `ja`, `zh_CN`) to note that some OS skins still display the default app icon in notification cards.

## v0.2.2 - 2026-11-28

- Apply the Captain Flint pirate icon toggle consistently across every dynamic surface: launcher adaptive and Material You monochrome themed icons, Android 12+ splash screen (including notification, deep-link, and Quick Settings launches), VPN and Network Rules status bar notifications, Quick Settings tile, home screen widget (including Android 15+ widget picker preview), dynamic toggle shortcut, Recents task icon, file provider root icon, and in-app Theme/About views.
- Scale the pirate adaptive icon layer so the pipe stays inside circular launcher and splash masks.
- Clarify in Theme settings that the Android system App Info screen always shows the default app icon.

## v0.2.1 - 2026-11-28

- Fix in-app update checks and APK downloads failing while the VPN is active under strict routing profiles (such as `MATCH,REJECT`) by routing direct GitHub requests over the physical (`NET_CAPABILITY_NOT_VPN`) network with automatic fallback to the local proxy.
- Map TLS and socket transport errors to the network error message instead of "Unknown network error".
- Move the Updates section (manual check and automatic-check toggle) from About into General Settings.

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
