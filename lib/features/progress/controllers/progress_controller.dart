import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/progress_repository.dart';
import '../models/progress_models.dart';

class ProgressController extends AsyncController<ProgressOverview> {
  ProgressController({
    AsyncLoader<ProgressOverview>? loader,
    CachedAsyncLoader<ProgressOverview>? cachedLoader,
    ProgressRepository? repository,
    this.weeks = 1,
  }) : _repository = repository,
       super(
         loader ??
             () => (repository ?? AppBindings.production().progressRepository)
                 .getOverview(weeks: weeks),
         cachedLoader:
             cachedLoader ??
             (loader == null
                 ? () =>
                       (repository ??
                               AppBindings.production().progressRepository)
                           .getOverviewCached(weeks: weeks)
                 : null),
       );

  final ProgressRepository? _repository;
  final int weeks;

  Future<void> refresh({int? requestedWeeks}) async {
    final repository = _repository;
    if (repository == null) {
      return loadCached();
    }
    await loadCachedWith(
      () => repository.getOverviewCached(weeks: requestedWeeks ?? weeks),
    );
  }
}
