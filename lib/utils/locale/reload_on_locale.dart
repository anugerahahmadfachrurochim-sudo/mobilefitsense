import 'package:flutter/widgets.dart';

/// Tracks the active language for one screen.
///
/// Backend content is localized per request, so a screen that stays mounted
/// (for example inside an `IndexedStack`) must reload when the user switches
/// between Indonesian and English.
mixin ReloadOnLocaleChange<T extends StatefulWidget> on State<T> {
  String? _activeLocale;

  /// True on the first call and whenever the locale changed since the last
  /// call. Call it from [didChangeDependencies] before loading data.
  bool shouldReloadForLocale(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    if (_activeLocale == locale) return false;
    _activeLocale = locale;
    return true;
  }
}
