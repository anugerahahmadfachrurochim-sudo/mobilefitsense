import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/fitness_repository.dart';
import '../models/fitness_models.dart';

/// Loads the Fitness catalog through [FitnessRepository].
class FitnessController extends AsyncController<FitnessCatalog> {
  FitnessController({
    AsyncLoader<FitnessCatalog>? loader,
    FitnessRepository? repository,
  }) : super(
         loader ??
             () => (repository ?? AppBindings.production().fitnessRepository)
                 .getOverview(),
       );
}
