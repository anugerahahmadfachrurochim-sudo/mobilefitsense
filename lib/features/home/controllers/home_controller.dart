import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/home_repository.dart';
import '../../../data/services/fitness_api.dart';
import '../models/home_model.dart';

class HomeController extends AsyncController<HomeModel> {
  HomeController({
    AsyncLoader<HomeModel>? loader,
    CachedAsyncLoader<HomeModel>? cachedLoader,
    HomeRepository? repository,
    FitnessApi? fitnessApi,
  }) : super(
         loader ??
             fitnessApi?.getHome ??
             (repository ?? AppBindings.production().homeRepository).getHome,
         cachedLoader:
             cachedLoader ??
             (loader == null
                 ? (fitnessApi?.getHomeCached ??
                       (repository ?? AppBindings.production().homeRepository)
                           .getHomeCached)
                 : null),
       );
}
