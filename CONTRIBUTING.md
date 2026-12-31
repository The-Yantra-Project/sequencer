# Contributing

## Developer setup

Needs Flutter (see the version in `.github/workflows/ci.yml`), [uv](https://docs.astral.sh/uv/) and, for Android builds, the Android SDK with JDK 17.

```bash
uv sync
uv run pre-commit install
scripts/check.sh get
```

## Checks

`scripts/check.sh` is the single entry point. The hooks and CI all call it, so they cannot disagree.

| Step | What it runs |
|---|---|
| `scripts/check.sh format` | `dart format` in check mode on every package and the app |
| `scripts/check.sh analyze` | `dart analyze --fatal-infos`, `flutter analyze`, `ruff check` |
| `scripts/check.sh test-dart` | tests of `core`, `data`, `integrations` and `app` |
| `scripts/check.sh test-app` | Flutter widget tests |
| `scripts/check.sh test-py` | scorer training tests |
| `scripts/check.sh all` | everything above |

| Hook stage | Checks |
|---|---|
| pre-commit | whitespace, line endings, merge markers, YAML/TOML/JSON/XML syntax, files over 1 MB, private keys, secrets (detect-secrets), Google API keys, keystores and `local.properties`, `dart format` (auto-fixes), ruff, analyzers, and the tests of whatever you touched |
| commit-msg | [Conventional Commits](https://www.conventionalcommits.org/) via commitizen |
| pre-push | the Flutter widget tests |

Run every hook on the whole repo:

```bash
uv run pre-commit run --all-files
```

If detect-secrets flags a false positive, mark it in the baseline:

```bash
uv run detect-secrets audit .secrets.baseline
```

## Commits

Messages follow Conventional Commits: `feat(sync): …`, `fix(solver): …`, `docs: …`. Versions come from git tags (`fix` bumps the patch, `feat` the minor), so don't edit version numbers by hand.

## Releases

Releases are made from the **release** workflow (Actions tab, Run workflow, on `main`). It runs every check, bumps the version, builds the signed Android APK, the Linux bundle and the web build, then pushes the release commit and tag and publishes the release with a checksum file.

The first release has no conventional commits to read, so choose `MINOR` (giving `v0.1.0`). After that, `auto` works.

### One-time setup

1. Make a signing key and keep it safe. Losing it means existing installs cannot update.

   ```bash
   keytool -genkeypair -v -keystore sequencer-release.jks -alias sequencer \
     -keyalg RSA -keysize 2048 -validity 10000
   ```

2. Add four repository secrets:

   ```bash
   base64 -w0 sequencer-release.jks | gh secret set SEQUENCER_KEYSTORE_BASE64
   gh secret set SEQUENCER_KEYSTORE_PASSWORD
   gh secret set SEQUENCER_KEY_ALIAS
   gh secret set SEQUENCER_KEY_PASSWORD
   ```

3. Never commit the `.jks` file. The `forbid-secret-files` hook blocks it.

A local `flutter build apk --release` without those variables is signed with the debug key. That is fine for trying a build and is not for distributing.

## Code style

- Docstrings in the Google style. Comments only for design decisions.
- Mark a known limit as `shortcut: <the limit>, <when to upgrade>`.
- New logic comes with a small test.
- Python projects use uv.
