# Smart Workout Tracker (Flutter + Firebase)

An adaptive workout log that tracks sessions, estimates recovery/fatigue, and surfaces simple coaching recommendations based on your recent training volume and frequency.

## What’s in this app

- **Workout logging**: Create a session, add exercises + sets, mark sets complete, and save the workout to your log.
- **Quick start flow**: Start a draft session from Home and resume it later the same day.
- **Recovery score (0–100)**: Rolling-window recovery estimate based on weekly volume + training frequency.
- **Muscle fatigue bars**: Per-muscle stress/fatigue normalization for quick “what’s cooked?” visibility.
- **Coach note**: A recommendation generated from your recovery score + muscle fatigue.
- **Progression hints**: Suggests a next working weight for an exercise based on recent success rate.
- **Stats**:
  - Personal records (max completed-set weight per exercise)
  - Weekly volume trend (bar chart)
  - Strength trend for a selected exercise (line chart)
  - Plateau watch (flags lifts with unchanged top set across recent sessions)
- **Streak tracking**: Counts consecutive training days and displays the current streak on Home.

## Screens

- **Home**: Quick start, today’s draft session, coach note, weekly summary, last workout, streak.
- **Workout**: Build a session (exercises + sets), rest timer, and finish/save.
- **Stats**: PRs, volume trend, strength trend, plateau watch.
- **Recovery**: Recovery score ring, muscle fatigue bars, weekly summary, integration placeholder.

## Tech stack

- **Flutter** (Dart SDK constraint: `^3.11.4`)
- **State management**: Riverpod (`flutter_riverpod`)
- **Backend**: Firebase
  - `firebase_core`
  - `cloud_firestore`
  - `firebase_auth` (anonymous sign-in)
- **Charts**: `fl_chart`

## Firebase integration (how the app uses the database)

At runtime the app uses **Firebase Auth + Cloud Firestore** to persist workouts and simple profile data.

- **Initialization + offline cache**: `lib/main.dart` initializes Firebase and enables Firestore offline persistence (`persistenceEnabled: true`).
- **Authentication**: `lib/main.dart` attempts `FirebaseAuth.instance.signInAnonymously()` on startup so every user has a `uid`. If Anonymous auth isn’t enabled yet, the app logs the error and continues (you’ll just see empty data / failed writes).
- **Read path (live updates)**:
  - UI watches `workoutsStreamProvider` (`lib/providers/workout_provider.dart`)
  - which calls `WorkoutRepository.watchWorkouts()` (`lib/repositories/workout_repository.dart`)
  - which subscribes to `FirestoreService.workoutsStream(uid)` (`lib/services/firestore_service.dart`)
  - Firestore query: `users/{uid}/workouts` ordered by `date` descending.
- **Write path (draft autosave + finish)**:
  - `workoutSessionProvider` (`lib/providers/workout_session_provider.dart`) debounces and calls `repo.saveWorkout(...)` while you edit a session (draft autosave).
  - When you tap **Finish**, it saves a completed workout and clears the session.
- **Profile/streak**:
  - Streak reads/writes are stored under `users/{uid}/profile/settings` via `getProfile()` / `updateProfile()` and updated after completing a workout.
- **Serialization**: `FirestoreService` converts `date` / `completedAt` to Firestore `Timestamp` on write and back to `DateTime` on read.

## Data model (high level)

The app stores per-user data in Firestore using this shape:

- `users/{uid}/workouts/{workoutId}`
  - `date`: Firestore `Timestamp`
  - `completed`: `bool`
  - `totalVolume`: `number`
  - `completedAt`: Firestore `Timestamp` (optional)
  - `exercises`: array of
    - `name`: `string`
    - `muscle`: `string` (see `MuscleGroup`)
    - `sets`: array of
      - `reps`: `number`
      - `weight`: `number`
      - `completed`: `bool`

- `users/{uid}/profile/settings`
  - `streakCount`: `number`
  - `lastWorkoutDay`: `string` in `YYYY-MM-DD` format

## Firestore security rules

This repo includes `firestore.rules` that scope access to the authenticated user:

- Reads/writes are allowed only when `request.auth.uid == userId`.

If you deploy rules, make sure **Firebase Auth is enabled** (anonymous auth recommended for local/dev use).

## Getting started

### Prerequisites

- Flutter SDK installed (`flutter --version`)
- Xcode (for iOS)
- A Firebase project (Firestore + optional Auth)

### Install dependencies

```bash
flutter pub get
```

### Firebase setup (recommended: FlutterFire CLI)

This app expects Firebase options in `lib/firebase_options.dart` and iOS config in `ios/Runner/GoogleService-Info.plist`.

1) Install and authenticate FlutterFire CLI (once):

```bash
dart pub global activate flutterfire_cli
firebase login
```

2) Configure the project from the repo root:

```bash
flutterfire configure
```

3) Enable Firebase services:

- **Cloud Firestore**: create the database (test mode is okay for first run; deploy rules after)
- **Authentication**: enable **Anonymous** sign-in (recommended)

> Note: `lib/main.dart` attempts `signInAnonymously()` at startup, but won’t crash if Anonymous auth isn’t enabled yet.

### iOS setup

From the repo root:

```bash
cd ios
pod install
cd ..
```

If Pods aren’t installed yet, ensure you have CocoaPods:

```bash
sudo gem install cocoapods
```

### Run the app

```bash
flutter run
```

## Testing

Run unit/widget tests:

```bash
flutter test
```

Included tests cover:

- `FatigueEngine` recovery scoring + normalization
- `RecommendationEngine` rest/caution logic
- `ProgressionEngine` weight suggestions

## Project structure (key files)

- **App entry**
  - `lib/main.dart`: Firebase init + anonymous sign-in + app boot
  - `lib/app.dart`: tab scaffold and navigation
- **State / data**
  - `lib/providers/`: Riverpod providers (streams, engines, session state)
  - `lib/repositories/workout_repository.dart`: repository wrapper
  - `lib/services/firestore_service.dart`: Firestore read/write mapping
- **Training logic**
  - `lib/services/fatigue_engine.dart`: rolling-window fatigue + muscle load
  - `lib/services/recommendation_engine.dart`: coach note + progression hints
  - `lib/services/plateau_detector.dart`: plateau detection (used in Stats)
- **UI**
  - `lib/screens/`: Home / Workout / Stats / Recovery screens
  - `lib/widgets/`: exercise cards, recovery card, set tile

## Troubleshooting

- **“Not signed in” / empty workouts**:
  - Ensure Firebase Auth is enabled (Anonymous is easiest for dev).
  - Confirm Firestore rules allow the signed-in user (see `firestore.rules`).

- **iOS build errors after adding Firebase**:
  - Run `pod install` in `ios/`
  - In Xcode, open `ios/Runner.xcworkspace` (not `.xcodeproj`)

- **Firestore permission denied**:
  - The rules require `request.auth != null`.
  - Verify the app is signing in (check debug console output) and that your rules are deployed to the correct project.

## Notes / roadmap

- HealthKit sync is currently a placeholder (`Recovery` screen shows availability on iOS).
- Web/Android are not configured in `DefaultFirebaseOptions` yet. To add them, rerun `flutterfire configure` and extend `lib/firebase_options.dart`.
