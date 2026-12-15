# Fitness Tracker

A Flutter fitness-tracking app for Android. It reads step updates from the
device pedometer, summarizes activity, and stores profile and activity data
locally on the device.

## Features

- Live step updates from the Android pedometer.
- Automatic walking-session detection and activity history.
- Home screen summaries for steps, estimated calories, distance, and movement.
- Journal grouped by day, with activity details and summary rings.
- Editable profile, activity goals, and sleep schedule.
- Local persistence for activities, daily summaries, and profile data.

### Estimates

The app uses simple estimates rather than medical-grade measurements:

- Calories: `steps * 0.04`
- Distance: `steps * 0.0008 km`
- Heart points: estimated from the detected activity pace and duration.

## Frontend and data layer

The frontend is a Flutter Material app. Riverpod exposes the step and activity
streams to the screens. `StepTrackingService` reads the Android pedometer and
detects walking sessions. `ActivityRepository` stores activity, profile, and
daily-summary records in Hive boxes on the device.

```text
Android pedometer
        |
        v
StepTrackingService -- steps stream --> Riverpod --> Home screen
        |
        +-- detected activity --> ActivityRepository --> Hive
                                                   |
                                                   v
                                         Journal and profile data
```

### Backend and privacy

This project currently has **no remote backend, API, login, or cloud sync**.
The Hive database is local to the app installation. The app requests Android's
physical-activity permission so it can read step data. Uninstalling or clearing
the app's data may remove locally stored records.

## Project structure

```text
fitness_tracker/
├── android/
│   ├── app/
│   │   ├── build.gradle.kts
│   │   └── src/main/                 # Android manifest, launcher activity, resources
│   ├── gradle/wrapper/               # Gradle wrapper configuration
│   ├── build.gradle.kts              # Android build output and repository configuration
│   └── settings.gradle.kts           # Flutter, Android, and Kotlin Gradle plugins
├── lib/
│   ├── main.dart                     # App entry point, Riverpod providers, home screen
│   ├── models/
│   │   ├── activity.dart             # Activity and activity-type models
│   │   ├── activity.g.dart           # Generated Hive adapter
│   │   ├── daily_summary.dart        # Daily activity summary model
│   │   ├── daily_summary.g.dart      # Generated Hive adapter
│   │   ├── user_profile.dart         # Profile and goal model
│   │   └── user_profile.g.dart       # Generated Hive adapter
│   ├── screens/
│   │   ├── journal_screen.dart       # Activity journal
│   │   └── profile_screen.dart       # Profile, goals, and sleep schedule
│   ├── services/
│   │   ├── activity_repository.dart  # Hive persistence and summaries
│   │   └── step_tracking_service.dart # Pedometer stream and session detection
│   └── widgets/
│       └── activity_ring.dart        # Reusable circular progress indicator
├── test/
│   └── widget_test.dart              # App startup and screen smoke test
├── web/                              # Flutter web scaffold
├── analysis_options.yaml             # Dart analyzer and lint configuration
├── pubspec.yaml                      # App metadata and dependencies
├── pubspec.lock                      # Resolved Dart package versions
└── README.md
```

Hive adapter files ending in `.g.dart` are generated. When changing a Hive
model, regenerate adapters with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Requirements

- Flutter SDK and Dart SDK. The project was validated with Flutter 3.38.5 and
  Dart 3.10.4.
- Android Studio or Android SDK command-line tools.
- JDK 17 for the Android Gradle build.
- An Android device with a step counter; emulator sensor support varies.

The web directory is the standard Flutter web scaffold; step tracking depends
on the Android pedometer plugin and is intended for Android devices.

## Run locally

From the project root:

```bash
flutter pub get
flutter run
```

Grant the physical-activity permission when Android prompts for it. If the
permission is denied, step updates will not be available.

## Checks

```bash
flutter analyze
flutter test
```

## Build the Android APK

```bash
flutter build apk --release
```

Flutter writes the APK to:

```text
build/app/outputs/flutter-apk/app-release.apk
```

On the current development machine, the full path is:

```text
D:\preet\fitness_tracker\build\app\outputs\flutter-apk\app-release.apk
```

The APK is a generated build artifact and is excluded from source control by
`.gitignore`. The current Gradle release configuration uses the debug signing
key, which is suitable for local testing only. Configure a private release
signing key before publishing the app.

## Dependencies

- `flutter_riverpod` for app state and streams.
- `pedometer` and `permission_handler` for Android step tracking and permission.
- `hive` and `hive_flutter` for local persistence.
- `intl` for date and time formatting.
- `path_provider` for platform storage paths.
