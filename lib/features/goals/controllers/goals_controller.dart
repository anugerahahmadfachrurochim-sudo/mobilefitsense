import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/goals_repository.dart';
import '../models/goal_models.dart';

class GoalsController extends AsyncController<FitnessGoals> {
  GoalsController({
    AsyncLoader<FitnessGoals>? loader,
    GoalsRepository? repository,
  }) : _repository = repository,
       super(
         loader ??
             () => (repository ?? AppBindings.production().goalsRepository)
                 .getGoals(),
       );

  final GoalsRepository? _repository;

  bool _saving = false;

  bool get saving => _saving;

  GoalsRepository get _repo =>
      _repository ?? AppBindings.production().goalsRepository;

  Future<void> save(FitnessGoals goals) async {
    _saving = true;
    notifyListeners();
    try {
      await _repo.saveGoals(goals);
      await loadWith(_repo.getGoals);
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
