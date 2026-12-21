import 'package:flutter/foundation.dart';

/// Build-time configuration shared by the mobile app.
///
/// Override values with `--dart-define`, for example:
/// `flutter run --dart-define=API_BASE_URL=https://api.example.com`.
class AppConfig {
  const AppConfig._();

  static const String _configuredApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String? _runtimeOverride;

  /// Sets the server address chosen in the app settings. Call before the
  /// bindings are created (see `main.dart`).
  static void setRuntimeApiBaseUrl(String? value) {
    final trimmed = value?.trim();
    _runtimeOverride = trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  /// Base URL of the FitSense backend (no trailing slash).
  ///
  /// Priority: the runtime setting saved in the app, then `--dart-define`,
  /// then the platform default. The Android emulator reaches the host machine
  /// at `10.0.2.2`, while web, desktop, and the iOS simulator use
  /// `localhost`. A physical phone must point at the machine's LAN address
  /// (set it in the app under Account settings, or pass `API_BASE_URL`).
  static String get apiBaseUrl {
    final override = _runtimeOverride;
    if (override != null && override.isNotEmpty) return override;
    if (_configuredApiBaseUrl.isNotEmpty) return _configuredApiBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8081';
    }
    return 'http://localhost:8081';
  }

  /// Default timeout for a single HTTP request.
  static const Duration requestTimeout = Duration(seconds: 15);

  /// How long cached API data stays fresh before a background refresh.
  static const Duration cacheFreshFor = Duration(minutes: 10);

  /// Local development commonly talks to the emulator host over plain HTTP.
  static bool get usesCleartextLocalApi => apiBaseUrl.startsWith('http://');
}
