import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/data/models/api_failure.dart';
import 'package:mobile/data/services/cache_service.dart';
import 'package:mobile/features/home/models/home_model.dart';

Map<String, dynamic> _fixture(String name) {
  final file = File('test/contracts/$name');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  test('home success fixture parses into HomeModel', () {
    final home = HomeModel.fromJson(_fixture('home_success.json'));
    expect(home.activeMinutes, 120);
    expect(home.consistencyPercent, 43);
  });

  test('validation fixture maps to ApiFailure with field', () {
    final body = jsonEncode(_fixture('validation_error.json'));
    final failure = ApiFailure.fromResponse(
      http.Response(body, 422),
      fallbackRequestId: 'req_test',
    );
    expect(failure.code, 'VALIDATION_ERROR');
    expect(failure.field, 'heightCm');
  });

  test('unauthorized fixture maps to UNAUTHENTICATED failure', () {
    final body = jsonEncode(_fixture('unauthorized.json'));
    final failure = ApiFailure.fromResponse(
      http.Response(body, 401),
      fallbackRequestId: 'req_test',
    );
    expect(failure.code, 'UNAUTHENTICATED');
    expect(failure.isUnauthorized, isTrue);
  });

  test('stale partial fixture matches the cache envelope shape', () {
    final fixture = _fixture('stale_partial.json');
    final data = fixture['data'] as Map<String, dynamic>;
    final savedAt = DateTime.tryParse(fixture['savedAt'] as String);
    expect(data['activeMinutes'], 120);
    expect(savedAt, isNotNull);
    final snapshot = CacheSnapshot(data: data, savedAt: savedAt!);
    expect(snapshot.isStale(const Duration(hours: 1), now: savedAt.add(const Duration(hours: 2))), isTrue);
  });

  test('empty activity overview fixture has no activities', () {
    final fixture = _fixture('activity_overview_empty.json');
    expect(fixture['activities'], isEmpty);
    expect(fixture['totalMinutes'], 0);
  });
}
