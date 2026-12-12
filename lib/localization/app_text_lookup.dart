/// Read access to the backend-provided UI text.
///
/// The localization layer depends on this narrow contract instead of the
/// concrete store so tests can provide a plain in-memory implementation.
abstract interface class AppTextLookup {
  /// Returns the value for [key] in [languageCode] (`id` or `en`), or `null`
  /// when the backend has no entry and the bundled fallback should be used.
  String? textValue(String key, String languageCode);
}
