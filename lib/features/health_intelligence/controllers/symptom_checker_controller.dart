import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/health_intelligence_repository.dart';
import '../models/health_intelligence_models.dart';

class SymptomCheckerController extends AsyncController<List<SymptomItem>> {
  SymptomCheckerController({
    AsyncLoader<List<SymptomItem>>? loader,
    HealthIntelligenceRepository? repository,
  }) : _repository = repository,
       super(
         loader ??
             () =>
                 (repository ??
                         AppBindings.production().healthIntelligenceRepository)
                     .getSymptomCatalog(),
       );

  final HealthIntelligenceRepository? _repository;

  SymptomCheckResult? _result;
  bool _submitting = false;

  SymptomCheckResult? get result => _result;
  bool get submitting => _submitting;

  HealthIntelligenceRepository get _repo =>
      _repository ?? AppBindings.production().healthIntelligenceRepository;

  Future<void> submit(SymptomCheckInput input) async {
    _submitting = true;
    notifyListeners();
    try {
      _result = await _repo.checkSymptoms(input);
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  void clearResult() {
    _result = null;
    notifyListeners();
  }
}
