part of 'app_localizations.dart';

// Home text.

const Map<String, String> homeId = {
  'home.good_morning': 'Selamat pagi,',
  'home.good_afternoon': 'Selamat siang,',
  'home.good_evening': 'Selamat sore,',
  'home.good_night': 'Selamat malam,',
  'home.workouts_title': 'Latihan Fisik',
  'home.search_hint': 'Cari fitur atau insight…',
  'home.search_features': 'Fitur',
  'home.search_no_results': 'Tidak ada hasil untuk "{query}".',
  'home.today': 'Hari ini',
  'home.snapshot': 'Ringkasan hari ini',
  'home.small_steps': 'Langkah kecil,\nmomentum besar.',
  'home.activity_goal': '{percent}% dari target aktivitas harianmu',
  'home.your_metrics': 'Metrikmu',
  'home.see_all': 'Lihat semua',
  'home.kcal_burned': 'Kalori Terbakar',
  'home.bpm_average': 'Rata-Rata BPM',
  'home.active_minutes': 'Menit Aktif',
  'home.workouts': 'Latihan Fisik',
  'home.first_insight': 'Insight pertamamu',
  'home.complete_workout':
      'Selesaikan latihan untuk membuka rekomendasi personal.',
  'home.account_sheet_title': 'Akun',
  'home.signed_in_as': 'Masuk sebagai',
  'home.add_another_account': 'Tambah akun lain',
  'home.feature_health_assessment': 'Skrining risiko & sistem organ',
  'home.feature_symptom_checker': 'Periksa gejala yang kamu rasakan',
  'home.feature_nutrition': 'Catat makanan & makro',
  'home.feature_body_metrics': 'Berat, lemak, lingkar pinggang',
  'home.feature_goals': 'Target harian & mingguan',
  'home.feature_activity': 'Lacak aktivitas & cardio',
  'home.feature_workouts': 'Rencana latihan fisik',
  'home.feature_gym': 'Latihan beban & alat gym',
  'home.feature_fitness': 'HIIT, kardio, mobilitas',
  'home.feature_progress': 'Konsistensi & tren',
  'home.feature_insights': 'Rekomendasi personal',
  'home.feature_health': 'Ringkasan kesehatan',
  'home.feature_health_sync': 'Sinkron perangkat',
  'home.feature_settings': 'Akun & preferensi',
  'home.daily_targets': 'Target hari ini',
  'home.calories_intake': 'Kalori masuk',
  'home.day_streak': 'hari beruntun',
  'home.streak_hint': 'Jaga ritme harianmu.',
  'home.latest_weight': 'Berat terakhir',
  'home.last_workout': 'Latihan terakhir',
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
  'home.kcal_burned': 'Calories Burned',
  'home.bpm_average': 'Average BPM',
  'home.active_minutes': 'Active Minutes',
  'home.workouts': 'Workouts',
  'home.first_insight': 'Your first insight',
  'home.complete_workout':
      'Complete a workout to unlock a personalized recommendation.',
  'home.account_sheet_title': 'Account',
  'home.signed_in_as': 'Signed in as',
  'home.add_another_account': 'Add another account',
  'home.feature_health_assessment': 'Risk & organ screening',
  'home.feature_symptom_checker': 'Check the symptoms you feel',
  'home.feature_nutrition': 'Log meals & macros',
  'home.feature_body_metrics': 'Weight, fat, waist',
  'home.feature_goals': 'Daily & weekly targets',
  'home.feature_activity': 'Track activity & cardio',
  'home.feature_workouts': 'Physical training plans',
  'home.feature_gym': 'Weights & gym equipment',
  'home.feature_fitness': 'HIIT, cardio, mobility',
  'home.feature_progress': 'Consistency & trends',
  'home.feature_insights': 'Personal recommendations',
  'home.feature_health': 'Health summary',
  'home.feature_health_sync': 'Sync your device',
  'home.feature_settings': 'Account & preferences',
  'home.daily_targets': 'Today’s targets',
  'home.calories_intake': 'Calories eaten',
  'home.day_streak': 'day streak',
  'home.streak_hint': 'Keep your daily rhythm.',
  'home.latest_weight': 'Latest weight',
  'home.last_workout': 'Last workout',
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
  String get addAnotherAccount =>
      _text('home.add_another_account', homeId, homeEn);
  String get featureHealthAssessment =>
      _text('home.feature_health_assessment', homeId, homeEn);
  String get featureSymptomChecker =>
      _text('home.feature_symptom_checker', homeId, homeEn);
  String get featureNutrition =>
      _text('home.feature_nutrition', homeId, homeEn);
  String get featureBodyMetrics =>
      _text('home.feature_body_metrics', homeId, homeEn);
  String get featureGoals => _text('home.feature_goals', homeId, homeEn);
  String get featureActivity => _text('home.feature_activity', homeId, homeEn);
  String get featureWorkouts => _text('home.feature_workouts', homeId, homeEn);
  String get featureGym => _text('home.feature_gym', homeId, homeEn);
  String get featureFitness => _text('home.feature_fitness', homeId, homeEn);
  String get featureProgress => _text('home.feature_progress', homeId, homeEn);
  String get featureInsights => _text('home.feature_insights', homeId, homeEn);
  String get featureHealth => _text('home.feature_health', homeId, homeEn);
  String get featureHealthSync =>
      _text('home.feature_health_sync', homeId, homeEn);
  String get featureSettings => _text('home.feature_settings', homeId, homeEn);
  String get dailyTargets => _text('home.daily_targets', homeId, homeEn);
  String get caloriesIntake => _text('home.calories_intake', homeId, homeEn);
  String get dayStreak => _text('home.day_streak', homeId, homeEn);
  String get streakHint => _text('home.streak_hint', homeId, homeEn);
  String get latestWeight => _text('home.latest_weight', homeId, homeEn);
  String get lastWorkout => _text('home.last_workout', homeId, homeEn);
}
