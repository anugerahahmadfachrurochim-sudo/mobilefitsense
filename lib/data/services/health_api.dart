import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'package:mobile/config/app_config.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/utils/http/api_client.dart';

import '../models/api_failure.dart';
import '../models/cached_result.dart';
import '../repositories/repository_support.dart';

typedef HealthTokenProvider = Future<String?> Function();

class HealthSubmissionResult {
  const HealthSubmissionResult({required this.alerts, this.queued = false});

  final List<HealthAlertModel> alerts;
  final bool queued;
}

class HealthApi extends OfflineAwareRepository {
  HealthApi({
    FirebaseAuth? auth,
    http.Client? client,
    String? baseUrl,
    HealthTokenProvider? tokenProvider,
    ApiClient? apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  }) : _api =
           apiClient ??
           ApiClient(
             baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
             client: client,
             tokenProvider:
                 tokenProvider ??
                 () async {
                   final resolvedAuth = auth ?? FirebaseAuth.instance;
                   return resolvedAuth.currentUser?.getIdToken();
                 },
           );

  final ApiClient _api;

  Future<HealthSummaryModel> getSummary() async {
    final body = await _api.getJson('/api/health/summary');
    await cacheWrite('health_summary', body);
    return HealthSummaryModel.fromJson(body);
  }

  Future<CachedResult<HealthSummaryModel>> getSummaryCached() {
    return readThrough(
      resource: 'health_summary',
      fetch: () => _api.getJson('/api/health/summary'),
      parse: HealthSummaryModel.fromJson,
    );
  }

  /// Measurement history, newest first, optionally filtered by metric and
  /// date range. Backed by `GET /api/health/measurements`.
  Future<List<HealthMeasurementModel>> getMeasurements({
    String? metric,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    final response = await _api.getJson(
      '/api/health/measurements',
      queryParameters: {
        if (metric != null && metric.isNotEmpty) 'metric': metric,
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
        if (limit != null) 'limit': limit.toString(),
      },
    );
    final items = response['items'];
    if (items is! List) return const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(HealthMeasurementModel.fromJson)
        .toList(growable: false);
  }

  Future<List<HealthAlertModel>> getAlerts() async {
    final items = await _api.getJsonList('/api/health/alerts');
    return items
        .whereType<Map<String, dynamic>>()
        .map(HealthAlertModel.fromJson)
        .toList(growable: false);
  }

  /// Submits a measurement and reports whether the write was queued locally
  /// because the device is offline.
  Future<HealthSubmissionResult> submitMeasurement({
    required DateTime measuredAt,
    int? heartRate,
    int? restingHeartRate,
    double? weightKg,
    int? sleepMinutes,
    double? oxygenSaturation,
    int? steps,
    double? calories,
    double? distanceMeters,
    String source = 'manual',
    String? idempotencyKey,
  }) async {
    final body = <String, dynamic>{
      'measuredAt': measuredAt.toUtc().toIso8601String(),
      'heartRate': ?heartRate,
      'restingHeartRate': ?restingHeartRate,
      'weightKg': ?weightKg,
      'sleepMinutes': ?sleepMinutes,
      'oxygenSaturation': ?oxygenSaturation,
      'steps': ?steps,
      'calories': ?calories,
      'distanceMeters': ?distanceMeters,
      'source': source,
    };
    final key =
        idempotencyKey ?? OfflineAwareRepository.newIdempotencyKey('health');
    try {
      final response = await _api.postJson(
        '/api/health/measurements',
        idempotencyKey: key,
        body: body,
      );
      return HealthSubmissionResult(alerts: _parseAlerts(response['alerts']));
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'POST',
        path: '/api/health/measurements',
        body: body,
        idempotencyKey: key,
        failure: failure,
      );
      if (queued) return const HealthSubmissionResult(alerts: [], queued: true);
      rethrow;
    }
  }

  Future<List<HealthAlertModel>> postMeasurement({
    required DateTime measuredAt,
    int? heartRate,
    int? restingHeartRate,
    double? weightKg,
    int? sleepMinutes,
    String source = 'manual',
    String? idempotencyKey,
  }) async {
    final result = await submitMeasurement(
      measuredAt: measuredAt,
      heartRate: heartRate,
      restingHeartRate: restingHeartRate,
      weightKg: weightKg,
      sleepMinutes: sleepMinutes,
      source: source,
      idempotencyKey: idempotencyKey,
    );
    return result.alerts;
  }

  List<HealthAlertModel> _parseAlerts(Object? alerts) {
    if (alerts is! List) return const [];
    return alerts
        .whereType<Map<String, dynamic>>()
        .map(HealthAlertModel.fromJson)
        .toList(growable: false);
  }
}
