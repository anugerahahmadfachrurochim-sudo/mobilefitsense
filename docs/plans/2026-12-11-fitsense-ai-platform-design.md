# FitSense AI Fitness & Wellness Platform

## Intent

FitSense menjadi aplikasi mobile full-stack untuk membantu pengguna berolahraga
lebih konsisten dan memahami tren wellness mereka. Produk mencakup fitness
fitness guidance dan health monitoring, tetapi bukan pengganti dokter atau alat
diagnostik medis.

## Goals

- Program gym dan olahraga yang dipersonalisasi.
- Pencatatan latihan, aktivitas, kalori, berat, tidur, recovery, dan denyut
  nadi.
- Dashboard progres dan insight AI yang dapat dijelaskan.
- Health safety engine untuk menandai pola yang perlu diperhatikan.
- Integrasi Strava dan provider kesehatan secara bertahap.
- Full-stack contract: Flutter → Go API → Supabase PostgreSQL.
- Firebase Authentication tetap menjadi identitas pengguna.
- Bahasa Inggris dan Indonesia; tema Light, Night, dan System.

## Non-goals

- Diagnosis penyakit.
- Penentuan obat, dosis, atau tindakan klinis.
- Mengklaim bahwa sensor konsumen menggantikan pemeriksaan medis.
- Autopilot yang mengubah program berisiko tinggi tanpa persetujuan pengguna.
- Mengirim data kesehatan ke model eksternal tanpa consent eksplisit.

## Safety boundary

Semua insight kesehatan diberi:

- sumber data dan timestamp;
- tingkat kepercayaan;
- penjelasan rule/evidence;
- disclaimer yang sesuai;
- rekomendasi tindakan aman, misalnya istirahat, verifikasi sensor, atau
  menghubungi tenaga medis;
- jalur emergency guidance untuk gejala berat, tanpa mencoba mendiagnosis.

AI tidak boleh menyimpulkan penyakit dari satu pengukuran, memberi diagnosis,
atau menenangkan pengguna ketika data menunjukkan pola yang berpotensi serius.
Rule-based safety engine selalu berjalan sebelum model bahasa dan dapat
memblokir atau mengubah output model.

## Architecture

### Mobile

Flutter dengan struktur:

```text
lib/
├── core/
│   ├── constants/
│   ├── widgets/
│   ├── theme/
│   ├── l10n/
│   └── networking/
├── models/
├── services/
├── screens/
│   ├── today/
│   ├── workouts/
│   ├── activity/
│   ├── progress/
│   ├── profile/
│   └── health/
└── state/
```

Reusable widgets, loading/empty/error states, form validation, accessibility,
and responsive layouts are required for every new screen.

### Backend

Go remains the authorization and business-logic boundary:

```text
backend/
├── cmd/server/
├── internal/httpapi/
├── internal/auth/
├── internal/user/
├── internal/fitness/
├── internal/health/
├── internal/insights/
├── internal/integrations/
└── supabase/migrations/
```

Provider tokens and sensitive integration credentials remain server-side.
Mobile receives normalized records, never provider secrets.

### AI pipeline

```text
raw measurements
  → validation and normalization
  → safety rules
  → deterministic metrics
  → retrieval of user context
  → AI insight adapter
  → output safety filter
  → explainable insight response
```

The first implementation uses deterministic rules. An LLM adapter is optional,
must receive a minimized context, and must return a validated structured
response.

## Domain model

Core entities:

- `users`, `user_profiles`, `user_preferences`
- `workout_plans`, `workout_sessions`, `exercise_catalog`
- `activities`, `activity_laps`, `activity_sources`
- `daily_summaries`
- `heart_rate_samples`, `heart_rate_zones`
- `nutrition_logs`, `calorie_targets`, `body_measurements`
- `sleep_logs`, `recovery_metrics`
- `health_alerts`, `safety_events`
- `insights`, `insight_evidence`, `insight_actions`
- `integration_accounts`, `sync_runs`, `sync_errors`
- `consents`, `audit_events`

Every imported record stores `source`, `source_record_id`, `measured_at`,
`received_at`, timezone, unit, and provenance metadata. Duplicate imports must
be idempotent.

## API contract

Initial authenticated routes:

```text
GET    /api/v1/home
GET    /api/v1/workouts
POST   /api/v1/workouts/sessions
GET    /api/v1/activities
POST   /api/v1/activities
GET    /api/v1/progress
GET    /api/v1/health/summary
POST   /api/v1/health/measurements
GET    /api/v1/health/alerts
POST   /api/v1/insights/generate
GET    /api/v1/insights
GET    /api/v1/integrations
POST   /api/v1/integrations/{provider}/connect
POST   /api/v1/integrations/{provider}/sync
DELETE /api/v1/integrations/{provider}
```

All mutating routes validate ownership, units, timestamps, ranges, and
idempotency keys where applicable.

## AI features

### Fitness intelligence

- adaptive workout plan;
- exercise substitutions based on equipment and ability;
- progressive overload guidance;
- calorie and macro estimates;
- training load and recovery suggestions;
- activity summaries;
- weekly progress explanations;
- natural-language fitness assistant.

### Health intelligence

- resting heart-rate trend;
- heart-rate zone analysis;
- recovery and readiness trend;
- anomaly flags for repeated unusual readings;
- data quality warnings for impossible values or poor sensor coverage;
- explainable health summaries;
- escalation guidance with explicit safety boundaries.

## Integrations

Implement in this order:

1. Manual activity and heart-rate entry.
2. Strava OAuth and activity sync.
3. Android Health Connect.
4. Apple HealthKit.
5. Fitbit and Garmin adapters.

Each provider uses a common interface:

```text
connect → authorize → sync → normalize → deduplicate → persist → summarize
```

Provider failures are isolated, retryable, observable, and visible to the
user. A sync must never silently overwrite manually-entered data.

## Screens

- Today home.
- Workout catalog and workout detail.
- Log activity.
- Activity timeline and activity detail.
- Progress trends.
- Heart-rate and health summary.
- Health alerts and alert detail.
- AI insights and evidence detail.
- Profile and preferences.
- Integrations and sync status.
- Consent and privacy controls.

Every data screen includes loading, empty, error, retry, partial-data, stale
data, and success states.

## Delivery phases

### Phase 1 — Core foundation

Models, migrations, API contracts, home, workouts, activities, progress,
health measurements, deterministic insight engine, and mobile API services.

### Phase 2 — Health safety

Heart-rate samples, zones, trend calculations, anomaly rules, health alerts,
consent records, audit events, and safety-focused tests.

### Phase 3 — Strava

OAuth, encrypted token storage, activity sync, normalization, deduplication,
sync history, retry handling, and UI.

### Phase 4 — Device health data

Health Connect and HealthKit adapters with platform permissions, background
sync, source provenance, and user controls.

### Phase 5 — AI assistant

Structured LLM adapter, retrieval context, prompt versioning, output
validation, evaluation dataset, rate limiting, cost controls, and fallback to
deterministic insights.

## Acceptance criteria

- A user can authenticate, complete a profile, and set fitness/health goals.
- A user can log workouts, activities, calories, weight, and heart rate.
- Dashboard values come from backend data, not hardcoded demo values.
- Health alerts explain what data triggered them and what to do next.
- Strava sync is idempotent and shows sync status/errors.
- AI insights include evidence, timestamp, model/rules version, and disclaimer.
- Users can revoke integrations and delete exported health data.
- Backend tests cover authorization, validation, idempotency, safety rules, and
  repository failures.
- Flutter tests cover parsing, loading, empty, error, retry, validation, and
  primary user journeys.
