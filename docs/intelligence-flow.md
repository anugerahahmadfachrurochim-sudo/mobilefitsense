# FitSense Mobile Intelligence Flow

## User flow

```mermaid
flowchart TD
    A[User opens the intelligence dashboard] --> B[Symptoms, activity, or body-metric input]
    B --> C[Local validation and unit checks]
    C -->|Invalid| D[Localized inline error, no request]
    C -->|Valid| E{Cache available?}
    E -->|Yes| F[Render cached result with its timestamp and stale badge]
    E -->|No| G{Online?}
    F --> G
    G -->|Offline| H[Queue the write with an idempotency key]
    G -->|Online| I[Repository request with Accept-Language]
    I --> J[Backend returns the intelligence envelope]
    J --> K[IntelligenceResult.fromJson with malformed-payload protection]
    K --> L[Cache the response per user]
    L --> M[Render status, confidence, quality, source, limitations, safety flags]
    H --> N[Sync on resume or reconnect]
    N --> I
```

## Localization flow

1. `LocaleController` owns the active language (`id` or `en`) and persists it.
2. `ApiClient.localeProvider` reads that language and sends
   `Accept-Language` on every request.
3. The backend answers with localized text plus stable ids/enums.
4. `AppLocalizations` resolves all UI chrome, status, quality, vitals, safety,
   and limitation labels in the same language.
5. Unknown backend values fall back to a safe generic label instead of raw
   prose.

## Safety flow

- Results are screening, forecast, or fitness guidance only.
- Red-flag keys are rendered as emergency guidance; the app never invents a
  diagnosis or claims direct organ examination.
- Low data quality or stale data is always shown next to the result.
- Every health screen shows the non-diagnostic disclaimer.

## Offline rules

- Reads are read-through: cache first, refresh when online.
- Writes keep their original idempotency key across retries.
- Failed writes stay queued and surface a localized sync state.
- Cache entries are scoped by user id and cleared on sign-out.
