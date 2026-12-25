part of 'app_localizations.dart';

// Safety text.

const Map<String, String> safetyId = {
  'safety.safety_emergency': 'Ada tanda bahaya. Segera cari bantuan darurat.',
  'safety.safety_urgent_consult':
      'Disarankan segera konsultasi dengan tenaga kesehatan.',
  'safety.safety_mental_health':
      'Pertimbangkan dukungan kesehatan mental profesional.',
  'safety.limitation_not_diagnosis':
      'Hasil ini skrining, bukan diagnosis medis.',
  'safety.limitation_organ_inferred': 'Sistem organ disimpulkan dari data yang Anda berikan, bukan pemeriksaan langsung.',
  'safety.limitation_user_data':
      'Kualitas hasil bergantung pada data yang dimasukkan.',
  'safety.limitation_ml_not_validated':
      'Model ML medis belum divalidasi secara independen.',
  'safety.limitation_activity_kind':
      'Sebagian hasil aktivitas terbatas karena jenis olahraga belum didukung.',
  'safety.limitation_other': 'Ada batasan tambahan dari layanan analisis.',
};

const Map<String, String> safetyEn = {
  'safety.safety_emergency':
      'A danger sign is present. Seek emergency help now.',
  'safety.safety_urgent_consult':
      'Prompt consultation with a healthcare professional is advised.',
  'safety.safety_mental_health': 'Consider professional mental-health support.',
  'safety.limitation_not_diagnosis':
      'This is screening, not a medical diagnosis.',
  'safety.limitation_organ_inferred': 'Organ systems are inferred from the data you provided, not directly examined.',
  'safety.limitation_user_data': 'Result quality depends on the data entered.',
  'safety.limitation_ml_not_validated':
      'Medical ML models have not been independently validated.',
  'safety.limitation_activity_kind':
      'Some activity results are limited because this sport is not supported yet.',
  'safety.limitation_other': 'There are additional limits from the analysis service.',
};

extension SafetyText on AppLocalizations {
  String get safetyEmergency =>
      _text('safety.safety_emergency', safetyId, safetyEn);
  String get safetyUrgentConsult =>
      _text('safety.safety_urgent_consult', safetyId, safetyEn);
  String get safetyMentalHealth =>
      _text('safety.safety_mental_health', safetyId, safetyEn);
  String get limitationNotDiagnosis =>
      _text('safety.limitation_not_diagnosis', safetyId, safetyEn);
  String get limitationOrganInferred =>
      _text('safety.limitation_organ_inferred', safetyId, safetyEn);
  String get limitationUserData =>
      _text('safety.limitation_user_data', safetyId, safetyEn);
  String get limitationMlNotValidated =>
      _text('safety.limitation_ml_not_validated', safetyId, safetyEn);
  String get limitationActivityKind =>
      _text('safety.limitation_activity_kind', safetyId, safetyEn);
  String get limitationOther =>
      _text('safety.limitation_other', safetyId, safetyEn);
}
