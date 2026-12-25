part of 'app_localizations.dart';

// Health Vitals text.

const Map<String, String> healthVitalsId = {
  'health_vitals.vital_heart_rate': 'Denyut jantung',
  'health_vitals.vital_resting_heart_rate': 'Denyut istirahat',
  'health_vitals.vital_pulse_rate': 'Denyut nadi',
  'health_vitals.vital_blood_pressure': 'Tekanan darah',
  'health_vitals.vital_oxygen_saturation': 'Saturasi oksigen',
  'health_vitals.vital_body_temperature': 'Suhu tubuh',
  'health_vitals.vital_fasting_glucose': 'Gula darah puasa',
  'health_vitals.vital_hba1c': 'HbA1c',
  'health_vitals.vital_total_cholesterol': 'Kolesterol total',
  'health_vitals.vital_hemoglobin': 'Hemoglobin',
  'health_vitals.band_low': 'Rendah',
  'health_vitals.band_normal': 'Normal',
  'health_vitals.band_elevated': 'Meningkat',
  'health_vitals.band_high': 'Tinggi',
  'health_vitals.band_critical': 'Kritis',
  'health_vitals.band_borderline': 'Batas bawah',
  'health_vitals.band_fever': 'Demam',
  'health_vitals.band_high_fever': 'Demam tinggi',
  'health_vitals.band_prediabetes': 'Prediabetes',
  'health_vitals.band_very_high': 'Sangat tinggi',
  'health_vitals.band_hypotension': 'Tekanan darah rendah',
  'health_vitals.band_stage1': 'Hipertensi tahap 1',
  'health_vitals.band_stage2': 'Hipertensi tahap 2',
  'health_vitals.band_crisis': 'Krisis hipertensi',
  'health_vitals.bmi_underweight': 'Berat badan kurang',
  'health_vitals.bmi_ideal': 'Berat badan ideal',
  'health_vitals.bmi_overweight': 'Berat badan berlebih',
  'health_vitals.bmi_obese': 'Obesitas',
};

const Map<String, String> healthVitalsEn = {
  'health_vitals.vital_heart_rate': 'Heart rate',
  'health_vitals.vital_resting_heart_rate': 'Resting heart rate',
  'health_vitals.vital_pulse_rate': 'Pulse rate',
  'health_vitals.vital_blood_pressure': 'Blood pressure',
  'health_vitals.vital_oxygen_saturation': 'Oxygen saturation',
  'health_vitals.vital_body_temperature': 'Body temperature',
  'health_vitals.vital_fasting_glucose': 'Fasting glucose',
  'health_vitals.vital_hba1c': 'HbA1c',
  'health_vitals.vital_total_cholesterol': 'Total cholesterol',
  'health_vitals.vital_hemoglobin': 'Hemoglobin',
  'health_vitals.band_low': 'Low',
  'health_vitals.band_normal': 'Normal',
  'health_vitals.band_elevated': 'Elevated',
  'health_vitals.band_high': 'High',
  'health_vitals.band_critical': 'Critical',
  'health_vitals.band_borderline': 'Borderline',
  'health_vitals.band_fever': 'Fever',
  'health_vitals.band_high_fever': 'High fever',
  'health_vitals.band_prediabetes': 'Prediabetes',
  'health_vitals.band_very_high': 'Very high',
  'health_vitals.band_hypotension': 'Low blood pressure',
  'health_vitals.band_stage1': 'Hypertension stage 1',
  'health_vitals.band_stage2': 'Hypertension stage 2',
  'health_vitals.band_crisis': 'Hypertensive crisis',
  'health_vitals.bmi_underweight': 'Underweight',
  'health_vitals.bmi_ideal': 'Healthy weight',
  'health_vitals.bmi_overweight': 'Overweight',
  'health_vitals.bmi_obese': 'Obese',
};

extension HealthVitalsText on AppLocalizations {
  String get vitalHeartRate =>
      _text('health_vitals.vital_heart_rate', healthVitalsId, healthVitalsEn);
  String get vitalRestingHeartRate => _text(
    'health_vitals.vital_resting_heart_rate',
    healthVitalsId,
    healthVitalsEn,
  );
  String get vitalPulseRate =>
      _text('health_vitals.vital_pulse_rate', healthVitalsId, healthVitalsEn);
  String get vitalBloodPressure => _text(
    'health_vitals.vital_blood_pressure',
    healthVitalsId,
    healthVitalsEn,
  );
  String get vitalOxygenSaturation => _text(
    'health_vitals.vital_oxygen_saturation',
    healthVitalsId,
    healthVitalsEn,
  );
  String get vitalBodyTemperature => _text(
    'health_vitals.vital_body_temperature',
    healthVitalsId,
    healthVitalsEn,
  );
  String get vitalFastingGlucose => _text(
    'health_vitals.vital_fasting_glucose',
    healthVitalsId,
    healthVitalsEn,
  );
  String get vitalHba1c =>
      _text('health_vitals.vital_hba1c', healthVitalsId, healthVitalsEn);
  String get vitalTotalCholesterol => _text(
    'health_vitals.vital_total_cholesterol',
    healthVitalsId,
    healthVitalsEn,
  );
  String get vitalHemoglobin =>
      _text('health_vitals.vital_hemoglobin', healthVitalsId, healthVitalsEn);
  String get bandLow =>
      _text('health_vitals.band_low', healthVitalsId, healthVitalsEn);
  String get bandNormal =>
      _text('health_vitals.band_normal', healthVitalsId, healthVitalsEn);
  String get bandElevated =>
      _text('health_vitals.band_elevated', healthVitalsId, healthVitalsEn);
  String get bandHigh =>
      _text('health_vitals.band_high', healthVitalsId, healthVitalsEn);
  String get bandCritical =>
      _text('health_vitals.band_critical', healthVitalsId, healthVitalsEn);
  String get bandBorderline =>
      _text('health_vitals.band_borderline', healthVitalsId, healthVitalsEn);
  String get bandFever =>
      _text('health_vitals.band_fever', healthVitalsId, healthVitalsEn);
  String get bandHighFever =>
      _text('health_vitals.band_high_fever', healthVitalsId, healthVitalsEn);
  String get bandPrediabetes =>
      _text('health_vitals.band_prediabetes', healthVitalsId, healthVitalsEn);
  String get bandVeryHigh =>
      _text('health_vitals.band_very_high', healthVitalsId, healthVitalsEn);
  String get bandHypotension =>
      _text('health_vitals.band_hypotension', healthVitalsId, healthVitalsEn);
  String get bandStage1 =>
      _text('health_vitals.band_stage1', healthVitalsId, healthVitalsEn);
  String get bandStage2 =>
      _text('health_vitals.band_stage2', healthVitalsId, healthVitalsEn);
  String get bandCrisis =>
      _text('health_vitals.band_crisis', healthVitalsId, healthVitalsEn);
  String get bmiUnderweight =>
      _text('health_vitals.bmi_underweight', healthVitalsId, healthVitalsEn);
  String get bmiIdeal =>
      _text('health_vitals.bmi_ideal', healthVitalsId, healthVitalsEn);
  String get bmiOverweight =>
      _text('health_vitals.bmi_overweight', healthVitalsId, healthVitalsEn);
  String get bmiObese =>
      _text('health_vitals.bmi_obese', healthVitalsId, healthVitalsEn);
}
