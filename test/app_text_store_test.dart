import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/data/repositories/app_text_repository.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/localization/app_text_store.dart';
import 'package:mobile/utils/http/api_client.dart';
import 'package:mobile/utils/local_storage/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const bundle = {
    'version': 'app-text-v1',
    'items': [
      {
        'key': 'home.today',
        'page': 'home',
        'id': 'Hari ini dari server',
        'en': 'Today from the server',
        'sortOrder': 1,
      },
      {
        'key': 'health.pending_sync_writes.other',
        'page': 'health',
        'id': '{count} perubahan menunggu sinkronisasi.',
        'en': '{count} changes waiting to sync.',
        'sortOrder': 2,
      },
    ],
  };

  ApiClient clientFor(Future<http.Response> Function(http.Request) handler) {
    return ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient(handler),
    );
  }

  test(
    'backend text overrides the bundled fallback and formats plurals',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppTextStore(
        repository: AppTextRepository(
          apiClient: clientFor((request) async {
            expect(request.url.path, '/api/content/text');
            return http.Response(jsonEncode(bundle), 200);
          }),
        ),
        storage: await LocalStorage.open(),
      );

      await store.refresh();

      final english = AppLocalizations(const Locale('en'), textLookup: store);
      final indonesian = AppLocalizations(
        const Locale('id'),
        textLookup: store,
      );

      expect(store.revision, 1);
      expect(english.today, 'Today from the server');
      expect(indonesian.today, 'Hari ini dari server');
      expect(english.pendingSyncWrites(2), '2 changes waiting to sync.');
      expect(
        indonesian.pendingSyncWrites(2),
        '2 perubahan menunggu sinkronisasi.',
      );
      // Keys missing from the backend keep using the bundled page maps.
      expect(english.appName, 'FitSense');
      expect(indonesian.workoutDetail, 'Detail latihan');
    },
  );

  test('cached backend text survives a failed refresh', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorage.open();
    final online = AppTextStore(
      repository: AppTextRepository(
        apiClient: clientFor(
          (_) async => http.Response(jsonEncode(bundle), 200),
        ),
      ),
      storage: storage,
    );
    await online.refresh();

    final offline = AppTextStore(
      repository: AppTextRepository(
        apiClient: clientFor(
          (_) async => http.Response(jsonEncode({'message': 'offline'}), 503),
        ),
      ),
      storage: storage,
    );
    await offline.load();

    expect(offline.textValue('home.today', 'en'), 'Today from the server');
    expect(offline.revision, 1);
  });

  test('delegate reloads when the catalog revision changes', () {
    final store = AppTextStore(
      repository: AppTextRepository(
        apiClient: clientFor((_) async {
          return http.Response('{}', 200);
        }),
      ),
    );

    final first = AppLocalizations.delegateFor(store, 0);
    final same = AppLocalizations.delegateFor(store, 0);
    final second = AppLocalizations.delegateFor(store, 1);
    final base =
        AppLocalizations.delegate as LocalizationsDelegate<AppLocalizations>;

    expect(first.shouldReload(same), isFalse);
    expect(second.shouldReload(first), isTrue);
    expect(base.shouldReload(first), isTrue);
  });
}
