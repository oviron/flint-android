# Third-party notices

Flint for Android is released under the GNU General Public License v3.0
(see [LICENSE](LICENSE)). It includes or builds on the following work.

## Origin

Flint for Android is originally based on
[chen08209/FlClash](https://github.com/chen08209/FlClash) (GPL-3.0) and has
been developed independently since May 2026. The routing rule presets in
`lib/services/routing_rule_presets.dart` are adapted from it.

## Native core

- [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) (GPL-3.0), the proxy
  core, used through the `oviron/mihomo` fork.
- [oviron/libmihomo-android](https://github.com/oviron/libmihomo-android)
  (GPL-3.0): the JNI bridge `.aar` that the build downloads and verifies
  (SHA-256 and OpenPGP signature). Its own notices cover the Go modules it
  bundles.
- [concord-net/concord](https://github.com/concord-net/concord) (GPL-3.0), the
  Rust proxy core, used through the `oviron/concord` fork and its signed
  `libconcord-android` `.aar`.
- [kr328/ClashMetaForAndroid](https://github.com/kr328/ClashMetaForAndroid)
  (GPL-3.0): reference patterns for the Android bridge.

## Fonts (`assets/fonts/`)

| Font | Licence | Notice |
|---|---|---|
| Inter | SIL OFL 1.1 | `Inter-OFL.txt` |
| Unbounded | SIL OFL 1.1 | `Unbounded-OFL.txt` |
| JetBrains Mono, Copyright 2020 The JetBrains Mono Project Authors | SIL OFL 1.1 | `JetBrainsMono-OFL.txt` |
| Twemoji Mozilla (Twemoji artwork, Copyright 2020 Twitter, Inc and other contributors; font build by Mozilla) | CC BY 4.0 | `Twemoji-LICENSE.txt` |

## Geo databases (`assets/geo/`)

`GEOIP.metadb` and `GEOSITE.dat` are the data files the mihomo core reads.
They come from the releases of
[MetaCubeX/meta-rules-dat](https://github.com/MetaCubeX/meta-rules-dat), which
is also where the app downloads their updates from. They are bundled so the
first connection works before any download. `categories.txt` is an index Flint
makes from `GEOSITE.dat`. The data in them keeps the licences of its sources;
see that project for details.

## Dart and Android dependencies

Packages from pub.dev and Maven keep their own licences.
