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

  /// Base URL of the FitSense backend (no trailing slash).
  ///
  /// Without an `API_BASE_URL` override the Android emulator reaches the host
  /// machine at `10.0.2.2`, while web, desktop, and the iOS simulator use
  /// `localhost`. A physical device needs the machine's LAN address passed in.
  static String get apiBaseUrl {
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
