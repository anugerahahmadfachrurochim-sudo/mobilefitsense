part of 'app_localizations.dart';

// Goals text.

const Map<String, String> goalsId = {
  'goals.title': 'Target & tujuan',
  'goals.subtitle': 'Atur target harian dan mingguanmu.',
  'goals.daily_calorie_target': 'Target kalori harian',
  'goals.daily_active_minutes': 'Menit aktif harian',
  'goals.daily_step_target': 'Target langkah harian',
  'goals.weekly_workout_target': 'Target latihan fisik mingguan',
  'goals.target_weight_label': 'Berat target (kg)',
  'goals.save_goals': 'Simpan target',
  'goals.saved': 'Target berhasil disimpan.',
  'goals.save_failed': 'Gagal menyimpan target.',
};

const Map<String, String> goalsEn = {
  'goals.title': 'Goals & targets',
  'goals.subtitle': 'Set your daily and weekly targets.',
  'goals.daily_calorie_target': 'Daily calorie target',
  'goals.daily_active_minutes': 'Daily active minutes',
  'goals.daily_step_target': 'Daily step target',
  'goals.weekly_workout_target': 'Weekly workout target',
  'goals.target_weight_label': 'Target weight (kg)',
  'goals.save_goals': 'Save goals',
  'goals.saved': 'Goals saved.',
  'goals.save_failed': 'Could not save goals.',
};

extension GoalsText on AppLocalizations {
  String get goalsAndTargets => _text('goals.title', goalsId, goalsEn);
  String get goalsSubtitle => _text('goals.subtitle', goalsId, goalsEn);
  String get dailyCalorieTarget =>
      _text('goals.daily_calorie_target', goalsId, goalsEn);
  String get dailyActiveMinutes =>
      _text('goals.daily_active_minutes', goalsId, goalsEn);
  String get dailyStepTarget =>
      _text('goals.daily_step_target', goalsId, goalsEn);
  String get weeklyWorkoutTarget =>
      _text('goals.weekly_workout_target', goalsId, goalsEn);
  String get targetWeightLabel =>
      _text('goals.target_weight_label', goalsId, goalsEn);
  String get saveGoals => _text('goals.save_goals', goalsId, goalsEn);
  String get goalsSaved => _text('goals.saved', goalsId, goalsEn);
  String get goalsSaveFailed => _text('goals.save_failed', goalsId, goalsEn);
}
