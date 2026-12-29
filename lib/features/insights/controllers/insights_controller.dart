import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/insights_repository.dart';
import '../models/insight_models.dart';

class InsightsController extends AsyncController<InsightFeedModel> {
  InsightsController({
    AsyncLoader<InsightFeedModel>? loader,
    CachedAsyncLoader<InsightFeedModel>? cachedLoader,
    InsightsRepository? repository,
  }) : super(
         loader ??
             (repository ?? AppBindings.production().insightsRepository)
                 .getFeed,
         cachedLoader:
             cachedLoader ??
             (loader == null
                 ? (repository ?? AppBindings.production().insightsRepository)
                       .getFeedCached
                 : null),
       );
}
