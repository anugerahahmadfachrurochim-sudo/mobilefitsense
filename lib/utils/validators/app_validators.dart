abstract final class AppValidators {
  static String? required(
    String? value, {
    String message = 'This field is required.',
  }) {
    return value == null || value.trim().isEmpty ? message : null;
  }

  static String? integer(
    String? value, {
    int? min,
    int? max,
    String message = 'Enter a valid whole number.',
  }) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = int.tryParse(value.trim());
    if (parsed == null) return message;
    if (min != null && parsed < min) return message;
    if (max != null && parsed > max) return message;
    return null;
  }

  static String? decimal(
    String? value, {
    double? min,
    double? max,
    String message = 'Enter a valid number.',
  }) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    if (parsed == null) return message;
    if (min != null && parsed < min) return message;
    if (max != null && parsed > max) return message;
    return null;
  }
}
