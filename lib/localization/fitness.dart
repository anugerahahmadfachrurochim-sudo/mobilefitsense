part of 'app_localizations.dart';

// Fitness text.

const Map<String, String> fitnessId = {
  'fitness.title': 'Fitness',
  'fitness.subtitle': 'Kardio, HIIT, dan mobilitas untuk kebugaran.',
};

const Map<String, String> fitnessEn = {
  'fitness.title': 'Fitness',
  'fitness.subtitle': 'Cardio, HIIT, and mobility for conditioning.',
};

extension FitnessText on AppLocalizations {
  String get fitnessTitle => _text('fitness.title', fitnessId, fitnessEn);
  String get fitnessSubtitle =>
      _text('fitness.subtitle', fitnessId, fitnessEn);
}
