import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/activity_repository.dart';
import '../models/activity_models.dart';

class ActivityController extends AsyncController<ActivityOverview> {
  ActivityController({
    AsyncLoader<ActivityOverview>? loader,
    CachedAsyncLoader<ActivityOverview>? cachedLoader,
    ActivityRepository? repository,
  }) : _repository = repository,
       super(
         loader ??
             (repository ?? AppBindings.production().activityRepository)
                 .getOverview,
         cachedLoader:
             cachedLoader ??
             (loader == null
                 ? (repository ?? AppBindings.production().activityRepository)
                       .getOverviewCached
                 : null),
       );

  final ActivityRepository? _repository;

  Future<void> logActivity(ActivityLogInput input) async {
    final repository = _repository;
    if (repository == null) {
      throw StateError('Activity repository is not configured.');
    }
    await repository.logActivity(input);
    await loadCached();
  }

  Future<void> deleteActivity(String id) async {
    final repository = _repository;
    if (repository == null) {
      throw StateError('Activity repository is not configured.');
    }
    await repository.deleteActivity(id);
    await loadCached();
  }
}
