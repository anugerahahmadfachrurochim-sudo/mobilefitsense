import '../models/google_profile.dart';

/// Parses the subset of the Google People API response FitSense can use.
///
/// Google returns birthdays without a year when the user hides it; those are
/// ignored rather than inventing a year. Place of birth is not part of the
/// Google profile API.
class GoogleProfileParser {
  const GoogleProfileParser();

  GoogleProfile parse(Map<String, dynamic> body) {
    return GoogleProfile(
      gender: _gender(body['genders']),
      birthDate: _birthday(body['birthdays']),
    );
  }

  String? _gender(Object? raw) {
    if (raw is! List) return null;
    for (final entry in raw.whereType<Map>()) {
      final value = entry['value'];
      if (value is String) {
        final normalized = value.toLowerCase();
        if (normalized == 'male' ||
            normalized == 'female' ||
            normalized == 'other') {
          return normalized;
        }
      }
    }
    return null;
  }

  DateTime? _birthday(Object? raw) {
    if (raw is! List) return null;
    for (final entry in raw.whereType<Map>()) {
      final date = entry['date'];
      if (date is! Map) continue;
      final year = date['year'];
      final month = date['month'];
      final day = date['day'];
      if (year is int && month is int && day is int) {
        final parsed = DateTime(year, month, day);
        if (parsed.year == year && parsed.month == month && parsed.day == day) {
          return parsed;
        }
      }
    }
    return null;
  }
}
