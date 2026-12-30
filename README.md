# FitSense Phone and Wear OS

Flutter application for Android phones and Wear OS watches. Both targets share
the feature UI, localization, API repositories, offline queue, and account
system. Wear OS starts in its watch home flow and can work standalone or link
to the phone account.

## Stack

| Concern | Choice |
| --- | --- |
| Phone and watch UI | Flutter and Dart, shared feature-first app |
| Watch and health data | Wear OS, Health Connect, sensors_plus, Google Play Services Data Layer |
| Authentication | Firebase Auth and Google Sign-In, with backend token verification |
| API transport | `package:http` behind `ApiClient` with locale, request IDs, and idempotency keys |
| Offline data | SharedPreferences cache and queued writes with reconnect replay |
| Backend | Spring Boot 4.2, Java 27, REST API and Flyway migrations (`../backendfitsense`) |
| Database | PostgreSQL |
| ML service | Python 3.13, FastAPI, scikit-learn models and bilingual inference (`../ml`) |
| Monitoring/config | Firebase Crashlytics, Analytics, Remote Config, Supabase Flutter |

## Run

### Start the local full stack

Run the following in separate terminals from the repository root.

1. Start the PostgreSQL database:

   ```powershell
   docker compose -f backendfitsense/compose.yaml up -d postgres
   ```

2. Start the ML API:

   ```powershell
   cd ml
   python -m pip install -r requirements.txt
   python -m src.api.main
   ```

3. Start Spring Boot:

   ```powershell
   cd backendfitsense
   $env:DATABASE_USER = "postgres"
   $env:DATABASE_PASSWORD = "fitsense_local"
   $env:AUTH_SKIP_VERIFICATION = "true"
   $env:ML_BASE_URL = "http://127.0.0.1:8082"
   .\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=local"
   ```

4. Start the phone app in the Android emulator:

   ```powershell
   cd mobile
   flutter pub get
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8081
   ```

   Run the same Flutter app on a watch with `flutter run -d <watch-id>`.
   A physical phone or watch must use the development computer's LAN address,
   for example `http://192.168.1.20:8081`; set that address in Account settings
   or pass it with `--dart-define=API_BASE_URL=...`. The computer and device
   need to share a network, and the backend port must be reachable.

Local services use ports **5432** (PostgreSQL), **8082** (ML API), and **8081**
(Spring Boot). The local database password is `fitsense_local`; do not reuse
these local-only credentials in production. Set `AUTH_SKIP_VERIFICATION=true`
only for local development. Production requires HTTPS, Firebase token
verification, and a configured ML API key shared by the backend and ML service.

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
  integrations/    activity provider connect/sync/status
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

The phone and watch never talk to PostgreSQL directly. Data flows through the
Spring Boot API, which stores app data in PostgreSQL and calls the Python ML API
for predictions. The watch stores sensor records locally when offline and
syncs through the API or the paired-device Data Layer when connectivity returns.

## Quality gates

```bash
flutter analyze
flutter test
```

Contract fixtures shared with the backend live in `test/contracts/` and are
mirrored in `../../docs/contracts/` and `../backend/tests/fixtures/`.
