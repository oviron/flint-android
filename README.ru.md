<div align="center">

<img src="assets/images/icon.png" alt="Flint для Android" width="128" height="128">

# Flint для Android

**Открытый Android-клиент на ядре mihomo через прямой JNI — без рекламы, без отправки данных без вашего согласия.** Отчёты о сбоях и статистика включаются только по согласию и уходят на наш собственный сервер; подробно — в [PRIVACY.md](PRIVACY.md).

[English](README.md) · **Русский**

<p>
  <a href="https://github.com/oviron/flint-android/releases/latest"><img src="https://img.shields.io/github/v/release/oviron/flint-android?style=flat-square&color=FF6B00&logo=github" alt="Последний релиз"></a>
  <a href="https://github.com/oviron/flint-android/actions/workflows/build.yaml"><img src="https://img.shields.io/github/actions/workflow/status/oviron/flint-android/build.yaml?branch=main&style=flat-square&logo=githubactions&logoColor=white&label=CI" alt="Статус CI"></a>
  <a href="https://github.com/oviron/flint-android/releases/latest"><img src="https://img.shields.io/badge/Android-10%2B%20(API%2029%E2%80%9337)-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Android 10+"></a>
  <a href="https://github.com/oviron/libmihomo-android"><img src="https://img.shields.io/badge/core-mihomo%20JNI-162B3D?style=flat-square" alt="mihomo JNI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/oviron/flint-android?style=flat-square&color=2B6CB0" alt="Лицензия GPL-3.0"></a>
</p>

<p>
  <a href="#скриншоты">Скриншоты</a> ·
  <a href="#возможности">Возможности</a> ·
  <a href="#установка">Установка</a> ·
  <a href="#сборка-из-исходников">Сборка</a> ·
  <a href="#лицензия-и-благодарности">Лицензия</a> ·
  <a href="https://github.com/oviron/flint/blob/main/README.ru.md">Десктоп-версия</a>
</p>

</div>

---

Flint запускает [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) внутри Android **напрямую через JNI** — без локального REST-контроллера. Нативный мост живёт в отдельном репозитории [oviron/libmihomo-android](https://github.com/oviron/libmihomo-android) и подтягивается при сборке как `.aar` с проверкой SHA-256, подписи OpenPGP (`.aar.asc`) и гибридной подписи Ed25519 + ML-DSA-65 (`.aar.sig`), оставляя этот репозиторий свободным от C/C++/Go-тулчейнов.

Нужен клиент для macOS, Windows или Linux? См. десктопную версию: **[oviron/flint](https://github.com/oviron/flint/blob/main/README.ru.md)**.

## Скриншоты

<div align="center">
<table>
  <tr>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/android-dashboard-dark.png">
        <source media="(prefers-color-scheme: light)" srcset="docs/screenshots/android-dashboard-light.png">
        <img src="docs/screenshots/android-dashboard-dark.png" alt="Главный экран" width="240">
      </picture>
      <br><sub><b>Главный экран</b> — статус подключения, выход и профиль</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/android-proxies-dark.png" alt="Серверы" width="240">
      <br><sub><b>Серверы</b> — группы, протоколы и замер задержки</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/android-theme-dark.png" alt="Внешний вид и иконка Капитан Флинт" width="240">
      <br><sub><b>Внешний вид</b> — Material You и иконка «Капитан Флинт»</sub>
    </td>
  </tr>
</table>
</div>

## Возможности

- **Быстрый старт «вставил и работает»:** достаточно вставить ссылку (`VLESS` включая `XHTTP`, `Hysteria2`, `TUIC`, `Trojan`, `Shadowsocks`, `VMess`), base64-подписку, URL или отсканировать QR-код через CameraX + zxing-cpp. Приложение соберёт защищённый профиль и проверит реальную связность через HTTP-204, прежде чем показать статус «Подключено».
- **Единый интерфейс и редактор на месте:** Главная, Серверы, Редактор, Настройки и Диагностика в одной дизайн-системе. Списки, сценарии, правила приложений, узлы, группы, оверрайды и исходный YAML редактируются на месте с сохранением структуры файла и проверкой ядром перед сохранением.
- **Раздельное туннелирование и атомарная пересборка VPN:** режимы *Все*, *Только выбранные* и *Кроме выбранных* средствами самого Android (банковские и локальные приложения остаются вне туннеля), с атомарной пересборкой туннеля VPN→VPN без окна утечки при изменении правил или настроек.
- **Сетевые правила и Live Updates:** фоновый наблюдатель, который сам включает/выключает VPN или меняет профиль в зависимости от сети (*конкретный Wi-Fi*, *любой Wi-Fi*, *мобильная сеть*), а также живые уведомления (Live Updates) в строке состояния и на экране блокировки в Android 16+.
- **Смена ядра на телефоне и встроенная база GeoSite:** из коробки работает сборка `compat` из `oviron/mihomo` (ядро mihomo с отпечатками в стиле Xray, например `chrome155`), а в «Версии ядра» можно переключиться на апстрим или сборку `full`. В APK вшита базовая база GeoSite с фоновым автообновлением — первое подключение не зависнет в сети с заблокированным GitHub.
- **Подписки и квоты:** импорт Xray/V2Ray, sing-box, SIP008 и Clash YAML только с `proxies:` с группировкой и отображением остатка трафика и срока действия, а также передача полных Clash-конфигов напрямую ядру.
- **Диагностика:** история DNS-запросов ядра, проверка выходного IP (работает даже на белых списках с `MATCH,REJECT`), настраиваемый MTU туннеля и поддержка разрешения на доступ к локальной сети в Android 17.
- **Шифрованные бэкапы и защита транспорта:** резервные копии WebDAV шифруются на клиенте (`AES-256-GCM` + `Argon2id`, с обратной совместимостью со старыми `backup.zip`), релизные сборки доверяют только системным корневым сертификатам, VLESS REALITY использует постквантовый обмен ключами (где поддерживается отпечатком), а профили WireGuard без `pre-shared-key` выводят предупреждение с рекомендацией 256-битного PSK.
- **Встроенное автообновление:** stable-сборки проверяют GitHub Releases раз в сутки, canary — раз в час, каждая только в своём канале (или вручную в *Общих настройках*). APK скачивается напрямую через физическую сеть с автоматическим фоллбэком на локальный прокси при включённом VPN; перед установкой через `PackageInstaller` проверяются SHA-256 digest, ABI, рост `versionCode`, пакет и сертификат подписи.
- **Material You и иконка «Капитан Флинт»:** светлая, тёмная и чисто-чёрная AMOLED-темы, динамические цвета, локализация (`ru`, `en`, `ja`, `zh_CN`), а также опциональная пиратская иконка в настройках темы — для лаунчера (включая монохром Material You), заставки, плитки быстрых настроек, виджета, ярлыка, Recents и уведомлений (где позволяет оболочка).

## Установка

Нужен Android 10 (API 29) или новее; на Android 7–9 остаётся последний релиз, который их поддерживал (см. [CHANGELOG](CHANGELOG.md)).

Скачайте APK под архитектуру вашего устройства из [последнего релиза на GitHub](https://github.com/oviron/flint-android/releases/latest) (дальнейшие версии обновляются прямо из приложения):

| Файл | Устройства |
| :--- | :--- |
| `Flint-<version>-android-arm64-v8a.apk` | Большинство современных смартфонов и планшетов *(рекомендуется)* |
| `Flint-<version>-android-armeabi-v7a.apk` | Старые 32-битные ARM-устройства |
| `Flint-<version>-android-x86_64.apk` | Эмуляторы Android и планшеты на x86_64 |

Установка через ADB:

```bash
adb install -r Flint-<version>-android-arm64-v8a.apk
```

### Каналы выпуска

| Канал | Приложение | Идентификатор пакета | Откуда | Обновления |
| :--- | :--- | :--- | :--- | :--- |
| **Stable** | Flint | `io.github.oviron.flint` | [последний релиз](https://github.com/oviron/flint-android/releases/latest) (`vX.Y.Z`) | в приложении, только до новых stable-релизов |
| **Canary** | Flint Canary | `io.github.oviron.flint.canary` | pre-release `canary-<N>` на странице [релизов](https://github.com/oviron/flint-android/releases) | в приложении, только до новых canary-сборок |
| **Dev** | Flint Dev | `io.github.oviron.flint.dev` | локальные сборки из исходников | нет |

Каналы — отдельные приложения: ставятся рядом, у каждого свои профили и настройки. В Android одновременно работает только один VPN, поэтому включение одного приложения выключает другое.

Canary-сборки несут самые свежие изменения, иногда по нескольку раз в день, и могут ломаться. Их APK называются `Flint-<X.Y.Z>-canary.<N>-android-<abi>.apk`, хранятся последние 50. Стабильный Flint никогда не предлагает canary; чтобы уйти с canary, удалите Flint Canary.

## Сборка из исходников

<details>
<summary><b>Сборка и настройка окружения</b></summary>

Потребуются **Flutter**, **Android SDK platform 37** и **NDK 28**. `./gradlew` напрямую не вызывается — используйте `setup.dart`:

```bash
git clone https://github.com/oviron/flint-android.git
cd flint-android
dart setup.dart android          # все 3 ABI; --arch arm64 для одного ABI
```

Скрипт скачивает закреплённую версию `libmihomo-android-<version>.aar` в `android/core/libs/`, проверяет её SHA-256, подпись OpenPGP (`android/app/src/main/assets/oviron-signing.pub.asc`) и гибридную подпись Ed25519 + ML-DSA-65 (`android/app/src/main/assets/oviron-signing-hybrid.pub`) и собирает split-APK в `dist/`. Без релизного ключа подписи это сборки **Flint Dev** (`io.github.oviron.flint.dev`).

**Pre-commit хук** (запускает `dart format` и `flutter analyze --fatal-infos` на staged-файлах):

```bash
ln -s ../../scripts/pre-commit.sh .git/hooks/pre-commit
```

CI (`build.yaml`) проверяет форматирование, статический анализ, тесты, неиспользуемый код (DCM), Kotlin `detekt`, паритет ключей локализации, `shellcheck`, `gitleaks`, выравнивание нативных библиотек под страницы 16 КБ и smoke-запуск APK на эмуляторе при публикации релизных тегов. Canary-сборки делает `canary.yaml` на каждый push в ветку `canary`: анализ и тесты, затем проверка пакета, версии, подписи, выравнивания и размера каждого APK перед публикацией pre-release.

</details>

## Экосистема Flint

Flint устроен как набор небольших независимых репозиториев. Приложения и Android JNI-библиотека — самостоятельные проекты, а форки `mihomo` и `utls` — **временные наборы патчей**, которые существуют только пока апстрим отстаёт по конкретным актуальным фичам (свежие TLS-отпечатки браузеров и совместимость с Xray-core 26.12.22); по мере принятия изменений в апстриме патчи убираются.

```mermaid
flowchart LR
  FD["<b>oviron/flint</b><br/>macOS · Windows · Linux"] --> MH
  FA["<b>oviron/flint-android</b><br/>Android-клиент"] --> LM["<b>oviron/libmihomo-android</b><br/>Android JNI .aar"]
  LM -. "стабильные: апстрим" .-> UP["MetaCubeX/mihomo"]
  LM -. "сборки compat/full" .-> MH["<b>oviron/mihomo</b><br/>временные патчи"]
  MH --> UT["<b>oviron/utls</b><br/>временные патчи"]
  MH -. "ребейз на теги" .-> UP
```

| Репозиторий | Роль | Статус |
| :--- | :--- | :--- |
| **[oviron/flint](https://github.com/oviron/flint/blob/main/README.ru.md)** | Нативный десктопный клиент (macOS AppKit, Windows WPF, Linux GTK 4) | Самостоятельный продукт |
| **[oviron/flint-android](https://github.com/oviron/flint-android/blob/main/README.ru.md)** | Android-клиент (Flutter + Kotlin Material 3) | Самостоятельный продукт |
| **[oviron/libmihomo-android](https://github.com/oviron/libmihomo-android/blob/main/README.ru.md)** | Отдельная Android JNI-библиотека `.aar` поверх mihomo | Самостоятельная библиотека |
| **[oviron/mihomo](https://github.com/oviron/mihomo/blob/compat/README.ru.md)** | Слои патчей поверх `MetaCubeX/mihomo` (`utls` / `compat` / `full`) | Временный форк до апстрима |
| **[oviron/utls](https://github.com/oviron/utls/blob/oviron/README.ru.md)** | Firefox 158, Chrome 155, фикс P-256 key share и zstd CVE | Временный форк до апстрима |

## Участие и безопасность

- [CONTRIBUTING.md](CONTRIBUTING.md): настройка окружения, проверки CI и требование **Developer Certificate of Origin (DCO)** (`git commit -s`). Файл на английском.
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md): правила сообщества.
- [SECURITY.md](SECURITY.md): как сообщить об уязвимости приватно через GitHub Security Advisories.

## Лицензия и благодарности

Распространяется под лицензией **GNU General Public License v3.0 (GPL-3.0)**. См. [LICENSE](LICENSE). Шрифты, геоданные и прочие сторонние материалы перечислены в [NOTICE.md](NOTICE.md).

Flint для Android — модифицированная производная работа на базе [chen08209/FlClash](https://github.com/chen08209/FlClash) (GPL-3.0), развивается самостоятельно с мая 2026 года.

- [chen08209/FlClash](https://github.com/chen08209/FlClash) — исходная кодовая база (GPL-3.0).
- [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) — ядро прокси (GPL-3.0).
- [oviron/libmihomo-android](https://github.com/oviron/libmihomo-android) — нативный JNI-мост `.aar` (GPL-3.0).
- [kr328/ClashMetaForAndroid](https://github.com/kr328/ClashMetaForAndroid) — референсные паттерны для JNI-моста Android.
