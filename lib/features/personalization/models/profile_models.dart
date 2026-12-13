import '../../../utils/helpers/iso_date.dart';

typedef ProfileLoader = Future<ProfileDraft> Function();

class ProfileDraft {
  const ProfileDraft({
    this.firstName = '',
    this.middleName = '',
    this.lastName = '',
    this.username = '',
    this.birthPlace = '',
    this.birthDate,
    this.gender = '',
    this.heightCm,
    this.weightKg,
    this.activityLevel = '',
    this.goal = '',
    this.locale = 'id',
    this.units = 'metric',
    this.bio = '',
    this.avatarUrl = '',
  });

  final String firstName;
  final String middleName;
  final String lastName;
  final String username;
  final String birthPlace;
  final DateTime? birthDate;
  final String gender;
  final double? heightCm;
  final double? weightKg;
  final String activityLevel;
  final String goal;
  final String locale;
  final String units;
  final String bio;
  final String avatarUrl;

  factory ProfileDraft.fromJson(Map<String, dynamic> json) {
    return ProfileDraft(
      firstName: json['firstName'] as String? ?? '',
      middleName: json['middleName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      username: json['username'] as String? ?? '',
      birthPlace: json['birthPlace'] as String? ?? '',
      birthDate: DateTime.tryParse(json['birthDate'] as String? ?? ''),
      gender: json['gender'] as String? ?? '',
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      activityLevel: json['activityLevel'] as String? ?? '',
      goal: json['goal'] as String? ?? '',
      locale: json['locale'] as String? ?? 'id',
      units: json['units'] as String? ?? 'metric',
      bio: json['bio'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'middleName': middleName,
    'lastName': lastName,
    'username': username,
    'birthPlace': birthPlace,
    if (birthDate != null) 'birthDate': isoDate(birthDate!),
    'gender': gender,
    if (heightCm != null) 'heightCm': heightCm,
    if (weightKg != null) 'weightKg': weightKg,
    'activityLevel': activityLevel,
    'goal': goal,
    'locale': locale,
    'units': units,
    'bio': bio,
    'avatarUrl': avatarUrl,
  };
}
