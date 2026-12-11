import 'api_failure.dart';
import 'cached_result.dart';

enum AsyncStatus { idle, loading, success, failure }

class AsyncState<T> {
  const AsyncState({
    required this.status,
    this.data,
    this.error,
    this.fromCache = false,
    this.savedAt,
    this.pendingWrites = 0,
  });

  const AsyncState.idle() : this(status: AsyncStatus.idle);

  const AsyncState.loading() : this(status: AsyncStatus.loading);

  const AsyncState.success(
    T data, {
    bool fromCache = false,
    DateTime? savedAt,
    int pendingWrites = 0,
  }) : this(
         status: AsyncStatus.success,
         data: data,
         fromCache: fromCache,
         savedAt: savedAt,
         pendingWrites: pendingWrites,
       );

  const AsyncState.failure(ApiFailure error)
    : this(status: AsyncStatus.failure, error: error);

  final AsyncStatus status;
  final T? data;
  final ApiFailure? error;

  /// True when [data] came from the local cache because the network failed.
  final bool fromCache;

  /// When the cached value was saved, if [fromCache] is true.
  final DateTime? savedAt;

  /// Number of writes waiting to be synced for the signed-in user.
  final int pendingWrites;

  bool get isIdle => status == AsyncStatus.idle;
  bool get isLoading => status == AsyncStatus.loading;
  bool get isSuccess => status == AsyncStatus.success;
  bool get hasError => status == AsyncStatus.failure;
  bool get hasPendingWrites => pendingWrites > 0;

  static AsyncState<T> fromCachedResult<T>(CachedResult<T> result) {
    return AsyncState.success(
      result.data,
      fromCache: result.fromCache,
      savedAt: result.savedAt,
      pendingWrites: result.pendingWrites,
    );
  }
}
