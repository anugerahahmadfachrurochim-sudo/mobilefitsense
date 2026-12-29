import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

class FitSenseTheme {
  static const ink = AppColors.navy;
  static const navy = AppColors.navy;
  static const orange = Color(0xFFFF6B2C);
  static const orangeSoft = Color(0xFFFFE3D6);
  static const lime = AppColors.lime;
  static const muted = Color(0xFF8A94A6);
  static const surface = Color(0xFFF7F7F5);
  static const darkSurface = Color(0xFF000000);
  static const darkCard = Color(0xFF121212);

  static ThemeData get data => _build(Brightness.light);

  static ThemeData get darkData => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: orange,
          brightness: brightness,
        ).copyWith(
          primary: orange,
          onPrimary: Colors.white,
          secondary: isDark ? lime : ink,
          onSecondary: isDark ? ink : Colors.white,
          surface: isDark ? darkCard : Colors.white,
          surfaceContainerHighest: isDark
              ? const Color(0xFF1B2A44)
              : const Color(0xFFF2F4F7),
          outline: isDark ? Colors.white24 : const Color(0xFFE4E7EC),
          error: const Color(0xFFD92D20),
        );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Instrument Sans',
      colorScheme: scheme,
      // No ink splash or press highlight anywhere: taps are feedback-free
      // (buttons stay visually stable while pressed).
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textTheme:
          TextTheme(
            headlineLarge: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
            ),
            headlineMedium: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
            ),
            headlineSmall: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
            titleLarge: AppTextStyles.sectionTitle,
            titleMedium: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            titleSmall: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            bodyLarge: const TextStyle(fontSize: 16, height: 1.45),
            bodyMedium: AppTextStyles.body,
            labelLarge: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ).apply(
            bodyColor: isDark ? Colors.white : ink,
            displayColor: isDark ? Colors.white : ink,
          ),
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: 0,
        leadingWidth: 40,
        titleTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : ink,
        ),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(Icons.chevron_left),
      ),
      cardTheme: CardThemeData(
        color: isDark ? darkCard : Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
                : const Color(0xFFE6E8EC),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: orange,
          foregroundColor: Colors.white,
          overlayColor: Colors.transparent,
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? Colors.white : ink,
          overlayColor: Colors.transparent,
          minimumSize: const Size(48, 52),
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(overlayColor: Colors.transparent),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? darkCard : const Color(0xFFF2F4F7),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : ink,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outline, thickness: 1),
      // The tab indicator is the only line under the tabs: no divider
      // doubling it, so the two never overlap on one background.
      tabBarTheme: const TabBarThemeData(dividerColor: Colors.transparent),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? darkCard : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: orange, width: 1.6),
        ),
      ),
    );
  }
}
