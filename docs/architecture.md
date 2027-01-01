# FitSense Mobile Architecture

## Layers

```text
screens (features/*/screens)
    -> controllers (features/*/controllers)
        -> repositories (data/repositories) or services (data/services)
            -> ApiClient (utils/http/api_client.dart)
            -> FitSense backend /api/...
```

- `bindings/app_bindings.dart` is the composition root. Screens get services
  through `AppBindingsScope` instead of constructing HTTP clients.
- `ApiClient` owns cross-cutting concerns: bearer token, `x-request-id`,
  `Idempotency-Key`, timeout, one retry for GET on 408/429/5xx, and typed
  `ApiFailure` errors parsed from the backend envelope.
- Repositories extend `OfflineAwareRepository`, which provides per-user
  read-through caching and an offline write queue backed by `SyncService`.
- `HealthApi` and `ProfileService` are compatibility boundaries kept while
  older screens still construct them; both accept an injected `ApiClient`.

## Offline behaviour

1. Reads: try the network, cache the payload, fall back to the cached value
   with `CachedResult.isStale = true` when offline.
2. Writes: on a network error, enqueue `{method, path, body, idempotencyKey}`.
3. `AppBindings.flushPendingWrites()` replays queued writes. The backend
   deduplicates by `(uid, Idempotency-Key)`, so a retry cannot create a second
   activity, measurement, workout, or profile update.
4. Sign-out calls `clearLocalData()` so another account cannot read stale data.

## Feature map

| Feature | Entry screen | Data boundary |
| --- | --- | --- |
| Authentication | `splash`, `onboarding`, `auth gateway`, `complete profile` | `AuthService`, `ProfileService` |
| Home | `home_screen` | `HomeRepository` |
| Health | `health_summary`, `heart_rate`, `alerts`, `log measurement` | `HealthApi` |
| Activity | `activity_screen`, `log_activity_screen` | `ActivityRepository` |
| Workout | `workout_screen`, `workout_detail_screen` | `WorkoutRepository` |
| Progress | `progress_screen` | `ProgressRepository` |
| Insights | `insights_screen` | `InsightsRepository` |
| Goals | `goals_screen` | `GoalsRepository` |
| Nutrition | `nutrition_screen` | `NutritionRepository` |
| Body metrics | `body_metrics_screen` | `BodyMetricsRepository` |
| Strava | `strava_screen` | `StravaRepository` |
| Personalization | `profile_screen`, `edit_profile`, field screens | `PersonalizationRepository` |

## Configuration

`lib/config/app_config.dart` reads `--dart-define` values:

- `API_BASE_URL` (the configured default is an emulator URL; full-stack examples explicitly target local backend port `8081`).

Firebase options live in `lib/firebase_options.dart`.
