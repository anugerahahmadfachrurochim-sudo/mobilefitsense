# Mobile data, wearable and synchronization flows

## Read request

```mermaid
sequenceDiagram
  actor User
  participant Screen
  participant Controller
  participant Repo as Feature repository
  participant Cache
  participant Client as ApiClient
  participant Backend
  User->>Screen: Open feature / refresh
  Screen->>Controller: Request state
  Controller->>Repo: load(user, filters)
  Repo->>Client: GET with locale and request ID
  Client->>Backend: Authenticated HTTP request
  Backend-->>Client: Envelope or typed error
  Client-->>Repo: Parsed result
  Repo->>Cache: Store successful response per user
  Repo-->>Controller: Fresh result
  Controller-->>Screen: Render loading/data/error state
```

When a read cannot reach the network, repository policy may return cached content marked stale. A stale result is not a fresh measurement and the UI must preserve timestamp/status.

## Offline write and replay

1. Controller validates user input and calls a repository mutation.
2. Repository submits through `ApiClient` with an idempotency key.
3. On success, result is cached and the UI receives the persisted response.
4. On eligible network failure, persist method, path, body and same key in the per-user queue.
5. Connectivity/retry flow calls `SyncService.flush`; requests replay in queue order.
6. Backend deduplication returns the prior result for a repeated `(uid, Idempotency-Key)` rather than creating a second record.
7. On sign-out, clear account-scoped cached values and queued private data according to the sign-out policy.

Do not queue authorization failures, malformed payloads or permanent validation errors as network outages. Surface pending state and retry failure.

## Wearable capture and transfer

```mermaid
flowchart TD
  A[User starts a watch feature] --> B{Permission available?}
  B -->|No| C[Explain unavailable state / supported manual entry]
  B -->|Yes| D[Read sensor or Health Connect data]
  D --> E[Validate timestamps, units and sample quality]
  E --> F{Phone link available?}
  F -->|Yes| G[Send through Wear Data Layer or API]
  F -->|No| H[Keep supported local pending data]
  H --> I[Reconnect / retry]
  I --> G
  G --> J[Backend validates, authorizes and persists]
  J --> K[Phone refreshes summary]
```

Only values actually reported by device, provider or user may be stored as observations. Missing samples must not be fabricated. Phone/watch communication and standalone API sync are distinct paths and should be tested separately.

## Request metadata and account isolation

- Bearer token: identity credential for backend verification; never log or paste into issues.
- Locale: `id` or `en`, used for localized labels and server content.
- Request ID: diagnostic correlation value; share only after verifying it contains no credentials.
- Idempotency key: stable per mutation and retained during retry.
- Cache key: scoped to user and feature parameters; clear on account switch/sign-out.

## Failure states to represent

| Failure | Expected state |
|---|---|
| No cached result and API unavailable | Retryable error and clear next step |
| Cached result available offline | Data with stale timestamp/indicator |
| Write queued | Pending sync state; do not claim server persistence yet |
| Replay rejected by validation/auth | Actionable error; do not silently discard or loop forever |
| Sensor permission denied | Permission explanation and supported alternative |
| Watch disconnected | Device unavailable/reconnect state |
| ML unavailable | Rules-only/backend fallback if supplied, retaining source and limitation |

## Data ownership overview

| Data | Primary owner | Client responsibility |
|---|---|---|
| Account identity | Firebase and backend user record | Sign-in UI and token attachment |
| Health/activity/nutrition records | Backend PostgreSQL | Input, display, scoped cache and offline queue |
| Raw sensor observations | Device/provider, then backend when synced | Permission, timestamp/unit quality and transparent source |
| Model artifacts/training data | ML project | Display provenance/confidence; do not reinterpret as diagnosis |
| UI preferences and locale | App preferences/profile service | Keep values account-aware and localized |
