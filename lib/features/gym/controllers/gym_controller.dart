import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/gym_repository.dart';
import '../models/gym_models.dart';

/// Loads the Gym catalog through [GymRepository].
class GymController extends AsyncController<GymCatalog> {
  GymController({AsyncLoader<GymCatalog>? loader, GymRepository? repository})
    : super(
        loader ??
            () => (repository ?? AppBindings.production().gymRepository)
                .getOverview(),
      );
}
