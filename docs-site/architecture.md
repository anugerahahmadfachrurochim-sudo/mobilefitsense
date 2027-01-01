---
layout: default
title: Mobile architecture
---
# Mobile architecture

```mermaid
flowchart TD
  UI[features: screens and widgets] --> CTRL[feature controllers]
  CTRL --> REPO[data repositories / service boundary]
  REPO --> CLIENT[ApiClient]
  REPO --> LOCAL[cache and queued writes]
  CLIENT --> BACKEND[Spring Boot API]
  BACKEND --> PG[(PostgreSQL)]
  BACKEND --> ML[FastAPI ML service]
```

`AppBindings` is the composition root and provides shared services. Repositories own feature request/cache policy. `ApiClient` owns auth token attachment, locale, request ID, idempotency and typed API failure parsing. Phone and watch do not connect to PostgreSQL.

| Feature | Typical client boundary | Server domain |
|---|---|---|
| Activity/workout | Activity and workout repositories | activity, workouts, session |
| Health/symptom | Health API and health repositories | health, symptoms, intelligence |
| Nutrition/body metrics | Nutrition and body metric repositories | nutrition, body metrics |
| Sleep/mindfulness | Sleep repository and feature services | sleep, mindfulness |
| Profile/preferences | Profile and settings repositories | profile, content |
| Wear | device service, bridge, wear link repository | wear link, activity and health |
| ML insight | intelligence repository | intelligence endpoint and ML adapter |

Cache is per account; cached results can be stale. Network writes may be queued and replayed with the same idempotency key. Sign-out clears account-scoped local data. A model result must retain source, quality/confidence, locale and disclaimers. UI content supports Indonesian and English; stable codes do not change with locale.

See the [data-flow page](data-flow.md), [diagram page](diagrams.md), and [development page](development.md).
