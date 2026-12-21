part of 'app_localizations.dart';

// Home text.

const Map<String, String> homeId = {
  'home.good_morning': 'Selamat pagi,',
  'home.good_afternoon': 'Selamat siang,',
  'home.good_evening': 'Selamat sore,',
  'home.good_night': 'Selamat malam,',
  'home.workouts_title': 'Latihan',
  'home.search_hint': 'Cari fitur atau insight…',
  'home.search_features': 'Fitur',
  'home.search_no_results': 'Tidak ada hasil untuk "{query}".',
  'home.today': 'Hari ini',
  'home.snapshot': 'Ringkasan hari ini',
  'home.small_steps': 'Langkah kecil,\nmomentum besar.',
  'home.activity_goal': '{percent}% dari target aktivitas harianmu',
  'home.your_metrics': 'Metrikmu',
  'home.see_all': 'Lihat semua',
  'home.kcal_burned': 'kalori terbakar',
  'home.bpm_average': 'rata-rata bpm',
  'home.active_minutes': 'menit aktif',
  'home.workouts': 'latihan',
  'home.first_insight': 'Insight pertamamu',
  'home.complete_workout':
      'Selesaikan latihan untuk membuka rekomendasi personal.',
  'home.account_sheet_title': 'Akun',
  'home.signed_in_as': 'Masuk sebagai',
  'home.open_profile': 'Buka profil',
  'home.add_another_account': 'Tambah akun lain',
};

const Map<String, String> homeEn = {
  'home.good_morning': 'Good morning,',
  'home.good_afternoon': 'Good afternoon,',
  'home.good_evening': 'Good evening,',
  'home.good_night': 'Good night,',
  'home.workouts_title': 'Workouts',
  'home.search_hint': 'Search features or insights…',
  'home.search_features': 'Features',
  'home.search_no_results': 'No results for "{query}".',
  'home.today': 'Today',
  'home.snapshot': 'Today’s snapshot',
  'home.small_steps': 'Small steps,\nbig momentum.',
  'home.activity_goal': '{percent}% of your daily activity goal',
  'home.your_metrics': 'Your metrics',
  'home.see_all': 'See all',
  'home.kcal_burned': 'calories burned',
  'home.bpm_average': 'bpm average',
  'home.active_minutes': 'active minutes',
  'home.workouts': 'workouts',
  'home.first_insight': 'Your first insight',
  'home.complete_workout':
      'Complete a workout to unlock a personalized recommendation.',
  'home.account_sheet_title': 'Account',
  'home.signed_in_as': 'Signed in as',
  'home.open_profile': 'Open profile',
  'home.add_another_account': 'Add another account',
};

extension HomeText on AppLocalizations {
  String get goodMorning => _text('home.good_morning', homeId, homeEn);
  String get goodAfternoon => _text('home.good_afternoon', homeId, homeEn);
  String get goodEvening => _text('home.good_evening', homeId, homeEn);
  String get goodNight => _text('home.good_night', homeId, homeEn);
  String get workoutsTitle => _text('home.workouts_title', homeId, homeEn);
  String get searchHint => _text('home.search_hint', homeId, homeEn);
  String get searchFeatures => _text('home.search_features', homeId, homeEn);
  String searchNoResults(String query) => _format(
    _text('home.search_no_results', homeId, homeEn),
    {'query': query},
  );
  String get today => _text('home.today', homeId, homeEn);
  String get snapshot => _text('home.snapshot', homeId, homeEn);
  String get smallSteps => _text('home.small_steps', homeId, homeEn);
  String activityGoal(int percent) => _format(
    _text('home.activity_goal', homeId, homeEn),
    {'percent': '$percent'},
  );
  String get yourMetrics => _text('home.your_metrics', homeId, homeEn);
  String get seeAll => _text('home.see_all', homeId, homeEn);
  String get kcalBurned => _text('home.kcal_burned', homeId, homeEn);
  String get bpmAverage => _text('home.bpm_average', homeId, homeEn);
  String get activeMinutes => _text('home.active_minutes', homeId, homeEn);
  String get workouts => _text('home.workouts', homeId, homeEn);
  String get firstInsight => _text('home.first_insight', homeId, homeEn);
  String get completeWorkout => _text('home.complete_workout', homeId, homeEn);
  String get accountSheetTitle =>
      _text('home.account_sheet_title', homeId, homeEn);
  String get signedInAs => _text('home.signed_in_as', homeId, homeEn);
  String get openProfile => _text('home.open_profile', homeId, homeEn);
  String get addAnotherAccount =>
      _text('home.add_another_account', homeId, homeEn);
}
