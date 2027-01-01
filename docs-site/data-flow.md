---
layout: default
title: Mobile data flow
---
# Mobile data flow

```mermaid
flowchart TD
  Permission{Permission available?} -->|No| Fallback[Explain unavailable/manual option]
  Permission -->|Yes| Sensor[Read sensor/provider]
  Sensor --> Validate[Validate source, time, units and quality]
  Validate --> Connected{Phone/backend reachable?}
  Connected -->|Yes| API[Send through Data Layer or API]
  Connected -->|No| Pending[Keep supported local pending record]
  Pending --> Retry[Reconnect and retry]
  Retry --> API
  API --> Persist[Backend validates and persists]
  Persist --> Refresh[Phone refreshes summary]
```

The client sends authenticated API requests with active locale and request ID; writes also carry an idempotency key. Values need a source and timestamp where applicable. A cached response is marked stale; queued writes are pending, not confirmed. For device commands, localization and verification, see [Development](development.md).
