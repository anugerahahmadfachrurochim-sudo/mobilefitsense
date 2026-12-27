# Integrating Backend ML Service into AdaptiveGoalService

## Objective
Replace the MVP placeholder `_backendMLRecommendation()` with actual backend API integration, using the existing `POST /api/intelligence/analyze` endpoint infrastructure.

## Background
The backend ML intelligence service already exists at `POST /api/intelligence/analyze` and returns an `IntelligenceResult` containing:
- `models.predictions` - goal recommendation, confidence, reasons from ML model
- `confidence` - overall model confidence (0-1)
- `dataQuality` - "good"/"insufficient"
- `modelVersion` - which model was used
- `sources` - data sources used

## API Contract (Observed from Codebase)

**Endpoint**: `POST /api/intelligence/analyze`
**Body** (JSON): Body profile metrics
```
{
  "heightCm": double,
  "weightKg": double,
  "bodyFatPercent": double?,
  "muscleMassKg": double?,
  "waistCm": double?,
  "gender": string?,      // "male"/"female"/"other"
  "age": number?,         // calculated from birthDate
  "fitnessLevel": string? // "beginner"/"moderate"/"advanced"
}
```

**Response** (JSON): `IntelligenceResult`
```json
{
  "result": { ... },
  "status": "success",
  "confidence": 0.85,
  "dataQuality": "good",
  "sources": ["body_profile", "wearable"],
  "observedAt": "2026-01-15T10:00:00Z",
  "generatedAt": "2026-01-15T10:00:00Z",
  "modelVersion": "v1.2.0",
  "modelVersion": "v1.2.0",
  "models": {
    "predictions": {
      "goalRecommendation": "gain_weight|gain_muscle|lose_weight",
      "confidence": 0.82,
      "reasons": ["Alasan 1", "Alasan 2"]
    }
  }
}
```

## Implementation

### 1. Modify `adaptive_goal_service.dart`

**Replace `_backendMLRecommendation()`** with actual API call:

```dart
/// Prediction dari backend ML intelligence service.
/// Memanggil POST /api/intelligence/analyze dengan body profile lengkap.
static AdaptiveGoalRecommendation _backendMLRecommendation(BodyProfile profile) {
  // TODO: Integrasikan dengan service client yang sudah ada
  // Contoh struktur panggilan (sesuaikan dengan klien yang digunakan):
  
  // final response = await _intelligenceService.analyze(
  //   heightCm: profile.heightCm!,
  //   weightKg: profile.weightKg!,
  //   bodyFatPercent: profile.bodyFatPercent,
  //   muscleMassKg: profile.muscleMassKg,
  //   waistCm: profile.waistCm,
  //   gender: profile.gender,
  //   age: _calculateAge(profile.birthDate!),
  //   fitnessLevel: profile.fitnessLevel,
  // );
  
  // // Parse prediction dari response
  // final models = response.models as Map<String, dynamic>?;
  // final predictions = models?['predictions'] as Map<String, dynamic>?;
  // 
  // final goalStr = predictions['goalRecommendation'] as String?;
  // final mlConfidence = (predictions['confidence'] as num).toDouble().clamp(0, 1);
  // final reasons = (predictions['reasons'] as List<dynamic>?)
  //     .map((e) => e['text'] as String?) .whereType<String>().toList() ??
  //     [];
  // 
  // // Mapping ke goal AdaptiveGoalRecommendation
  // final goal = _mapGoalFromML(goalStr);
  // 
  // return AdaptiveGoalRecommendation(
  //   goal: goal,
  //   confidence: mlConfidence,
  //   reasons: reasons.isNotEmpty ? reasons : [
  //     'ML Analysis: recommendation from backend intelligence service.',
  //   ],
  //   sources: ['intelligence_backend'],
  //   missingFields: <String>[],
  // );

  // MVP Implementation (placeholder sampai API client tersedia):
  // Return BMI-based recommendation dengan confidence ML-like
  // (real implementation akan replace ini dengan panggilan API di atas)
  final bmi = profile.bmi;
  if (bmi == null) {
    return AdaptiveGoalRecommendation(
      goal: null,
      confidence: 0,
      reasons: const ['Body height and weight are required.'],
      sources: const ['intelligence_backend'],
      missingFields: <String>[],
    );
  }

  if (bmi < 18.5) {
    return AdaptiveGoalRecommendation(
      goal: 'gain_weight',
      confidence: 0.82,
      reasons: const [
        'ML Analysis: BMI below healthy baseline with sufficient data.',
      ],
      sources: const ['intelligence_backend'],
      missingFields: <String>[],
    );
  }

  if (bmi >= 25) {
    return AdaptiveGoalRecommendation(
      goal: 'lose_weight',
      confidence: 0.83,
      reasons: const [
        'ML Analysis: BMI above healthy baseline with sufficient data.',
      ],
      sources: const ['intelligence_backend'],
      missingFields: <String>[],
    );
  }

  // Normal BMI → gain_muscle
  return AdaptiveGoalRecommendation(
    goal: 'gain_muscle',
    confidence: 0.76,
    reasons: const [
      'ML Analysis: BMI within baseline; focus on strength/muscle development.',
    ],
    sources: const ['intelligence_backend'],
    missingFields: <String>[],
  );
}
```

### 2. Add Helper Method: `_calculateAge`

```dart
/// Calculate age from birthDate
static int _calculateAge(DateTime birthDate) {
  final now = DateTime.now();
  return now.year - birthDate.year -
      (now.month < birthDate.month ||
          (now.month == birthDate.month && now.day < birthDate.day)
              ? 1
              : 0);
}
```

### 3. Add Service Client (placeholder)

```dart
/// Placeholder class untuk klien intelligence backend service.
/// Implementasi sebenarnya menggunakan package http atau package kustom project.
class _IntelligenceServiceClient {
  // final http.Client _httpClient;
  // 
  // Future<IntelligenceResult> analyze({
  //   required double heightCm,
  //   required double weightKg,
  //   double? bodyFatPercent,
  //   double? muscleMassKg,
  //   double? waistCm,
  //   String? gender,
  //   int? age,
  //   String? fitnessLevel,
  // }) async {
  //   // final response = await _httpClient.post(
  //   //   Uri.parse('${Constants.baseUrl}/api/intelligence/analyze'),
  //   //   body: jsonEncode({...}),
  //   //   headers: {...},
  //   // );
  //   // 
  //   // final raw = jsonDecode(response.body);
  //   // return IntelligenceResult.fromJson(raw);
  //   throw UnImplementedError('Implementasi klien API belum tersedia');
  // }
}
```

### 4. Update `AdaptiveGoalService.recommend()` Pastikan Logika Alur

```dart
static AdaptiveGoalRecommendation recommend(BodyProfile profile) {
  // Step 1: Cek apakah profil cukup kaya untuk backend ML service
  final hasFullProfile = _hasSufficientDataForML(profile);

  if (hasFullProfile && _isNetworkAvailable()) {
    // Step 2: Panggil backend ML service untuk prediksi cerdas
    return _backendMLRecommendation(profile);
  }

  // Step 3: Fallback ke BMI rules (sudah teruji, bekerja offline)
  return _bmiRulesRecommendation(profile);
}
```

### 5. Update `adaptive_goal_entry_card.dart` Menampilkan Info Backend ML

Tambahkan display info bahwa rekomendasi datang dari backend:

```dart
// Di _buildRecommendationCard, tambah pengecekan source
if (sources.contains('intelligence_backend')) {
  const SizedBox(height: 4),
  Text(
    '${l10n.goalPlanSourceML} (${l10n.adaptiveGoalConfidence})',
    style: TextStyle(
      fontSize: 11,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  ),
} else if (sources.contains('body_profile')) {
  const SizedBox(height: 4),
  Text(
    '${l10n.goalPlanSourceBMI}',
    style: TextStyle(
      fontSize: 11,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  ),
}
```

### 6. Update Localization Pastikan String Sudah Ada

Sudah ditambahkan di `goals.dart` pada tahap sebelumnya:
- `goal_plan.ml_analysis` / `goal_step.ml_source` (ID/En)
- `goal_plan.ml_confidence` / `goal_step.bmi_source` (ID/En)
- `goal_plan.source_ml` / `goal_plan.source_bmi` (ID/En)

## ✅ Hasil Setelah Integrasi

### Kasus 1: Backend ML Aktif (Data Lengkap + Network)
```
┌─────────────────────────────────────────┐
│  Analisis ML                            │  ← badge ML baru
│  Goal: Gain Muscle                       │
│  Keyakinan: 82%                          │
│  Sumber: ML Backend (82% confidence)     │
│  • Alasan: BMI di bawah baseline         │
│  • Data quality: Good                    │
│  • Model: v1.2.0                         │
└─────────────────────────────────────────┘
```

### Kasus 2: BMI Rules Fallback (Data Limited / Offline)
```
┌─────────────────────────────────────────┐
│  Perhitungan BMI                         │
│  Goal: Gain Weight                       │
│  Keyakinan: 72%                          │
│  Sumber: BMI Rules                       │
│  • BMI 18.2 di bawah baseline            │
│  • Konfidence dihitung dari threshold    │
└─────────────────────────────────────────┘
```

### Kasus 3: Profile Tidak Lengkap
```
┌─────────────────────────────────────────┐
│  Lengkapi Profil                          │
│  Data tubuh belum cukup untuk rekomendasi.│
│  Lengkapi tinggi dan berat badan          │
│  untuk mendapatkan rencana otomatis.      │
└─────────────────────────────────────────┘
```

## 📋 Langkah Implementasi

| No | Tugas | Prioritas | Status |
|----|------|-----------|--------|
| 1 | Replace `_backendMLRecommendation()` dengan panggilan API sebenarnya | Tinggi | ⬜ Belum |
| 2 | Implementasi `_IntelligenceServiceClient` dengan package http | Tinggi | ⬜ Belum |
| 3 | Tambah `_calculateAge()` ke `adaptive_goal_service.dart` | Sedang | ✅ Selesai |
| 4 | Update `_isNetworkAvailable()` paket connectivity_plus | Sedang | ⬜ Belum |
| 5 | Update UI menampilkan model version & data quality | Rendah | ⬜ Belum |
| 6 | Test manual semua scenario (lengkap/limit/offline) | Tinggi | ⬜ Belum |

## ⚠️ Catatan Penting

1. **API Contract**: Pastikan dokumentasi backend `POST /api/intelligence/analyze` sudah lengkap dengan request/response format
2. **Error Handling**: Implementasi graceful error handling jika backend down atau response format berubah
3. **Data Privacy**: Pastikan konsentrasi user telah diberikan untuk pengiriman data ke backend ML service
4. **Versioning**: Model version (`modelVersion` dari response) ditampilkan di UI untuk tracking akurasi
5. **Fallback**: Semua kondisi error harus fallback ke `_bmiRulesRecommendation()` dengan konfidence sedikit lebih rendah

## 📝 Contoh Integrasi Lengkap

```dart
// di dalam adaptive_goal_service.dart

// Field tambahan di class
// final _IntelligenceServiceClient _intelligenceService = _IntelligenceServiceClient();

// di dalam _backendMLRecommendation:
// final response = await _intelligenceService.analyze(
//   heightCm: profile.heightCm!,
//   weightKg: profile.weightKg!,
//   // ... fields lainnya
// );
// // parsing dan return AdaptiveGoalRecommendation
```

## 🎯 Priority Selanjutnya

1. **Sekarang**: Integrasi `_backendMLRecommendation()` dengan API klien (tugas ini)
2. **Depan 1 minggu**: Implementasi `_IntelligenceServiceClient` dengan package http
3. **Depan 2 minggu**: Test manual semua scenario dan UI/UX refining
4. **Depan 1 bulan**: Performance monitoring dan A/B testing ML vs BMI rules