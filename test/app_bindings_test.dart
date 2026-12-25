import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/data/services/cache_service.dart';
import 'package:mobile/data/services/sync_service.dart';
import 'package:mobile/utils/local_storage/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('clearLocalData accepts the account uid after auth deletion', () async {
    Firebase.delegatePackingProperty = _FakeFirebaseCore();
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorage.open();
    final cache = CacheService(storage: storage);
    final sync = SyncService(storage: storage);

    await cache.write(
      uid: 'user-1',
      resource: 'settings_content_id_privacy',
      data: {'items': []},
    );
    await sync.enqueue(
      uid: 'user-1',
      operation: 'PUT',
      path: '/api/users/me',
      body: const {'displayName': 'Queued'},
      idempotencyKey: 'profile-1',
    );

    final bindings = AppBindings(
      cacheService: cache,
      syncService: sync,
      uidProvider: () => null,
    );

    await bindings.clearLocalData(uid: 'user-1');

    expect(
      await cache.read(uid: 'user-1', resource: 'settings_content_id_privacy'),
      isNull,
    );
    expect(await sync.pending(uid: 'user-1'), isEmpty);
  });
}

class _FakeFirebaseCore extends FirebasePlatform {
  _FakeFirebaseCore()
    : _app = FirebaseAppPlatform(
        defaultFirebaseAppName,
        const FirebaseOptions(
          apiKey: 'test-api-key',
          appId: '1:1234567890:android:test',
          messagingSenderId: '1234567890',
          projectId: 'fitsense-test',
        ),
      );

  final FirebaseAppPlatform _app;

  @override
  List<FirebaseAppPlatform> get apps => [_app];

  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) => _app;

  @override
  Future<FirebaseAppPlatform> initializeApp({
    String? name,
    FirebaseOptions? options,
  }) async {
    return _app;
  }
}
