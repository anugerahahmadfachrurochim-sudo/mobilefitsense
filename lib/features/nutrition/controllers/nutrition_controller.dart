import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/nutrition_repository.dart';
import '../models/nutrition_models.dart';

class NutritionController extends AsyncController<NutritionDiary> {
  NutritionController({
    AsyncLoader<NutritionDiary>? loader,
    NutritionRepository? repository,
    DateTime? date,
  }) : _repository = repository,
       super(
         loader ??
             () => (repository ?? AppBindings.production().nutritionRepository)
                 .getDiary(date: date),
       );

  final NutritionRepository? _repository;

  Future<void> addEntry(
    NutritionEntryInput input, {
    NutritionRepository? repository,
  }) async {
    final resolved =
        repository ??
        _repository ??
        AppBindings.production().nutritionRepository;
    await resolved.addEntry(input);
    await load();
  }

  Future<void> deleteEntry(
    String id, {
    NutritionRepository? repository,
  }) async {
    final resolved =
        repository ??
        _repository ??
        AppBindings.production().nutritionRepository;
    await resolved.deleteEntry(id);
    await load();
  }
}
