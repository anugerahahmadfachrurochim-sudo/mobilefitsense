---
layout: default
title: FitSense Mobile and Wear OS
---

# FitSense Mobile and Wear OS

FitSense is a Flutter client for Android phones and Wear OS watches. It provides activity, health, sleep, mindfulness, nutrition, workout, goals, progress and educational AI-assisted insights. **Bahasa Indonesia:** FitSense adalah aplikasi Flutter untuk ponsel Android dan Wear OS dengan fitur aktivitas, kesehatan, tidur, mindfulness, nutrisi, latihan, sasaran, progres, dan insight edukasional berbantuan AI.

> Health and model output are educational estimates, not diagnosis or treatment. App content is localized in Indonesian (`id`) and English (`en`).

## System map

```mermaid
flowchart LR
  Phone[Flutter phone] --> API[Spring Boot API]
  Watch[Wear OS app] --> API
  Watch <--> DataLayer[Wear Data Layer]
  DataLayer <--> Phone
  API --> DB[(PostgreSQL)]
  API --> ML[FastAPI ML service]
  Phone --> Auth[Firebase Auth]
  Watch --> Sensors[Health Connect and sensors]
```

The app uses controllers, feature repositories, a shared `ApiClient`, per-user cache and offline write queue. Requests carry locale and request metadata; mutations use idempotency keys. See [Architecture](architecture.md), [Diagrams](diagrams.md), [Data flows](data-flow.md), and [Development](development.md).

## Get started

From repository root, start PostgreSQL with `docker compose -f backendfitsense/compose.yaml up -d postgres`. Start ML with `python -m src.api.main` from `machine-learning-fitsense/`, and backend with the local Maven profile from `backendfitsense/`. Then run:

```powershell
cd mobilefitsense
flutter pub get
flutter devices
flutter run -d <device-id> --dart-define=API_BASE_URL=http://10.0.2.2:8081
```

Use `10.0.2.2` only from Android emulator. A physical device needs a reachable development host LAN address. For Wear OS, select its own device ID and pair phone/watch for Data Layer transfer.

## Main guides

- [Architecture and feature boundaries](architecture.md)
- [Use cases, class, activity, data and sequence diagrams](diagrams.md)
- [Caching, offline replay and wearable data](data-flow.md)
- [Setup, localization, testing and debugging](development.md)
- [On-device model asset contract](model-assets.md)

## Quality and privacy

Run `flutter analyze` and `flutter test`. Handle permission denial, stale cache and pending writes visibly. Do not put tokens or personal health data in logs. Health measurements must come from a user, device or provider; never fabricate missing sensor readings.
