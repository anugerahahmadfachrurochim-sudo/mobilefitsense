/// Optional Google account fields read through the People API.
class GoogleProfile {
  const GoogleProfile({this.gender, this.birthDate});

  final String? gender;
  final DateTime? birthDate;
}
