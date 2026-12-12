String readTextString(Object? value, {String fallback = ''}) {
  if (value is String && value.trim().isNotEmpty) return value;
  return fallback;
}

String? readNullableTextString(Object? value) {
  if (value is String && value.isNotEmpty) return value;
  return null;
}
