import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/data/repositories/notification_repository.dart';
import 'package:mobile/utils/http/api_client.dart';

void main() {
  test('notification repository uses /api and parses read/delete', () async {
    final calls = <String>[];
    final repository = NotificationRepository(
      apiClient: ApiClient(
        baseUrl: 'https://example.test',
        client: MockClient((request) async {
          calls.add('${request.method} ${request.url.path}');
          if (request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'items': [
                  {
                    'id': 'n1',
                    'category': 'insight',
                    'title': 'Increase weekly activity',
                    'body': 'Add a 20 minute walk.',
                    'route': 'insights',
                    'isRead': false,
                    'createdAt': '2026-12-19T10:00:00Z',
                  },
                ],
                'unreadCount': 1,
              }),
              200,
            );
          }
          if (request.method == 'PUT' &&
              request.url.path == '/api/notifications/n1/read') {
            return http.Response(
              jsonEncode({
                'id': 'n1',
                'category': 'insight',
                'title': 'Increase weekly activity',
                'body': 'Add a 20 minute walk.',
                'route': 'insights',
                'isRead': true,
              }),
              200,
            );
          }
          if (request.method == 'DELETE') {
            return http.Response(
              jsonEncode({
                'id': 'n1',
                'category': 'insight',
                'title': 'Increase weekly activity',
                'body': 'Add a 20 minute walk.',
                'route': 'insights',
                'isRead': true,
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        }),
      ),
    );

    final feed = await repository.list();
    expect(feed.unreadCount, 1);
    expect(feed.items.single.title, 'Increase weekly activity');
    expect(feed.items.single.route, 'insights');

    final read = await repository.markRead('n1');
    expect(read.isRead, isTrue);

    await repository.delete('n1');

    expect(calls, [
      'GET /api/notifications',
      'PUT /api/notifications/n1/read',
      'DELETE /api/notifications/n1',
    ]);
  });
}
