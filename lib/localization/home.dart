part of 'app_localizations.dart';

// Home text.

const Map<String, String> homeId = {
  'home.good_morning': 'Selamat pagi,',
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
};

const Map<String, String> homeEn = {
  'home.good_morning': 'Good morning,',
  'home.today': 'Today',
  'home.snapshot': 'Today’s snapshot',
  'home.small_steps': 'Small steps,\nbig momentum.',
  'home.activity_goal': '{percent}% of your daily activity goal',
  'home.your_metrics': 'Your metrics',
  'home.see_all': 'See all',
  'home.kcal_burned': 'kcal burned',
  'home.bpm_average': 'bpm average',
  'home.active_minutes': 'active minutes',
  'home.workouts': 'workouts',
  'home.first_insight': 'Your first insight',
  'home.complete_workout':
      'Complete a workout to unlock a personalized recommendation.',
};

extension HomeText on AppLocalizations {
  String get goodMorning => _text('home.good_morning', homeId, homeEn);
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
}
