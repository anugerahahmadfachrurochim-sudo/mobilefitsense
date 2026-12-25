import '../../features/health_intelligence/models/health_intelligence_models.dart';
import '../../utils/http/api_client.dart';
import '../models/cached_result.dart';
import '../models/intelligence_result.dart';
import 'repository_support.dart';

class HealthIntelligenceRepository extends OfflineAwareRepository {
  HealthIntelligenceRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<HealthAssessment> getAssessment() async {
    final response = await apiClient.getJson('/api/health/assessment');
    await cacheWrite('health_assessment', response);
    return _parseAssessment(response);
  }

  Future<CachedResult<HealthAssessment>> getAssessmentCached() {
    return readThrough(
      resource: 'health_assessment',
      fetch: () => apiClient.getJson('/api/health/assessment'),
      parse: _parseAssessment,
    );
  }

  /// The assessment endpoint returns the ML intelligence envelope; the
  /// assessment itself lives under `result.health`.
  static HealthAssessment _parseAssessment(Map<String, dynamic> json) {
    final assessment = HealthScreeningResult.fromJson(json).assessment;
    if (assessment == null) {
      throw const FormatException('Missing health assessment');
    }
    return assessment;
  }

  /// Full intelligence envelope: deterministic assessment plus status,
  /// confidence, data quality, provenance, limitations and safety flags.
  /// Falls back to the last cached envelope when backend/ML is unreachable.
  Future<HealthScreeningResult> getScreening() async {
    final result = await readThrough(
      resource: 'health_screening',
      fetch: () => apiClient.getJson('/api/intelligence/health/screening'),
      parse: HealthScreeningResult.fromJson,
    );
    return result.data;
  }

  Future<IntelligenceResult> predictActivity({
    required String activityKind,
    double? averageHeartRate,
    String? source,
    DateTime? observedAt,
  }) async {
    final body = <String, dynamic>{'activityKind': activityKind};
    if (averageHeartRate != null) {
      body['averageHeartRate'] = averageHeartRate;
    }
    if (source != null) {
      body['source'] = source;
    }
    if (observedAt != null) {
      body['observedAt'] = observedAt.toUtc().toIso8601String();
    }
    final response = await apiClient.postJson(
      '/api/intelligence/activity/predict',
      body: body,
      idempotencyKey: OfflineAwareRepository.newIdempotencyKey(
        'activity_prediction',
      ),
    );
    return IntelligenceResult.fromJson(response);
  }

  /// Sends one observation to Spring Boot, which forwards it to the Python ML
  /// service and returns the bilingual intelligence envelope.
  Future<IntelligenceResult> analyzeObservation({
    required Map<String, dynamic> observation,
    required String locale,
  }) async {
    final response = await apiClient.postJson(
      '/api/intelligence/analyze',
      body: {'observation': observation, 'locale': locale},
      idempotencyKey: OfflineAwareRepository.newIdempotencyKey(
        'intelligence_analyze',
      ),
    );
    return IntelligenceResult.fromJson(response);
  }

  Future<List<SymptomItem>> getSymptomCatalog() async {
    final response = await apiClient.getJson('/api/health/symptoms/catalog');
    await cacheWrite('symptom_catalog', response);
    final items = response['items'];
    if (items is! List) return const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(SymptomItem.fromJson)
        .toList(growable: false);
  }

  Future<SymptomCheckResult> checkSymptoms(SymptomCheckInput input) async {
    final response = await apiClient.postJson(
      '/api/health/symptoms/check',
      body: input.toJson(),
      idempotencyKey: OfflineAwareRepository.newIdempotencyKey('symptom'),
    );
    return SymptomCheckResult.fromJson(response);
  }

  Future<List<SymptomCheckResult>> getHistory() async {
    final response = await apiClient.getJson('/api/health/symptoms/history');
    final items = response['items'];
    if (items is! List) return const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final assessment = item['assessment'];
          final merged = <String, dynamic>{
            ...item,
            if (assessment is Map<String, dynamic>) ...assessment,
          };
          return SymptomCheckResult.fromJson(merged);
        })
        .toList(growable: false);
  }
}
