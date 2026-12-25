import '../models/api_failure.dart';
import '../models/cached_result.dart';
import '../services/cache_service.dart';
import '../services/sync_service.dart';

typedef UidProvider = String? Function();

/// Thrown by repositories that return a server-created model when the write
/// was accepted into the offline queue instead. Callers should treat this as a
/// successful local accept, not as a failure.
class QueuedWriteException implements Exception {
  const QueuedWriteException(this.operation);

  final String operation;

  @override
  String toString() => 'Write queued for sync: $operation';
}

/// Shared cache/queue behavior for repositories.
///
/// Every dependency is optional. When [uidProvider] is null or returns null
/// (signed out, tests), repositories stay network-only. This keeps the
/// existing repository contracts intact while production wiring turns on the
/// offline layer.
abstract class OfflineAwareRepository {
  OfflineAwareRepository({
    this.cacheService,
    this.syncService,
    this.uidProvider,
  });

  final CacheService? cacheService;
  final SyncService? syncService;
  final UidProvider? uidProvider;

  String? get currentUid => uidProvider?.call();

  static bool isConnectivityFailure(ApiFailure failure) =>
      failure.code == 'network_error' || failure.code == 'timeout';

  /// Warms the cache after a normal (non-fallback) successful read.
  Future<void> cacheWrite(String resource, Map<String, dynamic> body) async {
    final uid = currentUid;
    if (uid == null || cacheService == null) return;
    await cacheService!.write(uid: uid, resource: resource, data: body);
  }

  Future<CachedResult<T>> readThrough<T>({
    required String resource,
    required Future<Map<String, dynamic>> Function() fetch,
    required T Function(Map<String, dynamic>) parse,
  }) async {
    final uid = currentUid;
    try {
      final body = await fetch();
      if (uid != null) {
        await cacheService?.write(uid: uid, resource: resource, data: body);
      }
      return CachedResult(
        data: parse(body),
        pendingWrites: await pendingWrites(),
      );
    } on ApiFailure catch (failure) {
      if (!isConnectivityFailure(failure) || uid == null) rethrow;
      final snapshot = await cacheService?.read(uid: uid, resource: resource);
      if (snapshot == null) rethrow;
      try {
        return CachedResult(
          data: parse(snapshot.data),
          fromCache: true,
          savedAt: snapshot.savedAt,
          pendingWrites: await pendingWrites(),
        );
      } catch (_) {
        throw failure;
      }
    }
  }

  /// Queues a write that failed because the device is offline. Returns false
  /// when the failure is not connectivity-related or no user is signed in, in
  /// which case the caller must rethrow the original failure.
  Future<bool> enqueueOfflineWrite({
    required String method,
    required String path,
    required Map<String, dynamic> body,
    required String idempotencyKey,
    required ApiFailure failure,
  }) async {
    final uid = currentUid;
    if (uid == null || syncService == null || !isConnectivityFailure(failure)) {
      return false;
    }
    await syncService!.enqueue(
      uid: uid,
      operation: method,
      path: path,
      body: body,
      idempotencyKey: idempotencyKey,
    );
    return true;
  }

  Future<int> pendingWrites() async {
    final uid = currentUid;
    if (uid == null || syncService == null) return 0;
    return (await syncService!.pending(uid: uid)).length;
  }

  static int _sequence = 0;

  /// Dependency-free idempotency key. The microsecond timestamp is unique per
  /// operation within the process; the sequence guards clock collisions.
  static String newIdempotencyKey(String prefix) {
    final stamp = DateTime.now().toUtc().microsecondsSinceEpoch;
    return '${prefix}_${stamp}_${_sequence++}';
  }
}
