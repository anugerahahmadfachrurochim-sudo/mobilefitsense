# Mobile and Wear OS development guide

## Local setup

1. Install Flutter/Android tools and check `flutter doctor -v`.
2. From this directory, run `flutter pub get`.
3. Start the Spring Boot/PostgreSQL/ML dependencies in their own checkout, or use an already deployed API. This repository contains the Flutter app and Firebase resources, not the backend source tree.
4. Run `flutter devices` and select the exact phone or watch identifier.
5. Set `API_BASE_URL` with `--dart-define`; use emulator host mapping only for an emulator.
6. Sign in with a development account and use non-sensitive sample data.

## Phone and watch workflows

- Phone: validate navigation, locale switching, auth, API error states, cache/stale display and queued mutation recovery.
- Watch: validate small-screen layouts, sensor permission lifecycle, no-data states, phone pairing, Data Layer transfer and standalone connectivity where supported.
- Do not validate phone/watch assumptions on only one target. Platform-specific plugins and permission behavior differ.
- Before changing a repository contract, inspect its controller, API client, backend endpoint and tests together.

## Localization workflow

1. Add a stable localization key to the source catalog.
2. Add both Indonesian and English text, including plural/date/unit forms if relevant.
3. Replace widget literals with the localization accessor.
4. Check both locales on phone and watch widths; ensure translated strings do not clip.
5. Keep API enum IDs stable and test locale propagation separately from UI display.

## Verification commands

```powershell
flutter pub get
flutter analyze
flutter test
flutter test test/contracts
flutter run -d <phone-device-id> --dart-define=API_BASE_URL=<reachable-api-url>
flutter run -d <wear-device-id> --dart-define=API_BASE_URL=<reachable-api-url>
```

Use focused tests when iterating. Contract fixtures in `test/contracts/` should agree with backend/ML schemas. Physical sensors and vendor integrations may need device tests beyond emulator coverage.

## Pull request checklist

- [ ] Phone and watch impact considered; permission-denied and unavailable states defined.
- [ ] Both `id` and `en` strings exist for user-visible content.
- [ ] API request/response and error changes agree with backend and contract fixtures.
- [ ] Cache keys, user isolation, stale state, queueing and idempotency remain correct.
- [ ] Health/ML output retains source, confidence/quality and educational disclaimer.
- [ ] `flutter analyze` and relevant `flutter test` checks pass.
- [ ] No token, key, personal health data or real user export appears in diff/logs.
- [ ] Documentation updated for changed flows/configuration.

## Debugging sequence

1. Confirm device target, app build mode and `API_BASE_URL`.
2. Check backend liveness and auth mode; inspect redacted logs by request ID.
3. For ML features, check ML `/health` and `/models`, then backend ML URL/key config.
4. For watch sensors, verify permission, provider availability, pairing and timestamp/source.
5. Separate rendering issues from repository/cache/network state with focused tests.

Never paste bearer tokens, signing credentials, private health records or complete production logs into a ticket.
