# FitSense Mobile

Flutter client for FitSense: Firebase authentication, a thin API layer over the
FitSense backend, offline cache + queued writes, and feature-first screens.

## Stack

| Concern | Choice |
| --- | --- |
| UI | Flutter (`material_ui`), custom design system |
| Auth | Firebase Auth (Google Sign-In) |
| HTTP | `package:http` behind `ApiClient` |
| Local storage | `shared_preferences` (cache, preferences, sync queue) |
| Backend | Laravel for Rust API (`../backend`) over PostgreSQL |

## Run

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

`API_BASE_URL` defaults to `http://10.0.2.2:8080` (Android emulator host).
For a physical device use your machine's LAN IP, and for production an HTTPS URL.

## Structure

```text
lib/
  config/            build-time configuration (API base URL, timeouts)
  bindings/          AppBindings composition root + InheritedWidget scope
  common/            shared models, styles, widgets (cards, states, rings)
  data/
    models/          ApiFailure, cached results, async state, sync operations
    repositories/    feature repositories with read-through cache + offline queue
    services/        ApiClient, auth, cache, sync, preferences, health/home APIs
  features/
    authentication/  splash, onboarding, auth gateway, complete profile
    home/            dashboard controller, model, screen
    health/          summary, heart rate, alerts, measurement logging
    activity/        overview + logging
    workout/         plan list, detail, session input
    progress/        weekly overview
    insights/        insight feed
    health_intelligence/ screening risiko, vital signs, gejala, dan sistem organ
    nutrition/       calorie + macro diary
    body_metrics/    weight, body fat, muscle mass, waist
    integrations/    Strava connect/sync/status
    personalization/ profile + edit-profile flows
  localization/      AppLocalizations (id/en), locale controller
  utils/             constants, formatters, http client, theme, validators
test/                unit, widget, contract, and architecture-boundary tests
```

## Data flow

1. Screens call a controller.
2. Controllers call a repository (or `HealthApi` / `ProfileService`).
3. Repositories go through `ApiClient`, which attaches the Firebase bearer
   token, `x-request-id`, and an `Idempotency-Key` for writes.
4. Successful responses are cached per user. Failed writes are queued with
   their original idempotency key and replayed by `SyncService.flush`.

The mobile app never talks to PostgreSQL directly; every data call goes
through the backend.

## Quality gates

```bash
flutter analyze
flutter test
```

Contract fixtures shared with the backend live in `test/contracts/` and are
mirrored in `../../docs/contracts/` and `../backend/tests/fixtures/`.
