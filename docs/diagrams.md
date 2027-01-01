# Mobile diagrams and system flows

These diagrams show logical relationships. Confirm exact names and signatures in source before changing implementation.

## Context and use cases

```mermaid
flowchart LR
  User((FitSense user)) --> UC1[Create account / sign in]
  User --> UC2[Manage profile and language]
  User --> UC3[Record activity, workout and goals]
  User --> UC4[Review health, sleep and nutrition]
  User --> UC5[View educational insights]
  User --> UC6[Connect / use Wear OS]
  User --> UC7[Review progress and history]
  Watch((Wear OS device)) --> UC6
  Operator((Service operator)) --> UC8[Configure backend and ML services]
  UC1 --> Firebase[Firebase Auth]
  UC2 --> API[FitSense backend API]
  UC3 --> API
  UC4 --> API
  UC5 --> API
  UC6 --> API
  UC7 --> API
  API --> ML[ML service when applicable]
```

## Class and responsibility diagram

```mermaid
classDiagram
  class AppBindings {
    +ApiClient apiClient
    +flushPendingWrites()
    +clearLocalData()
  }
  class ApiClient {
    +get(path, query)
    +post(path, body)
    +request metadata and typed failures
  }
  class OfflineAwareRepository {
    +readThroughCache()
    +enqueueOfflineWrite()
  }
  class SyncService {
    +flush()
  }
  class CacheService {
    +read(userKey)
    +write(userKey, value)
    +clearUser(userKey)
  }
  class AuthService {
    +currentUser
    +signIn()
    +signOut()
  }
  class ActivityRepository
  class HealthRepository
  class NutritionRepository
  class SleepRepository
  class WearDeviceService
  class WearBridgeService
  AppBindings --> ApiClient : provides
  AppBindings --> SyncService : coordinates
  AppBindings --> AuthService : provides
  OfflineAwareRepository <|-- ActivityRepository
  OfflineAwareRepository <|-- HealthRepository
  OfflineAwareRepository <|-- NutritionRepository
  OfflineAwareRepository <|-- SleepRepository
  OfflineAwareRepository --> ApiClient : sends requests
  OfflineAwareRepository --> CacheService : reads/writes
  SyncService --> ApiClient : replays
  WearDeviceService --> WearBridgeService : transfers device data
  WearBridgeService --> ActivityRepository : submits supported records
```

Repository types are representative; use `lib/data/repositories/` as the exact inventory.

## Authentication activity

```mermaid
flowchart TD
  A[Launch app] --> B[Load saved locale and config]
  B --> C{Valid signed-in session?}
  C -->|No| D[Onboarding / sign-in]
  D --> E{Firebase sign-in succeeds?}
  E -->|No| F[Localized retryable auth error]
  F --> D
  E -->|Yes| G[Load or complete profile]
  C -->|Yes| G
  G --> H{Profile complete?}
  H -->|No| I[Collect required profile fields]
  I --> J[Save through profile API]
  H -->|Yes| K[Enter app shell]
  J --> K
  K --> L[Feature screens]
  L --> M[Sign out]
  M --> N[Clear account-scoped cache and pending private state]
```

## Activity tracking

```mermaid
flowchart TD
  A[Choose activity type] --> B[Request required location/sensor permission]
  B --> C{Permission granted?}
  C -->|No| D[Show unavailable/manual option]
  C -->|Yes| E[Start session and sensor streams]
  E --> F[Filter invalid GPS jumps and bad samples]
  F --> G[Update duration, route, distance and summaries]
  G --> H{User pauses or finishes?}
  H -->|Pause| I[Pause timers and stream processing]
  I --> J{Resume?}
  J -->|Yes| E
  J -->|No| H
  H -->|Finish| K[Review session]
  K --> L[Save via ActivityRepository]
  L --> M{API available?}
  M -->|Yes| N[Persist and show confirmed result]
  M -->|No| O[Queue with idempotency key and show pending status]
```

## Conceptual data model and storage boundary

```mermaid
erDiagram
  USER ||--o{ ACTIVITY : owns
  USER ||--o{ HEALTH_MEASUREMENT : reports
  USER ||--o{ SLEEP_RECORD : records
  USER ||--o{ NUTRITION_ENTRY : logs
  USER ||--o{ WORKOUT_SESSION : completes
  USER ||--o{ GOAL : tracks
  USER ||--o{ BODY_METRIC : records
  USER ||--o{ INSIGHT : receives
  USER ||--o{ WEAR_LINK : links
  DEVICE ||--o{ SENSOR_OBSERVATION : supplies
  ACTIVITY ||--o{ SENSOR_OBSERVATION : may_reference
```

This is a conceptual client/API view, not a SQL migration specification. PostgreSQL migrations and constraints are owned by the separate backend checkout/deployment. This repository does not include those migration files. Client caches are derived account-scoped copies, not the source of truth.

## ML-assisted insight sequence

```mermaid
sequenceDiagram
  actor User
  participant App as Flutter feature
  participant Repo as Intelligence repository
  participant BE as Spring Boot
  participant ML as Python ML API
  User->>App: Request estimate / screening
  App->>Repo: Submit reported inputs and locale
  Repo->>BE: Authenticated request
  BE->>BE: Validate identity, payload and request policy
  BE->>ML: Forward allowed feature payload
  ML->>ML: Validate, assess quality, apply rules and compatible model
  ML-->>BE: Result, status, confidence, source and disclaimer
  BE-->>Repo: API response
  Repo-->>App: Typed result
  App-->>User: Localized educational result and limitations
```

## State lifecycle

```mermaid
stateDiagram-v2
  [*] --> Idle
  Idle --> Loading: load/refresh
  Loading --> Ready: network success
  Loading --> Stale: network unavailable and cache exists
  Loading --> Error: no usable result
  Ready --> PendingWrite: mutation submitted offline
  PendingWrite --> Syncing: connectivity restored
  Syncing --> Ready: backend accepts/replays
  Syncing --> Error: permanent validation/auth failure
  Stale --> Loading: user refreshes
  Error --> Loading: retry
```
