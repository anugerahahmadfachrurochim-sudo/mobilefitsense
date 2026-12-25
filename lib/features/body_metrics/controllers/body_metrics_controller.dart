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
  bool _saving = false;

  bool get saving => _saving;

  BodyMetricsRepository get _resolvedRepository =>
      _repository ?? AppBindings.production().bodyMetricsRepository;

  Future<void> addMetric(BodyMetricInput input) async {
    await _write(() => _resolvedRepository.add(input));
  }

  Future<void> updateMetric(String id, BodyMetricInput input) async {
    await _write(() => _resolvedRepository.update(id, input));
  }

  Future<void> deleteMetric(String id) async {
    await _write(() => _resolvedRepository.delete(id));
  }

  Future<void> _write(Future<Object> Function() write) async {
    _saving = true;
    notifyListeners();
    try {
      await write();
      await load();
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
