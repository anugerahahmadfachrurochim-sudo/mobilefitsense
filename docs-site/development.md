---
layout: default
title: Mobile development
---
# Mobile development

```powershell
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d <device-id> --dart-define=API_BASE_URL=<reachable-api-url>
```

Use `10.0.2.2` only from Android emulator. Physical devices need the host LAN address. The Spring Boot, PostgreSQL and Python ML components are not included in this checkout; start them separately or use a deployed API as described on the [site home](index.md).

## Change checklist

- Add both Indonesian and English text for every visible string.
- Validate phone/watch layouts and permission-denied states.
- Preserve stable API IDs, user-scoped cache, stale status and idempotent replay.
- Keep source, confidence/quality and educational limitations visible for AI outputs.
- Run analyzer and relevant tests; do not add secrets or private health data to logs/issues.

For plugin/Gradle issues, run `flutter clean`, `flutter pub get`, then rebuild; never hand-edit generated registrant Java. For network issues, check emulator host mapping, backend port 8081 and auth mode. For ML issues, check `/health` and `/models`. For watch data, check pairing, permissions and provider availability.
