String readContentString(Object? value, {String fallback = ''}) {
  return value is String && value.trim().isNotEmpty ? value : fallback;
}

String? readNullableContentString(Object? value) {
  final result = readContentString(value);
  return result.isEmpty ? null : result;
}
