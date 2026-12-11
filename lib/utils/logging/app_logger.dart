import 'package:material_ui/material_ui.dart';

typedef AppLogWriter = void Function(String message);

enum AppLogLevel { debug, info, warning, error }

class AppLogger {
  AppLogger({AppLogWriter? writer}) : _writer = writer ?? debugPrint;

  final AppLogWriter _writer;

  void debug(String message, {Map<String, Object?> data = const {}}) =>
      _write(AppLogLevel.debug, message, data);

  void info(String message, {Map<String, Object?> data = const {}}) =>
      _write(AppLogLevel.info, message, data);

  void warning(String message, {Map<String, Object?> data = const {}}) =>
      _write(AppLogLevel.warning, message, data);

  void error(
    String message, {
    Object? error,
    Map<String, Object?> data = const {},
  }) {
    final details = {...data, if (error != null) 'error': error.toString()};
    _write(AppLogLevel.error, message, details);
  }

  void _write(AppLogLevel level, String message, Map<String, Object?> data) {
    final suffix = data.isEmpty ? '' : ' ${sanitize(data)}';
    _writer('[${level.name.toUpperCase()}] $message$suffix');
  }

  static Map<String, Object?> sanitize(Map<String, Object?> data) {
    return data.map(
      (key, value) => MapEntry(
        key,
        _isSensitive(key) ? '[REDACTED]' : _sanitizeValue(value),
      ),
    );
  }

  static Object? _sanitizeValue(Object? value) {
    if (value is Map<String, Object?>) return sanitize(value);
    if (value is List) {
      return value.map(_sanitizeValue).toList(growable: false);
    }
    return value;
  }

  static bool _isSensitive(String key) {
    final normalized = key.toLowerCase();
    return normalized.contains('token') ||
        normalized.contains('secret') ||
        normalized.contains('password') ||
        normalized.contains('refresh');
  }
}
