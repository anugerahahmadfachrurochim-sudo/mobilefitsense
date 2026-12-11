import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/utils/theme/theme_controller.dart';

void main() {
  test('system theme follows the operating system automatically', () {
    expect(FitSenseThemeMode.system.materialMode, ThemeMode.system);
  });

  test('light and night themes map to explicit Flutter modes', () {
    expect(FitSenseThemeMode.light.materialMode, ThemeMode.light);
    expect(FitSenseThemeMode.night.materialMode, ThemeMode.dark);
  });
}
