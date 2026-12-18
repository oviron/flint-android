# Changelog

Stable releases of Flint (`io.github.oviron.flint`). Canary builds (`canary-<N>`) are not listed here: each carries its source commit in its own release notes.

## v1.0.2 - 2026-12-18

### Fixed

- **Clash `proxies:`-only import:** classify node-only Clash YAML (`proxies:` without `proxy-groups`, `rules`, `proxy-providers`, or custom routing keys) across URLs, subscriptions, paste/QR, and file imports so servers get Quick Start routing and per-app rules are preserved on updates.
- **Empty `proxies: []` & routing-less configs:** surface a clear "no servers" error when importing an empty `proxies: []` payload, and show a non-blocking warning if a passthrough Clash config has neither `proxy-groups` nor `rules`.

## v1.0.1 - 2026-12-17

### Fixed

- **Search fields:** vertically center the placeholder and typed text inside the search bar across all screens.
- **App routing list:** keep the route pill aligned beside multi-word and hyphenated app names instead of wrapping it onto a second line on narrow screens.

## v1.0.0 - 2026-12-14

Android 10 or newer is now required: Android 7–9 devices stay on v0.2.8, which gets no further updates.

### New

- **New interface:** every screen is redrawn on one design system and regrouped into Home, Servers, Editor, Settings and Diagnostics.
- **First run:** a link on the clipboard is offered on its own; Flint connects, checks the connection through the tunnel and says which step failed. Battery optimisation is asked about only after that check succeeds.
- **Editor:** rules, scenarios, lists, nodes, groups, overrides and raw YAML are edited in place. Untouched lines stay as they were, undo restores the file exactly, and missing references and group cycles are caught before saving. Every change is checked by the core before it is stored, including rules added from a connection in Diagnostics; one the running profile does not start with is taken back, and Flint says so.
- **Live update:** on Android 16 and newer, the connection can show as a live update: a timer in the status bar chip, on the lock screen and in Samsung's Now Bar. Turn it on in Settings → Advanced → Behaviour.
- **Crash reports and statistics (opt-in):** Flint asks once whether it may send crash reports, usage statistics, both or nothing, and sends nothing before you answer. Both go only to the developers' own servers; the switches are in Settings → Reports and statistics. Error texts and logs are cleaned of addresses, links and keys first, and no identifier of you or your phone is sent. A crash that happens while reports are off stays on the phone, and Home offers to send it. Report a problem sends your own description, with the log if you choose. Clearing the app's data takes back the answer. Details in PRIVACY.md.
- **Lists on demand (opt-in):** GEOSITE and GEOIP rules added in Flint get a small list in front of them, downloaded through the profile's exit group and cached for offline use; lists that do not load are named.
- **XHTTP:** VLESS XHTTP links and Xray JSON `xhttpSettings` are read with all their settings; contradictory or unsupported ones, and Trojan or VMess over XHTTP, are refused with the setting named.
- **TUN stack:** `mips`, the core's own light stack, can be picked in Settings; `mixed` stays the default.
- **Site detection:** HTTP, TLS and QUIC domain recognition is on by default for profiles without a sniffer block; Settings → Advanced → Site detection changes it.

### Changed

- **Built-in core:** Flint now ships `libmihomo-android v0.3.22-compat.1` (`oviron/mihomo v1.19.35-compat.2`), which accepts Xray-style client fingerprints such as `chrome155`, so profiles made for desktop clients connect as written. The main-line and full builds stay available in Settings → Core version.
- **Smaller app (−11.6 MB):** the APK carries only the country and site databases; the others are downloaded when a profile needs them, or imported from a file in Settings → Geo databases. Only the databases the running profile uses are updated, and a profile's own `geox-url` wins over the app's.
- **Network rules:** a manual choice holds until the network changes, and automation can be resumed from Home and Settings. A rule that switches to a profile builds the tunnel with that profile's apps, also with the app closed.
- **Connection check:** "through the VPN" is shown only when Flint's own request went through the tunnel, and Home and Diagnostics show the route the profile's rules gave it. A tunnel that passes nothing is set up again once, a profile whose default route is REJECT is checked on the selected server, a check whose VPN went on or off meanwhile is dropped, and in port-only mode Diagnostics says "through the proxy".
- **Latency tests:** each node's latency shows as soon as it is measured; a dead node no longer holds back the rest of its group.
- **QR scanner without Google code:** codes are read by zxing-cpp through CameraX instead of ML Kit and its telemetry; without camera access the scanner offers to allow it.
- **Files through Android's pickers:** files are opened and saved through the system document picker, QR pictures come from the photo picker where Android has one, and a file too large for memory is refused with its limit.
- **Battery:** no Wi-Fi lock; the tunnel's wake lock is released 20 s after the screen goes off instead of 2 minutes; the notification refreshes every 4 s; Home's rechecks run only in the foreground; the recovery job ends at once while the VPN runs.
- **Language:** sizes and speeds follow the app language, including the notification; a failed app update says why in the app's language (not from Flint's release page, too large, damaged, not a build of this Flint, no permission to install apps, another install still running, or Android's developer verification needing a network or refusing it); the notification channel is called "Connection" in Android's settings.
- **Accessibility:** the custom colour wheel can be read and adjusted with TalkBack and with a keyboard.
- **Port login:** the old `fl-clash` login of the local port is kept only where v0.2.8 or older made its password; a fresh install has the `flint` login alone.
- **Readable stack traces:** release builds no longer obfuscate Dart or Kotlin names.
- **Toolchain:** built with Flutter 3.50, Android Gradle Plugin 9.3 and Gradle 9.9, with Dart and Android libraries updated.

### Fixed

- **Zero-leak tunnel rebuilds:** rebuilding the VPN for app-list or tunnel option changes now hands over to the new interface atomically instead of tearing down the tunnel first, and guards against unroutable IPv6 setups.
- **Subscription names:** a subscription is named by the provider's `Profile-Title` (plain UTF-8 or `base64:`), and otherwise by the file name it is served under without the `.yaml`, `.yml`, `.txt`, `.json` or `.conf` extension. Subscriptions that took the bare file name, such as "Home.yaml", get the clean name on their next update; a name you gave yourself stays.
- **Duplicate profile names:** adding a profile whose name matches an existing one that ends in a bracketed number of three or more digits, such as "Berlin (2026)", no longer crashes the app.

- **Pasted links tunnel every app:** a profile added from a pasted link or a list of them, or from a subscription that serves links rather than a Clash config, sent only Flint itself through the VPN, so every other app went around it while Home said the connection was through the VPN. Such profiles now send every app through the tunnel; ones added that way before are repaired once on update or when an older backup is restored, unless they were edited.
- **The tunnel follows the profile's apps:** changing which apps use the VPN now rebuilds the tunnel at once. A tunnel no longer starts with every app in it when the app list could not be read in time, with a network rule's profile, or when a profile's excluded apps cover every app it lists. An app list that older versions kept apart from the profile moves into the profile file once.
- **Profile switches never run without rules:** the tile, a boot start and network rules switch to a profile only once the core accepts its config. A config the core refuses or does not answer is rolled back and the reason is shown: a geo database that cannot load, Override rules sent via VPN with no group to send them to, a port another program holds. A tunnel that cannot start is shown off with the reason; a second tile tap during a start does nothing, and a stop cancels it.
- **Port after a refused profile:** after the core refused a profile, or a start or profile change was cancelled or answered too late, Flint no longer takes its own core's port for one another program holds.
- **A late apply no longer wins:** a config the core finishes applying late, such as a network rule's profile switch or a settings change, can no longer replace a newer one.
- **Starts and stops during launch:** a start the system asked for while Flint was still starting is no longer dropped, and a stop asked for then is no longer undone by the launch's own auto-start. Declining the disclaimer no longer counts as agreeing.
- **VPN taken over:** when another VPN app starts or you tap Disconnect in Android's VPN dialog, Flint's tunnel stops at once, and network rules leave it off until the network changes.
- **Log settings after a slow launch:** the in-app log and the logcat and file log settings are applied each time the core connects, so a core that connected late, or again, no longer runs without them until they are toggled.
- **Network rules on the move:** a rule's start no longer brings the VPN up after the phone has moved on, while the start waited (for its profile, for the app to open, for the notification permission), to a network whose rule keeps it off or wants a profile Flint could not build. A rule that turns the VPN off now also cancels a start still on its way, and once a start or stop still on its way has ended, the VPN is brought to what the current network's rule wants, with its profile, unless you picked another profile meanwhile. A start at boot or a recovery on another profile than the rule picks is switched to the rule's profile, and stopped where the rule keeps the VPN off. Connecting by hand where a rule picks a profile and leaves the VPN to you uses that profile unless you picked one yourself; once you turn the VPN on or off against a rule, or pick a profile, your tunnel stays as you set it until the network changes, and a profile change no longer leaves the VPN off when it lands during a rebuild of the tunnel.
- **VPN permission taken back:** a start without the VPN permission now fails at once and says so, instead of retrying and reporting that the system rejected the tunnel.
- **Edits keep what they did not touch:** renaming a node, group or list in an edit that also changed rules, scenarios or app routes no longer drops those changes; renaming a list keeps the file's comments and layout.
- **Scripts that return nothing:** an override script whose `main` returns no config is now an error, shown with the script's own errors.
- **Backups:** a backup kept the WebDAV login even with "Include WebDAV details" off; it leaves it out now, and restoring such a backup keeps the login in use. Only Flint backups restore, and a backup with a damaged file is refused before anything is restored.
- **Recovery:** a tunnel restore that Android blocks in the background leaves a notification that reconnects on tap; a call to a core that restarted meanwhile is answered at once instead of after three minutes.
- **Subscriptions that did not download:** adding a subscription whose link could not be fetched now says so.
- **Base64 Xray subscriptions split by remark:** a subscription that serves its Xray JSON list base64-encoded no longer comes out empty when its servers are grouped by remark.
- **Country flags in Diagnostics:** a flag that could not be looked up is looked up again the next time it is shown.
- **Editor search on big files:** a file over 5,000 lines is searched on Enter, away from the UI, so a 40,000-line profile no longer freezes the editor.
- **Why an update did not install:** an update the phone blocked (a device policy or Android's app checks), one without room to install, one this phone cannot run, or one that clashes with another installed app now says so instead of only that it failed.
- **Updates for a newer Android:** a release that needs a newer Android is not handed to the installer; Flint names the Android it needs.

### Security and privacy

- **Profiles no longer go to Android backup:** Android could copy Flint's data, including profiles with server passwords and keys, to a Google cloud backup or to a new phone during setup. Flint now opts out of both; use Flint's own encrypted backup to move your data.
- **Other apps can no longer turn the VPN on or off:** the hidden screen behind the tile, the widget, the notification and the launcher shortcut was open to any installed app. Only Flint itself can open it now.
- **Downloaded cores run only as installed:** a core from Settings → Core version is loaded only from the folder Flint extracted it to and only while its files match what was checked at install, signature included; anything else falls back to the built-in core and says why. A core downloaded with an earlier version is offered for download again.
- **Files provider:** the "Flint" folder in the system file picker shows only your profiles and scripts, read-only.
- **Local port with the system proxy:** the port no longer goes without a login once the local network can reach it.
- **Logs:** errors and logs no longer carry profile contents, passwords or subscription URLs, and unquoted YAML tags that would silently empty a value are refused.

### Removed

- The `hosts` DNS mode and the `keep-alive-interval` setting, which the core on Android never read.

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
