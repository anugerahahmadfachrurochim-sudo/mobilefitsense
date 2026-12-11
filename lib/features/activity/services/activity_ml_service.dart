import '../models/activity_ml_models.dart';
import '../models/activity_models.dart';

class ActivityMlService {
  const ActivityMlService();

  ActivityMlPrediction predict({
    required LiveActivitySession session,
    double? bodyWeightKg,
  }) {
    final weight = (bodyWeightKg ?? 70).clamp(35, 250);
    final hours = session.elapsed.inSeconds / 3600;
    final speed = session.speedKmh;
    final met = switch (session.kind) {
      ActivityKind.cycling => speed >= 25 ? 10.5 : speed >= 18 ? 8 : 6,
      ActivityKind.running => speed >= 12 ? 12.8 : speed >= 9 ? 9.8 : 7,
      ActivityKind.walking => speed >= 6 ? 5 : 3.5,
      ActivityKind.workout => 7,
      _ => 6,
    };
    final calories = met * 3.5 * weight / 200 * hours * 60;
    final performance = (speed * 4 +
            session.distanceKilometers * 2 +
            session.elevationGainMeters / 100)
        .clamp(0, 100)
        .toDouble();
    final intensity = speed >= 12 ||
            (session.kind == ActivityKind.cycling && speed >= 25)
        ? 'tinggi'
        : speed >= 7
            ? 'sedang'
            : 'ringan';
    return ActivityMlPrediction(
      calories: calories,
      performanceScore: performance,
      intensity: intensity,
      confidence: session.route.length >= 10 ? 0.86 : 0.55,
      recommendation: intensity == 'tinggi'
          ? 'Pertahankan hidrasi dan lakukan pemulihan setelah aktivitas.'
          : 'Tingkatkan durasi secara bertahap sesuai kemampuan.',
    );
  }
}
