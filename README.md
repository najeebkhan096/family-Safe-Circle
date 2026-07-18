# FamilySafeCircle

Premium family safety app — live map, geofence alerts, SOS, trips, and circle chat.

## Architecture

Clean Architecture with feature modules under `lib/features/`:

```
lib/
  core/           # shared theme, DI, router, entities, utilities
  features/
    auth/         # splash → onboarding → welcome → login/register/profile
    home/         # dashboard + shell tabs
    family/       # circle members stream (circles/{id}/members)
    map/          # location updates via geolocator + flutter_map
    places/       # saved places CRUD + geofences UI
    location_history/ # per-member day timeline + map
    sos/          # SOS trigger + resolve
    trips/        # trip history, insights, reports
    chat/         # circle messaging
    notifications/# activity feed + FCM token sync
    settings/     # profile, privacy, subscription
```

Each feature follows:

- **domain/** — repository interfaces, entities (shared in `core/domain/entities.dart`)
- **data/** — Firestore datasources, repository implementations
- **presentation/** — BLoC/Cubit + pages (Halo UI)

State management: **flutter_bloc** + **equatable**. Repository results use **dartz** `Either<Failure, T>` via `core/utils/result.dart`.

Navigation: **go_router** with auth redirect and `StatefulShellRoute` for home tabs (`lib/core/router/app_router.dart`).

Dependency injection: **get_it** in `lib/core/di/injection.dart`.

## Firebase

- Auth (email, Google, Apple)
- Cloud Firestore — see `lib/core/constants/firestore_paths.dart`
- FCM — token saved client-side; push fan-out needs backend
- Security rules — `firestore.rules` at project root

### Cloud Functions TODOs

Replace `StubCloudFunctionClient` with real callables:

| Function | Purpose |
|----------|---------|
| `mintInviteCode` | Generate unique circle invite codes |
| `fanOutSos` | Push + notify all circle members on SOS |
| `sendPushToUsers` | Targeted notifications (geofence, battery, etc.) |
| `validateSubscription` | Verify IAP receipts before upgrading tier |

Also TODO in app:

- Firebase Phone Auth OTP flow (`otp_page.dart`)
- In-app purchase wiring (`SubscriptionCubit`)
- Remove stale FCM tokens on sign-out (Cloud Function)

## Run

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```

Widget tests avoid live Firebase by pumping a simple `MaterialApp`.
