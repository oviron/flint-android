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
- **Android SDK:** API 37 (`compileSdk 37`, `minSdk 29`) and NDK 28
- **Native core:** `dart setup.dart android` downloads and verifies the pinned `libmihomo-android` `.aar` (SHA-256 + OpenPGP signature via `android/app/src/main/assets/oviron-signing.pub.asc`)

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

`.github/workflows/build.yaml` runs on every pull request and push to `main`:

1. `format` — `dart format` check
2. `analyze` — `flutter analyze --fatal-infos`
3. `dead-code` — unused code, files and l10n keys via `dart_code_linter`
4. `test` — `flutter test`
5. `detekt` — static analysis of the Android Kotlin sources
6. `locale-parity` — matching key sets across `arb/`
7. `shellcheck` — `scripts/*.sh`
8. `secrets-scan` — `gitleaks` across the repository history
9. `build` (push to `main` and tags) — split-ABI APKs, 16-KB native page-size alignment and the APK size budget; on `v*` tags also an emulator smoke test, signed APKs and the GitHub Release

`.github/workflows/canary.yaml` publishes a canary build (prerelease `canary-<N>`, package `io.github.oviron.flint.canary`) on each push to the `canary` branch. It runs analysis and tests, checks the package, version, signing certificate, alignment and size of every APK, keeps the last 50 canaries, and is reserved for the maintainer. See [Release channels](README.md#release-channels).

## Pull Request Checklist

- [ ] Commits signed off with `git commit -s` (DCO)
- [ ] `dart format --output=none --set-exit-if-changed .` passes
- [ ] `flutter analyze --fatal-infos` and `flutter test` pass locally
- [ ] Relevant unit tests and documentation (`README.md`, `CHANGELOG.md`) updated
