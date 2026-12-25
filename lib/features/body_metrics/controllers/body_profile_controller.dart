import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/body_profile_repository.dart';
import '../models/body_metric_models.dart';

class BodyProfileController extends AsyncController<BodyProfile?> {
  BodyProfileController({
    AsyncLoader<BodyProfile?>? loader,
    BodyProfileRepository? repository,
  }) : _repository = repository,
       super(
         loader ??
             () => (repository ?? AppBindings.production().bodyProfileRepository).get(),
       );

  final BodyProfileRepository? _repository;
  bool _saving = false;

  bool get saving => _saving;

  BodyProfileRepository get _resolvedRepository =>
      _repository ?? AppBindings.production().bodyProfileRepository;

  Future<void> save(BodyProfileInput input) async {
    _saving = true;
    notifyListeners();
    try {
      final profile = await _resolvedRepository.save(input);
      await _stateFrom(profile);
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<void> _stateFrom(BodyProfile profile) {
    // Reuse the base controller's loader contract without a second request.
    return loadWith(() async => profile);
  }
}
