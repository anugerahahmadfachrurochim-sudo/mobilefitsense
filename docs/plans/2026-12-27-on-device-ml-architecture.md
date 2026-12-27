# On-Device ML Model Architecture - Future Roadmap

## Background
This document outlines the architecture for implementing on-device Machine Learning models for goal determination, as a complement to the existing backend ML service integration. This roadmap is for future releases when offline capability or enhanced privacy is required.

## Current Architecture (Client-Server)

```
┌─────────────────────────────────────────────────────────────┐
│                      Klien (Flutter)                        │
├───────────────┬──────────────────────────────────────┤
│               │                                      │
│  → Backend ML │                                      │
│  Service      │  → POST /api/intelligence/analyze   │
│  (online)     │                                      │
├───────────────┼──────────────────────────────────────┤
│               │                                      │
│  → BMI Rules  │                                      │
│  Fallback     │  → Offline capable                     │
│  (offline)    │                                      │
└───────────────┴──────────────────────────────────────┘
```

## Option: On-Device ML Model

### Mengapa Butuh On-Device ML?

1. **Offline Capability**: Menentukan goal tanpa koneksi internet
2. **Privacy**: Data tidak perlu dikirim ke server (important for health data)
3. **Latency**: Menghilang waktu round-trip ke server (~200-500ms)
4. **Cost**: Mengurangi biaya backend server per request

### Arsitektur On-Device

```
┌────────────────────────────────────────┐
│          Flutter Application           │
├────────────────────────────────────────┤
│  ┌─────────────────────────────────┐   │
│  │  On-Device ML Model              │   │
│  │  (TensorFlow Lite / TorchScript) │   │
│  └─────────────────────────────────┘   │
│                                      │
│  Input: [BMI, bodyFat%, muscle, waist] │
│  Output: [prob_gain_weight,           │
│           prob_gain_muscle,          │
│           prob_lose_weight]          │
│                                      │
│  ┌─────────────────────────────────┐   │
│  │  Fallback Logic                  │   │
│  │  → BMI Rules jika model gagal     │   │
│  └─────────────────────────────────┘   │
├────────────────────────────────────────┤
│          Body Profile Data             │
│  dari repository (local storage)       │
└────────────────────────────────────────┘
```

### Model Specification

**Input Features** (7 features recommended):

| Feature | Type | Range | Source |
|---------|------|-------|--------|
| BMI | float | 10-60 | heightCm, weightKg |
| Body Fat Percentage | float | 1-70% | bodyFatPercent |
| Muscle Mass (kg) | float | 0-150kg | muscleMassKg |
| Waist Circumference (cm) | float | 30-250cm | waistCm |
| Age (years) | int | 18-100 | dari birthDate |
| Gender (encoded) | int | 0-2 | male=0, female=1, other=2 |
| Fitness Level | int | 0-2 | beginner=0, moderate=1, advanced=2 |

**Output Layer** (3 neurons):

| Neuron | Output Meaning | Interpretation |
|--------|---------------|----------------|
| 0 | `prob_gain_weight` | Probability user should gain weight |
| 1 | `prob_gain_muscle` | Probability user should gain muscle |
| 2 | `prob_lose_weight` | Probability user should lose weight |

**Konfigurasi Output**:

```
Sum of outputs = 1.0 (softmax activation)
User gets: argmax(output) = goal recommendation
Confidence = max(output) * 100 %
```

### Pemilihan Framework

| Framework | Kelebihan | Kekurangan | Rekomendasi |
|-----------|-----------|------------|-------------|
| **TensorFlow Lite** | - Matang, banyak dokumentasi<br>- Komunitas besar | - File model agak besar<br>- Debugging agak sulit | ✅ Rekomendasi utama |
| **PyTorch Mobile** | - Fleksibel, debugging mudah<br>- Dynamic graph support | - File model bisa lebih besar<br>- Komunitas lebih kecil | Alternatif |
| **ONNX Runtime** | - Cross-framework compatibility<br>- Performa optimal | - Setup sedikit lebih kompleks | Alternatif kedua |

### Konversi Model dari Training

**Alur Satu**:

1. **Training** (Python):
   - Dataset: Riwayat user lama dengan goal dan body metrics
   - Model: Neural Network sederhana (2-3 layer MLP)
   - Loss Function: Categorical Crossentropy
   - Optimizer: Adam
   - Epochs: 50-100

2. **Export** (Python):
   ```python
   import tensorflow as tf
   import numpy as np
   
   # Load model terlatih
   model = tf.keras.models.load_model('ml_goal_model.h5')
   
   # Konver ke TFLite dengan quantization
   converter = tf.lite.TFLiteConverter.from_keras_model(model)
   converter.optimizations = [tf.lite.Optimize.default]
   # Aktifkan integer quantization untuk performa terbaik
   converter.target_spec.supported_ops = [
     tf.lite.OpsSet.TFLITE_BUILTINS_INT8,
   ]
   converter.inference_input_type = tf.uint8  # atau tf.float32
   converter.inference_output_type = tf.uint8
   
   tflite_model = converter.convert()
   with open('ml_goal_model.tflite', 'wb') as f:
     f.write(tflite_model)
   ```

3. **Validasi** (Python):
   - Test dengan dataset uji
   - Akurasi target: >= 80%
   - Confusion matrix analysis

4. **Import ke Flutter**:
   - Letakkan file `ml_goal_model.tflite` di `assets/`
   - Tambahkan di `pubspec.yaml`:
   ```yaml
   flutter:
     assets:
       - assets/ml_goal_model.tflite
   ```

5. **Flutter Implementation**:
   ```dart
   import 'package:tflite/tflite.dart';
   
   class TFLiteGoalModel {
     late Tflite tflite;
     late List<double> _inputs = List.filled(7, 0.0); // 7 features
     late List<double> _outputs = List.filled(3, 0.0); // 3 classes
     late Interpreter? _interpreter;
   
     Future<void> loadModel() async {
       _interpreter = await Tflite.loadModel(
         model: 'assets/ml_goal_model.tflite',
         numThreads: 1, // optional
       );
     }
   
     Future<void> predict( double bmi, double bodyFat, double muscleMass,
           double waistCm, int age, int gender, int fitnessLevel) async {
       // Prepare input
       _inputs = [
         bmi,
         bodyFat,
         muscleMass,
         waistCm,
         age.toDouble(),
         gender.toDouble(), // 0=male, 1=female, 2=other
         fitnessLevel.toDouble(), // 0=beginner, 1=moderate, 2=advanced
       ];
       
       // Run inference
       _outputs = await _interpreter!.run(
         inputs: [_inputs],
         asTF: false, // return List<double>
       );
     }
   
     Map<String, double> getResults() {
       final probGainWeight = _outputs[0];
       probGainMuscle = _outputs[1];
       probLoseWeight = _outputs[2];
       
       final total = _outputs.reduce((a, b) => a + b);
       final normalized = _outputs.map((e) => e / total);
       
       return {
         'gain_weight': normalized[0],
         'gain_muscle': normalized[1],
         'lose_weight': normalized[2],
       };
     }
   
     String getRecommendation() {
       final results = getResults();
       final goal = results.entries.reduce((a, b) =>
         a.value > b.value ? a : b);
       return goal.key; // 'gain_weight', 'gain_muscle', atau 'lose_weight'
     }
   
     double getConfidence() {
       return getResults()[getRecommendation()] * 100;
     }
   }
   ```

### Integrasi ke `AdaptiveGoalService`

```dart
// di dalam adaptive_goal_service.dart

// Tambahkan field di class
// late TFLiteGoalModel? _tfliteModel;

// di initState atau fungsi init:
// _tfliteModel = TFLiteGoalModel()..loadModel();

// di dalam recommend():
// Jika _tfliteModel != null dan bisa akses → gunakan on-device model
// Jika tidak → fallback ke backend ML atau BMI rules
```

### Strategi Hibrid (Recommended)

```
┌──────────────────────────────────────────────────────────────┐
│                    On-Device + Backend Logic                 │
├───────────────┬──────────────────────────────────────┤
│  Model Tersedia│ Model Tidak Tersedia                  │
│  + Network      │                                      │
├───────────────┼──────────────────────────────────────┤
│  → Coba On-Device Model  │  → Fallback ke Backend ML Service    │
│  → Jika akurasi ✅  │  → Gunakan response dari server     │
│  → Jika gagal     │  → Error handling                      │
│  → Gunakan result  │                                      │
├───────────────┼──────────────────────────────────────┤
│  Model Tidak Tersedia│                                      │
│  + Network      │  → Hanya pakai Backend ML Service     │
│  + No Network    │  → Gunakan BMI Rules Fallback         │
│  No Network      │  → Gunakan BMI Rules Fallback         │
└───────────────┴──────────────────────────────────────┘
```

### 📊 Perbandingan Performansi

| Metrik | Backend ML | On-Device ML | Perbedaan |
|--------|-----------|-------------|-----------|
| Latency | 200-500ms | 50-100ms | On-device 3-5x faster |
| Akurasi | Tingkat tinggi (model sering diupdate) | Terdiri pada training quality | Bergantung training |
| Privacy | Data terkirim ke server | Data tetap di device | On-device lebih privat |
| File Size | Tidak ada di app | +5-15MB ke app size | Perbedaan signifikan |
| Offline Capable | Tidak | Ya | Kritis untuk offline |
| Maintenance | Update server | Update app + model file | Perbedaan operasi |

### 🛠️ Daftar Tugas Implementasi On-Device

| No | Tugas | Estimasi Waktu | Prioritas |
|----|-------|----------------|-----------|
| 1 | Persiapan data latih dari riwayat user | 1-2 minggu | Tinggi |
| 2 | Training model MLP/TFLite | 1 minggu | Tinggi |
3 | Konversi ke TFLite dengan quantization | 2-3 hari | Tinggi |
4 | Implementasi Flutter `TFLite` wrapper | 2-3 hari | Tinggi |
5 | Integrasi ke `AdaptiveGoalService` | 1 minggu | Tinggi |
6 | Test akurasi vs backend ML | 1 minggu | Tinggi |
7 | UI/UX penambahan indicator "On-Device" | 2-3 hari | Rendah |
8 | Release ke production | 2 minggu | Rendah |

### 📋 Checklist Release On-Device

- [ ] Data latih sudah bersih dan representatif
- [ ] Model TFLite dihasilkan dengan akurasi >= 80%
- [ ] File `ml_goal_model.tflite` ditambahkan ke `assets/`
- [ ] `pubspec.yaml` sudah mendefinisikan assets
- [ ] `TFLiteGoalModel` class implementasi dan test
- [ ] Fallback ke BMI rules jika model gagal load
- [ ] Indicator UI menampilkan "On-Device Model" badge
- [ ] A/B test vs backend ML untuk 2 minggu
- [ ] Monitoring akurasi di production

### 💡 Rekomendasi Strategi

**Fase 1 (Bulan 1-2)**: Hanya backend ML + BMI rules fallback (sudah selesai)
**Fase 2 (Bulan 3-4)**: Tambahkan on-device ML model sebagai opsi utama ketika online
**Fase 3 (Bulan 5-6)**: Fully offline capability - model menjadi primary, backend jadi backup

**Rasonya**: Memulai dengan backend-only mengurangi risiko, lalu menambahkan on-device capability untuk meningkatkan privasi dan performa seiring dengan maturnya model.

---

# 📋 Ringkasan Lengkap

## Sudah Dikerjakan (Phase 1)
- ✅ Hybrid ML + BMI Rules di `adaptive_goal_service.dart`
- ✅ Backend integration point siap (`_backendMLRecommendation()`)
- ✅ 12 new bilingual localization strings
- ✅ `adaptive_goal_entry_card.dart` menampilkan source info
- ✅ PersonalizedPlanCard dihapus dari 3 screens
- ✅ Catalogs (Gym/Fitness/Workout) tetap utuh

## Belum Dikerjakan (Phase 2 - Masa Depan)
- ⏳ On-device ML model arsitektur (documentation di atas)
- ⏳ TFLite model training & conversion
- ⏳ Flutter TFLite integration
- ⏳ A/B testing: backend vs on-device
- ⏳ Offline-first capability

## 🎯 Rekomendasi Jalur

**Short-term (Saat ini)**: Pakai hybrid backend + BMI rules yang sudah selesai
**Medium-term (1-2 bulan)**: Implementasi on-device model untuk offline + privacy
**Long-term (3-6 bulan)**: Fully adaptive system yang memilih otomatis antara on-device vs backend berdasarkan kondisi

**Rekomendasi**: Mulai dengan Phase 1 sudah selesai dan ready pakai. Phase 2 bisa dijadwalkan setelah release awal stabil.

## 📞 Kontak

Untuk pertanyaan lebih lanjut tentang arsitektur on-device ML atau bantuan implementasi Flutter TFLite, silakan hubungi team ML atau membuat issue di repo ini.