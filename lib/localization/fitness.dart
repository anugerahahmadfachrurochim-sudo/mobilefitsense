part of 'app_localizations.dart';

// Fitness text.

const Map<String, String> fitnessId = {
  'fitness.title': 'Fitness',
  'fitness.subtitle': 'Kardio, HIIT, dan mobilitas untuk kebugaran.',
  'fitness.intervals': 'Interval',
};

const Map<String, String> fitnessEn = {
  'fitness.title': 'Fitness',
  'fitness.subtitle': 'Cardio, HIIT, and mobility for conditioning.',
  'fitness.intervals': 'Intervals',
};

extension FitnessText on AppLocalizations {
  String get fitnessTitle => _text('fitness.title', fitnessId, fitnessEn);
  String get fitnessSubtitle =>
      _text('fitness.subtitle', fitnessId, fitnessEn);
  String get fitnessIntervals =>
      _text('fitness.intervals', fitnessId, fitnessEn);
}
