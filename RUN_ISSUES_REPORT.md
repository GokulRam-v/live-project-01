# Project Run & Build Issues Report — `ev_app`

- **Date:** 2026-12-30
- **Project root:** `C:\Users\acer\Documents\kiro\ev_app-Games`
- **Flutter SDK:** `3.50.2` stable (Dart `3.14.2`) at `C:\deveopement\flutter`
- **Java:** `JAVA_HOME` → Temurin JDK `25.0.5.1` (`C:\Eclipse Adoptium\jdk-25.0.5.10002-hotspot`); CI uses Java 17
- **Investigation mode:** Read-only diagnostics. No project source files were modified.

---

## 1. Executive Summary

The Dart source code itself **compiles and runs**. There is **no single broken source file** that stops compilation. Failures depend on:

1. **Environment setup on this PC** (missing Android SDK, disabled Windows Developer Mode/symlinks, missing Visual Studio C++).
2. **Calling plugins on platforms they do not support** (Crashlytics, Analytics, FCM, `flutter_local_notifications`, `sqflite` on Windows/Web).
3. **Firebase configuration and security-rule mismatches** (`google-services.json` OAuth/SHA setup, missing `GoogleService-Info.plist` on iOS/macOS, non-web startup using Android/bare Firebase options, Firestore device-token fields contradicting `firestore.rules`).
4. **Intentionally disabled or stubbed app features** (11 routes redirected to `/home`, payments stubbed, incomplete `functions/` folder, outdated `README.md`).
5. **CI failing on an info-level lint** because `flutter analyze` returns exit code 1.

### Verified test results

| Check run | Actual result |
|---|---|
| `flutter analyze --no-pub` | **0 compile errors**, 1 info lint (`use_build_context_synchronously` at `lib/features/auth/splash_screen.dart:33:36`) → **exit code 1** |
| `flutter test --no-pub` | **6/6 tests passed** |
| `flutter build web --debug --no-pub` | **Succeeded** (`build\web` generated) |
| Headless Chrome run of built web app | **Reached Onboarding screen**; Firebase initialized; **0 startup exceptions** |
| `flutter build apk --debug --no-pub` | **Failed immediately:** `[!] No Android SDK found. Try setting the ANDROID_HOME environment variable.` (exit code 1) |
| `flutter build windows --debug --no-pub` | **Failed immediately:** `Building with plugins requires symlink support. Please enable Developer Mode in your system settings.` (exit code 1) |
| `flutter doctor -v` | Android SDK not found; Visual Studio (Desktop development with C++) not found; Chrome available; devices = Windows, Chrome, Edge only; HTTP checks to `pub.dev`, `storage.googleapis.com`, `maven.google.com` failed with `Connection closed before full header was received` |
| Open Charge Map live API + CORS preflight | `GET` returned **HTTP 200**; CORS preflight reflected origin and allowed `x-api-key` header |

---

## 2. Android Failures

### 2.1 Build fails now — Android SDK missing (Verified)
- `flutter build apk --debug` fails before Gradle runs with:
  `[!] No Android SDK found. Try setting the ANDROID_HOME environment variable.`
- `ANDROID_HOME` and `ANDROID_SDK_ROOT` are unset; `adb` is not on `PATH`.
- `android/local.properties` only sets `flutter.sdk=C:\\deveopement\\flutter`. It has **no `sdk.dir`** entry.

### 2.2 Likely next build blockers after installing SDK (Environment checks)
- **Toolchain versions** (`android/settings.gradle.kts`, `android/app/build.gradle.kts`):
  - AGP `9.1.1`, Kotlin `2.4.0`, Gradle wrapper `9.3.1`, `compileSdk = 37`.
  - Requires Android SDK Platform 37 and matching build-tools/downloads.
- **Java mismatch risk:** local `JAVA_HOME` is JDK 25; `.github/workflows/dart.yml:23` pins Java 17. If Gradle/AGP rejects JDK 25, set `JAVA_HOME` to JDK 17 or 21.
- **Network interference risk:** `flutter doctor` HTTP checks failed (`Connection closed before full header was received`) while `curl` in PowerShell succeeded (HTTP 200). Antivirus SSL inspection, VPN, or firewall rules may be breaking Dart HTTP downloads (`flutter pub get`, engine artifacts) or Gradle downloads.
- **Release signing:** `android/app/build.gradle.kts` requires `android/key.properties` signing config for release builds unless local release signing is allowed.
- **Gradle properties note:** `android/gradle.properties` disables parallel execution and limits workers (`org.gradle.workers.max=2`, `org.gradle.parallel=false`) — slows builds but does not break them.

### 2.3 Runtime failures on Android (Code & config defects)
1. **Phone Auth (OTP) risk — `oauth_client` empty**
   - `android/app/google-services.json` has `oauth_client` count = **0** (no OAuth clients/SHA fingerprints recorded).
   - Package in `google-services.json` is `nexoragen.com`, matching `applicationId = "nexoragen.com"`.
   - `lib/core/services/auth_service.dart:16` calls `verifyPhoneNumber`. Android Phone Auth requires SHA-1 and SHA-256 registered in Firebase Console for `nexoragen.com` (see `FIREBASE_SETUP.md`), otherwise `app-not-authorized` / reCAPTCHA / SafetyNet errors occur.
2. **App Check requirements** (`lib/main.dart:53-57`)
   - Debug uses `AndroidDebugProvider` → debug token must be registered in Firebase App Check console.
   - Release uses `AndroidPlayIntegrityProvider` → Play Integrity must be configured.
   - If App Check enforcement is enabled on Firebase services and tokens are missing/invalid, backend calls are rejected.
3. **CONFIRMED BUG: Firestore rejects every device-token save**
   - Code (`lib/core/services/firestore_service.dart:32-36`) writes:
     `identifierType`, `installationId`, `updatedAt`.
   - Rules (`firestore.rules:27-30`) require:
     `hasOnly(['token', 'updatedAt'])`, `token is string`, `token.size() <= 4096`.
   - Path `users/{uid}/devices/{deviceId}` rules exist (`firestore.rules:24-31`), so the collection path is valid, **but the field names contradict each other**.
   - Triggered from `lib/core/services/messaging_service.dart:93-99` (`onRegistered` → `saveInstallationId`) inside an async listener with no local try/catch → fails with **`PERMISSION_DENIED`** for signed-in users with notification permission.

### 2.4 Things that are NOT Android errors
- **`applicationId` vs `namespace`:** `applicationId = "nexoragen.com"` vs namespace/MainActivity `com.example.ev_app` is legal in Android. `applicationId` matches `google-services.json` package name, which is what the google-services Gradle plugin checks.
- **`android/build/reports/problems/problems-report.html`:** contains only one **WARNING** (`Deprecated 'org.jetbrains.kotlin.android' plugin usage` with AGP 9 built-in Kotlin), not a build error.

---

## 3. GitHub Actions CI Failure

- File: `.github/workflows/dart.yml` (triggers on branch `Games`).
- Step `Analyze Dart code` (line 38) runs `flutter analyze`.
- `flutter analyze` exits with **code 1** on any reported issue, including info lints.
- Sole issue: `lib/features/auth/splash_screen.dart:33:36` — `use_build_context_synchronously`.
  - Cause: `_openApp()` awaits `FirebaseAuth.instance.authStateChanges().first` (line 26) and then uses `context` (`EvAppScope.of(context)`, line 33) without an intervening `if (!mounted) return;` check.
- **Effect:** CI fails at "Analyze Dart code" before running `flutter test` or `flutter build apk --debug`, even though the code compiles and tests pass.

---

## 4. Windows Desktop Failures

### 4.1 Build blockers (Verified)
1. **Developer Mode / symlinks disabled:** `flutter build windows --debug --no-pub` fails with:
   `Building with plugins requires symlink support. Please enable Developer Mode in your system settings.`
2. **Visual Studio missing:** `flutter doctor -v` reports Visual Studio with **Desktop development with C++** workload is not installed. Required to compile Windows runners and native plugins.

### 4.2 Startup crash after build blockers are fixed (Code defect)
- `lib/main.dart:52` uses `if (!kIsWeb)`, which is **true on Windows**.
- `lib/main.dart:58-60` runs:
  `await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode);`
- `firebase_crashlytics` (v`6.2.0` in cache) supports **android, ios, macos only** — no Windows implementation (verified in its `pubspec.yaml`).
- Because this `await` is **outside** the `try/catch` (lines 26–51) and **before** `runApp` (line 76), it throws a plugin `MissingPluginException`/`UnimplementedError` that aborts `main()` before the first UI frame.

### 4.3 Other unsupported plugins on Windows
| Package | Verified platforms | Used at | Impact on Windows |
|---|---|---|---|
| `firebase_crashlytics` | android, ios, macos | `main.dart:58,61,64`, `telemetry_service.dart:15`, `firebase_providers.dart:41` | Fatal at startup (line 58); `_record` also calls it |
| `firebase_analytics` | android, ios, macos, web | `firebase_providers.dart:40`, `main.dart:242`, `telemetry_service.dart` | Route logging (`_AnalyticsObserver`) and login/logout/button analytics fail asynchronously |
| `firebase_messaging` | android, ios, macos, web | `main.dart:68`, `firebase_providers.dart:49`, `messaging_service.dart` | FCM background handler/registration unsupported |
| `flutter_local_notifications` | android, ios, macos | `messaging_service.dart:54` | Local notification init/show unsupported (caught by `.catchError(_record)`, which then calls Crashlytics) |
| `sqflite` | android, ios, macos | `vehicle_store.dart:25`, `local_profile_store.dart:23` | Garage read/write failures are **caught gracefully** (`app_state.dart:67-69,78`), so vehicles silently don't persist locally. Profile store errors are caught in `main.dart:205` but passed to Crashlytics via `_record`. |

Note: `firebase_app_check` and `firebase_remote_config` and `firebase_core` do list `windows` support in their cached pubspecs.

---

## 5. iOS / macOS / Linux Firebase Initialization Failures

`lib/main.dart:27-35`:
```dart
if (kIsWeb) {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
} else if (AppFirebaseOptions.hasOptions) {
  await Firebase.initializeApp(options: AppFirebaseOptions.android);
} else {
  await Firebase.initializeApp();
}
```

- **iOS/macOS without dart-defines:** calls bare `Firebase.initializeApp()` with `options: null`. On Apple platforms that reads `GoogleService-Info.plist` from the app bundle.
  - Verified: **neither `ios/` nor `macos/` contains `GoogleService-Info.plist`** (only `Info.plist`, `AppFrameworkInfo.plist`, workspace plists).
  - Result: init throws → caught at `main.dart:37-50` → app displays static screen: *"Firebase configuration is required. See FIREBASE_SETUP.md."* forever.
- **iOS/macOS with `FIREBASE_*` dart-defines:** `main.dart:32` passes `AppFirebaseOptions.android` (built from `lib/core/firebase/firebase_options.dart:18-24`) — i.e., **Android app ID and API key on iOS/macOS**.
- **Unused valid config:** `lib/firebase_options.dart` already defines generated `ios` (`iosBundleId: 'com.example.evApp'`), `macos`, and `windows` options in `DefaultFirebaseOptions`, but `main.dart` only reads `DefaultFirebaseOptions.currentPlatform` on web.
- **Bundle ID note:** iOS (`ios/Runner.xcodeproj/project.pbxproj`) and macOS (`macos/Runner/Configs/AppInfo.xcconfig`) use `com.example.evApp`, matching `DefaultFirebaseOptions.ios`/`macos` (`iosBundleId: 'com.example.evApp'`), and differing from Android `applicationId` (`nexoragen.com`). `firebase.json` FlutterFire config only lists `android` and `web`/`dart` outputs.
- **Linux:**
  - `lib/firebase_options.dart:31-35` throws `UnsupportedError` for Linux, though `main.dart` doesn't call `DefaultFirebaseOptions` on Linux anyway.
  - Non-web block in `main.dart` still runs Crashlytics (`main.dart:58`), App Check Android provider (`main.dart:55`), and FCM background handler (`main.dart:68`) — unsupported on Linux, and `sqflite` / `flutter_local_notifications` also lack Linux support.

---

## 6. Chrome / Web Behavior (Starts, but specific features fail)

### 6.1 Verified working
- `flutter build web --debug` compiles.
- Built app launched in headless Chrome initialized Firebase JS SDKs (`core`, `firestore`, `analytics`, `app_check`, `auth`, `messaging`, `remote_config`, `storage`) and rendered the Onboarding screen with no startup exceptions.

### 6.2 Web runtime defects & conditions
1. **Phone OTP domain / provider requirements**
   - `AuthService.verifyPhone` (`lib/core/services/auth_service.dart:9-23`) calls `verifyPhoneNumber`. In cached `firebase_auth_web` `6.5.0`, this uses `PhoneAuthProvider` + `RecaptchaVerifierFactoryWeb` (reCAPTCHA verifier).
   - Requires **Phone** provider enabled in Firebase Console for project `base-38316` and hostname in **Authorized domains**.
   - `localhost` is default; **`127.0.0.1`, LAN IPs, and custom domains are not authorized by default** → `auth/unauthorized-domain` or reCAPTCHA errors.
   - Also App Check is never activated on web (`main.dart:52` `if (!kIsWeb)`). If App Check enforcement is enabled for Auth/Firestore/Storage, web requests without App Check tokens are rejected.
2. **Web runs unsupported notification & Crashlytics error chain**
   - `main.dart:36` sets `AppFirebaseOptions.configured = true` on web too.
   - `_AppState.initState` (`main.dart:124-135`) therefore reads `messagingProvider` and calls `messaging.initialize().catchError(_record)`.
   - `MessagingService.initialize` (`lib/core/services/messaging_service.dart:54`) awaits `FlutterLocalNotificationsPlugin().initialize(...)` — unsupported on web.
   - Failure is caught by `.catchError(_record)` → `_record` (`main.dart:150-152`) calls `telemetryProvider.record` → `TelemetryService.record` (`lib/core/services/telemetry_service.dart:14-15`) → `FirebaseCrashlytics.instance.recordError` — which is **also unsupported on web**. The error handler reports errors through another unsupported plugin.
3. **Local persistence doesn't work on web**
   - `sqflite` has no web implementation:
     - Garage (`app_state.dart:53`) fails → caught at `app_state.dart:67-69` → garage is empty in memory and `_persistGarage` errors are swallowed (`app_state.dart:78`) → **vehicles do not persist across page reloads on web**.
     - Local profile (`main.dart:188-193`, `edit_profile_screen.dart:75-77`) fails → caught at `main.dart:205-206` → passed to `_record` → Crashlytics on web.
4. **Nearby stations API works now, but key is hardcoded**
   - `lib/features/nearby/views/map_screen.dart:24-27` hardcodes an Open Charge Map API key as `defaultValue` (redacted here). `run_android.ps1` / `.tool_state/nearby.json` can override via `OPEN_CHARGE_MAP_API_KEY`, but `.tool_state/` does not currently exist in the workspace.
   - Live `GET` test returned **HTTP 200** and CORS preflight allowed `x-api-key`, so API/CORS are not currently blocking web.
   - Risks:
     - Public hardcoded key can be scraped and abused → quota exhaustion/rate limiting/revocation.
     - Geolocation (`lib/features/nearby/services/location_service.dart`) needs browser permission and a secure context (`localhost` or `https://`). On failure, `nearby_view_model.dart:67-71` sets a visible error message.
     - Map tiles and trip routing (`trip_service.dart:40-42` default `https://router.project-osrm.org`) require internet access.

### 6.3 Remote Config / Startup Gate behavior (`lib/features/settings/startup_gate.dart`)
- Defaults in `config_service.dart:13-18` are safe (`maintenance_mode: false`, `minimum_version: 1.0.0`, `latest_version: 1.0.0`), and `fetchAndActivate` is wrapped in try/catch (`config_service.dart:19-23`).
- However, `setConfigSettings` and `setDefaults` (`config_service.dart:7-18`) are **not** in try/catch and are awaited before `runApp` (`main.dart:71`).
- If Remote Config values in the Firebase project are set to `maintenance_mode = true` or `minimum_version` higher than the app version (`pubspec.yaml` `1.0.0+1`), the UI intentionally blocks on maintenance/update screens.

---

## 7. App Features That Look Broken but Are Intentionally Disabled or Stubbed

### 7.1 Disabled charging / booking / rewards routes (Confirmed)
- `lib/core/routes/app_router.dart:57-70` defines `removedRoutes` and redirects all 11 to `/home` (`EvRoutes.homeShell`):
  - `connectorSelection` (`/connector-selection`)
  - `chargingMode` (`/charging-mode`)
  - `chargingTarget` (`/charging-target`)
  - `reviewStart` (`/review-start`)
  - `liveCharging` (`/live-charging`)
  - `chargingCompleted` (`/charging-completed`)
  - `slotBooking` (`/slot-booking`)
  - `slotBookingUnavailable` (`/slot-booking-unavailable`)
  - `myBookings` (`/my-bookings`)
  - `chargingHistory` (`/charging-history`)
  - `milesRewards` (`/miles-rewards`)
- `buildScreenRoutes()` (`app_router.dart:26-46`) does not register those routes at all (redirect handles them).
- Yet callers still navigate to them:
  - `lib/features/notifications/notifications_screen.dart:45` → `EvRoutes.chargingCompleted`
  - `lib/features/home/live_charging_screen.dart:75,77` → `EvRoutes.chargingCompleted` (and `LiveChargingScreen` itself is not in `buildScreenRoutes`)
  - `lib/features/home/charging_target_screen.dart:152` → flow route
  - Push notification allowlist in `lib/core/services/messaging_service.dart:38-42` permits `/my-bookings` and `/charging-history` → both redirected to `/home`.
- Effect: buttons and notification taps silently bounce the user back to Home.

### 7.2 Payments / wallet are demo stubs
- `lib/features/home/wallet_screen.dart:10-30` shows a dialog: *"Payments not connected — Wallet top-ups and charging payments are not connected yet. No money will be added or charged."*
- `lib/state/app_state.dart:31-32` hardcodes wallet balance `1450.00` and miles `2480`.
- `lib/state/app_state.dart:81+` contains hardcoded demo stations alongside nearby API results.

### 7.3 Firestore profile repository is unused and partially incompatible with rules
- `FirestoreService.ensureUser` / `updateUser` and `AppUser` (`lib/models/app_user.dart`, `lib/core/services/firestore_service.dart:11-27`) have **no callers in `lib/`** (profile UI uses `LocalProfileStore` SQLite instead).
- If wired up later:
  - `firestore.rules:11` requires `d.email == request.auth.token.get('email', '')`. Phone-only sign-in tokens have no `email` claim → `''`, so non-empty profile emails would be denied.
  - `AppUser.toMap()` includes `uid, name, email, photoUrl, phone, updatedAt` (createdAt added in `ensureUser`); rule fields otherwise align on create/update.

### 7.4 Incomplete Cloud Functions folder
- `functions/` contains **only `package-lock.json`** (~110 KB).
- Missing: `package.json` and all JS/TS entry files (`index.js`/`index.ts`).
- `firebase.json` configures only `firestore`, `storage`, and `flutter` — no `functions` section.
- Consequence: `npm ci` / `npm run build` in `functions/` fails (no `package.json`); `firebase deploy --only functions` or Functions emulator deployment has no configured target. `package-lock.json` is leftover from a removed `package.json`.

### 7.5 Outdated `README.md`
- Claims: no third-party runtime packages, demo-only auth with no backend, code under `lib/screens/`.
- Reality: Riverpod, GoRouter, Firebase Auth/Firestore/Storage/Analytics/Crashlytics/Remote Config/Messaging/App Check, `sqflite`, `flutter_map`, `geolocator`, etc.; code under `lib/features/`, `lib/core/`, `lib/providers/`.

---

## 8. Prioritized Action Plan

| Priority | Target | Action | Files involved |
|---|---|---|---|
| P0 | CI (`Games` branch) | Add `if (!mounted) return;` before `context` use after `await` (fixes exit code 1), or use `flutter analyze --no-fatal-infos` in CI | `lib/features/auth/splash_screen.dart:33`, `.github/workflows/dart.yml:38` |
| P0 | Android build on this PC | Install Android Studio + Android SDK Platform 37; set `ANDROID_HOME` and `sdk.dir` in `android/local.properties`; add platform-tools (`adb`) to PATH | Machine env, `android/local.properties` |
| P0 | Android Phone Auth | Register SHA-1 & SHA-256 for `nexoragen.com` in Firebase Console, enable Phone provider, download updated `google-services.json` with OAuth client; register App Check debug token / Play Integrity | `android/app/google-services.json`, Firebase Console |
| P1 | Notification device registration | Align written fields with rules (write `token` + `updatedAt`, or update rules to allow `identifierType` + `installationId`); wrap `onRegistered` callback body in try/catch | `lib/core/services/firestore_service.dart:32-36`, `firestore.rules:27-30`, `lib/core/services/messaging_service.dart:93-99` |
| P1 | Windows build | Enable Windows Developer Mode (symlinks); install Visual Studio with "Desktop development with C++" | System settings, VS Installer |
| P1 | Non-web platform startup | Only run Crashlytics on Android/iOS/macOS, Analytics where supported, FCM on Android/iOS/Web/macOS, and gate `MessagingService` local notifications to mobile/macOS. Don't route web/Windows plugin errors into Crashlytics. | `lib/main.dart:52-69,124-152`, `lib/core/services/telemetry_service.dart`, `lib/core/services/messaging_service.dart` |
| P1 | iOS/macOS startup | Use `DefaultFirebaseOptions.currentPlatform` (or `AppFirebaseOptions` per-platform values) instead of `AppFirebaseOptions.android`/bare `initializeApp()`; add `GoogleService-Info.plist` to Xcode projects or rely on options | `lib/main.dart:27-35`, `ios/`, `macos/` |
| P2 | Restore disabled flows (if desired) | Register intended screens in `buildScreenRoutes()` and remove unwanted entries from `removedRoutes` (or remove dead buttons/notification routes that point to them) | `lib/core/routes/app_router.dart:26-70`, `lib/features/notifications/notifications_screen.dart:45`, `lib/core/services/messaging_service.dart:38-42` |
| P2 | Security hygiene | Remove hardcoded Open Charge Map API key from source; supply via `--dart-define` / `nearby.json`; rotate exposed key | `lib/features/nearby/views/map_screen.dart:24-27` |
| P2 | Repo cleanup | Either restore `functions/package.json` + source or remove stale `functions/package-lock.json`; update `README.md` to reflect Firebase/Riverpod/GoRouter architecture | `functions/`, `firebase.json`, `README.md` |
| P3 | Web local persistence | Use `shared_preferences` / IndexedDB / web-compatible storage instead of `sqflite` when `kIsWeb` (or on desktop via `sqflite_common_ffi`) | `lib/core/services/vehicle_store.dart`, `lib/core/services/local_profile_store.dart` |

---

## 9. Suggested Commands for Verification (After Fixes)

```powershell
# Static analysis & tests
flutter analyze
flutter test

# Web
flutter build web --debug
flutter run -d chrome

# Android (after SDK installed & ANDROID_HOME / sdk.dir set)
flutter doctor -v
flutter build apk --debug

# Windows (after Developer Mode + Visual Studio C++ installed)
flutter build windows --debug
```
