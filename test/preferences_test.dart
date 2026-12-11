import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/localization/locale_controller.dart';
import 'package:mobile/data/services/preferences_service.dart';
import 'package:mobile/utils/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('theme mode defaults to system when nothing is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final mode = await PreferencesService().loadThemeMode();
    expect(mode, FitSenseThemeMode.system);
  });

  test('saved theme mode is restored', () async {
    SharedPreferences.setMockInitialValues({'fitsense_theme_mode': 'night'});
    final mode = await PreferencesService().loadThemeMode();
    expect(mode, FitSenseThemeMode.night);
  });

  test('unknown stored theme mode falls back to system', () async {
    SharedPreferences.setMockInitialValues({'fitsense_theme_mode': 'bogus'});
    final mode = await PreferencesService().loadThemeMode();
    expect(mode, FitSenseThemeMode.system);
  });

  test('saved locale is restored and defaults to Indonesian', () async {
    SharedPreferences.setMockInitialValues({'fitsense_locale': 'en'});
    expect(await PreferencesService().loadLocale(), const Locale('en'));

    SharedPreferences.setMockInitialValues({});
    expect(await PreferencesService().loadLocale(), const Locale('id'));
  });

  test('saving theme and locale writes to preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final service = PreferencesService();

    await service.saveThemeMode(FitSenseThemeMode.light);
    await service.saveLocale(const Locale('en'));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('fitsense_theme_mode'), 'light');
    expect(prefs.getString('fitsense_locale'), 'en');
  });

  test('theme controller persists changes through callback', () async {
    FitSenseThemeMode? persisted;
    final controller = ThemeController(persist: (mode) => persisted = mode);

    controller.setMode(FitSenseThemeMode.night);
    expect(persisted, FitSenseThemeMode.night);

    controller.setMode(FitSenseThemeMode.night);
    expect(controller.mode, FitSenseThemeMode.night);
  });

  test('locale controller persists changes through callback', () async {
    Locale? persisted;
    final controller = LocaleController(
      persist: (locale) => persisted = locale,
    );

    controller.setLocale(const Locale('en'));
    expect(persisted, const Locale('en'));
  });
}
