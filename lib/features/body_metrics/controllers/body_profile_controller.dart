import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/body_profile_repository.dart';
import '../models/body_metric_models.dart';
import '../../personalization/models/profile_models.dart';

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
      await _syncCanonicalProfile(input);
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<void> _syncCanonicalProfile(BodyProfileInput input) async {
    try {
      final bindings = AppBindings.production();
      final cached = await bindings.personalizationRepository.getProfileCached();
      final current = cached.data;
      final mappedActivity = _mapFitnessToActivityLevel(input.fitnessLevel) ?? (current.activityLevel.isNotEmpty ? current.activityLevel : 'moderate');
      await bindings.personalizationRepository.saveProfile(
        ProfileDraft(
          email: current.email,
          firstName: current.firstName,
          middleName: current.middleName,
          lastName: current.lastName,
          username: current.username,
          birthPlace: current.birthPlace,
          birthDate: input.birthDate,
          gender: input.gender ?? current.gender,
          heightCm: input.heightCm,
          weightKg: input.weightKg,
          activityLevel: mappedActivity,
          goal: current.goal,
          locale: current.locale,
          bio: current.bio,
          avatarUrl: current.avatarUrl,
        ),
      );
    } catch (_) {
      // Best-effort: body profile is the source of truth for this save.
    }
  }

  String? _mapFitnessToActivityLevel(String? fitnessLevel) {
    final v = fitnessLevel?.trim().toLowerCase();
    if (v == null || v.isEmpty) return null;
    switch (v) {
      case 'beginner':
        return 'low';
      case 'intermediate':
        return 'moderate';
      case 'advanced':
        return 'active';
      default:
        return v;
    }
  }

  Future<void> _stateFrom(BodyProfile profile) {
    // Reuse the base controller's loader contract without a second request.
    return loadWith(() async => profile);
  }
}
