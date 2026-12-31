# ShamaEduERP Mobile — CI/CD & Automatic In-App Updates Guide

This guide explains how to distribute **ShamaEduERP Mobile** to Android users **for free (without paying for Google Play Store)**, how to deliver **automatic in-app update popups** without sharing links repeatedly, and how GitHub testing & CI/CD works across the project.

---

## 1. CI/CD Setup (Matches Backend & Frontend)

| Repo | Automated Test Workflow (`push` / `PR`) | Manual Release / Deploy Workflow (`workflow_dispatch`) |
|---|---|---|
| **Backend** | `ci-tests.yml` (.NET build, tests, coverage) | `deploy-backend.yml` (test gate → EC2 deploy) |
| **Frontend** | `ci-frontend-tests.yml` (Vitest, Playwright E2E, build) | `deploy-frontend.yml` (prod build → Cloudflare Pages) |
| **Mobile** | `ci-mobile-tests.yml` (format, analyze, tests, coverage, Android debug build check) | `deploy-mobile.yml` (test gate → signed APK → `version.json` → GitHub Release) |

### What happens automatically on every `push` or Pull Request
`.github/workflows/ci-mobile-tests.yml` runs:
1. `flutter pub get`
2. `dart format --set-exit-if-changed .`
3. `flutter analyze --fatal-infos --fatal-warnings`
4. `flutter test --coverage` (uploads `mobile-test-coverage` artifact)
5. `flutter build apk --debug -t lib/main_prod.dart` (verifies Android compiles cleanly)

### What happens when you trigger a release
`.github/workflows/deploy-mobile.yml` (manual trigger under **GitHub → Actions → Deploy Mobile APK to GitHub Releases**):
1. Runs the full quality gate (`format` + `analyze` + `test`) — release stops if anything fails.
2. Decodes your permanent Android release keystore from GitHub Secrets (never committed to Git).
3. Builds a signed production APK using `lib/main_prod.dart` and your production `API_BASE_URL`.
4. Generates `version.json` containing the latest version, build number, minimum required version, download URL, and release notes.
5. Publishes a **GitHub Release** (`v<version>`) attaching both the `.apk` and `version.json`.
6. Cleans up all temporary signing files from the runner.

---

## 2. How Automatic In-App Updates Work (No More Sharing Links!)

Without the Play Store, Android does not silently update sideloaded apps in the background. Instead, your app uses an **In-App Update Checker** so users **never need a link on WhatsApp again**:

```text
You bump version in pubspec.yaml (e.g. 1.0.1+2)
        │
        ▼
Push to GitHub → Run "Deploy Mobile APK" Action
        │
        ▼
GitHub builds signed APK + version.json → Publishes Release
        │
        ▼
User opens Shama EduERP app on their phone
        │
        ▼
App checks GET /api/app-version (or hosted version.json)
        │
        ├─ If up to date → Normal app startup
        └─ If newer version exists → Popup: "Update Available (v1.0.1)"
              ├─ Optional update: "Later" / "Update Now"
              └─ Force update (below minRequiredVersion): "Update Now" only
                    │
                    ▼
              App downloads APK + opens Android installer
              Android upgrades in-place (keeps login & data!)
```

### Example `version.json` format
```json
{
  "latestVersion": "1.0.1",
  "buildNumber": 2,
  "minRequiredVersion": "1.0.0",
  "downloadUrl": "https://github.com/ashif58/ShamaEduErpMobile/releases/download/v1.0.1/shama-eduerp-1.0.1.apk",
  "releaseNotes": "Bug fixes and performance improvements",
  "releasedAt": "2026-12-31T06:00:00Z"
}
```

### Where should the app read `version.json` from?
- **Recommended (works even if GitHub repo is Private):**
  Add a simple public endpoint on `ShamaEduERPBackend`:
  `GET /api/app-version` returning the JSON above (updated whenever you ship a release).
- **Alternative (if GitHub repo is Public):**
  Read directly from:
  `https://github.com/ashif58/ShamaEduErpMobile/releases/latest/download/version.json`
  *(Note: If the repo is **private**, unauthenticated phones cannot download APK or JSON from GitHub Releases — either make a separate public releases-only repo with zero source code, or serve the APK from Cloudflare R2 / your backend.)*

---

## 3. One-Time Setup Checklist

### Step A: Change the Android Package ID (Before wide distribution)
Currently `android/app/build.gradle.kts` uses `com.example.shama_eduerp_mobile`.
Change it to a permanent unique ID (for example `com.shamaeduerp.mobile`) **before** handing out your first production APK. You will need the same ID when you eventually publish on Google Play Store.

### Step B: Create Your Permanent Release Keystore (Once Ever!)
Run this in PowerShell (outside the repo, e.g. in `D:\Keys`):

```powershell
keytool -genkey -v -keystore D:\Keys\shama-upload-keystore.jks `
  -keyalg RSA -keysize 2048 -validity 10000 `
  -alias shama_upload
```

> **CRITICAL:** Back up `shama-upload-keystore.jks` and its passwords in at least 2 safe places (e.g. encrypted cloud drive / password manager).
> If you lose this file, existing users **cannot** install future updates without uninstalling the app first.

### Step C: Convert Keystore to Base64 for GitHub Secrets
```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("D:\Keys\shama-upload-keystore.jks")) | Set-Clipboard
```

### Step D: Add GitHub Secrets
Open **GitHub → `ashif58/ShamaEduErpMobile` → Settings → Secrets and variables → Actions → New repository secret**:

| Secret Name | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Pasted Base64 output from Step C |
| `ANDROID_KEYSTORE_PASSWORD` | Your keystore password |
| `ANDROID_KEY_ALIAS` | `shama_upload` |
| `ANDROID_KEY_PASSWORD` | Your key password |

### Step E: Configure Signing in `android/app/build.gradle.kts`
Update `android/app/build.gradle.kts` so release builds automatically use `android/key.properties` when present (created by CI or locally) and never commit `key.properties` or `*.jks`.

### Step F: Add `REQUEST_INSTALL_PACKAGES` Permission (For In-App Installer)
When implementing the in-app downloader/installer inside Flutter, add this to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" />
```
This lets Android open the native **"Update"** dialog directly after the APK finishes downloading inside the app.

---

## 4. Every-Time Release Process (Just 3 Steps)

1. **Bump version** in `pubspec.yaml`:
   ```yaml
   version: 1.0.1+2   # <versionName>+<buildNumber>
   ```
   Always increment **both** the version name and the `+buildNumber`.
2. **Commit & push to `main`**:
   ```powershell
   git add .
   git commit -m "chore: bump mobile version to 1.0.1+2"
   git push
   ```
   Wait for **`Mobile Automated Tests & Quality Gate`** to pass green.
3. **Run the Release Action**:
   Go to **GitHub → Actions → Deploy Mobile APK to GitHub Releases → Run workflow**, fill in:
   - `version_name`: `1.0.1`
   - `min_required_version`: `1.0.0` *(raise this only if you want to force everyone to update)*
   - `release_notes`: what changed for users
   - Click **Run workflow**.

That's it! Every user receives the update prompt automatically the next time they open the app.

---

## 5. Golden Rules (So Updates Never Fail)

Every single release APK **must** have:
1. **Same `applicationId`** (package name)
2. **Same signing keystore** (`shama-upload-keystore.jks`)
3. **Higher `buildNumber`** (`+1` → `+2` → `+3`)

If any of these don't match, Android will show *"App not installed"* and force users to uninstall first.

### Never commit secrets to Git
Already ignored by `.gitignore` and `android/.gitignore`:
- `*.jks`, `*.keystore`
- `key.properties`
- `local.properties`
- `.env`, `.env.*`
- `google-services.json`, `GoogleService-Info.plist`
