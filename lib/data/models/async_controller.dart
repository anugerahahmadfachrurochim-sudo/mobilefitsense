import 'package:material_ui/material_ui.dart';

import 'api_failure.dart';
import 'async_state.dart';
import 'cached_result.dart';

typedef AsyncLoader<T> = Future<T> Function();
typedef CachedAsyncLoader<T> = Future<CachedResult<T>> Function();

abstract class AsyncController<T> extends ChangeNotifier {
  AsyncController(this.loader, {this.cachedLoader});

  final AsyncLoader<T> loader;

  /// Optional offline-first read. When null, [loadCached] falls back to the
  /// plain network loader so controllers keep working in tests.
  final CachedAsyncLoader<T>? cachedLoader;

  AsyncState<T> _state = const AsyncState.idle();

  AsyncState<T> get state => _state;

  Future<void> load() => loadWith(loader);

  Future<void> loadCached() {
    final cached = cachedLoader;
    return cached == null ? load() : loadCachedWith(cached);
  }

  Future<void> loadWith(AsyncLoader<T> requestedLoader) {
    return _run(() async => CachedResult(data: await requestedLoader()));
  }

  Future<void> loadCachedWith(CachedAsyncLoader<T> requestedLoader) {
    return _run(requestedLoader);
  }

  Future<void> _run(Future<CachedResult<T>> Function() requestedLoader) async {
    _state = const AsyncState.loading();
    notifyListeners();
    try {
      final result = await requestedLoader();
      _state = AsyncState.fromCachedResult(result);
    } on ApiFailure catch (error) {
      _state = AsyncState.failure(error);
    } catch (error) {
      _state = AsyncState.failure(
        ApiFailure(
          code: 'unexpected_error',
          message: error.toString(),
          cause: error,
        ),
      );
    }
    notifyListeners();
  }

  void reset() {
    _state = const AsyncState.idle();
    notifyListeners();
  }
}
