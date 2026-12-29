import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/personalization_repository.dart';
import '../models/profile_models.dart';

class PersonalizationController extends AsyncController<ProfileDraft> {
  PersonalizationController({
    AsyncLoader<ProfileDraft>? loader,
    CachedAsyncLoader<ProfileDraft>? cachedLoader,
    PersonalizationRepository? repository,
  }) : _repository = repository,
       super(
         loader ??
             (repository ?? AppBindings.production().personalizationRepository)
                 .getProfile,
         cachedLoader:
             cachedLoader ??
             (loader == null
                 ? (repository ??
                           AppBindings.production().personalizationRepository)
                       .getProfileCached
                 : null),
       );

  final PersonalizationRepository? _repository;

  Future<void> saveProfile(ProfileDraft profile) async {
    final repository = _repository;
    if (repository == null) {
      throw StateError('Personalization repository is not configured.');
    }
    await repository.saveProfile(profile);
    await loadCached();
  }
}
