---
layout: default
title: Mobile diagrams
---
# Mobile diagrams

This page gives the use case and state context; the architecture, data flow and model pages add class, activity and sequence views.

```mermaid
flowchart LR
  U((User)) --> A[Sign in and manage profile]
  U --> B[Log activity/workout and goals]
  U --> C[Review health, sleep and nutrition]
  U --> D[Use a Wear OS device]
  U --> E[View educational AI insights]
  W((Watch)) --> D
  A --> API[FitSense backend API]
  B --> API
  C --> API
  D --> API
  E --> API --> ML[ML service]
```

```mermaid
flowchart TD
  Start[Open feature] --> Read[Repository reads API]
  Read --> Good{Network result?}
  Good -->|Yes| Fresh[Render fresh data and cache]
  Good -->|No, cache exists| Stale[Render stale data with status]
  Good -->|No cache| Error[Render retryable error]
  Fresh --> Write[User submits change]
  Write --> Online{API reachable?}
  Online -->|Yes| Saved[Save and show confirmed]
  Online -->|No| Pending[Queue idempotent write]
  Pending --> Retry[SyncService replays after reconnect]
  Retry --> Saved
```
