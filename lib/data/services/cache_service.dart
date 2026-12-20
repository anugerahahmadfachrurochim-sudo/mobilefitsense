import 'dart:convert';

import '../../utils/local_storage/local_storage.dart';

class CacheSnapshot {
  const CacheSnapshot({required this.data, required this.savedAt});

  final Map<String, dynamic> data;
  final DateTime savedAt;

  bool isStale(Duration maxAge, {DateTime? now}) {
    final reference = now ?? DateTime.now().toUtc();
    return reference.isAfter(savedAt.add(maxAge));
  }
}

/// User-scoped JSON cache backed by [LocalStorage].
///
/// Storage is resolved lazily so production code can construct the service
/// before `SharedPreferences` has been opened, while tests can keep injecting
/// an already opened storage instance.
class CacheService {
  factory CacheService({
    LocalStorage? storage,
    Future<LocalStorage> Function()? open,
  }) {
    return CacheService._(storage, open ?? LocalStorage.open);
  }

  CacheService._(this._storage, this._open);

  LocalStorage? _storage;
  final Future<LocalStorage> Function() _open;

  /// Active UI language. Cached server payloads contain localized text, so
  /// each language is stored under its own key instead of reusing one.
  String? Function()? localeProvider;

  Future<LocalStorage> _storageInstance() async => _storage ??= await _open();

  Future<CacheSnapshot?> read({
    required String uid,
    required String resource,
  }) async {
    final storage = await _storageInstance();
    final raw = storage.getString(_key(uid, resource));
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final data = decoded['data'];
      final savedAt = DateTime.tryParse(decoded['savedAt'] as String? ?? '');
      if (data is! Map || savedAt == null) return null;
      return CacheSnapshot(
        data: Map<String, dynamic>.from(data),
        savedAt: savedAt,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> write({
    required String uid,
    required String resource,
    required Map<String, dynamic> data,
    DateTime? savedAt,
  }) async {
    final storage = await _storageInstance();
    await storage.setString(
      _key(uid, resource),
      jsonEncode({
        'data': data,
        'savedAt': (savedAt ?? DateTime.now().toUtc())
            .toUtc()
            .toIso8601String(),
      }),
    );
  }

  /// Every cached resource for one user, with its raw server payload.
  ///
  /// Used by the data export so nothing stored on the device is left out,
  /// even resources whose typed models are not JSON-serialisable.
  Future<Map<String, Map<String, dynamic>>> readAll({
    required String uid,
  }) async {
    final storage = await _storageInstance();
    final prefix = 'fitsense_cache_${Uri.encodeComponent(uid)}_';
    final result = <String, Map<String, dynamic>>{};
    for (final key in storage.getKeys()) {
      if (!key.startsWith(prefix)) continue;
      final raw = storage.getString(key);
      if (raw == null || raw.isEmpty) continue;
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map && decoded['data'] is Map) {
          result[Uri.decodeComponent(key.substring(prefix.length))] = {
            'savedAt': decoded['savedAt'],
            'data': decoded['data'],
          };
        }
      } on FormatException {
        // Skip corrupted entries; one bad key must not fail the export.
      }
    }
    return result;
  }

  Future<void> remove({required String uid, required String resource}) async {
    final storage = await _storageInstance();
    await storage.remove(_key(uid, resource));
  }

  /// Removes every cached resource for one user. Used on sign-out so a second
  /// user on the same device cannot read the previous user's data.
  Future<void> clearUser({required String uid}) async {
    final storage = await _storageInstance();
    final prefix = 'fitsense_cache_${Uri.encodeComponent(uid)}_';
    for (final key in storage.getKeys()) {
      if (key.startsWith(prefix)) {
        await storage.remove(key);
      }
    }
  }

  String keyFor({required String uid, required String resource}) =>
      _key(uid, resource);

  String _key(String uid, String resource) {
    final locale = localeProvider?.call();
    final suffix = locale == null || locale.isEmpty ? '' : '@$locale';
    return 'fitsense_cache_${Uri.encodeComponent(uid)}_'
        '${Uri.encodeComponent(resource)}$suffix';
  }
}
