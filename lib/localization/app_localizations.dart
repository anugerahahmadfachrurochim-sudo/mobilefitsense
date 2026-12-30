import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app_text_lookup.dart';

part 'activity.dart';
part 'appearance.dart';
part 'auth.dart';
part 'body_metrics.dart';
part 'common.dart';
part 'fitness.dart';
part 'goal_plan_fallback_text.dart';
part 'goals.dart';
part 'gym.dart';
part 'health.dart';
part 'health_intelligence.dart';
part 'health_vitals.dart';
part 'history.dart';
part 'home.dart';
part 'insights.dart';
part 'ml_labels.dart';
part 'navigation.dart';
part 'notifications.dart';
part 'nutrition.dart';
part 'organs.dart';
part 'onboarding.dart';
part 'profile.dart';
part 'progress.dart';
part 'safety.dart';
part 'security.dart';
part 'settings.dart';
part 'settings_fallback_text.dart';
part 'states.dart';
part 'support.dart';
part 'activity_sync.dart';
part 'wear.dart';
part 'wellness.dart';
part 'workout.dart';

/// Uppercases the first letter of every word while leaving the rest of the
/// word untouched, so acronyms such as BPM or API stay intact.
String titleCase(String value) {
  return value.replaceAllMapped(
    RegExp(r'(^|[\s\-/(])([a-z])'),
    (match) => '${match[1]}${match[2]!.toUpperCase()}',
  );
}

/// Bilingual UI text for FitSense.
///
/// Values come from the backend catalog when [textLookup] has them, otherwise
/// from the bundled per-page fallbacks that mirror the backend seeders.
class AppLocalizations {
  const AppLocalizations(this.locale, {this.textLookup});

  final Locale locale;
  final AppTextLookup? textLookup;

  bool get isIndonesian => locale.languageCode.toLowerCase() == 'id';

  static const delegate = _AppLocalizationsDelegate();
  static const supportedLocales = [Locale('en'), Locale('id')];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('id'));
  }

  /// Builds a delegate bound to one catalog revision. `app.dart` recreates it
  /// after [AppTextLookup] content changes so `Localizations` can reload.
  static LocalizationsDelegate<AppLocalizations> delegateFor(
    AppTextLookup lookup,
    int revision,
  ) {
    return _AppLocalizationsDelegate(lookup: lookup, revision: revision);
  }

  /// Resolves [key] from the backend catalog first, then from the bundled
  /// page maps, and finally returns the key so missing text is visible.
  String _text(String key, Map<String, String> id, Map<String, String> en) {
    final language = isIndonesian ? 'id' : 'en';
    final backendValue = textLookup?.textValue(key, language);
    if (backendValue != null && backendValue.isNotEmpty) return backendValue;
    return (isIndonesian ? id[key] : en[key]) ?? key;
  }

  /// Fills `{name}` placeholders. Unknown placeholders stay visible so a
  /// backend typo is easy to spot instead of silently disappearing.
  String _format(String template, Map<String, String> values) {
    if (values.isEmpty) return template;
    return template.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (match) => values[match[1]] ?? match[0]!,
    );
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate({this.lookup, this.revision = 0});

  final AppTextLookup? lookup;
  final int revision;

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  SynchronousFuture<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(
        AppLocalizations(locale, textLookup: lookup),
      );

  @override
  bool shouldReload(_AppLocalizationsDelegate old) =>
      old.lookup != lookup || old.revision != revision;
}
