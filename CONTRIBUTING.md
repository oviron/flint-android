# Contributing to Flint for Android

Thank you for considering a contribution to Flint for Android!

## Developer Certificate of Origin (DCO)

Every commit **must** include a `Signed-off-by` trailer certifying the [Developer Certificate of Origin](https://developercertificate.org/):

```sh
git commit -s -m "Describe the observable behavior change"
```

Pull requests without DCO sign-off on all commits cannot be merged.

## Development Setup

- **Flutter:** stable channel (`3.35+`, Dart `>=3.8.0 <4.0.0`, see `pubspec.yaml`)
- **Android SDK:** API 37 (`compileSdk 37`, `minSdk 24`) and NDK 28
- **Native core:** `dart setup.dart android` downloads and verifies the pinned `libmihomo-android` `.aar` (SHA-256 + OpenPGP signature via `scripts/oviron-signing.pub.asc`)

```sh
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
```

Install the local pre-commit hook to run formatting and static analysis automatically:

```sh
ln -s ../../scripts/pre-commit.sh .git/hooks/pre-commit
```

## Coding Conventions

- **English everywhere:** Source code, comments, tests, documentation, commit messages, and PRs use English (localized UI strings belong in `arb/`).
- **Pure-Dart ingest & crypto:** Keep `lib/ingest/`, `lib/common/share_link.dart`, and `lib/common/backup_crypto.dart` free of Flutter UI imports so they stay fast and unit-testable.
- **No silent profile degradation:** Never drop unknown proxy fields silently; keep `support-x25519mlkem768` gated to PQ-capable uTLS fingerprints (`firefox`, `chrome155`), and preserve backward compatibility for existing profiles and legacy `backup.zip` archives.
- **No secrets in git or logs:** Never print credentials, subscription URLs with tokens, or private keys. Test fixtures must use synthetic hosts and keys.

## CI Pipeline

Every PR runs `.github/workflows/build.yaml`:

1. `format-and-analyze` — `dart format` check and `flutter analyze --fatal-infos`
2. `test` — `flutter test`
3. `dcm` — dead-code and lint checks via `dart_code_linter`
4. `kotlin-detekt` — static analysis for Android Kotlin sources
5. `l10n-and-scripts` — locale key parity across `arb/` and `shellcheck` on `scripts/`
6. `gitleaks` — secret scanning across repository history
7. `build-android` — split-ABI APK build, 16-KB ELF page-size alignment check, and emulator smoke test on release tags

## Pull Request Checklist

- [ ] Commits signed off with `git commit -s` (DCO)
- [ ] `dart format --output=none --set-exit-if-changed .` passes
- [ ] `flutter analyze --fatal-infos` and `flutter test` pass locally
- [ ] Relevant unit tests and documentation (`README.md`, `CHANGELOG.md`) updated
