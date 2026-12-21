import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/workout_repository.dart';
import '../models/workout_models.dart';

class WorkoutController extends AsyncController<WorkoutOverview> {
  WorkoutController({
    AsyncLoader<WorkoutOverview>? loader,
    WorkoutRepository? repository,
  }) : _repository = repository,
       super(
         loader ??
             () => (repository ?? AppBindings.production().workoutRepository)
                 .getOverview(category: 'workout'),
       );

  final WorkoutRepository? _repository;

  Future<void> saveSession(WorkoutSessionInput input) async {
    final repository = _repository;
    if (repository == null) {
      throw StateError('Workout repository is not configured.');
    }
    await repository.saveSession(input);
    await load();
  }
}
