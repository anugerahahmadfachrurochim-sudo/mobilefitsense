# FitSense Core Full-Stack Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Mengubah FitSense dari demo statis menjadi fondasi full-stack fitness,
wellness, dan health monitoring yang memiliki kontrak data nyata dari Flutter
ke Go API dan Supabase PostgreSQL.

**Architecture:** Firebase Auth menyediakan identity, Go menjadi authorization
dan business-logic boundary, Supabase PostgreSQL menyimpan data aplikasi, dan
Flutter memakai service/model layer untuk mengambil state backend. Insight
health dimulai dengan deterministic rules sebelum adapter LLM ditambahkan.

**Tech Stack:** Flutter/Dart, `material_ui`, Firebase Auth, Go, `net/http`,
pgx/v5, Supabase PostgreSQL, SQL migrations, Flutter test, Go test.

---

## Task 1: Baseline and shared contract tests

**Files:**
- Create: `backend/internal/fitness/contract_test.go`
- Create: `mobile/test/fitness_contract_test.dart`
- Review: `backend/internal/fitness/fitness.go`
- Review: `mobile/lib/models/home_model.dart`

### Steps

1. Write failing Go tests for home defaults, bounded percentages, and
   insight provenance.
2. Run `go test ./internal/fitness` using the installed Go toolchain.
3. Write failing Dart parsing tests for null numeric fields, empty insights,
   and unknown insight fields.
4. Run `flutter test test/fitness_contract_test.dart`.
5. Implement only the missing contract behavior.
6. Run both focused test commands and confirm they pass.

## Task 2: Supabase fitness schema

**Files:**
- Create: `backend/supabase/migrations/003_fitness_measurements.sql`
- Modify: `backend/supabase/migrations/002_fitness_core.sql` only if an existing
  constraint must be corrected

### Steps

1. Add tables for `heart_rate_samples`, `heart_rate_zones`,
   `body_measurements`, `nutrition_logs`, `sleep_logs`, `recovery_metrics`,
   `health_alerts`, `integration_accounts`, `sync_runs`, `consents`, and
   `audit_events`.
2. Add ownership indexes on `uid`, timestamp indexes, source/idempotency
   uniqueness, and check constraints for units and safe ranges.
3. Add RLS policies that restrict rows to the authenticated Firebase UID
   mapping used by the backend.
4. Add SQL verification queries or migration tests for duplicate prevention and
   ownership constraints.
5. Run the local Supabase migration verification available in the project.

## Task 3: Go health domain and safety engine

**Files:**
- Create: `backend/internal/health/models.go`
- Create: `backend/internal/health/validation.go`
- Create: `backend/internal/health/safety.go`
- Create: `backend/internal/health/safety_test.go`

### Steps

1. Write failing tests for valid heart-rate samples, impossible values,
   stale timestamps, sensor gaps, repeated unusual resting readings, and
   emergency symptom text.
2. Run `go test ./internal/health`.
3. Implement typed measurements, normalization, validation errors, and
   deterministic alert severity.
4. Ensure the engine never returns a diagnosis or medication instruction.
5. Run the focused health tests and the complete backend suite.

## Task 4: Go health repository and service

**Files:**
- Create: `backend/internal/health/repository.go`
- Create: `backend/internal/health/postgres_repository.go`
- Create: `backend/internal/health/service.go`
- Create: `backend/internal/health/service_test.go`

### Steps

1. Write failing service tests for inserting measurements idempotently,
   calculating resting heart-rate trends, building zones, and creating alerts.
2. Run the focused tests.
3. Implement repository interfaces first, then pgx queries with parameterized
   SQL and ownership checks.
4. Implement service orchestration around validation and safety rules.
5. Run `gofmt` and the full backend test suite.

## Task 5: Go fitness repositories and service expansion

**Files:**
- Modify: `backend/internal/fitness/fitness.go`
- Modify: `backend/internal/fitness/postgres_repository.go`
- Create: `backend/internal/fitness/workout_service.go`
- Create: `backend/internal/fitness/activity_service.go`
- Create: `backend/internal/fitness/service_test.go`

### Steps

1. Write failing tests for workout plans, session completion, activity
   idempotency, calorie totals, and weekly progress.
2. Run the focused tests.
3. Add repository methods and normalized DTOs.
4. Implement services with user ownership and server-side timestamps.
5. Run backend formatting and all tests.

## Task 6: Authenticated Go API routes

**Files:**
- Create: `backend/internal/httpapi/fitness_handler.go`
- Create: `backend/internal/httpapi/health_handler.go`
- Create: `backend/internal/httpapi/handler_test.go`
- Modify: `backend/internal/httpapi/router.go`
- Modify: `backend/cmd/server/main.go`

### Steps

1. Write failing HTTP tests for unauthorized access, malformed payloads,
   cross-user access, success responses, and repository failures.
2. Run `go test ./internal/httpapi`.
3. Add routes:
   `GET /home`, `GET/POST /activities`, `GET /progress`,
   `GET/POST /health/measurements`, `GET /health/summary`,
   `GET /health/alerts`, and `GET /insights`.
4. Use the existing Firebase middleware and shared JSON writer.
5. Run the complete backend suite.

## Task 7: Flutter API clients and state models

**Files:**
- Create: `mobile/lib/models/health_model.dart`
- Create: `mobile/lib/models/activity_model.dart`
- Create: `mobile/lib/services/fitness_api.dart`
- Create: `mobile/lib/services/health_api.dart`
- Create: `mobile/lib/state/fitness_controller.dart`
- Create: `mobile/lib/state/health_controller.dart`
- Create: `mobile/test/api_models_test.dart`

### Steps

1. Write failing model tests for home, activity, heart-rate summary,
   health alert, loading, and error states.
2. Run the focused Flutter tests.
3. Implement immutable parsing models and authenticated API clients.
4. Add explicit loading/error/retry state objects without hiding exceptions.
5. Run `flutter analyze` and the focused tests.

## Task 8: Replace static Today and Activity data

**Files:**
- Modify: `mobile/lib/screens/home_screen.dart`
- Modify: `mobile/lib/screens/activity_screen.dart`
- Modify: `mobile/lib/widgets/fit_sense_loading_skeleton.dart`
- Modify: `mobile/lib/widgets/fit_sense_error_state.dart`
- Create: `mobile/test/backend_data_screens_test.dart`

### Steps

1. Add widget tests for loading, empty, error/retry, and backend success states.
2. Run the tests and confirm they fail against static-only screens.
3. Connect screens to the controller/API layer.
4. Preserve demo fallback only behind an explicit development fixture, never as
   a silent production fallback.
5. Run all Flutter tests.

## Task 9: Health screens

**Files:**
- Create: `mobile/lib/screens/health/health_summary_screen.dart`
- Create: `mobile/lib/screens/health/heart_rate_screen.dart`
- Create: `mobile/lib/screens/health/health_alerts_screen.dart`
- Create: `mobile/lib/screens/health/widgets/heart_rate_chart.dart`
- Create: `mobile/test/health_screens_test.dart`
- Modify: `mobile/lib/screens/home_screen.dart`

### Steps

1. Write widget tests for trend display, no-data state, stale data warning,
   alert severity, retry, and emergency guidance copy.
2. Run the focused tests to verify the red state.
3. Build screens with existing tokens and reusable widgets.
4. Add explicit source, timestamp, confidence, and disclaimer presentation.
5. Run `flutter analyze` and all Flutter tests.

## Task 10: Manual activity and heart-rate logging

**Files:**
- Create: `mobile/lib/screens/health/log_health_measurement_screen.dart`
- Modify: `mobile/lib/screens/log_activity_screen.dart`
- Create: `mobile/test/health_form_test.dart`

### Steps

1. Write failing tests for required fields, numeric bounds, units,
   timestamps, duplicate submission prevention, success, and server error.
2. Run the focused tests.
3. Implement validated forms and API submission.
4. Show pending, success, and retryable error states.
5. Run the complete Flutter suite.

## Task 11: Strava integration foundation

**Files:**
- Create: `backend/internal/integrations/provider.go`
- Create: `backend/internal/integrations/strava.go`
- Create: `backend/internal/integrations/service.go`
- Create: `backend/internal/integrations/service_test.go`
- Create: `backend/internal/httpapi/integration_handler.go`
- Create: `mobile/lib/models/integration_model.dart`
- Create: `mobile/lib/screens/integrations_screen.dart`

### Steps

1. Write tests for provider normalization, duplicate activities, expired
   tokens, sync retries, and revoked consent.
2. Run focused backend tests.
3. Implement provider interface and Strava adapter behind configuration.
4. Add server-side OAuth state validation and token storage abstraction.
5. Add sync status UI without exposing secrets.
6. Run backend and Flutter suites.

## Task 12: Verification and release hardening

**Files:**
- Modify: `mobile/README.md`
- Modify: `backend/README.md`
- Create: `docs/api/fitness-health-api.md`

### Steps

1. Run `dart format lib test`.
2. Run `flutter analyze`.
3. Run `flutter test`.
4. Run `gofmt` on changed Go files.
5. Run `go test ./...`.
6. Verify migration ordering and environment variable documentation.
7. Perform a manual mobile flow: auth → profile → log activity → health
   measurement → home → alert → retry.
8. Record any provider credentials or platform permissions still required.
