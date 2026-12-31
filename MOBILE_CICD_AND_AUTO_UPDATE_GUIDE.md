# ShamaEduERP Mobile — CI/CD & Automatic In-App Updates Guide (Production Standard)

This guide documents the hardened CI/CD pipeline, permanent Android signing setup, Cloudflare R2 / GitHub Release distribution, and automatic in-app update architecture for **ShamaEduERP Mobile**.

---

## 1. CI/CD Architecture

| Workflow | Trigger | What It Does |
|---|---|---|
| `.github/workflows/ci-mobile-tests.yml` | `push` / `PR` (`main`, `develop`) | Pinned Flutter `3.50.4`, `--enforce-lockfile`, `dart format --set-exit-if-changed`, `flutter analyze --fatal-infos --fatal-warnings`, `flutter test --coverage`, Android debug APK compile check |
| `.github/workflows/deploy-mobile.yml` | Manual (`workflow_dispatch`, `production` environment) | Validates `version_name` against `pubspec.yaml`, checks tag immutability, validates `min_supported_build_number` & `rollout_percentage`, decodes keystore to `$RUNNER_TEMP`, builds signed & obfuscated APK, computes SHA-256 + byte size, generates platform-aware `version.json`, atomically uploads APK then manifest to Cloudflare R2 (when configured), archives debug symbols, publishes GitHub Release, cleans up `$RUNNER_TEMP` |

---

## 2. Hardened Android Identity & Manifest (Already Configured)

- **Package ID / Namespace:** `com.shamaeduerp.mobile` (`android/app/build.gradle.kts` & `MainActivity.kt`)
- **App Label:** `Shama EduERP`
- **Release Signing:** Reads from `ANDROID_KEYSTORE_PATH` / `ANDROID_KEYSTORE_PASSWORD` / `ANDROID_KEY_ALIAS` / `ANDROID_KEY_PASSWORD` environment variables (used by CI via `$RUNNER_TEMP`) or local `android/key.properties`. **Release builds fail loudly** if signing credentials are missing instead of falling back to debug keys.
- **Permissions (`AndroidManifest.xml`):**
  - `android.permission.INTERNET` (required for release builds)
  - `android.permission.REQUEST_INSTALL_PACKAGES` (required for Android 8+ in-app APK updates)
- **Scoped `FileProvider`:** Configured with `android/app/src/main/res/xml/file_paths.xml` scoped strictly to `updates/` inside cache directories.

---

## 3. Platform-Aware `version.json` Manifest (`schemaVersion: 1`)

```json
{
  "schemaVersion": 1,
  "updatedAt": "2026-12-31T06:00:00Z",
  "android": {
    "latestVersion": "1.0.1",
    "latestBuildNumber": 2,
    "minSupportedBuildNumber": 1,
    "distributionMode": "direct_apk",
    "downloadUrl": "https://downloads.shamaeduerp.com/mobile/android/shama-eduerp-1.0.1-b2.apk",
    "playStoreUrl": "https://play.google.com/store/apps/details?id=com.shamaeduerp.mobile",
    "sha256": "<64-char hex digest>",
    "fileSizeBytes": 24839120,
    "releaseNotes": "Faster attendance sync and timetable fixes",
    "rolloutPercentage": 100
  },
  "ios": {
    "latestVersion": "1.0.0",
    "latestBuildNumber": 1,
    "minSupportedBuildNumber": 1,
    "storeUrl": "",
    "releaseNotes": ""
  }
}
```

- Uses integer `latestBuildNumber` & `minSupportedBuildNumber` (never fragile string semver comparisons).
- Supports staged canary rollouts via `rolloutPercentage` (1–100%).
- Supports instant rollback by reverting `version.json` to the previous immutable APK filename.
- Supports seamless future switch to Google Play Store by flipping `distributionMode` to `"play_store"`.
- Client-side model & evaluator live in `lib/core/update/` (`app_update_manifest.dart` and `app_update_service.dart`).

---

## 4. One-Time GitHub Secrets Setup

Create a GitHub **Environment** named `production` under **Settings → Environments**, then add:

### Required (Android Release Signing)
Generate your permanent keystore once **outside the repo** (e.g. `D:\Keys`):
```powershell
keytool -genkey -v -keystore D:\Keys\shama-upload-keystore.jks `
  -keyalg RSA -keysize 2048 -validity 10000 `
  -alias shama_upload
```
Convert to Base64:
```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("D:\Keys\shama-upload-keystore.jks")) | Set-Clipboard
```

| Secret Name | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64 output of `shama-upload-keystore.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | `shama_upload` |
| `ANDROID_KEY_PASSWORD` | Key password |

> **CRITICAL:** Back up `shama-upload-keystore.jks` and its passwords in at least 2 encrypted locations. Losing it prevents in-place updates for existing installs.

### Public Releases-Only Repo (Zero Cost, No Card, No Egress Cap)
Source code stays private in `ShamaEduErpMobile`; compiled APKs + `version.json` publish to `ashif58/shama-eduerp-mobile-releases`:

| Secret Name | Value |
|---|---|
| `RELEASES_REPO_TOKEN` | Fine-grained GitHub PAT with `Contents: Read and write` **only** on `ashif58/shama-eduerp-mobile-releases` |

Public download manifest URL:
`https://github.com/ashif58/shama-eduerp-mobile-releases/releases/latest/download/version.json`

---

## 5. Every-Time Release Process (3 Steps)

1. Bump **both** version name and `+buildNumber` in `pubspec.yaml` (e.g. `version: 1.0.1+2`).
2. Commit & push to `main`; wait for **`Mobile Automated Tests & Quality Gate`** to pass green.
3. Run **GitHub → Actions → Deploy Mobile APK & Update Manifest → Run workflow** with matching `version_name`, `min_supported_build_number`, `rollout_percentage`, and `release_notes`.

---

## 6. Golden Rules

1. **Same `applicationId`** (`com.shamaeduerp.mobile`) for every release.
2. **Same upload keystore** (`shama-upload-keystore.jks`) for every release.
3. **Strictly increasing `buildNumber`** (`+1` → `+2` → `+3`).
4. **Never commit secrets** (`*.jks`, `*.keystore`, `key.properties`, `local.properties`, `.env*`).
5. **Store debug symbols** (`shama-eduerp-symbols-*` artifact) for every release so obfuscated stack traces can be decoded.
