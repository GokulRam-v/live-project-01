# Android Firebase setup

The Android application ID is currently `nexoragen.com`, matching the supplied
Firebase configuration. Choose the final
Play Store application ID before registering the production app. Update
`applicationId` in `android/app/build.gradle.kts` if it changes.

## Connect a project

1. Create or select a Firebase project and register the Android app using the
   exact application ID. Download its `google-services.json` into
   `android/app/`. The Gradle Google Services and Crashlytics plugins are
   applied when that file exists. Firebase initializes from the generated
   Android resources.
2. In Firebase Authentication, enable Phone. Add the SHA-1
   and SHA-256 fingerprints for each debug, upload and Play app-signing key.
   Download the updated JSON after adding fingerprints. Configure SMS region
   policy and review quotas and billing. Use fictional test phone numbers in
   the console for testing without sending SMS.
3. Create Firestore and Cloud Storage in the desired region. Deploy the included
   rules and indexes to the intended project using the Firebase CLI:

   ```sh
   firebase deploy --only firestore:rules,firestore:indexes,storage --project PROJECT_ID
   ```

4. Register the Android app with App Check using Play Integrity. Register the
   debug token printed in development logs in the Firebase console. Monitor
   metrics before enabling enforcement for Firestore, Storage and other
   supported products.
5. Enable Analytics and Crashlytics in the Firebase console. Configure Remote
   Config parameters `maintenance_mode` (Boolean), `latest_version` and
   `minimum_version` (String release versions such as `1.0.0`), and
   `welcome_message` (String). The app has offline defaults.
6. Configure a trusted server to send FCM messages using Firebase Installation
   IDs (FIDs), which are stored under `users/{uid}/devices` with
   `identifierType: fid`. Include a notification payload for background
   display and an optional data field `route` with one of `/notifications`,
   `/my-bookings`, or `/charging-history`. Never put server credentials in
   the app.

Alternatively, Firebase's public Android options can be supplied with
`--dart-define` values `FIREBASE_API_KEY`, `FIREBASE_APP_ID`,
`FIREBASE_PROJECT_ID`, `FIREBASE_SENDER_ID`, and
`FIREBASE_STORAGE_BUCKET`. For Android release symbol processing and
Google Services resources, the JSON file is still recommended.

## Build and release

On Windows, run the app with the project-local Gradle cache if the global
cache fails to extract Android libraries.

```powershell
.\run_android.ps1 -DeviceId YD4LV4ZHUO5HZ9WS
```

The first run may download Gradle dependencies. The script restores the
previous `GRADLE_USER_HOME` after Flutter exits.

Run `flutter pub get`, `flutter analyze`, and `flutter test`. Test phone
sign-in, SMS verification, image uploads, notification taps,
and account deletion on a physical Android device against a staging project.

Create an upload keystore and an untracked `android/key.properties` containing
the following values. Paths are relative to `android/` unless absolute.

```properties
storeFile=/secure/path/upload-key.jks
storePassword=...
keyAlias=...
keyPassword=...
```

Build with `flutter build appbundle --release`. Keep the keystore and passwords
outside source control. Register the Play app-signing fingerprints in Firebase.
Review Play Console data safety, privacy policy, notification permission and
account deletion requirements before publishing.

## Scope

The existing station inventory, bookings, charging sessions, rewards and
payments are local demonstration data. Connect these to trusted production
services before enabling real charging or payments. Account deletion currently
removes the app-owned profile, device records and uploaded images from the
client. For production at scale, add a trusted deletion workflow with retries
and retention handling for any additional server-side records.
