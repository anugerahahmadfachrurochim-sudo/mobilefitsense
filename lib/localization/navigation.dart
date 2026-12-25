part of 'app_localizations.dart';

// Navigation text.

const Map<String, String> navigationId = {
  'navigation.profile': 'Profil',
  'navigation.menu': 'Menu',
  'navigation.health_menu': 'Kesehatan',
  'navigation.training_menu': 'Latihan Fisik',
  'navigation.account_menu': 'Akun',
  'navigation.your_workouts': 'Latihan Fisikmu',
  'navigation.plans_sessions':
      'Rencana dan sesi latihan akan tersedia di sini.',
  'navigation.your_progress': 'Progresmu',
  'navigation.log_activity':
      'Catat aktivitas untuk melihat progres dari waktu ke waktu.',
};

const Map<String, String> navigationEn = {
  'navigation.profile': 'Profile',
  'navigation.menu': 'Menu',
  'navigation.health_menu': 'Health',
  'navigation.training_menu': 'Training',
  'navigation.account_menu': 'Account',
  'navigation.your_workouts': 'Your workouts',
  'navigation.plans_sessions': 'Plans and sessions will live here.',
  'navigation.your_progress': 'Your progress',
  'navigation.log_activity': 'Log activity to see your progress over time.',
};

extension NavigationText on AppLocalizations {
  String get profile => _text('navigation.profile', navigationId, navigationEn);
  String get menu => _text('navigation.menu', navigationId, navigationEn);
  String get healthMenu =>
      _text('navigation.health_menu', navigationId, navigationEn);
  String get trainingMenu =>
      _text('navigation.training_menu', navigationId, navigationEn);
  String get accountMenu =>
      _text('navigation.account_menu', navigationId, navigationEn);
  String get yourWorkouts =>
      _text('navigation.your_workouts', navigationId, navigationEn);
  String get plansSessions =>
      _text('navigation.plans_sessions', navigationId, navigationEn);
  String get yourProgress =>
      _text('navigation.your_progress', navigationId, navigationEn);
  String get logActivity =>
      _text('navigation.log_activity', navigationId, navigationEn);
}
