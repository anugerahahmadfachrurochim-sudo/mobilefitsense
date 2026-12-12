import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/personalization/models/profile_models.dart';
import 'package:mobile/features/personalization/models/profile_completion.dart';

void main() {
  test('profile completion matches the backend eight-field contract', () {
    expect(
      ProfileCompletion.percent(
        const ProfileDraft(
          firstName: 'Ayu',
          lastName: 'Pratama',
          username: 'ayu',
          gender: 'female',
          heightCm: 165,
          weightKg: 58,
          activityLevel: 'active',
          goal: 'maintain',
        ),
      ),
      100,
    );
  });

  test('profile completion reports partial profile progress', () {
    expect(
      ProfileCompletion.percent(
        const ProfileDraft(firstName: 'Ayu', lastName: 'Pratama'),
      ),
      25,
    );
  });
}
