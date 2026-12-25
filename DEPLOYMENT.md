# Findora Production & GitHub Deployment Guide

This guide covers environment configuration, production build verification, and automated GitHub Actions deployment for Findora.

## 1. Environment Variables (`--dart-define`)

Findora reads compile-time environment variables through `AppConfig.fromEnvironment()` (`Source-Code/lib/core/config/app_config.dart`). See `Source-Code/.env.example` for the full template.

| Variable | Default | Description |
| :--- | :--- | :--- |
| `FINDORA_ENV` | `development` | Runtime environment (`development`, `staging`, `production`) |
| `FINDORA_APP_NAME` | `Findora` | Application display title |
| `FINDORA_API_BASE_URL` | `""` | Backend API base URL (empty runs local/offline sample mode) |
| `FINDORA_ENABLE_GOOGLE_SIGN_IN` | `true` | Toggles optional Google sign-in availability |
| `FINDORA_DEFAULT_NEIGHBOURHOOD` | `Maple Grove` | Default neighbourhood label for new sessions |
| `FINDORA_MAX_PHOTO_MB` | `10` | Maximum per-photo upload size limit (MB) |

> **Security Note**: Never commit real API keys, Firebase/OAuth secrets, or `android/local.properties` / keystores (`.jks`, `key.properties`) into Git. Store sensitive values only in GitHub repository **Secrets** and non-sensitive values in **Variables**.

## 2. GitHub Repository Setup

In your GitHub repository under **Settings → Secrets and variables → Actions**:

1. **Variables** (optional overrides):
   - `FINDORA_ENV`: `production`
   - `FINDORA_APP_NAME`: `Findora`
   - `FINDORA_API_BASE_URL`: your production API endpoint
   - `FINDORA_ENABLE_GOOGLE_SIGN_IN`: `true`
   - `FINDORA_DEFAULT_NEIGHBOURHOOD`: `Maple Grove`
   - `FINDORA_MAX_PHOTO_MB`: `10`
   - `ENABLE_GITHUB_PAGES`: set to `true` once GitHub Pages (**Settings → Pages → Source: GitHub Actions**) is enabled to auto-publish the web app on every push to `main`.

## 3. Automated CI/CD Pipeline (`.github/workflows/ci_deploy.yml`)

Every push or pull request to `main` automatically runs:

1. **`analyze-and-test`**:
   - `flutter pub get`
   - `dart analyze --fatal-infos`
   - `flutter test --no-pub --reporter expanded`
2. **`build-and-deploy`** (on `main` pushes after tests pass):
   - Builds production web assets (`flutter build web --release`)
   - Builds signed/unsigned Android release APK (`flutter build apk --release`)
   - Uploads `findora-release-builds` artifact containing `build/web` and `app-release.apk`
3. **`deploy-pages`** (when `ENABLE_GITHUB_PAGES == 'true'`):
   - Publishes `Source-Code/build/web` directly to GitHub Pages.

## 4. Manual Local Release Builds

```bash
cd Source-Code

# Verify static analysis and full test suite
dart analyze --fatal-infos
flutter test --no-pub

# Build production web bundle
flutter build web --release \
  --dart-define=FINDORA_ENV=production \
  --dart-define=FINDORA_DEFAULT_NEIGHBOURHOOD="Maple Grove"

# Build Android release APK
flutter build apk --release \
  --dart-define=FINDORA_ENV=production \
  --dart-define=FINDORA_DEFAULT_NEIGHBOURHOOD="Maple Grove"
```
