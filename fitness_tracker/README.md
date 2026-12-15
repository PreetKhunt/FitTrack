# Fitness Tracker

Fitness Tracker is a Flutter app for Android that turns pedometer updates into
walking sessions, activity summaries, and a local activity journal. Users can
also maintain a profile, set activity goals, and record a preferred sleep
schedule.

> This is a personal activity-tracking project, not a medical device. Its
> calorie, distance, and heart-point values are estimates and are not intended
> for diagnosis or treatment.

## Contents

- [Features](#features)
- [Screens and navigation](#screens-and-navigation)
- [How step tracking works](#how-step-tracking-works)
- [Metrics and implementation notes](#metrics-and-implementation-notes)
- [Architecture and data storage](#architecture-and-data-storage)
- [Project structure](#project-structure)
- [Requirements and setup](#requirements-and-setup)
- [Run, test, and build](#run-test-and-build)
- [Privacy and current limitations](#privacy-and-current-limitations)

## Features

- Live step updates from the device pedometer.
- Automatic walking-session detection and activity records.
- Home dashboard with step and heart-point rings, estimated calories and
  distance, move minutes, personal goals, and a weekly summary.
- Journal with daily activity summaries and individual walking sessions.
- Editable personal profile, date of birth, height, weight, gender, step goal,
  heart-point goal, and sleep schedule.
- Local persistence for activities, daily summaries, and profile information.

## Screens and navigation

- **Home:** Displays the current pedometer step value, progress toward the
  profile's daily step goal, heart points, estimated calories and distance,
  move minutes, and weekly totals.
- **Journal:** Shows recorded sessions for today, yesterday, and the previous
  five calendar days when data is available. Session cards include the label,
  start time, steps, duration, distance, and heart points.
- **Profile:** Edits personal details, goals, and bedtime/wake-up preferences.
  Changes are saved to the local Hive database.
- **Activity rings:** A reusable `CustomPainter` widget draws circular progress
  indicators. Progress is clamped between 0 and 100 percent.

The profile is opened from the avatar in the Home app bar. The Journal is
opened from the bottom navigation bar.

## How step tracking works

1. On startup, `FitnessScreen` initializes `StepTrackingService`.
2. The service requests Android's physical-activity permission and subscribes
   to `Pedometer.stepCountStream`.
3. Each sensor event is emitted through a Riverpod stream provider to update
   the Home screen.
4. A positive increase in the sensor count starts or continues a walking
   session. Every increase restarts a two-minute inactivity timer.
5. After two minutes without another increase, the session ends. It is saved
   only when it contains more than 10 steps.
6. The activity stream is listened to by the Home screen, which sends finished
   sessions to `ActivityRepository`. The repository stores the activity and
   refreshes that date's summary.

Sessions are detected automatically; the current UI does not provide manual
activity entry.

## Metrics and implementation notes

### Estimates

Activity metrics are intentionally simple:

- **Calories:** `steps * 0.04`
- **Distance:** `steps * 0.0008 km`
- **Heart points:** if the session pace is over 100 steps per minute, the
  session receives one point per minute; otherwise it receives approximately
  half a point per minute, rounded to an integer.
- **Duration:** elapsed minutes between the session's start and end times.

These are heuristic estimates. Calories are based only on step count; profile
weight, age, and other personal details do not currently adjust the formula.
The session end time is recorded after the two-minute inactivity timeout, so
the reported duration includes that timeout.

### Live steps and saved summaries

The Home screen's step, calorie, and distance figures are calculated from the
latest pedometer value. Move minutes and heart points come from saved walking
sessions. Journal and weekly summaries also aggregate saved sessions, not every
live sensor update. As a result, live Home values and journal totals may differ.

The app currently displays the pedometer value directly and does not normalize
it to a midnight-reset daily baseline. Step-counter behavior can vary by device
and operating system.

### Weekly period

The weekly summary query covers the current Monday-to-Sunday calendar week.
Although the dashboard label says "last 7 days," it is not a rolling seven-day
window.

## Architecture and data storage

The UI is built with Flutter Material. Riverpod exposes the step and activity
streams to the screens, while `ActivityRepository` is responsible for local
storage and summary aggregation.

```text
Android pedometer
        |
        v
StepTrackingService
        |
        +-- step stream --> Riverpod --> Home dashboard
        |
        +-- activity stream --> Riverpod listener
                                  |
                                  v
                         ActivityRepository
                                  |
                                  v
                                Hive
                         /        |        \
                 Activities   Profile   Daily summaries
                    |             |             |
                 Journal      Profile screen   Home/Journal
```

### Hive boxes and models

`ActivityRepository.initialize()` initializes Hive, registers the generated
adapters, and opens three boxes:

- **`activities`** — `Activity` records keyed by activity ID. Each record stores
  start/end time, steps, type, label, and heart points. Calories, distance, and
  duration are derived from the record.
- **`profile`** — one `UserProfile` stored under the key `user`. It includes
  name, date of birth, age, gender, height, weight, goals, and sleep times.
- **`summaries`** — `DailySummary` records keyed by `YYYY-MM-DD`. Each summary
  contains totals for steps, active minutes, distance, calories, and heart
  points.

Daily summaries are recalculated from saved activities for the activity's
start date. They are not uploaded or synchronized to a server.

## Project structure

```text
fitness_tracker/
├── android/
│   ├── app/
│   │   ├── build.gradle.kts          # Android app, SDK, and signing configuration
│   │   └── src/main/                 # Manifest, Kotlin launcher, and Android resources
│   ├── gradle/wrapper/               # Gradle wrapper
│   ├── build.gradle.kts              # Android build configuration
│   └── settings.gradle.kts           # Flutter, Android, and Kotlin plugins
├── lib/
│   ├── main.dart                     # App startup, providers, Home dashboard
│   ├── models/
│   │   ├── activity.dart             # Activity model and derived metrics
│   │   ├── activity.g.dart           # Generated Hive adapter
│   │   ├── daily_summary.dart        # Daily totals model
│   │   ├── daily_summary.g.dart     # Generated Hive adapter
│   │   ├── user_profile.dart         # Profile and goal model
│   │   └── user_profile.g.dart       # Generated Hive adapter
│   ├── screens/
│   │   ├── journal_screen.dart       # Recent days and activity cards
│   │   └── profile_screen.dart       # Profile, goals, and sleep schedule
│   ├── services/
│   │   ├── activity_repository.dart  # Hive access and daily aggregation
│   │   └── step_tracking_service.dart # Pedometer permission and session detection
│   └── widgets/
│       └── activity_ring.dart        # Circular progress painter
├── test/
│   └── widget_test.dart              # Home screen startup smoke test
├── web/                              # Flutter web scaffold
├── analysis_options.yaml             # Dart lint configuration
├── pubspec.yaml                      # Dependencies and SDK constraints
├── pubspec.lock                      # Resolved dependency versions
└── README.md
```

Hive adapter files ending in `.g.dart` are generated. After changing a Hive
model, regenerate adapters from the project root:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Requirements and setup

- Flutter SDK and Dart SDK. The project was validated with Flutter 3.38.5 and
  Dart 3.10.4.
- Android Studio or Android SDK command-line tools.
- JDK 17 for the Android Gradle build.
- An Android device with a step counter. Emulator sensor support varies.

The Android manifest declares `ACTIVITY_RECOGNITION`, and the app requests
physical-activity permission at runtime. The `web/` directory is the standard
Flutter scaffold; pedometer tracking is intended for Android and is not
implemented for web.

From the project directory:

```bash
flutter pub get
flutter doctor
```

## Run, test, and build

Run on a connected Android device or configured emulator:

```bash
flutter run
```

Run the analyzer and widget tests:

```bash
flutter analyze
flutter test
```

Build a release APK:

```bash
flutter build apk --release
```

The generated APK is written to:

```text
build/app/outputs/flutter-apk/app-release.apk
```

On the current development machine, the full path is:

```text
D:\preet\fitness_tracker\build\app\outputs\flutter-apk\app-release.apk
```

The APK is a generated build artifact and is excluded from source control by
`.gitignore`. The current Android application ID is
`com.example.fitness_tracker`. The release build currently uses the debug
signing key, which is suitable for local testing only. Configure a private
release signing key and a production application ID before publishing.

## Privacy and current limitations

- There is no remote backend, API, account system, or cloud sync. Profile,
  activity, and summary data stay in the app's local Hive database.
- Android physical-activity permission is required for step updates. If it is
  denied or the device has no compatible sensor, tracking will not work.
- A journal entry appears after a detected session ends; it is not created
  immediately when walking starts.
- Step, calorie, and distance values are estimates and may not match the
  session-derived journal totals.
- Clearing app storage or uninstalling the app may remove locally stored data.
- This project is not a medical device and should not be used to make health
  decisions.

## Dependencies

- `flutter_riverpod` — state management and sensor streams.
- `pedometer` — device step-count stream.
- `permission_handler` — Android activity-recognition permission.
- `hive` and `hive_flutter` — local typed storage.
- `intl` — date and time formatting in the Journal.
- `path_provider` — platform storage paths.
