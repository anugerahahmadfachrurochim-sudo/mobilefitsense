# Task: Split FitSense settings into detailed feature screens

## Phases
- [ ] Phase 1: Add failing widget coverage
- [ ] Phase 2: Implement reusable settings navigation and feature screens
- [ ] Phase 3: Wire the settings hub and localization
- [ ] Phase 4: Run analysis, focused tests, and the full suite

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
