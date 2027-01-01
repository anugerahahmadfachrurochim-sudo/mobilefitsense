# FitSense Mobile documentation

This directory explains the Flutter phone and Wear OS client, boundaries to the backend and ML API, data lifecycle, contributor workflow and diagrams. It documents intended behavior alongside source; implementation and automated contracts are the final authority.

## Contents

| Guide | Reader goal |
|---|---|
| [Architecture](architecture.md) | Understand app layers, composition, features and runtime boundaries |
| [Diagrams](diagrams.md) | Read use cases, class relationships, activity flows and system data paths |
| [Data and sync flow](data-flow.md) | Understand caches, offline writes, wearable input and replay semantics |
| [Development](development.md) | Set up, run, localize, test and debug phone/watch work |
| [Current plan and release status](plans/README.md) | See what is implemented, what remains unverified and release checks |
| [Model assets](../assets/models/README.md) | Understand the optional on-device motion model contract |
| [Docs site](../docs-site/index.md) | Navigate the Jekyll-rendered documentation |

## System boundary

```mermaid
flowchart LR
  P[Phone Flutter app] --> A[Spring Boot API]
  W[Wear OS Flutter target] --> A
  W <--> D[Wear Data Layer]
  D <--> P
  A --> DB[(PostgreSQL)]
  A --> M[Python ML API]
  P --> F[Firebase Auth]
  W --> H[Health Connect and sensors]
```

The client owns interaction, local state, permissions and request presentation. Backend owns authorization, persistence and service orchestration. ML returns model/rule results; the app preserves screening and confidence context.

Application UI content must be available in Indonesian and English. This documentation is primarily English with Indonesian summaries where useful. When changing UI behavior, update both localization catalogs and document new permissions, data or user-visible limitations.
