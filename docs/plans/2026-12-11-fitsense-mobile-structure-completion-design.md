# FitSense Mobile Structure Completion Design

## Intent

Complete FitSense's Flutter project structure so it follows the requested feature-first layout while remaining a working full-stack application. Empty directories will receive meaningful architecture code rather than placeholder files. Existing screens, authentication, health monitoring, home data, localization, theming, and tests remain the source of truth and are preserved.

## Goals

- Provide a complete, discoverable `lib/` architecture.
- Add testable controllers for each feature.
- Add shared models and result/error contracts.
- Add reusable device, HTTP, local-storage, logging, formatting, validation, and theme utilities.
- Correctly register all existing assets and fonts in `pubspec.yaml`.
- Keep Firebase Auth -> Go API -> Supabase boundaries intact.
- Verify every change with static analysis and the full Flutter test suite.

## Non-goals

- Rewriting every existing screen into a new state-management framework.
- Adding unused third-party packages just to fill directories.
- Replacing Firebase Auth, the Go backend, or Supabase.
- Claiming wearable integrations are complete before provider credentials and platform permissions exist.

## Architecture

```text
features/<feature>/screens
        |
features/<feature>/controllers
        |
data/repositories + data/services
        |
authenticated Go API
        |
Supabase PostgreSQL
```

Feature models stay close to their feature. Shared transport types belong in `data/models`. Common visual primitives belong in `common/widgets` and `common/styles`. Cross-cutting infrastructure belongs in `utils`.

## Implementation Approach

1. Inventory and baseline verification.
2. Add shared contracts and styles.
3. Add utility services with dependency injection and deterministic tests.
4. Add feature controllers/models that compose existing API clients.
5. Correct asset registration and add only necessary dependencies.
6. Run focused tests, analyzer, and the full test suite.

## Security and Reliability

- Client validation improves UX; server validation remains authoritative.
- Authenticated API clients must not accept a client-supplied UID as authority.
- HTTP failures become typed application failures and are not silently swallowed.
- Logs must not contain access tokens, refresh tokens, or sensitive health payloads.
- Health output remains wellness-oriented and non-diagnostic.
- Asset paths must be validated against files present in the repository.

## Acceptance Criteria

- No previously empty requested folder remains empty.
- No duplicate screen is introduced.
- `flutter pub get` succeeds.
- `flutter analyze` reports no issues.
- `flutter test` passes.
