part of 'app_localizations.dart';

// Labels for the ML / neural-network prediction values.

const Map<String, String> mlLabelsId = {
  'ml.neural_calories': 'Kalori (neural)',
};

const Map<String, String> mlLabelsEn = {
  'ml.neural_calories': 'Calories (neural)',
};

extension MlLabelsText on AppLocalizations {
  String get mlNeuralCalories =>
      _text('ml.neural_calories', mlLabelsId, mlLabelsEn);
}
