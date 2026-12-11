/// A value read through the repository layer together with its cache
/// metadata. Repositories return this only from their `...Cached` variants;
/// the plain getters keep returning the domain model so existing callers do
/// not change behavior.
class CachedResult<T> {
  const CachedResult({
    required this.data,
    this.fromCache = false,
    this.savedAt,
    this.pendingWrites = 0,
  });

  final T data;

  /// True when the network read failed and the value came from local storage.
  final bool fromCache;

  /// When the cached snapshot was written, if [fromCache] is true.
  final DateTime? savedAt;

  /// Number of writes currently waiting in the offline queue for this user.
  final int pendingWrites;
}

/// Result of an offline-first write. A queued write is accepted locally and
/// will be replayed on the next sync run.
class WriteResult {
  const WriteResult({this.queued = false});

  const WriteResult.online() : queued = false;

  const WriteResult.queued() : queued = true;

  final bool queued;
}
