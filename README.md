# FitSense Mobile and Wear OS

FitSense is a Flutter app for Android phones and Wear OS watches, with activity, health, sleep, mindfulness, nutrition, workouts, goals, progress and educational AI-assisted insights. Phone and watch use the Spring Boot API; neither connects directly to PostgreSQL.

**Bahasa Indonesia.** FitSense adalah aplikasi Flutter untuk ponsel Android dan jam Wear OS yang menyediakan aktivitas, kesehatan, tidur, mindfulness, nutrisi, latihan, sasaran, progres, dan insight edukasional berbantuan AI. Ponsel dan jam menggunakan API Spring Boot; keduanya tidak terhubung langsung ke PostgreSQL.

> Predictions and screening are educational estimates, not diagnosis, treatment, emergency guidance, or a substitute for a qualified health professional. Wearable measurements can be incomplete or inaccurate.

## Product scope and stack

| Area | Function and boundary |
|---|---|
| Account/profile | Firebase Auth and profile API |
| Activity | Manual logging, live route/session and summaries via activity repositories |
| Health | User/device reported measurements, alerts, symptom screening and history |
| Nutrition | Food diary, calories, macros and backend food catalog |
| Workout/goals | Plans, exercise steps, sessions, goals and progress |
| Sleep/mindfulness | Sleep records, mindfulness sessions and summaries |
| Intelligence | Backend adapter to the Python FastAPI/scikit-learn service |
| Wear OS | Sensor capture, Health Connect and phone/watch Data Layer linking |
| Localization | Indonesian (id) and English (en); stable API IDs stay language-independent |
| App | Flutter/Dart, feature UI, repositories, typed HTTP client and app bindings |
| Resilience | Per-user read-through cache, queued writes and idempotent replay |

## Architecture

```mermaid
flowchart LR
 UI[Flutter screens] --> C[Feature controllers]
 C --> R[Repositories and services]
 R --> API[ApiClient: auth, locale, request ID, idempotency]
 R --> CACHE[Per-user cache and queued writes]
 API --> BE[Spring Boot API]
 BE --> DB[(PostgreSQL)]
 BE --> ML[Python FastAPI ML]
 W[Wear sensors and Health Connect] --> WR[Wear bridge and repositories]
 WR --> R
 CACHE --> SYNC[SyncService replay]
 SYNC --> API
```

Detailed references: [architecture](docs/architecture.md), [diagrams and flows](docs/diagrams.md), [docs index](docs/README.md).

## Prerequisites

- Flutter and Android SDK versions compatible with `pubspec.yaml`; run `flutter doctor -v`.
- Android emulator/device; for watch development, Wear OS emulator/device and pairing for Data Layer tests.
- Docker Desktop, Java/Maven wrapper, and Python compatible with `ml/requirements.txt` for full-stack work.
- Firebase project configuration for real sign-in. Never commit admin credentials, signing keys, private API keys or user health exports.

## Run the full local stack

Use separate PowerShell terminals from the repository root.

### PostgreSQL

```powershell
docker compose -f backendfitsense/compose.yaml up -d postgres
```

Local data is persisted in `fitsense-postgres`. Resetting that volume deletes local data.

### ML API

```powershell
cd machine-learning-fitsense
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m src.api.main
```

Check `GET http://127.0.0.1:8082/health` and `GET /models`.

### Backend API

```powershell
cd backendfitsense
$env:DATABASE_USER = 'postgres'
$env:DATABASE_PASSWORD = 'fitsense_local'
$env:AUTH_SKIP_VERIFICATION = 'true'
$env:ML_BASE_URL = 'http://127.0.0.1:8082'
.\mvnw.cmd spring-boot:run '-Dspring-boot.run.profiles=local'
```

Backend listens on port 8081. Skipping token verification is local-only. Production must use HTTPS and Firebase token verification.

### Android phone

```powershell
cd mobilefitsense
flutter pub get
flutter devices
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8081
```

Android emulator uses `10.0.2.2` to reach the host. A physical device needs a reachable development-computer LAN address (for example `http://192.168.1.20:8081`) and network/firewall access.

### Wear OS

```powershell
cd mobilefitsense
flutter devices
flutter run -d <wear-device-id> --dart-define=API_BASE_URL=http://10.0.2.2:8081
```

Use an exact ID printed by `flutter devices`. Pair watch and phone for Data Layer coverage. Grant sensor/Health Connect permissions explicitly. When permission or data is unavailable, display an unavailable/manual state; never invent a measurement.

## Configuration, privacy and localization

`lib/config/app_config.dart` reads `--dart-define=API_BASE_URL=...`. Review `lib/firebase_options.dart` and platform Firebase setup. Firebase client identifiers are not admin credentials. API requests include a bearer token when available, active locale, request ID, and idempotency key on writes. Never log tokens or private health data in bug reports.

Every user-facing label, error, validation, empty state, permission explanation and tutorial step must have both Indonesian and English catalog values. Use stable machine IDs in APIs and localize only display text. Format dates, numbers and units with the current locale. Keep chart and watch controls accessible with semantic labels and readable contrast.

## Source map

```text
lib/
  app.dart, main.dart       startup, theme and routing
  bindings/                 composition root and dependency scope
  common/                   shared widgets and models
  config/                   API and build-time settings
  data/models/              API, cache and sync models
  data/repositories/        feature data boundaries and offline behavior
  data/services/            auth, health, wear, sync and preferences
  features/                 feature screens, controllers and state
  integrations/             provider connections
  localization/             id/en catalogs and locale controller
  utils/                    HTTP, validation, formatting and constants
test/                        unit, widget, contract and boundary tests
assets/models/               optional on-device motion model contract
docs/                        architecture and contributor guides
docs-site/                   Jekyll documentation site
```

## Request and offline lifecycle

1. Screen delegates an action to a feature controller.
2. Controller calls its repository/service.
3. `ApiClient` sends to `/api/...`, adds authentication, locale and request metadata, and parses typed errors.
4. Successful reads are cached per user. Network failures can return a stale cached result.
5. A failed network write may be queued with its original idempotency key; `SyncService` replays it after connectivity returns.
6. Backend idempotency avoids duplicate records. Sign-out clears account-scoped local data.

Queued writes remain pending until the API is reachable. UI should distinguish pending writes and stale data.

## Verification

```powershell
cd mobilefitsense
flutter pub get
flutter analyze
flutter test
```

Run an individual test with `flutter test test/path/to/file_test.dart`. Run phone and watch targets separately. For full-stack diagnosis, check database, ML health/model readiness, backend health/auth mode, and app base URL before investigating UI symptoms.

## Troubleshooting

| Symptom | First checks |
|---|---|
| Gradle cannot find a plugin class | `flutter clean`, `flutter pub get`, then rebuild; check lockfile/plugin versions and generated registrant. Do not hand-edit generated Java. |
| Emulator cannot reach API | Use `10.0.2.2`; check backend listens on 8081 and `API_BASE_URL`. Physical devices need host LAN address. |
| API returns 401/403 | Check sign-in, token freshness and backend verifier. Only local profile may skip verification. |
| Prediction unavailable | Check ML `/health`, `/models`, backend `ML_BASE_URL` and matching API key settings. |
| Watch has no data | Check pairing, permissions, Health Connect, connectivity and manual-entry state. |
| Old value shown | Check stale indicator, network and pending queue; refresh when API is reachable. |
| Wrong language | Check both catalog entries, active locale and locale propagation to API. |

## Docs

- [Documentation index](docs/README.md)
- [Architecture](docs/architecture.md)
- [Diagrams: use cases, classes, activities, data and sequence](docs/diagrams.md)
- [Wear, sync and offline flows](docs/data-flow.md)
- [Development and verification](docs/development.md)
- [Current plan and release status](docs/plans/README.md)
- [On-device model contract](assets/models/README.md)
- [Jekyll docs site](docs-site/index.md)
