import '../../features/nutrition/models/nutrition_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

class NutritionRepository extends OfflineAwareRepository {
  NutritionRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<NutritionDiary> getDiary({DateTime? date}) async {
    final response = await _fetch(date);
    await cacheWrite(_resource(date), response);
    return NutritionDiary.fromJson(response);
  }

  Future<CachedResult<NutritionDiary>> getDiaryCached({DateTime? date}) {
    return readThrough(
      resource: _resource(date),
      fetch: () => _fetch(date),
      parse: NutritionDiary.fromJson,
    );
  }

  /// Diary entries across a date range, newest first.
  Future<List<NutritionEntry>> getHistory({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    final response = await apiClient.getJson(
      '/api/nutrition/history',
      queryParameters: {
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
        if (limit != null) 'limit': limit.toString(),
      },
    );
    final items = response['items'];
    if (items is! List) return const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(NutritionEntry.fromJson)
        .toList(growable: false);
  }

  Future<NutritionEntry> addEntry(NutritionEntryInput input) async {
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey('meal');
    try {
      final response = await apiClient.postJson(
        '/api/nutrition',
        body: input.toJson(),
        idempotencyKey: idempotencyKey,
      );
      return NutritionEntry.fromJson(response);
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'POST',
        path: '/api/nutrition',
        body: input.toJson(),
        idempotencyKey: idempotencyKey,
        failure: failure,
      );
      if (queued) {
        throw const QueuedWriteException('nutrition.create');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _fetch(DateTime? date) {
    return apiClient.getJson(
      '/api/nutrition',
      queryParameters: {'date': _dateKey(date)},
    );
  }

  String _resource(DateTime? date) => 'nutrition_${_dateKey(date)}';

  String _dateKey(DateTime? date) {
    final value = (date ?? DateTime.now()).toUtc();
    return value.toIso8601String().split('T').first;
  }
}
