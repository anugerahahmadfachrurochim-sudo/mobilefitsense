# Mobile Architecture Flow

Alur aplikasi mobile FitSense. / FitSense mobile application flow.

```mermaid
flowchart TD
    A[main.dart] --> B[App / MaterialApp]
    B --> C[AppLocalizations: id / en]
    B --> D[Splash screen]
    D --> E{Session available?}
    E -->|No| F[Onboarding / Google sign-in]
    E -->|Yes| G[AppShell + bottom navigation]
    G --> H[Home]
    G --> I[Activity]
    G --> J[Health]
    G --> K[Workout]
    G --> L[Profile / Menu]

    I --> M[ActivityScreen]
    M --> N[LogActivityScreen]
    M --> O[LiveActivityScreen]
    O --> P[LiveActivityController]
    P --> Q[Geolocator GPS stream]
    O --> R[FlutterMap + OpenStreetMap]
    O --> S[ActivityMlService]

    I --> T[ActivityRepository]
    J --> U[HealthRepository]
    K --> V[WorkoutRepository]

    T --> W[ApiClient]
    T --> X[CacheService]
    T --> Y[SyncService]
    W --> Z[FitSense backend API]
```

## Layers

- **Presentation**: screens and widgets under `lib/features/`.
- **Controllers**: change notifiers such as `LiveActivityController`.
- **Data**: repositories under `lib/data/repositories/`.
- **Transport**: `ApiClient`, which attaches auth, request id, and the active
  `locale` so backend text comes back in Indonesian or English.
- **Offline**: cache and sync queue keep writes when the network is down.
- **Wiring**: `AppBindings` supplies repositories to the widget tree.

## Activity tracking

1. The user picks a sport: fitness, gym, home workout, jogging, running,
   cycling, or walking.
2. GPS fixes are filtered for accuracy and impossible jumps.
3. Valid points extend the route polyline and the distance in meters.
4. Distance is shown in meters below 1 km and kilometers above it.
5. Pace, average/max speed, elevation, splits, and calories update live.
6. The on-device ML card shows intensity, performance score, confidence, and
   a bilingual recommendation.
7. Finishing the session writes it through `ActivityRepository`, which falls
   back to the offline queue when the API is unavailable.
