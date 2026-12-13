import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/body_metrics_repository.dart';
import '../models/body_metric_models.dart';

class BodyMetricsController extends AsyncController<List<BodyMetric>> {
  BodyMetricsController({
    AsyncLoader<List<BodyMetric>>? loader,
    BodyMetricsRepository? repository,
  }) : _repository = repository,
       super(
         loader ??
             () =>
                 (repository ?? AppBindings.production().bodyMetricsRepository)
                     .list(),
       );

  final BodyMetricsRepository? _repository;

  Future<void> addMetric(BodyMetricInput input) async {
    final repository =
        _repository ?? AppBindings.production().bodyMetricsRepository;
    await repository.add(input);
    await load();
  }
}
