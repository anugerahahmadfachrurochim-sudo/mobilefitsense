part of 'app_localizations.dart';

// Labels for the ML / neural-network prediction values.

const Map<String, String> mlLabelsId = {
  'ml.neural_calories': 'Kalori (neural)',
  'ml.no_recommendations':
      'Belum ada rekomendasi. Lengkapi profil dan pengukuran agar model bisa memberi saran.',
};

const Map<String, String> mlLabelsEn = {
  'ml.neural_calories': 'Calories (neural)',
  'ml.no_recommendations':
      'No recommendations yet. Complete your profile and measurements so the model can advise.',
};

extension MlLabelsText on AppLocalizations {
  String get mlNeuralCalories =>
      _text('ml.neural_calories', mlLabelsId, mlLabelsEn);
  String get mlNoRecommendations =>
      _text('ml.no_recommendations', mlLabelsId, mlLabelsEn);
}
