import 'package:material_ui/material_ui.dart';

abstract final class AppTextStyles {
  static TextStyle get pageTitle => const TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
  );

  static TextStyle get sectionTitle =>
      const TextStyle(fontSize: 18, fontWeight: FontWeight.w600);

  static TextStyle get body => const TextStyle(fontSize: 14, height: 1.45);
  static TextStyle get label =>
      const TextStyle(fontSize: 13, fontWeight: FontWeight.w600);
}
