# FitTrack

FitTrack is a Flutter app for tracking daily movement and keeping a personal journal of activities and health readings. It brings step counts, activity summaries, and vital metrics together in one place.

## Features

- **Live step tracking** using the device pedometer, with activity-recognition permission.
- **Daily activity summary** with step count, estimated calories, and estimated distance.
- **Activity journal** with daily summaries, recent activity history, and manual activity entry.
- **Vitals dashboard** for viewing readings such as heart rate, blood pressure, blood oxygen, blood glucose, body temperature, respiratory rate, and heart-rate variability.
- **Manual vital entry** and detailed history screens for selected metrics.
- **Health Connect integration on Android** to read health data after the user grants access.
- **Local persistence** for activity summaries, profile data, and manually recorded vitals.

> FitTrack is a personal tracking tool, not a medical device. Health readings and estimates should not be used for diagnosis or treatment.

## Getting started

### Requirements

- Flutter SDK 3.32 or newer
- Dart 3.0 or newer
- Android Studio or another Flutter-compatible IDE
- An Android device or emulator; a physical device is recommended for pedometer testing

### Run locally

```bash
git clone https://github.com/PreetKhunt/FitTrack.git
cd FitTrack
flutter pub get
flutter run
```

For step tracking, grant the app's **Physical activity** permission when prompted. Sensor availability and background step behavior depend on the device and operating system.

## Health data and sign-in setup

- On Android, Health Connect data is optional. Install/configure Health Connect as needed, then grant FitTrack access from the Vitals screen. Available readings depend on the health sources connected to the device.
- Firebase is initialized at startup. Configure Firebase for the platforms you intend to run and keep platform configuration files and signing credentials out of public commits when they contain private project information.
- Google Sign-In in the current implementation is supported on Android only. Other platforms should use the available Firebase authentication options.

## Tech stack

- **Flutter / Dart** for the cross-platform application
- **Riverpod** for step-tracking state and providers
- **Pedometer** and **permission_handler** for sensor access and permission requests
- **Hive** for activity, daily-summary, and profile storage
- **SharedPreferences** for vital-reading storage
- **Health** package for Health Connect data access
- **Firebase Core / Firebase Auth / Google Sign-In** for Firebase setup and Android Google authentication

## Project layout

```text
lib/
├── main.dart             # App initialization and bottom navigation
├── models/               # Activity, daily summary, profile, and vital models
├── screens/              # Home, journal, profile, and vitals screens
├── services/             # Step tracking, persistence, auth, and health data
└── widgets/              # Reusable activity and vital UI
android/                  # Android app and Health Connect permissions
ios/                      # iOS runner
test/                     # Flutter tests
```

## Additional app

This repository also contains a separate Flutter app in
[`fitness_tracker/`](fitness_tracker/README.md). It is an Android-focused
step-tracking app with local Hive storage; its setup, architecture, and APK
instructions are documented in that folder's README.

To run it from the repository root:

```bash
cd fitness_tracker
flutter pub get
flutter run
```

## Notes

- Calorie and distance figures are estimates derived from steps; they are not measured values.
- Health Connect readings require compatible data sources and explicit user permission. FitTrack may show no reading when no source has supplied data.
- The app requests Android activity-recognition permission to access step counting.

## Useful commands

```bash
flutter pub get
flutter analyze
flutter test
```

## License

See [LICENSE](LICENSE).
