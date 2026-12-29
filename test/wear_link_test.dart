import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/data/repositories/activity_repository.dart';
import 'package:mobile/data/repositories/wear_link_repository.dart';
import 'package:mobile/data/repositories/wear_sync_repository.dart';
import 'package:mobile/data/services/auth_service.dart';
import 'package:mobile/data/services/wear_bridge_service.dart';
import 'package:mobile/features/wear/screens/wear_link_code_screen.dart';
import 'package:mobile/features/wear/services/wear_local_store.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/http/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends Fake implements AuthService {}

class _FakeBridge extends WearBridgeService {
  final List<(String path, String json)> published = [];
  final List<(String path, String json)> messages = [];
  List<Map<String, dynamic>> nodes = const [];

  @override
  Future<void> publish(String path, String json) async {
    published.add((path, json));
  }

  @override
  Future<int> sendMessage(String path, [String json = '']) async {
    messages.add((path, json));
    return nodes.length;
  }

  @override
  Future<List<Map<String, dynamic>>> connectedNodes() async => nodes;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('WearLocalStore persists and clears LinkedWearAccount', () async {
    final store = WearLocalStore();
    expect(await store.loadLinkedAccount(), isNull);

    await store.saveLinkedAccount(
      const LinkedWearAccount(
        deviceId: 'wear_1',
        deviceToken: 'fs_wear_token_12345678901234567890',
        uid: 'uid-abc',
        email: 'user@example.com',
        displayName: 'User',
      ),
    );
    final loaded = await store.loadLinkedAccount();
    expect(loaded?.isValid, isTrue);
    expect(loaded?.email, 'user@example.com');
    expect(loaded?.uid, 'uid-abc');

    await store.clearLinkedAccount();
    expect(await store.loadLinkedAccount(), isNull);
  });

  test('WearLinkRepository creates and exchanges pairing code', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        if (request.url.path == '/api/wear/link/code') {
          return http.Response(
            jsonEncode({'code': '654321', 'expiresAt': '2026-12-30T01:00:00Z'}),
            200,
          );
        }
        if (request.url.path == '/api/wear/link/exchange') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['code'], '654321');
          return http.Response(
            jsonEncode({
              'deviceId': 'wear_99',
              'deviceToken': 'fs_wear_secret_token_9876543210',
              'uid': 'uid-phone',
              'email': 'phone@example.com',
              'displayName': 'Phone User',
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      }),
    );

    final repo = WearLinkRepository(apiClient: client);
    final created = await repo.createPairingCode(displayName: 'Phone User');
    expect(created.code, '654321');

    final account = await repo.exchangePairingCode(
      code: created.code,
      deviceName: 'Wear_OS_XL_Round',
    );
    expect(account.uid, 'uid-phone');
    expect(account.email, 'phone@example.com');
    expect(account.deviceToken, startsWith('fs_wear_'));
  });

  test('pushAccountOverWearLayer provisions token and broadcasts over bridge', () async {
    final bridge = _FakeBridge()
      ..nodes = [
        {'id': 'node-1', 'displayName': 'Wear_OS_XL_Round', 'isNearby': true},
      ];
    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        if (request.url.path == '/api/wear/link/code') {
          return http.Response(jsonEncode({'code': '112233'}), 200);
        }
        if (request.url.path == '/api/wear/link/exchange') {
          return http.Response(
            jsonEncode({
              'deviceId': 'wear_bt_1',
              'deviceToken': 'fs_wear_bt_token_12345678901234',
              'uid': 'uid-bt',
              'email': 'bt@example.com',
              'displayName': 'BT User',
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      }),
    );
    final syncRepo = WearSyncRepository(
      bridge: bridge,
      activityRepository: ActivityRepository(apiClient: client),
      apiClient: client,
    );

    final provisioned = await syncRepo.pushAccountOverWearLayer(
      ownerUid: 'uid-bt',
      email: 'bt@example.com',
      displayName: 'BT User',
      language: 'id',
    );

    expect(provisioned, isTrue);
    expect(bridge.published, isNotEmpty);
    final sent = jsonDecode(bridge.published.single.$2) as Map<String, dynamic>;
    expect(sent['ownerUid'], 'uid-bt');
    expect(sent['email'], 'bt@example.com');
    expect(sent['deviceToken'], 'fs_wear_bt_token_12345678901234');
  });

  testWidgets('WearLinkCodeScreen accepts 6 digits and links account', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(260, 320);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        expect(request.url.path, '/api/wear/link/exchange');
        return http.Response(
          jsonEncode({
            'deviceId': 'wear_watch',
            'deviceToken': 'fs_wear_watch_token_1234567890',
            'uid': 'uid-watch',
            'email': 'watch@example.com',
            'displayName': 'Watch User',
          }),
          200,
        );
      }),
    );
    final bindings = AppBindings(
      apiClient: client,
      authService: _FakeAuthService(),
    );
    final store = WearLocalStore();

    await tester.pumpWidget(
      AppBindingsScope(
        bindings: bindings,
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: WearLinkCodeScreen(localStore: store),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final digit in ['1', '2', '3', '4', '5', '6']) {
      await tester.ensureVisible(find.text(digit));
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.ensureVisible(find.byIcon(Icons.check));
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    final saved = await store.loadLinkedAccount();
    expect(saved?.uid, 'uid-watch');
    expect(saved?.email, 'watch@example.com');
  });
}
