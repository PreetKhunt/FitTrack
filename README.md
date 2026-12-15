# FitTrack

FitTrack is an Android-first fitness and health journal built with Flutter. It combines pedometer-based activity tracking, a daily activity journal, manually entered vital readings, optional Health Connect reads, and a locally stored user profile.

> This README describes the FitTrack app at the repository root. The GitHub repository also contains a separate Flutter app in [`fitness_tracker/`](./fitness_tracker/README.md); see its README for that app's features.

## Table of contents

- [Project status](#project-status)
- [Features](#features)
- [Navigation](#navigation)
- [Screenshots](#screenshots)
- [Technology stack](#technology-stack)
- [Architecture](#architecture)
- [Activity tracking](#activity-tracking)
- [Vitals and Health Connect](#vitals-and-health-connect)
- [Data storage](#data-storage)
- [Authentication and backend](#authentication-and-backend)
- [Android permissions and privacy](#android-permissions-and-privacy)
- [Getting started](#getting-started)
- [Firebase and Google Sign-In setup](#firebase-and-google-sign-in-setup)
- [Health Connect setup](#health-connect-setup)
- [Build and install](#build-and-install)
- [Tests and analysis](#tests-and-analysis)
- [Android configuration](#android-configuration)
- [Project structure](#project-structure)
- [Known limitations](#known-limitations)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [License and author](#license-and-author)

## Project status

FitTrack is an active personal project, not a released medical product. The table below describes the current implementation in the root Flutter app; it separates working screens from saved profile preferences and features that are not built yet.

## Features

| Area | Status | What is currently implemented |
|---|---|---|
| Home | Implemented | Step count, estimated calories and distance, latest locally saved heart-rate/blood-pressure/oxygen readings, and a static motivational message. |
| Step tracking | Partial | Reads Android pedometer events after Activity Recognition permission is granted. Background operation and calendar-day rollover are not guaranteed. |
| Journal | Implemented | Shows today, yesterday, and the previous five days; displays steps, heuristic Heart Points, activity rings, and saved activities. |
| Manual activities | Implemented | Add walking, running, cycling, or manual entries with date, time, duration, steps, and calories. |
| Vitals | Implemented with limitations | Seven dashboard cards, manual entry, local history, and optional Health Connect reads. A refresh action adds sample data; it is not measured data. |
| Profile and goals | Partial | Edit profile information, daily step and weekly Heart Points goals, and bedtime/wake-up preferences. The Home screen does not use these settings to render dynamic goal progress. |
| Sleep | Not sleep tracking | The Profile screen stores a preferred bedtime and wake-up time; it does not record or analyze sleep. |
| Nutrition and cycle tracking | Not implemented | No food logging, nutrition database, menstrual-cycle records, or related dashboards. |
| Body measurements | Partial | Height and weight are profile fields only; there is no measurement history or trend chart. |
| Wearables | Partial | Health Connect can read supported records from connected data sources. There is no direct Bluetooth wearable integration or Health Connect write support. |
| Cloud data sync | Not implemented | Firebase is used for authentication only; activity, profile, and manual vital data are stored on the device. |

Calories, distance, and Heart Points are estimates, not measurements. See [Activity tracking](#activity-tracking) and [Known limitations](#known-limitations) before interpreting them.

## Navigation

The app's bottom navigation contains four tabs:

1. **Home** — step, calorie, and distance cards, plus a local vital-reading summary.
2. **Journal** — daily summaries, activity rings, past activities, and manual activity entry.
3. **Browse** — currently opens the **Vitals** dashboard; it is not a nutrition or content browser.
4. **Profile** — profile fields, saved activity goals, sleep schedule preferences, and Android Google Sign-In controls.

## Screenshots

Screenshots are not included in the repository yet. Add genuine captures of the running app here when they are available; no screenshot paths or UI images are fabricated in this README.

## Technology stack

| Technology | Use | Version / constraint |
|---|---|---|
| Flutter | Cross-platform UI toolkit; this app is Android-first | `>=3.32.0`; verified local toolchain: `3.38.5` |
| Dart | Application language | `>=3.0.0`; verified local toolchain: `3.10.4` |
| Riverpod | Step-tracking providers and stream state | `flutter_riverpod 2.6.1` |
| Pedometer | Android step-count stream | `pedometer 4.1.1` |
| Hive | Local activity, summary, and profile storage | `hive 2.2.3`, `hive_flutter 1.1.0` |
| SharedPreferences | Local JSON storage for manual vital readings | `shared_preferences 2.5.4` |
| Health Connect | Read supported health records | `health 11.1.1` |
| Firebase | Firebase initialization and authentication | `firebase_core 3.15.2`, `firebase_auth 5.7.0` |
| Google Sign-In | Android Google account sign-in | `google_sign_in 6.3.0` |
| Charts and formatting | Charts and date/number formatting | `fl_chart 0.68.0`, `intl 0.19.0` |
| Permission handling | Runtime Android Activity Recognition permission | `permission_handler 11.4.0` |
| Hive code generation | Hive adapters during development | `hive_generator 2.0.1`, `build_runner 2.4.13` |

Package versions are taken from the checked-in `pubspec.lock`. SDK minimums are taken from `pubspec.yaml`; the verified versions above describe the local development toolchain, not a guarantee for every machine.

## Architecture

```mermaid
flowchart TD
    Startup["Flutter app startup"] --> FirebaseCore["Firebase Core"]
    Startup --> HiveInit["Hive initialization"]
    Startup --> Providers["Riverpod ProviderScope"]

    Home["Home / Journal"] --> StepService["StepTrackingService"]
    StepService --> Pedometer["Android Pedometer stream"]
    StepService --> ActivityRepo["ActivityRepository"]
    ActivityRepo --> Hive["Hive: activities, summaries, profile"]

    Vitals["Vitals dashboard"] --> HealthService["HealthConnectService"]
    HealthService --> HealthConnect["Android Health Connect"]
    Vitals --> VitalsService["VitalsService"]
    VitalsService --> Preferences["SharedPreferences JSON"]

    Profile["Profile"] --> AuthService["GoogleAuthService"]
    AuthService --> Google["Google Sign-In"]
    AuthService --> FirebaseAuth["Firebase Authentication"]
```

The app has no custom web API or cloud database. Firebase Authentication does not synchronize local activity, profile, or manual vital records.

## Activity tracking

`StepTrackingService` subscribes to `Pedometer.stepCountStream` after Android's Activity Recognition permission is granted. It uses the first event it receives as a baseline, then calculates the displayed count as the difference between the current sensor total and that baseline.

The current estimates are:

| Value | Calculation | Notes |
|---|---|---|
| Distance | `steps * 0.0008 km` | Approximation; not GPS-measured. |
| Calories | `steps * 0.04` | Approximation used as the default activity calorie value. |
| Heart Points | `round(distance * 2)` | Heuristic, not derived from measured heart rate or exercise intensity. |

The service checks for an automatic walking activity when another 50 steps have arrived. It saves a segment only if at least two minutes have elapsed since that segment started, then starts a new segment. The Journal's manual-entry form supports walking, running, cycling, and manual activity types; it does not provide GPS route recording.

The first-event baseline is not a midnight reset. It is re-established when the tracking service starts again, and the app does not configure a dedicated Android foreground/background tracking service. See [Known limitations](#known-limitations).

## Vitals and Health Connect

The Vitals dashboard requests read access to supported Health Connect data and prefers the latest available Health Connect reading. If it has no reading for a metric, the dashboard falls back to a manually stored local reading. Health Connect data is queried on demand; the app does not write readings back to Health Connect.

| Metric | Health Connect support | Manual entry and dashboard status |
|---|---|---|
| Heart rate | Reads heart-rate records | Manual entry and dashboard card; detail screen available. |
| Resting heart rate | Permission and read method exist | Model/form supports the type, but there is no resting-heart-rate dashboard card. |
| Blood pressure | Reads systolic and diastolic records | Manual form requires both values; dashboard card. |
| Blood oxygen (SpO2) | Reads oxygen-saturation records | Manual entry and dashboard card. |
| Blood glucose | Reads glucose records | Manual entry includes fasting/post-meal selection; dashboard card and detail screen. |
| Body temperature | Reads temperature records | Manual entry supports Celsius/Fahrenheit selection; dashboard card and detail screen. |
| Respiratory rate | Reads respiratory-rate records | Manual entry and dashboard card/detail screen. |
| Heart-rate variability (HRV) | Reads HRV SDNN records; history query is available | Manual entry and dashboard card/detail screen. |
| Steps | Health Connect step-query helper exists | The active Home counter uses the Android pedometer stream instead. |

Health Connect lookups cover a recent seven-day window for the latest readings. Data appears only if a connected app or device has written a compatible record and the user grants access. FitTrack does not directly measure blood pressure, glucose, temperature, or the other vital signs using phone hardware.

The Vitals screen's refresh icon generates **sample/demo readings** for heart rate, blood pressure, and blood oxygen and saves them locally. Do not treat generated values as measurements. Manual entries can include a timestamp and notes; blood pressure also has a diastolic value, glucose has a measurement type, and temperature has a unit selection.

FitTrack is not a medical device and does not diagnose, treat, or prevent any condition. Do not use estimates or manually entered readings as a substitute for clinical advice.

## Data storage

| Data | Local storage | Scope |
|---|---|---|
| Activities | Hive box `activities` | Activity records keyed by activity ID. |
| Daily summaries | Hive box `daily_summaries` | Daily step, distance, Heart Point, and activity-ID summary. |
| Profile and preferences | Hive box `profiles`, key `profile` | Profile fields, goals, and preferred sleep schedule. |
| Manual vital readings | SharedPreferences key `vital_readings` | JSON-encoded readings, including optional notes and metric-specific fields. |
| Google account | Firebase Authentication | Sign-in identity; this does not sync the local health/activity data. |

Activity, summary, and profile data use Hive adapters (type IDs 1–4). Manual vital readings use SharedPreferences, not Hive. Health Connect readings are read from Health Connect and are not uploaded to a FitTrack backend.

## Authentication and backend

The Profile screen offers Google Sign-In on Android. The sign-in service exchanges the Google credential with Firebase Authentication; the app also supports signing out and reading the current Firebase user.

- Google Sign-In is implemented for Android only.
- There is no email/password sign-in screen, account-deletion flow, or custom backend API.
- Profile fields are stored locally in Hive; signing into Firebase does not cloud-sync them.
- Firebase initialization uses generated platform options in `lib/firebase_options.dart`. Firebase configuration and OAuth setup must match the developer's Firebase project.

## Android permissions and privacy

The Android manifest declares `ACTIVITY_RECOGNITION` and Health Connect read permissions for steps, heart rate, resting heart rate, blood pressure, oxygen saturation, glucose, body temperature, respiratory rate, and HRV. The app does not declare Health Connect write permissions. Internet access is present in the Android build manifests for network-dependent functionality such as Firebase authentication.

Permissions are requested at runtime where required. Health Connect access is user-granted and read-only. App activity/profile/vital records described above are stored locally; uninstalling the app or clearing its storage can remove that local data. Firebase authentication sends sign-in information to Google/Firebase under their respective policies.

Do not put private OAuth client secrets, release keystores, signing passwords, or other credentials in this README or commit them to source control.

## Getting started

### Prerequisites

- Flutter SDK `3.32.0` or newer and a compatible Dart SDK.
- Android Studio or Android SDK command-line tools.
- JDK 17 or newer for the Android Gradle Plugin.
- Android device or emulator with API level 26 or newer.
- For Google Sign-In, a Firebase project configured as described below.
- For Health Connect data, a compatible Android device, Health Connect availability, and a source app/device that has written health records.

### Run locally

```bash
git clone https://github.com/PreetKhunt/FitTrack.git
cd FitTrack
flutter pub get
flutter run
```

Grant Activity Recognition permission when prompted. Firebase-dependent sign-in requires valid project configuration; the app can start without successful Firebase initialization, but authentication will not be available.

## Firebase and Google Sign-In setup

1. Create or select a Firebase project and register an Android app using the configured Android `applicationId`: `com.example.fittrack`.
2. Enable the **Google** provider under Firebase Authentication sign-in providers.
3. Add the SHA-1 certificate fingerprints for the signing keys you use (debug and, if configured, release) to the Android app in Firebase Console.
4. Configure the Android OAuth client and any required web client in the associated Google Cloud project.
5. If using a different Firebase project, regenerate the Flutter platform options with FlutterFire CLI (`flutterfire configure`) and keep any private credentials out of the repository.
6. Rebuild and test Google Sign-In on an Android device.

To display Android signing fingerprints, run the Gradle signing report:

```powershell
cd android
.\gradlew.bat signingReport
```

On macOS/Linux, run `./gradlew signingReport` from the `android` directory. Never publish private signing keys or signing passwords. The current release build configuration uses the debug signing configuration; set up a private release/upload key before distributing a production build.

## Health Connect setup

1. Use a supported Android device and install/update Health Connect if the device requires a separate Health Connect app.
2. Have a compatible health app or wearable write records to Health Connect.
3. Open FitTrack's **Browse** (Vitals) tab and grant the requested read permissions using the Health Connect permission screen.
4. Return to the dashboard. Metrics without available source records may show “No data yet”; use manual entry when appropriate.

Granting permission does not create readings. The app reads available records; it does not write or import them into another cloud service.

## Build and install

From the repository root, create a release APK:

```bash
flutter pub get
flutter build apk --release
```

Expected output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

To build an Android App Bundle for Play distribution:

```bash
flutter build appbundle --release
```

Expected output:

```text
build/app/outputs/bundle/release/app-release.aab
```

To install a locally built APK on a connected device with ADB:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Build outputs are generated locally and are not prebuilt downloads in this repository. Before publishing, replace the debug signing configuration with a protected release/upload key and verify the Firebase OAuth fingerprints for that key.

## Tests and analysis

Run the project's static analysis and Flutter tests from the repository root:

```bash
flutter analyze
flutter test
```

For Android device/emulator diagnostics, run:

```bash
flutter doctor -v
```

## Android configuration

| Setting | Configured value |
|---|---|
| Android application ID | `com.example.fittrack` |
| Android namespace | `com.fittrack.fittrack` |
| Minimum / target / compile SDK | 26 / 36 / 36 |
| Android Gradle Plugin | 8.6.0 |
| Gradle wrapper | 8.14 |
| Kotlin Gradle plugin | 2.2.20 |
| Java/Kotlin bytecode target | 1.8 |
| NDK | Flutter-managed `flutter.ndkVersion`; the verified Flutter 3.38.5 SDK resolves this to `28.2.13676358` |
| Android release signing | Debug signing configuration currently selected; not production-ready |
| Minification / resource shrinking | Disabled for release |

The application ID and namespace are different. Firebase Android registration and OAuth configuration must use the application ID, `com.example.fittrack`. Change and verify these values deliberately before publishing under a different package name.

## Project structure

```text
FitTrack/
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       └── kotlin/com/fittrack/fittrack/MainActivity.kt
├── assets/
│   └── icon/                  # Icon instructions; no screenshots included
├── fitness_tracker/           # Separate Flutter project in the GitHub repository
├── lib/
│   ├── main.dart              # App startup, tab navigation, Home
│   ├── firebase_options.dart  # Generated Firebase platform options
│   ├── models/
│   │   ├── activity.dart
│   │   ├── daily_summary.dart
│   │   ├── user_profile.dart
│   │   └── vital_reading.dart
│   ├── screens/
│   │   ├── journal_screen.dart
│   │   ├── profile_screen_new.dart
│   │   ├── vitals_dashboard_screen.dart
│   │   └── *_detail_screen.dart
│   ├── services/
│   │   ├── activity_repository.dart
│   │   ├── google_auth_service.dart
│   │   ├── health_connect_service.dart
│   │   ├── step_tracking_service.dart
│   │   └── vitals_service.dart
│   └── widgets/
│       ├── activity_ring.dart
│       └── add_vital_reading_sheet.dart
├── test/                      # Flutter tests
├── pubspec.yaml
├── pubspec.lock
├── LICENSE
└── README.md
```

`main.dart` is the active app entry point. The repository also contains older or alternate screen/source files; the navigation described above reflects the screens currently wired into the main app.

## Known limitations

- Step counts use a baseline from the first pedometer event after tracking starts. The baseline is not reset at midnight, so a process/service restart can affect what the app displays as “today.”
- No dedicated Android foreground service is configured; reliable background step tracking is not promised.
- Distance, calories, and Heart Points use fixed estimates. Heart Points are not based on heart-rate intensity.
- Profile goals are editable, but the Journal ring uses fixed 10,000-step and 30-point targets; the Home screen does not show dynamic goal progress.
- Health Connect is read-only and depends on records supplied by other apps/devices. The resting-heart-rate reader exists, but that metric is not displayed as a dashboard card.
- The refresh action adds demo vital readings. Treat them as sample data, not sensor readings.
- Sleep schedule preferences are not sleep monitoring; nutrition, cycle tracking, and body-measurement history are not implemented.
- Google Sign-In is Android-only. Firebase is not a database or synchronization backend in this project.
- The configured release signing key is the debug key; production distribution requires release signing setup.

## Roadmap

The following are possible future improvements, not current features:

- Reliable daily step rollover and a properly managed background/foreground tracking mode.
- Use profile goals consistently in Home and Journal progress.
- Add real screenshots, broader widget/service tests, and a documented production signing workflow.
- Improve Health Connect history integration and support additional verified wearable sources.
- Add optional sleep tracking, nutrition logging, cycle tracking, and body-measurement history.
- Add an authenticated cloud data backend only if synchronization is intentionally designed and privacy-reviewed.

## Contributing

Issues and pull requests are welcome. Before opening a pull request:

1. Keep changes focused and describe user-visible behavior.
2. Run `flutter analyze` and `flutter test`.
3. Do not include generated build outputs, private Firebase/OAuth credentials, signing keys, or personal health data.
4. Update this README when the implemented features, setup steps, or build configuration change.

## License and author

FitTrack is distributed under the [MIT License](LICENSE).

Created by [Preet Khunt](https://github.com/PreetKhunt). The repository's second Flutter app is documented in [`fitness_tracker/README.md`](./fitness_tracker/README.md).