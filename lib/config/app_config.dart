/// Build-time configuration shared by the mobile app.
///
/// Override values with `--dart-define`, for example:
/// `flutter run --dart-define=API_BASE_URL=https://api.example.com`.
class AppConfig {
  const AppConfig._();

  /// Base URL of the FitSense backend (no trailing slash).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  /// Default timeout for a single HTTP request.
  static const Duration requestTimeout = Duration(seconds: 15);

  /// How long cached API data stays fresh before a background refresh.
  static const Duration cacheFreshFor = Duration(minutes: 10);

  /// Local development commonly talks to the emulator host over plain HTTP.
  static bool get usesCleartextLocalApi => apiBaseUrl.startsWith('http://');
}
