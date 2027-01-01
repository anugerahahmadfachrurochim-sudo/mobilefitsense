# Findings

- `SettingsScreen` (`lib/features/personalization/screens/settings/settings_screen.dart`) is now a settings hub: it shows quick notification switches, five feature tiles (Account, Notifications, Health & data, Privacy & security, Help & about), direct shortcuts (Edit profile, Language, Appearance, Watch, Privacy policy, Open-source licenses), and sign out. The detailed settings sections no longer live in a single `ListView` on this screen.
- Each settings domain has its own screen: `account_settings_screen.dart`, `notification_settings_screen.dart`, `health_data_settings_screen.dart`, `privacy_security_screen.dart`, and `help/help_about_screen.dart` (with FAQ, topic, support, privacy detail, and licenses subpages).
- `health_data_settings_screen.dart` reuses existing domain screens (`BodyMetricsScreen`, `GoalsScreen`, `HealthAssessmentScreen`, `SymptomCheckerScreen`, `NutritionScreen`) instead of duplicating their flows.
- `PreferencesService` already supports boolean flags and is used by the hub and notification screen for notification preferences (`fitsense_notify_workout`, `fitsense_notify_health`, and detailed controls); notification settings remain local.
- Export uses the real `DataExportService` JSON export with a share sheet and a copyable fallback, and surfaces a failure snackbar instead of claiming success. Support submission goes through `supportRepository.submit`; when the repository is unavailable the form shows a failure message rather than a fake success.
- Feature screens load backend content via `SettingsContentPageView` with localized fallback pages (`settings_content_*_fallback.dart` and `settings_fallback_text.dart`).
- The app uses `material_ui` re-exports and `AppCard`/glass cards for the existing visual language.
- `AppLocalizations` defaults to Indonesian when no delegate is installed in widget tests.
