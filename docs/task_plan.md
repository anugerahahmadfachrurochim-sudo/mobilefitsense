# Task: Split FitSense settings into detailed feature screens

## Phases
- [x] Phase 1: Add failing widget coverage
- [x] Phase 2: Implement reusable settings navigation and feature screens
- [x] Phase 3: Wire the settings hub and localization
- [x] Phase 4: Run analysis, focused tests, and the full suite

## Decisions
| Decision | Rationale |
|---|---|
| Use one screen per settings domain | Matches the request for separate, detailed feature pages and keeps mobile navigation readable. |
| Reuse existing domain screens | Avoids duplicating Body Metrics, Goals, Health Assessment, Symptom Checker, and Nutrition flows. |
| Keep notification settings local | The current app has local preference storage; push delivery needs a later backend contract. |
| Keep export/support transparent | No export/support API exists yet, so the UI must not claim an unimplemented operation completed. |

## Errors Encountered
| Error | Attempt | Resolution |
|---|---:|---|
| Task docs described the pre-split single-`ListView` settings screen, while HEAD already contained the hub and feature screens | 1 | Verified the current implementation against the four decisions with focused widget coverage, then updated `docs/progress.md` and `docs/findings.md` to match the verified state. |
