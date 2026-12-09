# Changelog

Stable releases of Flint (`io.github.oviron.flint`). Canary builds (`canary-<N>`) are not listed here: each carries its source commit in its own release notes.

## [Unreleased]

- **Android 10 or newer required:** the minimum is now Android 10 (API 29). Android 7–9 devices cannot install this release; they stay on the previous one, which gets no further updates.
- **FlClash backups no longer restore:** Flint restores only backups written by Flint itself; a FlClash backup is refused with a message instead of being converted. Backups from any Flint release, encrypted or plain ZIP, restore as before.
- **New interface (Iskra):** every screen is redrawn on one design system (graphite surfaces, coral accent, Unbounded, Inter and JetBrains Mono) and regrouped into Home, Servers, Editor, Settings and Diagnostics. The old screens, widgets and their dead code are removed.
- **First run:** a link on the clipboard is offered on its own; the app connects, checks the connection through the tunnel and says which step failed (link, subscription download, server, internet). Battery optimisation is asked only after a check through the tunnel succeeds.
- **Editor:** rules, scenarios, lists, nodes, groups, overrides and raw YAML are edited in place of the profile, with minimal YAML patches that keep the order and flags of untouched lines, an undo that restores the file byte for byte, and checks for missing references and group cycles before anything is saved.
- **Network rules:** a manual choice holds until the network changes, and automation can be resumed from Home and Settings.
- **Subscriptions under the VPN:** with the VPN on, Flint's own requests (subscriptions, providers, geodata, the connection check) go through the tunnel instead of the local port. Home and the first-run check mark «through the VPN» only when the core saw the app's own request come through the tunnel; a tunnel that passes nothing is said, set up again once and rechecked. A profile whose default route is REJECT (only what its rules allow goes through) is no longer read as «no internet»: Home tests the selected server instead and says the rules block the check.
- **Port-only mode:** a port another program holds (TCP or UDP, either IP stack) is refused before Flint says the port works, from the app and from the Quick Settings tile.
- **Recovery:** if the core process dies while the VPN is on, the tunnel comes back on its own (up to three times in ten minutes); after that the power button or Restart brings back the core and the VPN.
- **Files provider:** the «Flint» folder in the system file picker opens only files inside the app's own files folder; a path that leads out of it (`..`, a symbolic link, another absolute path) is refused.
- **Privacy:** error messages and logs no longer carry profile contents, passwords or subscription URLs (links are cut to the host), and unquoted YAML tags that would silently empty a value are refused.
- **Formatting:** sizes and speeds follow the app language, including the notification.
- **XHTTP links:** a VLESS XHTTP link keeps the settings in its `extra` (padding, uplink, post sizes, `noGRPCHeader`, `xmux`) and the same keys Throne reads as separate parameters (`x_padding_bytes`, `max_concurrency` and the rest), instead of importing without them. A zero keeps Xray's default, and a link without `xmux` gets Xray's connection reuse defaults. A link whose parameters contradict each other or its `extra`, whose `extra` does not read or holds keys the app does not carry over, or a Trojan or VMess link over XHTTP, is refused, and the app says which parameter and why — also for the lines of a subscription it skips.
- **Removed:** the `hosts` DNS mode.
- **Core download:** a downloaded core version passes its OpenPGP signature check again; the check failed with a missing BouncyCastle class (`bcutil`, left out of bcpg 1.80's dependencies).
- **QR scanner without Google code:** the camera and pictures are read by zxing-cpp through CameraX instead of the bundled ML Kit, which also carried Google's telemetry (datatransport). Of several codes in one frame or picture, the first one Flint can import is used. Without camera access the scanner says so and offers to allow it, or to open Android's settings when Android will no longer ask.
- **Files through Android's pickers:** opening and saving files (profiles, scripts, providers, backups, logs) uses the system document picker, and a QR picture comes from the photo picker where Android has one. A backup is copied straight from the picked file, without first going through the picker's cache. A file too large to open is refused with its limit before it is read: 32 MB, or a quarter of the app's memory on phones that give an app less (12 MB at 48 MB).
- **Sniffer:** enable HTTP, TLS and QUIC domain recognition by default for profiles without a sniffer block. Profiles with their own block keep it by default; a screen of its own (Site detection) changes it.
- **A refused profile no longer runs without rules:** the file a start from the tile or at boot loads and the record of the running profile change only after the core accepts a config; a refused one is taken back. A geo database the core cannot load (missing offline, damaged) now refuses the profile with a message that names it, instead of leaving the VPN up on the core's defaults. The app, the Quick Settings tile and the network rules take turns on this, and a candidate left by a crash is put back before the next start. A start with no config the core took first applies one. A tunnel the core could not start is reported off, with the reason in the app or the tile's toast; a second tap of the tile while one start is being set up does nothing, and a stop cancels it. Requires libmihomo v0.3.17.
- **Smaller app (−11.6 MB):** the APK carries only the country (`GEOIP.metadb`) and site (`GEOSITE.dat`) databases, copied on first start without loading them into memory. The provider-network database (`ASN.mmdb`, for `IP-ASN` rules) and `GEOIP.dat` (for `geodata-mode: true`) are downloaded by the core when a profile needs them; offline, a database can be imported from a file in Settings → Geo databases.
- **Geo updates:** the core alone updates the databases, and only those the running profile uses: the update button, and the schedule with the app open or closed. Databases are found under any of the names the core reads them by, also when transferred between builds; an imported one is in use as soon as the import ends (a database the core had loaded is replaced by restarting its process). The per-database update buttons are replaced by import from a file. A profile's own `geox-url` addresses now win over the app's, field by field.
- **Battery:** the tunnel no longer holds a Wi-Fi lock (it did nothing for a background process), lets the CPU sleep 20 s after the screen goes off instead of two minutes, and refreshes the notification every 4 s instead of 2 s. The connection recheck on Home and the busy-port report check again only while the app is open, and the recovery job ends at once while the tunnel is up.
- **TUN stack:** `mips`, the core's own light stack and mihomo's default, can be picked in Settings; `mixed` stays the default for now..
- **Recovery:** a tunnel restore that Android does not let start in the background now leaves a notification; tapping it connects again.
- **Removed:** the `keep-alive-interval` setting the app wrote into every config: on Android the core turns TCP keep-alive off and never read it.
- **Backups:** a backup with a damaged file inside is refused before anything is restored, instead of restoring part of it over the current profiles.
- **Lists on demand (opt-in):** with the switch on the Rules for all profiles page, each plain GEOSITE and GEOIP rule added in Flint (rules for all profiles, a profile's added and override rules) gets a small list from the MetaCubeX catalogue in front of it, downloaded only through the profile's exit group and cached beside the other providers for offline use; GEOIP lists match without resolving names. The database rule stays behind the list, so a list that is empty never weakens it. The profile's own rules and conditions inside AND/OR/NOT/SUB-RULE are left as they are. After connecting, lists that did not load are asked for once more, and those still missing are named in a message.
- **Updates for a newer Android:** a release that needs a newer Android than the device runs is no longer handed to the installer after downloading. Flint says which Android it needs and that it keeps working on the installed version, and it stops offering that release until a newer one appears (stable and canary).
- **Toolchain:** built with Flutter 3.50 (Dart 3.14), Android Gradle Plugin 9.3 and Gradle 9.5; Dart and Android libraries updated to their current releases, among them riverpod 3.5, drift 2.35, dio 5.11, permission_handler 13 and re_editor 0.10.

## v0.2.8 - 2026-12-09

- **Subscription updates with the VPN on:** Flint's own requests (subscriptions, providers, the connection check) no longer go through the core's local port, which requires a password the app did not send, so they stopped failing with HTTP 407. With the VPN on they enter the tunnel like any other app and follow the profile's rules; with it off they go direct. With the system proxy on, where the port needs no password, they still go through the port as before.
- **Canary channel:** a separate app, Flint Canary (`io.github.oviron.flint.canary`), built by the `canary` workflow on each push to the `canary` branch or on demand and published as prereleases `canary-<N>` (version `X.Y.Z-canary.N`, last 50 kept). It installs beside stable Flint, updates itself hourly and only to newer canary builds; stable keeps reading `/releases/latest` and never sees a canary.
- **Coexisting builds:** a canary or dev build writes its own package as the tunnel's app-list sentinel and reads no Flint package back as a user app, so it no longer routes or excludes the stable app beside it. Data transfer between builds also covers Flint Canary.

## v0.2.7 - 2026-12-07

- **Release versioning:** bump `pubspec.yaml` version to `0.2.7+2026120701` so built APK filenames and `versionCode` match the release tag, and verify tag-to-`pubspec.yaml` parity in CI. The `v0.2.4` and `v0.2.6` releases shipped APKs built as `0.2.3`, so installed apps never updated to them; `v0.2.7` is the first release that carries their changes to existing installs.

## v0.2.6 - 2026-12-07

`v0.2.5` was tagged but never published; its changes shipped here.

- **Hybrid post-quantum `.aar.sig` verification:** upgrade BouncyCastle (`bcpg-jdk18on` / `bcprov-jdk18on`) to `1.80`, bundle `oviron-signing-hybrid.pub`, and verify both Ed25519 and ML-DSA-65 (`.aar.sig`) alongside OpenPGP (`.aar.asc`) in `AarInstaller` and `setup.dart` (keeping `.aar.asc`-only fallback for older AAR releases without `.aar.sig`).
- **Core update:** bump pinned `libmihomo-android` to `v0.3.16`.
- **WireGuard PQ defense:** emit a non-blocking warning when importing or applying WireGuard profiles that omit `pre-shared-key`, recommending a 256-bit PSK for post-quantum symmetric defense.
- **Build:** `setup.dart` fetches the SHA-256-pinned `bcprov-jdk18on-1.80.jar` itself instead of through `gradlew`.

## v0.2.4 - 2026-12-07

- **Client-side encrypted WebDAV backups:** encrypt WebDAV backups with `AES-256-GCM` and `Argon2id` key derivation (`FLINTBK1` versioned header) before upload, while preserving seamless restore of legacy plaintext `backup.zip` archives.
- **Post-quantum & cipher hardening:** enable `support-x25519mlkem768` for PQ-capable REALITY uTLS fingerprints (`firefox`, `chrome155`) across `share_link`, `xray`, `singbox`, and `task`, preserve VLESS ML-KEM `encryption`, and log non-blocking warnings when importing `aes-128-*`, legacy Shadowsocks stream ciphers, or VMess `auto`.
- **Transport & cache hardening:** replace MD5 provider cache filenames with SHA-256 (with automatic sweep of legacy 32-char MD5 cache files), remove cleartext `http://ip-api.com/json` from IP-info probes, and restrict release `network_security_config.xml` to system trust anchors (keeping user CAs in `debug`).
- **Signing key & OSS governance:** sync hardened `oviron-signing.pub.asc` (`4A94DA488A4C5033`), add `SECURITY.md`, `CONTRIBUTING.md` (DCO required), and `CODE_OF_CONDUCT.md`, and pin all GitHub Actions in CI to full 40-char commit SHAs.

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
