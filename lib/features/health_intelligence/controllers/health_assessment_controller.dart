import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/health_intelligence_repository.dart';
import '../models/health_intelligence_models.dart';

class HealthAssessmentController extends AsyncController<HealthAssessment> {
  HealthAssessmentController({
    AsyncLoader<HealthAssessment>? loader,
    HealthIntelligenceRepository? repository,
  }) : _repository = repository,
       super(
         loader ??
             () =>
                 (repository ??
                         AppBindings.production().healthIntelligenceRepository)
                     .getAssessment(),
       );

  final HealthIntelligenceRepository? _repository;

  Future<void> refresh() async {
    final repository = _repository;
    if (repository == null) {
      return load();
    }
    await loadWith(repository.getAssessment);
  }
}
