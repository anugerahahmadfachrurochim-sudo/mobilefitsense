import '../../../data/repositories/health_intelligence_repository.dart';
import '../models/activity_ml_models.dart';
import '../models/activity_models.dart';

/// ML predictions for a live activity session.
///
/// This service is the activity feature's boundary to backendfitsense: it
/// calls `POST /api/intelligence/analyze` through [HealthIntelligenceRepository].
/// The backend enriches the observation with the user's stored profile, latest
/// measurements, and body metrics, forwards it to the Python ML service, and
/// returns the bilingual intelligence envelope.
class ActivityMlService {
  const ActivityMlService({required this.repository});

  final HealthIntelligenceRepository repository;

  /// Predicts intensity, calories, fitness score, and recommendations for the
  /// current session state.
  Future<ActivityMlPrediction> predict({
    required LiveActivitySession session,
    required String locale,
  }) async {
    final result = await repository.analyzeObservation(
      observation: observationFor(session),
      locale: locale,
    );
    return ActivityMlPrediction.fromIntelligence(result);
  }

  /// Observation shared with the ML observation schema. Only values the
  /// session actually measured are sent; the backend adds stored user data.
  static Map<String, dynamic> observationFor(LiveActivitySession session) {
    return {
      'activity_kind': session.kind.apiValue,
      'duration_minutes': session.elapsed.inMinutes,
      'distance_km': double.parse(
        session.distanceKilometers.toStringAsFixed(2),
      ),
      'calories': double.parse(session.calories.toStringAsFixed(1)),
      'source': 'gps',
      'observed_at': DateTime.now().toUtc().toIso8601String(),
    };
  }
}
