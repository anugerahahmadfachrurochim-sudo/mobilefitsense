part of 'app_localizations.dart';

// Workout text.

const Map<String, String> workoutId = {
  'workout.next_workout': 'Latihan berikutnya',
  'workout.full_body_strength': 'Full Body Strength',
  'workout.warmup': 'Pemanasan',
  'workout.strength': 'Kekuatan',
  'workout.minutes': 'menit',
  'workout.planned': 'Direncanakan',
  'workout.start_workout': 'Mulai latihan',
  'workout.exercises': 'Gerakan',
  'workout.view_plan': 'Lihat rencana',
  'workout.workout_detail': 'Detail latihan',
  'workout.bodyweight_squat': 'Bodyweight Squat',
  'workout.dumbbell_press': 'Dumbbell Press',
  'workout.mountain_climbers': 'Mountain Climbers',
  'workout.exercise_sets_reps': '{sets} set • {reps} repetisi',
  'workout.exercise_sets_seconds': '{sets} set • {seconds} detik',
  'workout.mark_complete': 'Tandai selesai',
  'workout.completed_exercise': 'Selesai',
  'workout.session_saved': 'Latihan tersimpan.',
  'workout.session_save_failed': 'Gagal menyimpan latihan.',
  'workout.no_exercises': 'Belum ada gerakan untuk rencana ini.',
  'workout.filter_all': 'Semua',
  'workout.category_home': 'Rumahan',
  'workout.category_workout': 'Latihan Fisik',
  'workout.category_cardio': 'Kardio',
  'workout.category_core': 'Inti tubuh',
  'workout.category_general': 'Umum',
  'workout.category': 'Kategori',
  'workout.focus': 'Fokus',
  'workout.difficulty': 'Kesulitan',
  'workout.difficulty_beginner': 'Pemula',
  'workout.difficulty_intermediate': 'Menengah',
  'workout.difficulty_advanced': 'Mahir',
  'workout.muscles': 'Otot utama',
  'workout.equipment': 'Alat',
  'workout.instructions': 'Cara melakukan',
  'workout.tips': 'Tips',
  'workout.sets_label': 'Set',
  'workout.reps_label': 'Repetisi',
  'workout.rest_label': 'Istirahat',
  'workout.met_label': 'MET',
  'workout.exercise_detail': 'Detail gerakan',
  'workout.steps': 'Langkah-langkah',
  'workout.estimated_minutes': 'Estimasi waktu',
  'workout.estimated_calories': 'Estimasi kalori',
  'workout.estimate_note': 'Perkiraan memakai berat badan profilmu.',
  'workout.subtitle': 'Latihan umum, inti tubuh, dan tanpa alat.',
  'workout.goal_lose_weight': 'Turunkan berat badan',
  'workout.goal_gain_weight': 'Naikkan berat badan',
  'workout.goal_build_muscle': 'Bangun otot',
  'workout.goal_unknown': 'Tujuan belum diketahui',
  'workout.protein_short': 'protein',
  'workout.max_heart_rate': 'Detak maks',
  'workout.water_target': 'Target air',
};

const Map<String, String> workoutEn = {
  'workout.next_workout': 'Next workout',
  'workout.full_body_strength': 'Full Body Strength',
  'workout.warmup': 'Warm-up',
  'workout.strength': 'Strength',
  'workout.minutes': 'min',
  'workout.planned': 'Planned',
  'workout.start_workout': 'Start workout',
  'workout.exercises': 'Exercises',
  'workout.view_plan': 'View plan',
  'workout.workout_detail': 'Workout details',
  'workout.bodyweight_squat': 'Bodyweight Squat',
  'workout.dumbbell_press': 'Dumbbell Press',
  'workout.mountain_climbers': 'Mountain Climbers',
  'workout.exercise_sets_reps': '{sets} sets • {reps} reps',
  'workout.exercise_sets_seconds': '{sets} sets • {seconds} sec',
  'workout.mark_complete': 'Mark complete',
  'workout.completed_exercise': 'Completed',
  'workout.session_saved': 'Workout saved.',
  'workout.session_save_failed': 'Failed to save workout.',
  'workout.no_exercises': 'No exercises in this plan yet.',
  'workout.filter_all': 'All',
  'workout.category_home': 'Home',
  'workout.category_workout': 'Workout',
  'workout.category_cardio': 'Cardio',
  'workout.category_core': 'Core',
  'workout.category_general': 'General',
  'workout.category': 'Category',
  'workout.focus': 'Focus',
  'workout.difficulty': 'Difficulty',
  'workout.difficulty_beginner': 'Beginner',
  'workout.difficulty_intermediate': 'Intermediate',
  'workout.difficulty_advanced': 'Advanced',
  'workout.muscles': 'Primary muscles',
  'workout.equipment': 'Equipment',
  'workout.instructions': 'How to do it',
  'workout.tips': 'Tips',
  'workout.sets_label': 'Sets',
  'workout.reps_label': 'Reps',
  'workout.rest_label': 'Rest',
  'workout.met_label': 'MET',
  'workout.exercise_detail': 'Exercise details',
  'workout.steps': 'Steps',
  'workout.estimated_minutes': 'Estimated time',
  'workout.estimated_calories': 'Estimated calories',
  'workout.estimate_note': 'Estimates use your profile body weight.',
  'workout.subtitle': 'General, core, and bodyweight training.',
  'workout.goal_lose_weight': 'Lose weight',
  'workout.goal_gain_weight': 'Gain weight',
  'workout.goal_build_muscle': 'Build muscle',
  'workout.goal_unknown': 'Goal unknown',
  'workout.protein_short': 'protein',
  'workout.max_heart_rate': 'Max heart rate',
  'workout.water_target': 'Water target',
};

extension WorkoutText on AppLocalizations {
  String get nextWorkout => _text('workout.next_workout', workoutId, workoutEn);
  String get fullBodyStrength =>
      _text('workout.full_body_strength', workoutId, workoutEn);
  String get warmup => _text('workout.warmup', workoutId, workoutEn);
  String get strength => _text('workout.strength', workoutId, workoutEn);
  String get minutes => _text('workout.minutes', workoutId, workoutEn);
  String get planned => _text('workout.planned', workoutId, workoutEn);
  String get startWorkout =>
      _text('workout.start_workout', workoutId, workoutEn);
  String get exercises => _text('workout.exercises', workoutId, workoutEn);
  String get viewPlan => _text('workout.view_plan', workoutId, workoutEn);
  String get workoutDetail =>
      _text('workout.workout_detail', workoutId, workoutEn);
  String get bodyweightSquat =>
      _text('workout.bodyweight_squat', workoutId, workoutEn);
  String get dumbbellPress =>
      _text('workout.dumbbell_press', workoutId, workoutEn);
  String get mountainClimbers =>
      _text('workout.mountain_climbers', workoutId, workoutEn);
  String exerciseSetsReps(int sets, int reps) => _format(
    _text('workout.exercise_sets_reps', workoutId, workoutEn),
    {'sets': '$sets', 'reps': '$reps'},
  );
  String exerciseSetsSeconds(int sets, int seconds) => _format(
    _text('workout.exercise_sets_seconds', workoutId, workoutEn),
    {'sets': '$sets', 'seconds': '$seconds'},
  );
  String get markComplete =>
      _text('workout.mark_complete', workoutId, workoutEn);
  String get completedExercise =>
      _text('workout.completed_exercise', workoutId, workoutEn);
  String get workoutSaved =>
      _text('workout.session_saved', workoutId, workoutEn);
  String get workoutSaveFailed =>
      _text('workout.session_save_failed', workoutId, workoutEn);
  String get noExercises => _text('workout.no_exercises', workoutId, workoutEn);
  String get workoutFilterAll =>
      _text('workout.filter_all', workoutId, workoutEn);
  String get workoutCategoryHome =>
      _text('workout.category_home', workoutId, workoutEn);
  String get workoutCategoryWorkout =>
      _text('workout.category_workout', workoutId, workoutEn);
  String get workoutCategoryCardio =>
      _text('workout.category_cardio', workoutId, workoutEn);
  String get workoutCategoryCore =>
      _text('workout.category_core', workoutId, workoutEn);
  String get workoutCategoryGeneral =>
      _text('workout.category_general', workoutId, workoutEn);
  String get workoutCategory =>
      _text('workout.category', workoutId, workoutEn);
  String get workoutFocus => _text('workout.focus', workoutId, workoutEn);
  String get workoutDifficulty =>
      _text('workout.difficulty', workoutId, workoutEn);
  String get workoutDifficultyBeginner =>
      _text('workout.difficulty_beginner', workoutId, workoutEn);
  String get workoutDifficultyIntermediate =>
      _text('workout.difficulty_intermediate', workoutId, workoutEn);
  String get workoutDifficultyAdvanced =>
      _text('workout.difficulty_advanced', workoutId, workoutEn);
  String get workoutMuscles => _text('workout.muscles', workoutId, workoutEn);
  String get workoutEquipment =>
      _text('workout.equipment', workoutId, workoutEn);
  String get workoutInstructions =>
      _text('workout.instructions', workoutId, workoutEn);
  String get workoutTips => _text('workout.tips', workoutId, workoutEn);
  String get workoutSetsLabel =>
      _text('workout.sets_label', workoutId, workoutEn);
  String get workoutRepsLabel =>
      _text('workout.reps_label', workoutId, workoutEn);
  String get workoutRestLabel =>
      _text('workout.rest_label', workoutId, workoutEn);
  String get workoutMetLabel =>
      _text('workout.met_label', workoutId, workoutEn);
  String get workoutExerciseDetail =>
      _text('workout.exercise_detail', workoutId, workoutEn);
  String get workoutSteps => _text('workout.steps', workoutId, workoutEn);
  String get workoutEstimatedMinutes =>
      _text('workout.estimated_minutes', workoutId, workoutEn);
  String get workoutEstimatedCalories =>
      _text('workout.estimated_calories', workoutId, workoutEn);
  String get workoutEstimateNote =>
      _text('workout.estimate_note', workoutId, workoutEn);
  String get workoutSubtitle =>
      _text('workout.subtitle', workoutId, workoutEn);

  String get workoutGoalLoseWeight =>
      _text('workout.goal_lose_weight', workoutId, workoutEn);
  String get workoutGoalGainWeight =>
      _text('workout.goal_gain_weight', workoutId, workoutEn);
  String get workoutGoalBuildMuscle =>
      _text('workout.goal_build_muscle', workoutId, workoutEn);
  String get workoutGoalUnknown =>
      _text('workout.goal_unknown', workoutId, workoutEn);
  String get workoutProteinShort =>
      _text('workout.protein_short', workoutId, workoutEn);
  String get workoutMaxHeartRate =>
      _text('workout.max_heart_rate', workoutId, workoutEn);
  String get workoutWaterTarget =>
      _text('workout.water_target', workoutId, workoutEn);
}
