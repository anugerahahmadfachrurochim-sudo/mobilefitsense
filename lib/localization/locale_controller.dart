import 'package:material_ui/material_ui.dart';

Locale localeFromLanguageCode(String? code) =>
    code == 'id' ? const Locale('id') : const Locale('en');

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

  static LocaleController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<FitSenseLocaleScope>();
    assert(scope != null, 'FitSenseLocaleScope is missing above this context.');
    return scope!.notifier!;
  }
}
