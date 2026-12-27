# ML/DL Goal Determination - Adaptive Body Intelligence

## User Request
"BERFUNGSIONAL OTOMATIS UNTUK MENGETAHUI PENGGUNA APAKAH INGIN MENAMBAHKAN BERAT BADAN, OTOT DAN MENGURANGIN BERAT BADAN. INI MASIH BERTAMPLATE TIDAK, SEHARUS TUH KECERDASAN BUATAN, MACHINE LEARNING, DEEP LEARNING APLIKASINYA TUH. HARUS MENGETAHUIN SEMUA TUBUH PENGGUNA"

The user wants the goal determination (gain weight, gain muscle, lose weight) to be **automatic/intelligent** using Machine Learning/Deep Learning, not just template/placeholder BMI rules.

## Current Architecture

### 1. Rule-Based BMI System (Already Implemented)
The current implementation uses simple BMI thresholds (existing in 3 places):

| Location | Code | Logic |
|----------|------|-------|
| `adaptive_goal_entry_card.dart` | `_goalFromBmi(bmi)` | `bmi < 18.5 → gain_weight`, `bmi >= 25 → lose_weight`, else `gain_muscle` |
| `adaptive_goal_service.dart` | `recommend(profile)` | Same BMI thresholds with confidence adjustments |
| `goal_flow_screen.dart` | Profile completion card navigation | Opens edit profile when BMI data missing |

### 2. Backend ML Intelligence Service (Already Available)
There's a backend service at `POST /api/intelligence/analyze` that returns `IntelligenceResult` with:
- `modelVersion` - which ML model was used
- `models.predictions` - model predictions (calories, fitness, intensity, recommendations)
- `confidence` - model confidence score
- `dataQuality` - data quality assessment
- `sources` - data sources used

The `ActivityMlPrediction` class parses these predictions from the backend.

### 3. Body Profile Data Available
Users can provide these metrics (stored in repository):
- `heightCm`, `weightKg` → BMI calculation
- `bodyFatPercent` - body fat percentage
- `muscleMassKg` - muscle mass in kg
- `waistCm` - waist circumference
- `fitnessLevel` - beginner/moderate/advanced
- `gender` - male/female/other
- `birthDate` - for age-related calculations

## What "Full ML/DL" Would Require

### Option A: Enhanced Backend ML Service
Leverage the existing `POST /api/intelligence/analyze` more fully by:
- Sending all body profile metrics (not just height/weight)
- Getting richer predictions including goal recommendations from the ML model
- Using the `models.predictions.recommendations` field

**Current limitation**: The `AdaptiveGoalService.recommend()` only uses BMI thresholds and doesn't call the backend intelligence service for goal recommendations.

### Option B: On-Device ML Model
Deploy a TensorFlow Lite / TorchScript model for on-device inference:
- Model input: [BMI, bodyFat%, muscleMassKg, waistCm, age, gender]
- Model output: Goal probability distribution [gain_weight, gain_muscle, lose_weight]
- Would require: model training, conversion to TFLite, device inference code

### Option C: Hybrid Approach (Recommended)
1. **Use backend ML service** when available (has full user data, updated models)
2. **Fall back to BMI rules** when offline or service unavailable
3. **Combine with user context** (goals, preferences, activity history)

## Implementation Roadmap

### Phase 1: Fix Current Service Integration (Quick Win)
Modify `AdaptiveGoalService.recommend()` to optionally call the backend intelligence API when:
- Body profile is complete (all required fields present)
- User has consented to ML data processing
- Network available

**Benefit**: Immediately smarter goals using full ML model without on-device ML complexity.

### Phase 2: Enhance Backend API
Add goal-specific prediction to the intelligence endpoint:
- Extend `POST /api/intelligence/analyze` to return `goalRecommendation` field
- Include goal probability scores and confidence

### Phase 3: On-Device Model (Optional)
If required for privacy or offline capability:
- Train model on historical user data
- Convert to TFLite/LiteRT
- Add inference layer to `AdaptiveGoalService`

## Code Changes Needed

### 1. Modify `adaptive_goal_service.dart` to use backend ML
```dart
static AdaptiveGoalRecommendation recommend(BodyProfile profile) {
  // First try backend ML service if profile complete
  if (_canCallBackend(profile)) {
    return _backendRecommendation(profile);
  }
  // Fall back to BMI rules
  return _bmiRecommendation(profile);
}
```

### 2. Add backend call logic
```dart
static AdaptiveGoalRecommendation _backendRecommendation(BodyProfile profile) {
  // Call POST /api/intelligence/analyze
  // Parse goal from intelligence.models.predictions
  // Return adapted recommendation
}
```

### 3. Localization for ML-origin goals
Ensure all goal-related text has bilingual support from `goals.dart` (already done).

## Status Summary

| Component | Status |
|-----------|--------|
| BMI rule-based goal determination | ✅ Implemented in 3 locations |
| Backend ML intelligence service | ✅ Available at `/api/intelligence/analyze` |
| On-device ML model | ❌ Not yet implemented |
| Full ML/DL automatic determination | ⚠️ Partially available via backend, rules-based fallback |
| Bilingual localization | ✅ Complete in `goals.dart` |
| Profile completion card navigation | ✅ Functional, navigates to Edit Profile |

## Recommendation

The feature is **NOT just a placeholder** - there's real architecture behind it:

1. **Existing**: BMI-based rules work immediately with any body profile data
2. **Existing**: Backend ML intelligence service can provide richer recommendations if integrated
3. **Missing**: The `AdaptiveGoalService.recommend()` currently only uses BMI rules, not the backend ML service

**Next step**: Integrate the backend intelligence service into `AdaptiveGoalService` to make the goal determination truly "otomatis cerdas" using the existing ML pipeline, with BMI rules as fallback.

This would fulfill the user's request for " kecerdasan buatan, machine learning, deep learning aplikasi" without needing full on-device ML models.
