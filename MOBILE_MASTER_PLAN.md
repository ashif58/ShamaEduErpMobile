# ShamaEduERP Mobile (Flutter) — Industry-Standard Master Plan

> **Overall Progress:** `█████░░░░░` **45% (Phases 0–3 Dynamic Shell, Roles & Feature Flags Complete · Ready for Phase 4)**
>
> **Workspace Path (separate folder, matching Backend & Frontend):** `D:\ERP\ShamaEduERPMobile`
> **Backend API:** Reuses existing `D:\ERP\ShamaEduERPBackend` (`.NET 10`, zero duplicate mobile APIs)

---

## Verified Environment & Backend Facts (No Assumptions)

Checked directly against your repository before planning:

| Check | Actual Status | Impact on Plan |
|---|---|---|
| **Flutter & Dart SDK** | **Not installed yet** (`flutter` / `dart` not found on PATH) | **Phase 0** installs & verifies SDK + Android Studio + `flutter doctor` |
| **Duplicate Mobile APIs** | **None exist** | Mobile connects directly to existing REST endpoints |
| **Login Contract** | `POST api/Authentication/login` already accepts `SchoolCode`, `UserId`, `Password`, `DeviceId`, `DeviceName`, `DeviceType` | Zero backend changes needed for mobile login |
| **Dynamic Response Payload** | `LoginResponse` already returns `AccessToken`, `RefreshToken`, `Roles`, `Menu`, `Permissions`, `Tenant.Settings`, `Tenant.Theme` (`PrimaryColor`, `SecondaryColor`, `LogoUrl`), `ThemeJson`, `AvatarUrl` | Drives **100% dynamic** branding, role routing, and permissions |
| **Post-Login Dynamic Theme** | `GET api/tenant/theme` returns `PrimaryColor`, `AccentColor`, `FontFamily`, `FontSizePx`, `DarkMode`, `BorderRadiusPx` | Full white-label Material 3 theme per school |
| **Dynamic Feature Flags** | `GET api/feature-flags` (`TenantFeatureFlagsController`) | Show/hide modules dynamically per school |
| **Maintenance & Broadcasts** | `GET api/platform/status` (`[AllowAnonymous]`) & `GET api/platform/active-broadcasts` | Global maintenance screen & in-app announcement banners |
| **Push Notifications (FCM)** | `POST api/Communication/devices` (`Token`, `Platform`: `ANDROID`/`IOS`, `AppVersion`, `DeviceModel`) + `DELETE api/Communication/devices/{tokenId}` + `FcmPushProvider` | Ready to wire directly with Firebase Messaging |
| **Parent Portal API** | `api/parent` (`ParentPortalController`) — children, profile, attendance, fees, results, timetable, homework, notices, leaves | Full Parent app backend ready |
| **Student Portal API** | `api/student-portal` (`StudentPortalController`) — profile, timetable, attendance, homework + submit, hall tickets, results, fees, notices, leaves | Full Student app backend ready |
| **Online Payments** | `api/online-payment` (Initiate, Verify, Cancel, Retry, Status, History) + `api/PaymentGateway/Status` | Ready for checkout & receipt flow |
| **Secure File Downloads** | `GET api/files/token/{fileId}` (5-minute signed download token) | Safe PDF/receipt/attachment downloads on mobile |

---

## Target Folder Structure (`D:\ERP\ShamaEduERPMobile`)

Feature-First Clean Architecture — scalable for 100+ screens, easy for a beginner to navigate:

```text
D:\ERP\ShamaEduERPMobile\
├── .github/workflows/
│   ├── ci.yml                        # Format + Analyze (0 warnings) + Unit/Widget tests
│   └── cd.yml                        # Staging APK (Firebase) / Signed AAB & IPA release
├── android/                          # Native Android config (flavors: dev, staging, prod)
├── ios/                              # Native iOS config (flavors: dev, staging, prod)
├── lib/
│   ├── main_dev.dart                 # Dev entry point (local API URL)
│   ├── main_staging.dart             # Staging entry point
│   ├── main_prod.dart                # Production entry point
│   ├── app.dart                      # MaterialApp.router + Dynamic Theme + Localization
│   │
│   ├── core/                         # Shared platform layer (no business UI)
│   │   ├── config/                   # AppEnv (flavors, baseUrl, timeouts)
│   │   ├── network/                  # Dio client, AuthInterceptor (JWT + refresh queue), ApiException
│   │   ├── storage/                  # SecureStorage (tokens), LocalCache (Hive/Drift)
│   │   ├── router/                   # go_router + auth guard + role/permission guard
│   │   ├── theme/                    # Dynamic Material 3 ThemeBuilder (from TenantThemeDto)
│   │   ├── feature_flags/            # FeatureFlagService (from GET api/feature-flags)
│   │   ├── notifications/            # FCM + flutter_local_notifications + deep-link router
│   │   ├── platform/                 # Maintenance banner + broadcasts + app-version check
│   │   ├── utils/                    # UTC 'Z' -> local date, DateOnly, INR/currency formatters
│   │   └── widgets/                  # Design system: AppButton, AppCard, EmptyState, ErrorView, Shimmer
│   │
│   └── features/                     # One self-contained folder per module
│       ├── auth/                     # School code lookup, Login, Refresh, Logout, Forgot Password, Biometric
│       │   ├── data/                 # DTOs (freezed), AuthApi, AuthRepositoryImpl
│       │   ├── domain/               # AuthSession, UserRole, AuthRepository interface
│       │   └── presentation/         # LoginScreen, SchoolPicker, AuthController (Riverpod)
│       ├── dashboard/                # Dynamic role-aware home (Parent / Student / Teacher)
│       ├── attendance/               # Calendar, summary, teacher quick-mark (Phase 3)
│       ├── timetable/                # Daily schedule & class periods
│       ├── homework/                 # View, download attachment, student submit
│       ├── notices/                  # School circulars & announcements
│       ├── leaves/                   # Apply & track leave workflow
│       ├── fees/                     # Dues, online payment checkout, receipts
│       ├── exams/                    # Hall tickets, results, report cards
│       └── staff/                    # Phase 3: Teacher quick attendance, homework post, approvals
│
├── test/                             # Mirrors lib/ (Unit + Widget tests)
├── integration_test/                 # End-to-end journeys
├── analysis_options.yaml             # Strict lints (0 errors, 0 warnings)
└── pubspec.yaml                      # Locked dependencies
```

---

## Core Architecture & Engineering Standards

- **State Management:** `flutter_riverpod` (compile-safe, easy to learn & test)
- **Routing:** `go_router` (declarative routes + deep linking from FCM push notifications)
- **Networking:** `dio` with:
  - Automatic `Authorization: Bearer <token>` injection
  - Single-flight **refresh-token queue** (if 3 requests get `401` simultaneously, only **1** refresh call runs, then all 3 retry seamlessly)
  - Structured `ApiException` mapping (never raw stack traces to users)
  - `X-Device-Id`, `App-Version`, and timeouts
- **Models:** `freezed` + `json_serializable` (immutable DTOs, matching C# records)
- **Storage:** `flutter_secure_storage` (Android Keystore / iOS Keychain for tokens)
- **Dates & Timezones (Matches ShamaEduERP rule):**
  - Audit timestamps (`createdAt`, `paidAt`, `updatedAt`) parsed as UTC ISO-8601 (`Z`) and converted to device/school local time **only** in the UI.
  - Calendar dates (`dob`, `attendanceDate`, `dueDate`) kept as `YYYY-MM-DD` strings/date objects with **no** timezone shift.
- **Zero Hardcoded Fallbacks:** Empty API lists render dedicated `EmptyState` widgets (never demo/fake data).
- **Zero-Warning Rule:** `flutter analyze` must pass with **0 errors and 0 warnings** at every phase gate.

---

## Dynamic Theme & White-Label Strategy

1. **Before Login:** User enters `SchoolCode` → fetches school name, logo, and brand color (existing login-page branding endpoint) and stores it as the active pre-login theme.
2. **After Login:** `LoginResponse.Tenant.Theme` + `GET api/tenant/theme` builds a complete Material 3 `ThemeData` dynamically:
   - `PrimaryColor` & `AccentColor` → `ColorScheme.fromSeed(...)`
   - `DarkMode` → default `ThemeMode` (user can still toggle Light/Dark/System)
   - `BorderRadiusPx` → consistent button/card/input radius
   - `FontFamily` & `FontSizePx` → typography scale
3. **Design Tokens:** Never hardcode hex colors, padding, or font sizes inside screens—always read from `Theme.of(context)` and `AppSpacing`.

---

## Step-by-Step Build Phases & Progress Tracker

| Phase | Milestone | Progress | Status | Gate / Verification |
|---|---|---|---|---|
| **0** | **Environment & Repo Setup** — Flutter `3.50.4` (`C:\src\flutter`), OpenJDK 17, lightweight Android SDK `35`/`36` (`C:\Android`), `D:\ERP\ShamaEduERPMobile`, strict `analysis_options.yaml`, `dev`/`staging`/`prod` flavors, `device_preview` Chrome phone frame | `100%` | **Done** | Verified live (`flutter pub get`, `android/`, `web/`) |
| **1** | **Core Foundation & Design System** — `core/config` (`kIsWeb` aware), `core/network` (Dio + single-flight refresh queue + ProblemDetails parsing), `core/storage` (encrypted tokens), `core/theme` (dynamic Material 3 matching real web theme), `core/widgets` (`ShamaLogoMark`) | `100%` | **Done** | `flutter analyze --fatal-warnings` (`0` errors, `0` warnings) |
| **2** | **Auth, 3D Login & Forgot Password** — Official Shama branding & transparent tree orb, zero-scroll 3D Login screen, Forgot Password OTP screen, `POST api/Authentication/login` (with `DeviceName` ≤100), CORS dev origin `:5555`, encrypted JWT storage, Logout | `100%` | **Done** | Verified **live E2E** against `.NET 10` API (`SHAMA001`) + `2/2` unit tests passed |
| **3** | **Dynamic Shell, Roles & Feature Flags** — Fetch `api/feature-flags` + `api/tenant/theme` + `api/platform/active-broadcasts`, role-aware bottom navigation (Parent / Student / Teacher), profile & settings (theme toggle, biometric toggle, switch child) | `100%` | **Done** | Implemented + `flutter analyze` `0` errors/`0` warnings + `7/7` unit tests passed |
| **4** | **Push Notifications (FCM)** — Firebase setup, `firebase_messaging` + `flutter_local_notifications`, register via `POST api/Communication/devices`, unregister on logout, notification tap deep linking | `0%` | **Next Up** | Real test push arrives in foreground, background & terminated state |
| **5** | **Parent & Student Daily MVP** — Home dashboard, Attendance calendar/summary, Timetable, Homework (view + file download + student submit), Notices, Leave apply & history | `0%` | Pending | All 4 states (loading/empty/error/data) verified on real API; unit + widget tests pass |
| **6** | **Fees, Online Payments & Secure Downloads** — Fee dues breakdown, `api/online-payment` (Initiate → Checkout → Verify → Status/Retry), payment history, receipt PDF download via `api/files/token/{fileId}` | `0%` | Pending | End-to-end sandbox payment & receipt download verified; failure/cancel handled safely |
| **7** | **Exams & Academics** — Hall tickets (view/download), published results, subject-wise marks breakdown, report card PDF download | `0%` | Pending | Verified against `api/student-portal` & `api/parent` with zero-data & multi-term cases |
| **8** | **Teacher / Staff Companion Module** — Quick daily attendance marking, homework assignment posting, leave approvals, marks entry (reusing existing staff controllers) | `0%` | Pending | Role guard prevents student/parent access; optimistic UI + rollback on error |
| **9** | **Testing, Crashlytics & CI/CD Pipeline** — Unit/Widget/Integration test suite, Firebase Crashlytics/Sentry, GitHub Actions `ci.yml` (format + analyze + test) & `cd.yml` (Firebase App Distribution + signed AAB/IPA) | `0%` | Pending | Green GitHub Actions run + test build delivered automatically to phone |

---

## Testing Pyramid & Quality Gates

- **Unit Tests (`flutter_test` + `mocktail`):** Dio auth/refresh interceptor, DTO JSON parsing, UTC/DateOnly utilities, Riverpod controllers, fee/attendance logic.
- **Widget Tests (`flutter_test`):** Login validation, `EmptyState`, `ErrorView`, `AppButton` loading state, dynamic theme switching.
- **Integration Tests (`integration_test`):**
  1. Login → Refresh token → Home dashboard
  2. Switch child (Parent) → View attendance & notices
  3. Apply leave → Verify in history
  4. Logout → Token revoked & secure storage cleared
- **Mandatory CI Checks:**
  - `dart format --set-exit-if-changed .`
  - `flutter analyze` (**0 errors, 0 warnings**)
  - `flutter test --coverage`

---

## Small Optional Backend Enhancements (Not Duplicates)

We do **not** need a mobile API clone. Only two tiny additions are worth doing later when we reach Phase 9:
1. Add a minimum supported mobile app version field/endpoint inside `PlatformStatusController` (for force-update prompts on old Play Store/App Store builds).
2. Confirm production Firebase credentials are loaded for `FcmPushProvider` so pushes deliver reliably.

---

## Ready to Start?

Please confirm if you'd like to begin **Phase 0 (Environment & Repo Setup)** — I will walk you through installing Flutter & Android Studio step by step like a teacher, and then scaffold `D:\ERP\ShamaEduERPMobile` with the full scalable folder structure and strict quality rules.
