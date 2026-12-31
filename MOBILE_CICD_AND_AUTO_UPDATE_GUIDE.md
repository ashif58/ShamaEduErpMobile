# ShamaEduERP Mobile — Production CI/CD & Auto-Update Runbook

> **Status:** LIVE & VERIFIED (`v1.0.0-b1` released on 2026-12-31)
> **Cost:** \$0/month (no credit card, no daily download cap, source code stays 100% private)

---

## 1. Live Production Endpoints & Repositories

| Resource | Value |
|---|---|
| **Source Repo (Private)** | `https://github.com/ashif58/ShamaEduErpMobile` |
| **Public Releases Repo (No Source Code)** | `https://github.com/ashif58/shama-eduerp-mobile-releases` |
| **Latest Release Page** | `https://github.com/ashif58/shama-eduerp-mobile-releases/releases/latest` |
| **Permanent Direct APK Link (Never Changes)** | `https://github.com/ashif58/shama-eduerp-mobile-releases/releases/latest/download/shama-eduerp-latest.apk` |
| **Auto-Update Manifest URL** | `https://github.com/ashif58/shama-eduerp-mobile-releases/releases/latest/download/version.json` |
| **Production API Base URL** | `https://13.200.3.187.sslip.io/api` |
| **First Live Release** | `v1.0.0-b1` (`shama-eduerp-1.0.0-b1.apk`) |

> **Why two repos?** GitHub blocks unauthenticated phones from downloading APKs from a private repo (`404`). Putting only compiled APKs + `version.json` in a separate **public** releases-only repo keeps all Flutter source code private while giving users fast global CDN downloads with no credit card and no egress limits (unlike free-tier R2/B2 which require a card for public buckets).

---

## 2. CI/CD Workflows

| Workflow File | Trigger | What It Does |
|---|---|---|
| `.github/workflows/ci-mobile-tests.yml` | `push` / `PR` (`main`, `develop`) | Concurrency guard, pinned Flutter `3.50.4`, `flutter pub get --enforce-lockfile`, `dart format --set-exit-if-changed .`, `flutter analyze --no-fatal-infos --fatal-warnings`, `flutter test --coverage`, Android debug APK compile check |
| `.github/workflows/deploy-mobile.yml` | Manual (`workflow_dispatch`, `production` environment) | Validates `version_name` against `pubspec.yaml`, checks tag immutability (`v<version>-b<build>`), validates `min_supported_build_number` & `rollout_percentage`, verifies signing + `RELEASES_REPO_TOKEN` secrets, decodes keystore into `$RUNNER_TEMP`, builds signed & obfuscated APK (`--obfuscate --split-debug-info=build/symbols`), computes SHA-256 + byte size, generates platform-aware `version.json`, optionally uploads to S3/R2/B2 if configured, archives debug symbols (90 days) + release backup artifact, publishes release to `ashif58/shama-eduerp-mobile-releases` with `make_latest: "true"`, and cleans up `$RUNNER_TEMP` (`if: always()`) |

---

## 3. Hardened Android Identity & Manifest

- **Application ID / Namespace:** `com.shamaeduerp.mobile` (`android/app/build.gradle.kts` & `android/app/src/main/kotlin/com/shamaeduerp/mobile/MainActivity.kt`)
- **App Label:** `Shama EduERP`
- **Release Signing (`android/app/build.gradle.kts`):**
  - Reads `ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` (used in CI via `$RUNNER_TEMP`) or local `android/key.properties`.
  - Fails loudly with a `GradleException` if a release build is invoked without signing credentials (never falls back to debug keys).
- **Manifest Permissions (`android/app/src/main/AndroidManifest.xml`):**
  - `android.permission.INTERNET` (required for API calls in release builds)
  - `android.permission.REQUEST_INSTALL_PACKAGES` (required for Android 8+ in-app APK updates)
- **Scoped `FileProvider`:** Registered as `${applicationId}.fileprovider` using `android/app/src/main/res/xml/file_paths.xml`, restricted strictly to `updates/` inside cache directories (prevents `FileUriExposedException` on Android 7+).
- **In-App Update Core (`lib/core/update/`):**
  - `app_update_manifest.dart` — strongly typed `schemaVersion: 1` manifest parser.
  - `app_update_service.dart` — integer `buildNumber` evaluation, deterministic `rolloutPercentage` bucketing, and fail-open network check.
  - `test/core/update/app_update_service_test.dart` — 7 unit tests.

---

## 4. Keystore & GitHub Secrets Reference (Already Configured)

### Local Upload Keystore (Outside Git)
- **File path:** `D:\Keys\shama-upload-keystore.jks`
- **Algorithm:** RSA 2048-bit, validity `10,000` days
- **Key alias:** `shama_upload`
- **Backup rule:** Keep the `.jks` file and password(s) backed up in **2+ encrypted locations**. Losing this file breaks in-place updates for existing users.

### Generate Base64 (if ever rotating/re-uploading secret)
```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("D:\Keys\shama-upload-keystore.jks")) | Set-Clipboard
```

### GitHub Environment Secrets (`ShamaEduErpMobile` → Settings → Environments → `production`)

| Secret Name | Purpose |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64 of `D:\Keys\shama-upload-keystore.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | `shama_upload` |
| `ANDROID_KEY_PASSWORD` | Key password |
| `RELEASES_REPO_TOKEN` | Fine-grained GitHub PAT scoped **only** to `ashif58/shama-eduerp-mobile-releases` with **`Contents: Read and write`** |

*(Optional future S3/R2/B2 secrets: `STORAGE_ENDPOINT`, `STORAGE_BUCKET`, `STORAGE_ACCESS_KEY_ID`, `STORAGE_SECRET_ACCESS_KEY`, `STORAGE_PUBLIC_BASE_URL`.)*

---

## 5. How to Ship Every Future Release (1 Click — Auto-Versioned!)

You **never** need to manually edit `pubspec.yaml` or remember build numbers!

1. Push your code changes to `main` and wait for **`Mobile Automated Tests & Quality Gate`** to turn **green**.
2. Go to **GitHub → Actions → Deploy Mobile APK & Update Manifest → Run workflow** and click **`Run workflow`**.
   - `version_name` defaults to **`auto`** — automatically bumps the patch version from the latest published release (`1.0.0` → `1.0.1` → `1.0.2`). *(You can optionally override it with e.g. `1.1.0`.)*
   - `buildNumber` automatically increments (`1` → `2` → `3`) and is injected into the APK via `--build-name` / `--build-number`, guaranteeing it always matches `version.json`.
   - `min_supported_build_number` defaults to **`auto`** (keeps the previous minimum; enter a number only when you want to force older installs to update).
   - `api_base_url` defaults to `https://13.200.3.187.sslip.io/api`.

---

## 6. `version.json` Schema (`schemaVersion: 1`)

```json
{
  "schemaVersion": 1,
  "updatedAt": "2026-12-31T06:00:00Z",
  "android": {
    "latestVersion": "1.0.1",
    "latestBuildNumber": 2,
    "minSupportedBuildNumber": 1,
    "distributionMode": "direct_apk",
    "downloadUrl": "https://github.com/ashif58/shama-eduerp-mobile-releases/releases/download/v1.0.1-b2/shama-eduerp-1.0.1-b2.apk",
    "playStoreUrl": "https://play.google.com/store/apps/details?id=com.shamaeduerp.mobile",
    "sha256": "<64-char hex digest>",
    "fileSizeBytes": 24839120,
    "releaseNotes": "Bug fixes and performance improvements",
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

---

## 7. Golden Rules (So Updates Never Break)

1. **Same `applicationId`** (`com.shamaeduerp.mobile`) for every release.
2. **Same upload keystore** (`shama-upload-keystore.jks`) for every release.
3. **Strictly higher `buildNumber`** (`+1` → `+2` → `+3`).
4. **Never commit secrets** (`*.jks`, `*.keystore`, `key.properties`, `local.properties`, `.env*`).
5. **Always keep debug symbols** (`shama-eduerp-symbols-*` Actions artifact, retained 90 days) for decoding obfuscated crash traces.

---

## 8. Troubleshooting (Issues Solved During Setup)

| Error Seen | Root Cause | Fix |
|---|---|---|
| `dart format --set-exit-if-changed .` exits 1 | Unformatted Dart files | Run `dart format .` locally before pushing |
| `flutter analyze` fails on `package:flutter/material.dart` `info` | Flutter 3.47+ deprecation `info` notice | CI uses `flutter analyze --no-fatal-infos --fatal-warnings` (still fails on any error or warning) |
| `version_name does not match pubspec.yaml` | Form input didn't match `pubspec.yaml` | Match `version_name` to `pubspec.yaml` before running (prevents infinite update loops) |
| `Missing Android signing secrets` | One of the 4 secrets missing/typoed | Verify exact uppercase names in `production` environment (`ANDROID_KEY_ALIAS` = `shama_upload`) |
| `403 Resource not accessible by personal access token` | `RELEASES_REPO_TOKEN` lacked write permission | In fine-grained PAT, add repository permission **`Contents: Read and write`** for `ashif58/shama-eduerp-mobile-releases` |
| `Validation Failed: Repository is empty` | No initial commit in `shama-eduerp-mobile-releases` | Add a `README.md` commit on `main` (already done at `275b97c`) |
| Wrong API URL in release build | Frontend URL pasted instead of backend | Use `https://13.200.3.187.sslip.io/api` (now the workflow default) |

---

## 9. Future Roadmap (Zero Rework)

1. **In-App Updater UI:** Wire `AppUpdateService` to the app shell startup, show optional/forced update dialog, download APK with progress bar, verify `sha256`, and launch Android installer via `FileProvider`.
2. **Backend Proxy Endpoint (Optional):** Expose `GET /api/app-version` on `ShamaEduERPBackend` mirroring the public `version.json` if you want server-side override/kill-switch control.
3. **Google Play Store Migration (\$25 one-time):** Upload using the exact same `applicationId` (`com.shamaeduerp.mobile`) and upload keystore (`shama-upload-keystore.jks`), then flip `distribution_mode` to `play_store`.
