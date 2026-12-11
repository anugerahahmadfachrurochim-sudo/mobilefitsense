import 'package:material_ui/material_ui.dart';

class FitSenseTheme {
  static const navy = Color(0xFF0D1930);
  static const lime = Color(0xFFB8F44A);
  static const muted = Color(0xFF6B7890);
  static const surface = Color(0xFFF6F8F4);
  static const darkSurface = Color(0xFF0A1222);
  static const darkCard = Color(0xFF121F35);

  static ThemeData get data => _build(Brightness.light);

  static ThemeData get darkData => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Instrument Sans',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontSize: 16),
        bodyMedium: TextStyle(fontSize: 14),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      colorScheme: ColorScheme.fromSeed(seedColor: lime, brightness: brightness)
          .copyWith(
            primary: isDark ? lime : navy,
            onPrimary: isDark ? navy : Colors.white,
            secondary: lime,
            surface: isDark ? darkSurface : surface,
          ),
      scaffoldBackgroundColor: isDark ? darkSurface : surface,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? darkSurface : surface,
        foregroundColor: isDark ? Colors.white : navy,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: isDark ? darkCard : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? darkCard : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.white12 : Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: isDark ? lime : navy, width: 1.5),
        ),
      ),
    );
  }
}
