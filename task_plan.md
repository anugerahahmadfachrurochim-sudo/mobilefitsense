# Task Plan: FitSense Mobile Full-Stack Structure Completion

## Goal
Complete the requested feature-first Flutter structure, populate every previously empty folder with useful production code, register the real assets and required dependencies, and preserve all existing screens and tests.

## Phases
- [x] Phase 1: Inventory current code, assets, dependencies, and verification baseline
- [x] Phase 2: Add architecture design and shared foundation files
- [x] Phase 3: Populate data, utility, binding, and common layers
- [x] Phase 4: Populate feature controllers and feature models without breaking screens
- [x] Phase 5: Register assets/fonts and install only required dependencies
- [x] Phase 6: Add focused tests for new layers and run complete verification
- [x] Phase 7: Production-ready MVP wiring — shared `ApiClient`/`AppBindings`, per-UID cache, offline write queue with idempotency keys, stale/pending UI states, contract fixtures, root CI

## Acceptance Criteria
- Every directory under `lib/` that was empty has at least one meaningful Dart file.
- Existing screen behavior remains intact; no screen is overwritten or duplicated.
- Asset paths in `pubspec.yaml` match files that actually exist.
- Dependencies are justified by implemented code and resolve successfully.
- `flutter analyze` has no issues.
- `flutter test` passes completely.
- Full-stack boundaries remain explicit: screens/controllers -> repositories/services -> authenticated API/backend.

## Decisions
- Preserve existing `setState` screen implementations for this migration; introduce controllers as testable feature orchestration boundaries without forcing a risky screen rewrite.
- Keep feature-specific models under `features/<feature>/models`; use `data/models` for shared transport/result contracts.
- Backend is the Laravel for Rust service in `../backend` (PostgreSQL `fitsense`); Firebase Auth owns identity. No second backend or duplicate authentication flow.
- Cache/queue use the existing SharedPreferences wrapper; repositories stay network-only when the UID provider returns null (signed out/tests).
- Keep legacy `FitnessApi`/`HealthApi`/`ProfileService` as compatibility wrappers over repositories until all consumers migrate; screens resolve production services from `AppBindingsScope`.

## Errors Encountered
- The previous session introduced `app.dart`; its localization and startup wiring must be verified before final completion.

## Status
**Status: Complete.** `flutter analyze` reports no issues and `flutter test`
passes (including `test/contracts_test.dart` fixture tests). Root CI in
`../.github/workflows/ci.yml` runs analyze + test. Nothing was committed or
pushed.
