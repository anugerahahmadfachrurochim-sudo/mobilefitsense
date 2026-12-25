import 'dart:convert';

import '../../utils/local_storage/local_storage.dart';
import '../models/sync_operation.dart';

typedef SyncExecutor = Future<void> Function(SyncOperation operation);

class SyncFlushResult {
  const SyncFlushResult({
    required this.completed,
    required this.failed,
    required this.pending,
  });

  final int completed;
  final int failed;
  final int pending;
}

/// Per-user queue of writes that failed because the network was unavailable.
///
/// Storage is resolved lazily for the same reason as [CacheService]: the app
/// composition root can construct it during startup.
class SyncService {
  factory SyncService({
    LocalStorage? storage,
    Future<LocalStorage> Function()? open,
    DateTime Function()? now,
  }) {
    return SyncService._(
      storage,
      open ?? LocalStorage.open,
      now ?? () => DateTime.now().toUtc(),
    );
  }

  SyncService._(this._storage, this._open, this._now);

  LocalStorage? _storage;
  final Future<LocalStorage> Function() _open;
  final DateTime Function() _now;

  Future<LocalStorage> _storageInstance() async => _storage ??= await _open();

  Future<List<SyncOperation>> pending({required String uid}) async {
    final storage = await _storageInstance();
    final raw = storage.getString(_key(uid));
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map(
            (value) => SyncOperation.fromJson(Map<String, dynamic>.from(value)),
          )
          .where((operation) => operation.uid == uid)
          .toList(growable: false);
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  Future<void> enqueue({
    required String uid,
    required String operation,
    required String path,
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) async {
    final operations = (await pending(uid: uid)).toList();
    if (operations.any(
      (existing) => existing.idempotencyKey == idempotencyKey,
    )) {
      return;
    }
    operations.add(
      SyncOperation(
        id: 'sync_${_now().microsecondsSinceEpoch}_${operations.length}',
        uid: uid,
        operation: operation,
        path: path,
        body: body,
        idempotencyKey: idempotencyKey,
        attempts: 0,
        createdAt: _now(),
      ),
    );
    await _save(uid, operations);
  }

  Future<SyncFlushResult> flush({
    required String uid,
    required SyncExecutor execute,
  }) async {
    final operations = (await pending(uid: uid)).toList();
    var completed = 0;
    var failed = 0;

    for (var index = 0; index < operations.length; index++) {
      final operation = operations[index];
      try {
        await execute(operation);
        operations.removeAt(index);
        index--;
        completed++;
      } catch (_) {
        failed++;
        operations[index] = operation.copyWith(
          attempts: operation.attempts + 1,
          lastAttemptAt: _now(),
        );
        break;
      }
    }

    await _save(uid, operations);
    return SyncFlushResult(
      completed: completed,
      failed: failed,
      pending: operations.length,
    );
  }

  /// Removes one queued operation. Used by the sync status screen so a failed
  /// write can be discarded instead of blocking the rest of the queue.
  Future<void> remove({
    required String uid,
    required String operationId,
  }) async {
    final operations = (await pending(uid: uid)).toList()
      ..removeWhere((operation) => operation.id == operationId);
    await _save(uid, operations);
  }

  /// Resets retry metadata so the operation is attempted again on the next
  /// flush, even if automatic retries had backed off.
  Future<void> retry({required String uid, required String operationId}) async {
    final operations = (await pending(uid: uid)).toList();
    for (var index = 0; index < operations.length; index++) {
      if (operations[index].id == operationId) {
        operations[index] = operations[index].copyWith(
          attempts: 0,
          lastAttemptAt: _now(),
        );
      }
    }
    await _save(uid, operations);
  }

  Future<void> clear({required String uid}) async {
    final storage = await _storageInstance();
    await storage.remove(_key(uid));
  }

  Future<void> _save(String uid, List<SyncOperation> operations) async {
    final storage = await _storageInstance();
    await storage.setString(
      _key(uid),
      jsonEncode(operations.map((operation) => operation.toJson()).toList()),
    );
  }

  String _key(String uid) => 'fitsense_sync_queue_${Uri.encodeComponent(uid)}';
}
