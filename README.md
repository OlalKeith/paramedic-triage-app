# Paramedic Triage Intake

A Flutter application for capturing patient triage information in the field. The app is offline-first: every record is saved locally immediately and automatically synchronized when connectivity is available again.

Demo video: [Loom demo](https://www.loom.com/share/a5c88622be0749cebf506ab44dd478e5)

## Architecture

```
          UI (TriageFormScreen)
               │
               ▼
        Riverpod State
     (TriageRecordsNotifier)
               │
               ▼
        TriageRepository
         │            │
         ▼            ▼
       Hive       SyncQueueService
    (local box)         │
         ▲              ▼
         └────── MockApiService
              (fake POST /api/v1/triage)
```

The UI only interacts with Riverpod. It never talks directly to Hive or the network. The repository handles persistence, while the sync service is responsible for uploading pending records. This separation keeps the UI focused on presentation and makes the storage or sync implementation easy to change without affecting the screens.

## Offline strategy

The main requirement is simple: never lose a triage record because the device is offline.

Every submission follows the same flow:

```
Submit
  │
  ▼
Save to Hive immediately
  │
  ▼
Attempt upload
  │
  ├── Success → mark record as synced
  └── Failure → keep record as pending
```

The app does not check connectivity before saving. A device may report that it is online while the API is still unreachable. Instead, every record is written to local storage first, then an upload is attempted. If the request fails for any reason, the record remains pending and is retried later.

Pending records are retried:

* immediately after a failed upload
* when `connectivity_plus` reports connectivity has been restored
* when the app returns to the foreground (`AppLifecycleState.resumed`)

This approach treats the upload itself as the source of truth instead of relying on connectivity status alone.

## Why Flutter

I chose Flutter because:

* I already have production experience with Flutter, so I could spend more time solving the offline workflow.
* Hive provides lightweight local persistence and integrates cleanly with Flutter.
* Riverpod keeps the UI, state management, and persistence clearly separated with minimal boilerplate.

### Trade-offs

Flutter was the right choice for this assessment, but React Native also has strengths.

* React Native has a larger JavaScript developer ecosystem.
* Flutter applications generally produce larger binaries, although that is not significant for an application of this size. etc

## Project structure

```
lib/
  models/          TriageRecord + manual Hive adapter
  repositories/    Data persistence
  services/        MockApiService, SyncQueueService
  providers/       Riverpod providers and state
  screens/         TriageFormScreen
  widgets/         Reusable UI components

test/
  triage_repository_test.dart
  sync_queue_service_test.dart
```

The Hive adapter is implemented manually rather than using `build_runner`. This removes the code generation step.

## Setup

Requirements:

* Flutter SDK
* Android SDK
* Physical Android device with USB debugging enabled (or an emulator)

Install dependencies:

```bash
flutter pub get
```

Confirm the device is available:

```bash
flutter devices
```

Run the application:

```bash
flutter run -d <device-id>
```

Run tests:

```bash
flutter test
```

## Demo

Demo video: [Loom demo](https://www.loom.com/share/a5c88622be0749cebf506ab44dd478e5) 

1. Enable airplane mode.
2. Submit a triage record.
3. Verify the record is saved immediately.
4. Disable airplane mode.
5. The app automatically retries pending uploads until the record is synchronized.

## Known limitations

* The API is mocked. In a production system this would be replaced with a real backend.
* Pending records are uploaded individually. Batch uploads would reduce network requests in production.
* The retry strategy is intentionally simple. A production implementation would likely use exponential backoff and server-driven retry policies.

