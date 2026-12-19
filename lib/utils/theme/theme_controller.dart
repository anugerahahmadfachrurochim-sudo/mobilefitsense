import 'package:material_ui/material_ui.dart';

enum FitSenseThemeMode {
  system,
  light,
  night;

  ThemeMode get materialMode {
    switch (this) {
      case FitSenseThemeMode.system:
        return ThemeMode.system;
      case FitSenseThemeMode.light:
        return ThemeMode.light;
      case FitSenseThemeMode.night:
        return ThemeMode.dark;
    }
  }

  String get label {
    switch (this) {
      case FitSenseThemeMode.system:
        return 'System';
      case FitSenseThemeMode.light:
        return 'Light';
      case FitSenseThemeMode.night:
        return 'Dark';
    }
  }

  IconData get icon {
    switch (this) {
      case FitSenseThemeMode.system:
        return Icons.brightness_auto_outlined;
      case FitSenseThemeMode.light:
        return Icons.light_mode_outlined;
      case FitSenseThemeMode.night:
        return Icons.dark_mode_outlined;
    }
  }
}

FitSenseThemeMode themeModeFromName(String? name) => switch (name) {
  'light' => FitSenseThemeMode.light,
  'dark' || 'night' => FitSenseThemeMode.night,
  _ => FitSenseThemeMode.system,
};

class ThemeController extends ChangeNotifier {
  ThemeController({
    FitSenseThemeMode initialMode = FitSenseThemeMode.system,
    this.persist,
  }) : _mode = initialMode;

  FitSenseThemeMode _mode;
  final void Function(FitSenseThemeMode mode)? persist;

  FitSenseThemeMode get mode => _mode;

  void setMode(FitSenseThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    persist?.call(mode);
    notifyListeners();
  }
}

class FitSenseThemeScope extends InheritedNotifier<ThemeController> {
  const FitSenseThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<FitSenseThemeScope>();
    assert(scope != null, 'FitSenseThemeScope is missing above this context.');
    return scope!.notifier!;
  }
}
