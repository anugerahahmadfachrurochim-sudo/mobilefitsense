import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../health_intelligence/models/health_intelligence_models.dart';

/// Loads the ML screening envelope that explains data quality.
class DataQualityController extends AsyncController<HealthScreeningResult> {
  DataQualityController({
    AsyncLoader<HealthScreeningResult>? loader,
  }) : super(
         loader ??
             () => AppBindings.production().healthIntelligenceRepository
                 .getScreening(),
       );
}
