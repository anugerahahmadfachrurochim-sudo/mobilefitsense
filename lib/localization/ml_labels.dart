part of 'app_localizations.dart';

// Labels for the ML / neural-network prediction values.

const Map<String, String> mlLabelsId = {
  'ml.neural_calories': 'Kalori (neural)',
  'ml.no_recommendations':
      'Belum ada rekomendasi. Lengkapi profil dan pengukuran agar model bisa memberi saran.',
  'ml.complete_data_title': 'Lengkapi data agar bisa dideteksi',
  'ml.complete_data_body':
      'Sebagian tanda vital belum diukur. Tambahkan pengukuran atau sinkronkan data kesehatan perangkat.',
};

const Map<String, String> mlLabelsEn = {
  'ml.neural_calories': 'Calories (neural)',
  'ml.no_recommendations':
      'No recommendations yet. Complete your profile and measurements so the model can advise.',
  'ml.complete_data_title': 'Complete your data so it can be detected',
  'ml.complete_data_body':
      'Some vitals have not been measured. Add a measurement or sync your device health data.',
};

extension MlLabelsText on AppLocalizations {
  String get mlNeuralCalories =>
      _text('ml.neural_calories', mlLabelsId, mlLabelsEn);
  String get mlNoRecommendations =>
      _text('ml.no_recommendations', mlLabelsId, mlLabelsEn);
  String get mlCompleteDataTitle =>
      _text('ml.complete_data_title', mlLabelsId, mlLabelsEn);
  String get mlCompleteDataBody =>
      _text('ml.complete_data_body', mlLabelsId, mlLabelsEn);
}
