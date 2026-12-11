# Notes: FitSense Mobile Structure Completion

## Current Structure

The requested top-level structure exists:

```text
lib/
  bindings/
  common/
  data/
  features/
  localization/
  utils/
  app.dart
  firebase_options.dart
  main.dart
```

Previously empty areas include feature `controllers` and several feature `models`, `common/styles`, `bindings`, and utility folders for device, formatting, HTTP, local storage, logging, and validation.

## Existing Runtime Boundaries

- Firebase Auth provides identity.
- The Laravel for Rust backend (`../backend`) owns authorization and business logic.
- Supabase PostgreSQL (`fitsense` database) stores application data; Flutter never connects directly.
- All feature calls go through the canonical bearer-authenticated `ApiClient`; `FitnessApi`, `HealthApi`, and `ProfileService` are compatibility wrappers over repositories.
- Existing screens already have widget tests and must not be replaced wholesale.

## Asset Findings

Existing asset files include:

- `assets/icons/images/google/google.png`
- `assets/logo/logo.png`
- `assets/logo/logo-FitSense.png`
- `assets/logo/logo.ico`
- Instrument Sans variable, static, italic, condensed, and semi-condensed fonts.

The current pubspec asset entries for `assets/google.png` and `assets/logo.png` do not match the actual locations and must be corrected.

The existing authentication screens also referenced `assets/google.png`; those references now use the real Google icon path.

The previous `app.dart` startup wiring used deprecated localization symbols directly. `GlobalMaterialLocalizations.delegates` now supplies the supported Material, Widgets, and Cupertino delegates without analyzer issues.

Baseline after these repairs:

- `flutter pub get` succeeds.
- `flutter analyze` succeeds with no issues.
- `flutter test` passes completely, including `test/contracts_test.dart`
  which loads the shared fixtures from `test/contracts/`.

Production-ready MVP wiring (completed): `AppBindings` is the single
composition root injecting one shared `ApiClient` plus per-Firebase-UID
`CacheService`/`SyncService` into all repositories and legacy wrappers;
`...Cached` repository reads return `CachedResult` metadata; offline writes
queue with stable idempotency keys and flush on app resume; home/health
screens show stale/pending banners (`FitSenseOfflineNotice`) and
pull-to-refresh. See `../notes.md` and `README.md`.

## Implemented Structure Completion

The previously empty directories now contain production-oriented code:

- `bindings/`: `AppBindings` composition root with authenticated API wiring.
- `data/models/`: typed API failures, async state, and reusable async controller.
- `data/repositories/`: activity, workout, progress, insights, and profile API boundaries.
- `common/styles/`: shared spacing, radius, and typography helpers.
- `features/*/models/`: typed authentication, activity, workout, progress, insights, and profile contracts.
- `features/*/controllers/`: injectable controllers for home, activity, workout, progress, insights, personalization, authentication, and health.
- `utils/device/`: platform and brightness snapshot.
- `utils/formatters/`: date, time, duration, and number formatting.
- `utils/http/`: bearer-authenticated JSON client with typed failures and GET/POST/PUT support.
- `utils/local_storage/`: typed SharedPreferences wrapper.
- `utils/logging/`: structured logging with secret redaction.
- `utils/validators/`: required, integer-range, and decimal-range validation.

The existing screens were not replaced. Controllers and repositories are
injection-ready so screens can migrate feature-by-feature without changing the
current tested UI tree.

## Test Coverage Added

- Foundation tests cover async states, validation, formatting, secret redaction,
  authenticated HTTP, HTTP failures, JSON PUT, and local storage.
- Controller tests cover backend home loading, feature model loading, health
  summary/measurement failure handling, and authentication state transitions.

## Dependency Policy

Only dependencies required by implemented behavior will be added. Avoiding unused packages reduces version conflicts and prevents a dependency installation from becoming a source of runtime bugs.
