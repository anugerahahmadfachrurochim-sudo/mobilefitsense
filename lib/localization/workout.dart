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
  String get noExercises =>
      _text('workout.no_exercises', workoutId, workoutEn);
}
