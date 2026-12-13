part of 'app_localizations.dart';

// Profile text.

const Map<String, String> profileId = {
  'profile.google_account': 'Akun Google',
  'profile.language': 'Bahasa',
  'profile.english': 'English',
  'profile.indonesian': 'Bahasa Indonesia',
  'profile.units': 'Satuan',
  'profile.metric': 'Metric',
  'profile.imperial': 'Imperial',
  'profile.complete_profile': 'Lengkapi profil',
  'profile.tell_us_about_you': 'Ceritakan tentangmu',
  'profile.subtitle':
      'Data ini digunakan untuk personalisasi rekomendasi FitSense.',
  'profile.first_name': 'Nama depan',
  'profile.middle_name': 'Nama tengah (opsional)',
  'profile.last_name': 'Nama belakang',
  'profile.generated_full_name': 'Nama lengkap otomatis',
  'profile.full_name_auto': 'Nama lengkap akan dibuat otomatis',
  'profile.username': 'Username',
  'profile.birth_place': 'Tempat lahir',
  'profile.birth_date': 'Tanggal lahir',
  'profile.gender': 'Gender',
  'profile.height': 'Tinggi (cm)',
  'profile.weight': 'Berat (kg)',
  'profile.activity_level': 'Level aktivitas',
  'profile.fitness_goal': 'Tujuan fitness',
  'profile.bio_optional': 'Bio (opsional)',
  'profile.save_continue': 'Simpan dan lanjutkan',
  'profile.choose_birth_date': 'Pilih tanggal lahir terlebih dahulu.',
  'profile.save_failed': 'Data gagal disimpan. Coba lagi.',
  'profile.required': 'Wajib diisi',
  'profile.username_no_space': 'Username tidak boleh memiliki spasi',
  'profile.male': 'Laki-laki',
  'profile.female': 'Perempuan',
  'profile.other': 'Lainnya',
  'profile.sedentary': 'Sedentari',
  'profile.low_activity': 'Ringan',
  'profile.moderate': 'Sedang',
  'profile.active': 'Aktif',
  'profile.extreme': 'Sangat aktif',
  'profile.lose_weight': 'Menurunkan berat badan',
  'profile.maintain': 'Mempertahankan',
  'profile.build_muscle': 'Membangun otot',
  'profile.endurance': 'Meningkatkan endurance',
  'profile.account_information': 'Informasi akun',
  'profile.preferences': 'Preferensi profil',
  'profile.email': 'Email',
  'profile.details': 'Detail profil',
  'profile.no_profile_data':
      'Lengkapi profil untuk mendapatkan rekomendasi yang lebih personal.',
  'profile.profile_photo': 'Foto profil',
  'profile.change_photo': 'Ganti foto profil',
};

const Map<String, String> profileEn = {
  'profile.google_account': 'Google account',
  'profile.language': 'Language',
  'profile.english': 'English',
  'profile.indonesian': 'Bahasa Indonesia',
  'profile.units': 'Units',
  'profile.metric': 'Metric',
  'profile.imperial': 'Imperial',
  'profile.complete_profile': 'Complete profile',
  'profile.tell_us_about_you': 'Tell us about you',
  'profile.subtitle':
      'This data helps personalize your FitSense recommendations.',
  'profile.first_name': 'First name',
  'profile.middle_name': 'Middle name (optional)',
  'profile.last_name': 'Last name',
  'profile.generated_full_name': 'Generated full name',
  'profile.full_name_auto': 'Full name will be generated automatically',
  'profile.username': 'Username',
  'profile.birth_place': 'Birth place',
  'profile.birth_date': 'Birth date',
  'profile.gender': 'Gender',
  'profile.height': 'Height (cm)',
  'profile.weight': 'Weight (kg)',
  'profile.activity_level': 'Activity level',
  'profile.fitness_goal': 'Fitness goal',
  'profile.bio_optional': 'Bio (optional)',
  'profile.save_continue': 'Save and continue',
  'profile.choose_birth_date': 'Choose your birth date first.',
  'profile.save_failed': 'We could not save your data. Try again.',
  'profile.required': 'Required',
  'profile.username_no_space': 'Username cannot contain spaces',
  'profile.male': 'Male',
  'profile.female': 'Female',
  'profile.other': 'Other',
  'profile.sedentary': 'Sedentary',
  'profile.low_activity': 'Light',
  'profile.moderate': 'Moderate',
  'profile.active': 'Active',
  'profile.extreme': 'Extreme',
  'profile.lose_weight': 'Lose weight',
  'profile.maintain': 'Maintain',
  'profile.build_muscle': 'Build muscle',
  'profile.endurance': 'Improve endurance',
  'profile.account_information': 'Account information',
  'profile.preferences': 'Profile preferences',
  'profile.email': 'Email',
  'profile.details': 'Profile details',
  'profile.no_profile_data':
      'Complete your profile to get more personal recommendations.',
  'profile.profile_photo': 'Profile photo',
  'profile.change_photo': 'Change profile photo',
};

extension ProfileText on AppLocalizations {
  String get googleAccount =>
      _text('profile.google_account', profileId, profileEn);
  String get language => _text('profile.language', profileId, profileEn);
  String get english => _text('profile.english', profileId, profileEn);
  String get indonesian => _text('profile.indonesian', profileId, profileEn);
  String get units => _text('profile.units', profileId, profileEn);
  String get metric => _text('profile.metric', profileId, profileEn);
  String get imperial => _text('profile.imperial', profileId, profileEn);
  String get completeProfile =>
      _text('profile.complete_profile', profileId, profileEn);
  String get tellUsAboutYou =>
      _text('profile.tell_us_about_you', profileId, profileEn);
  String get profileSubtitle => _text('profile.subtitle', profileId, profileEn);
  String get firstName => _text('profile.first_name', profileId, profileEn);
  String get middleName => _text('profile.middle_name', profileId, profileEn);
  String get lastName => _text('profile.last_name', profileId, profileEn);
  String get generatedFullName =>
      _text('profile.generated_full_name', profileId, profileEn);
  String get fullNameAuto =>
      _text('profile.full_name_auto', profileId, profileEn);
  String get username => _text('profile.username', profileId, profileEn);
  String get birthPlace => _text('profile.birth_place', profileId, profileEn);
  String get birthDate => _text('profile.birth_date', profileId, profileEn);
  String get gender => _text('profile.gender', profileId, profileEn);
  String get height => _text('profile.height', profileId, profileEn);
  String get weight => _text('profile.weight', profileId, profileEn);
  String get activityLevel =>
      _text('profile.activity_level', profileId, profileEn);
  String get fitnessGoal => _text('profile.fitness_goal', profileId, profileEn);
  String get bioOptional => _text('profile.bio_optional', profileId, profileEn);
  String get saveContinue =>
      _text('profile.save_continue', profileId, profileEn);
  String get chooseBirthDate =>
      _text('profile.choose_birth_date', profileId, profileEn);
  String get saveFailed => _text('profile.save_failed', profileId, profileEn);
  String get required => _text('profile.required', profileId, profileEn);
  String get usernameNoSpace =>
      _text('profile.username_no_space', profileId, profileEn);
  String get male => _text('profile.male', profileId, profileEn);
  String get female => _text('profile.female', profileId, profileEn);
  String get other => _text('profile.other', profileId, profileEn);
  String get sedentary => _text('profile.sedentary', profileId, profileEn);
  String get lowActivity => _text('profile.low_activity', profileId, profileEn);
  String get moderate => _text('profile.moderate', profileId, profileEn);
  String get active => _text('profile.active', profileId, profileEn);
  String get extreme => _text('profile.extreme', profileId, profileEn);
  String get loseWeight => _text('profile.lose_weight', profileId, profileEn);
  String get maintain => _text('profile.maintain', profileId, profileEn);
  String get buildMuscle => _text('profile.build_muscle', profileId, profileEn);
  String get endurance => _text('profile.endurance', profileId, profileEn);
  String get accountInformation =>
      _text('profile.account_information', profileId, profileEn);
  String get profilePreferences =>
      _text('profile.preferences', profileId, profileEn);
  String get email => _text('profile.email', profileId, profileEn);
  String get profileDetails => _text('profile.details', profileId, profileEn);
  String get noProfileData =>
      _text('profile.no_profile_data', profileId, profileEn);
  String get profilePhoto =>
      _text('profile.profile_photo', profileId, profileEn);
  String get changeProfilePhoto =>
      _text('profile.change_photo', profileId, profileEn);
}
