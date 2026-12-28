import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';

/// Saved preference first, then the device language, then English.
Locale localeFromLanguageCode(String? code) {
  final language = code ?? PlatformDispatcher.instance.locale.languageCode;
  return language == 'id' ? const Locale('id') : const Locale('en');
}

class LocaleController extends ChangeNotifier {
  LocaleController({Locale initialLocale = const Locale('en'), this.persist})
    : _locale = initialLocale;

  Locale _locale;
  final void Function(Locale locale)? persist;

  Locale get locale => _locale;

  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    persist?.call(locale);
    notifyListeners();
  }
}

class FitSenseLocaleScope extends InheritedNotifier<LocaleController> {
  const FitSenseLocaleScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<FitSenseLocaleScope>()
        ?.notifier;
  }

  static LocaleController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(
      controller != null,
      'FitSenseLocaleScope is missing above this context.',
    );
    return controller!;
  }
}
