import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/services/google_profile_parser.dart';

void main() {
  const parser = GoogleProfileParser();

  test('reads gender and a complete birthday', () {
    final profile = parser.parse({
      'genders': [
        {'value': 'male'},
      ],
      'birthdays': [
        {
          'date': {'year': 1995, 'month': 4, 'day': 12},
        },
      ],
    });

    expect(profile.gender, 'male');
    expect(profile.birthDate, DateTime(1995, 4, 12));
  });

  test('ignores hidden birth years and unknown genders', () {
    final profile = parser.parse({
      'genders': [
        {'value': 'unspecified'},
      ],
      'birthdays': [
        {
          'date': {'month': 4, 'day': 12},
        },
      ],
    });

    expect(profile.gender, isNull);
    expect(profile.birthDate, isNull);
  });

  test('rejects impossible calendar dates', () {
    final profile = parser.parse({
      'birthdays': [
        {
          'date': {'year': 2023, 'month': 2, 'day': 31},
        },
      ],
    });

    expect(profile.birthDate, isNull);
  });

  test('handles an empty response', () {
    final profile = parser.parse({});

    expect(profile.gender, isNull);
    expect(profile.birthDate, isNull);
  });
}
