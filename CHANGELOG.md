# Changelog

Stable releases of Flint (`io.github.oviron.flint`). Canary builds (`canary-<N>`) are not listed here: each carries its source commit in its own release notes.

## [Unreleased]

- **Backups without the WebDAV login:** a backup kept the WebDAV login and password even with «include WebDAV login» off; it leaves them out now, as the switch says.
- **Update errors in your language:** a failed app update says why (not from Flint's release page, too large, damaged, not saved on the device, not a build of this Flint, no permission to install apps, another install still running, or Android's developer verification needing a network or refusing it) in the app's language, instead of an English technical message.
- **Custom colour with a screen reader:** the colour wheel's hue, saturation and brightness can be read and adjusted with TalkBack, and with a keyboard (arrows for the shade, Page Up and Page Down for the hue).
- **Notification settings:** the connection's notification channel is called «Connection» in your language in Android's settings, not SERVICE_CHANNEL.
- **Scripts that return nothing:** an override script whose `main` returns no config is now an error, shown where the script's own errors are; before, the profile ran without the script's changes and nothing said so.
- **Country flags in Diagnostics:** a connection's flag that could not be looked up, because the core was not up yet or its database had not downloaded, is looked up again the next time it is shown instead of staying blank until the app restarts.
- **Exit means exit:** declining the disclaimer no longer counts as agreeing, and neither it nor the question about unreadable settings connects the core afterwards; subscriptions are updated only once the first-run questions are answered.
- **Port login:** the old `fl-clash` login of the local port is kept only where v0.2.8 or older made its password, since other programs may have it saved there; a fresh install has the `flint` login alone.
- **Starts and stops asked during launch:** a start the system asked for while the app was still starting (a reconnect, a network change) is no longer dropped, and a stop asked for then is no longer undone by the launch's own auto-start; both wait for the launch and run after it.
- **Pasted links tunnel every app:** a profile added from a pasted link or a list of them, or from a subscription that serves links rather than a Clash config, sent only Flint itself through the VPN, so every other app went around it while Home said the connection was through the VPN. Such a profile now sends every app through the tunnel, and profiles added that way before are repaired once, when Flint is updated or an older backup is restored, and a subscription's next update no longer keeps Flint alone, unless they were edited.
- **Renames keep the rest of an edit:** renaming a node, group or list in an edit that also changed rules, scenarios or app routes no longer drops those changes without a word.
- **List renames keep the file's layout:** renaming a list changes only its key and the rules that name it; its comments stay, and the other lists are left as written instead of being rewritten on one line.
- **Via-VPN Override rules need a group:** a profile with Override rules sent via VPN and no proxy group to send them to is refused with a message saying so, at start, on a subscription update and when a network rule switches to it, instead of starting without those rules and letting their traffic go direct.
- **Diagnostics rules checked first:** an Override rule added from a connection in Diagnostics is checked by the core before it is stored, as the editor's are; when the running profile does not start with it, the rule is taken back and Diagnostics says «the profile did not start with this change; the previous one keeps running».
- **VPN taken over:** when another VPN app starts or you tap Disconnect in Android's VPN dialog, Flint's tunnel now stops at once; before, it kept running until the app caught up.
- **Downloaded cores run only as installed:** a core from Settings → Core version is loaded only from the folder Flint extracted it to and only while its files match what was checked at install; anything else falls back to the built-in core and says why. A core downloaded with an earlier version has no such record: it is removed from the list and offered for download again.
- **Other apps can no longer turn the VPN on or off:** the hidden screen behind the tile, the widget, the notification and the launcher shortcut was open to any installed app, which could start or stop the tunnel without a word. Only Flint itself can open it now; the tile, the widget, the notification and the shortcut work as before.
- **Apps outside the tunnel stay outside:** a tunnel could start with every app in it, so apps the profile routes around the VPN (`tun.include-package` or `exclude-package`) hit its catch-all rule instead: when the core did not answer while the list was read, and when a network rule started another profile with the app closed, which used the last profile's list. The list is now read from the profile file if the core does not answer, a list that cannot be read keeps the last one, a network rule starts a profile with that profile's list, and a rule that switches to a profile with other apps while the VPN runs builds the tunnel again with them. A start waits for the list instead of using the one it was last given.
- **App lists from older versions:** a profile's app list that older versions kept apart from the profile moves into the profile file once (`tun.include-package` or `exclude-package`), on update or when an older backup is restored, so the Apps screen shows the apps the tunnel uses.
- **Live update:** on Android 16 and newer, the connection can show as a live update: a timer in the status bar chip, on the lock screen and in Samsung's Now Bar. Turn it on in Settings → Advanced → Behaviour.
- **Crash reports and statistics (opt-in):** Flint asks once whether it may send crash reports, usage statistics, both or nothing. Nothing is sent before you answer. Both go only to the developers' own servers, and the switches are in Settings → Reports and statistics. Reports cover errors in the app, freezes, native crashes and crashes of the core. A crash that happens while reports are off stays on the phone, and Home offers to send it. Error texts and logs are cleaned of addresses, links and keys first; no identifier of you or your phone is sent. Report a problem sends your own description, with the log if you choose. Details in PRIVACY.md.
- **Report consent after Clear data:** clearing the app's data takes back the answer about reports too, so nothing is sent until you are asked again; a change of the answer that could not be saved is shown as it stands.
- **Readable stack traces:** release builds no longer obfuscate Dart or Kotlin names.
- **Built-in core:** the app now ships the compat build of mihomo (libmihomo v0.3.20-compat.1), which accepts Xray-style client fingerprints such as `chrome155`, so profiles made for desktop clients connect as written. The main-line and full builds stay available in Settings → Core version.
- **Latency tests:** each node's latency shows as soon as it is measured; a dead node no longer holds back the rest of its group until it times out.
- **Android 10 or newer required:** Android 7–9 devices stay on v0.2.8, which gets no further updates.
- **New interface:** every screen is redrawn on one design system and regrouped into Home, Servers, Editor, Settings and Diagnostics.
- **First run:** a link on the clipboard is offered on its own; the app connects, checks the connection through the tunnel and says which step failed. Battery optimisation is asked only after that check succeeds.
- **Editor:** rules, scenarios, lists, nodes, groups, overrides and raw YAML are edited in place, untouched lines stay as they were, undo restores the file exactly, and missing references and group cycles are caught before saving.
- **Network rules:** a manual choice holds until the network changes, and automation can be resumed from Home and Settings.
- **Connection check:** «through the VPN» is shown only when the app's own request went through the tunnel, a tunnel that passes nothing is set up again once, and a profile whose default route is REJECT is checked on the selected server instead of being reported as «no internet». Diagnostics runs the same check as Home, and both show the route the profile's rules gave the app's own request: a check site the rules send out directly is called just that, not «via VPN» or «around the VPN». An answer is called «around the VPN» only when the app's own request did not enter the tunnel, a node sharing its name with another is not guessed at, and in port-only mode Diagnostics says «through the proxy» and reads only its own check. Geodata downloads also go through the tunnel.
- **Profile switches never run without rules:** the tile, a boot start and network rules switch to a profile only once the core accepts its config; a geo database that cannot load refuses the profile by name; a tunnel that cannot start is shown off with the reason; a second tile tap during a start does nothing, and a stop cancels it. A config the core refuses is rolled back. Downloadable cores need libmihomo v0.3.17 or newer.
- **No reply is no success:** a profile check or a settings change the core does not answer is no longer taken as accepted; it is kept or put back as a refused one.
- **First run, VPN turned off mid-check:** a VPN turned off while its connection is being checked no longer counts as a working one; setup says the VPN went off, and Retry connects again. Home and Diagnostics drop a check whose VPN went on or off while it ran.
- **Recovery:** a tunnel restore that Android blocks in the background leaves a notification that reconnects on tap.
- **Port-only mode:** a port another program holds is refused before Flint says the port works, from the app and the Quick Settings tile.
- **Smaller app (−11.6 MB):** the APK carries only the country and site databases; `ASN.mmdb` and `GEOIP.dat` are downloaded when a profile needs them, or imported from a file in Settings → Geo databases.
- **Geo updates:** only the databases the running profile uses are updated, by the one button or on schedule, and a profile's own `geox-url` wins over the app's.
- **Lists on demand (opt-in):** GEOSITE and GEOIP rules added in Flint get a small MetaCubeX list in front of them, downloaded through the profile's exit group and cached for offline use; lists that do not load are named.
- **XHTTP links:** VLESS XHTTP links keep the settings in `extra` and in Throne's separate parameters; contradictory or unsupported ones, and Trojan or VMess over XHTTP, are refused with the parameter named.
- **XHTTP in Xray JSON:** `xhttpSettings` is read as a link's `extra` (padding, post sizes, `xmux`, `headers`, `{from, to}` ranges); zeros keep Xray's defaults, keys of the server side are ignored, and a node with unsupported or contradictory values is left out with the reason, also from a QR picture.
- **Sniffer:** HTTP, TLS and QUIC domain recognition is on by default for profiles without a sniffer block; the Site detection screen changes it.
- **TUN stack:** `mips`, mihomo's own light stack, can be picked in Settings; `mixed` stays the default.
- **QR scanner without Google code:** codes are read by zxing-cpp through CameraX instead of ML Kit and its telemetry; without camera access the scanner offers to allow it.
- **Files through Android's pickers:** files are opened and saved through the system document picker, QR pictures come from the photo picker where Android has one, and a file too large for memory is refused with its limit.
- **Backups:** only Flint backups restore (a FlClash backup is refused with a message), and a backup with a damaged file is refused before anything is restored.
- **Editor search on big files:** a file over 5,000 lines is searched on Enter, away from the UI, and at most 10,000 matches are counted, so a 40,000-line profile no longer freezes the editor.
- **Excluded apps stay out:** when a profile's excluded apps cover every app it lists for the tunnel, only Flint goes through it, as the editor shows; before, all the listed apps went through.
- **Subscriptions that did not download:** adding a subscription whose link could not be fetched now says so instead of adding it quietly.
- **Local port with the system proxy:** the port no longer goes without a login once the LAN can reach it; only a port on loopback alone is left open to the system proxy's apps.
- **Files provider:** the «Flint» folder in the system file picker shows only your profiles and scripts, read-only; the app's config, cores, database and telemetry files are no longer listed, and nothing there can be changed or deleted from outside the app.
- **Privacy:** errors and logs no longer carry profile contents, passwords or subscription URLs, and unquoted YAML tags that would silently empty a value are refused.
- **Formatting:** sizes and speeds follow the app language, including the notification.
- **Battery:** no Wi-Fi lock, the tunnel's wake lock is released 20 s after the screen goes off instead of 2 minutes, the notification refreshes every 4 s, Home's rechecks run only in the foreground, and the recovery job ends at once while the VPN runs.
- **Updates for a newer Android:** a downloaded release that needs a newer Android is not handed to the installer; Flint names the Android it needs and stops offering it until a newer release appears.
- **Core download:** a downloaded core passes its OpenPGP signature check again.
- **Removed:** the `hosts` DNS mode and the `keep-alive-interval` setting, which the core on Android never read.
- **Toolchain:** built with Flutter 3.50, Android Gradle Plugin 9.3 and Gradle 9.5, with Dart and Android libraries updated.

### Security

- **Profiles no longer go to Android backup:** Android could copy Flint's data, including profiles with server passwords and keys, to a Google cloud backup or to a new phone during setup. Flint now opts out of both; use Flint's own encrypted backup to move your data.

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
