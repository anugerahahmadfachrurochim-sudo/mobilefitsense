import 'profile_models.dart';

/// Mirrors the backend's eight-field profile completion contract.
class ProfileCompletion {
  const ProfileCompletion._();

  static int percent(ProfileDraft profile) {
    final completed = [
      _hasText(profile.firstName),
      _hasText(profile.lastName),
      _hasText(profile.username),
      _hasText(profile.gender),
      profile.heightCm != null && profile.heightCm! > 0,
      profile.weightKg != null && profile.weightKg! > 0,
      _hasText(profile.activityLevel),
      _hasText(profile.goal),
    ].where((value) => value).length;

    return ((completed / 8) * 100).round();
  }

  static bool _hasText(String value) => value.trim().isNotEmpty;
}
