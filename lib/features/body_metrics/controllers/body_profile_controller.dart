import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/body_profile_repository.dart';
import '../../../data/repositories/personalization_repository.dart';
import '../models/body_metric_models.dart';
import '../../personalization/models/profile_models.dart';

class BodyProfileController extends AsyncController<BodyProfile?> {
  BodyProfileController({
    AsyncLoader<BodyProfile?>? loader,
    BodyProfileRepository? repository,
    PersonalizationRepository? personalizationRepository,
  }) : _repository = repository,
       _personalizationRepository = personalizationRepository,
       super(
         loader ??
             () => _loadMergedProfile(
               repository ?? AppBindings.production().bodyProfileRepository,
               personalizationRepository,
             ),
       );

  final BodyProfileRepository? _repository;
  final PersonalizationRepository? _personalizationRepository;
  bool _saving = false;

  bool get saving => _saving;

  BodyProfileRepository get _resolvedRepository =>
      _repository ?? AppBindings.production().bodyProfileRepository;

  static Future<BodyProfile?> _loadMergedProfile(
    BodyProfileRepository bodyRepo,
    PersonalizationRepository? personalizationRepo,
  ) async {
    final existing = await bodyRepo.get();
    final pRepo = personalizationRepo;
    if (pRepo == null) return existing;
    try {
      final cached = await pRepo.getProfileCached();
      final p = cached.data;
      if (existing == null) {
        final hasAny =
            p.gender.trim().isNotEmpty ||
            p.birthDate != null ||
            p.heightCm != null ||
            p.weightKg != null;
        if (!hasAny) return null;
        return BodyProfile(
          gender: p.gender.trim().isEmpty ? null : p.gender.trim().toLowerCase(),
          birthDate: p.birthDate,
          heightCm: p.heightCm,
          weightKg: p.weightKg,
          fitnessLevel: mapActivityLevelToFitnessLevel(p.activityLevel),
          exerciseTarget: mapGoalToExerciseTarget(p.goal),
        );
      }
      return BodyProfile(
        gender: (existing.gender?.trim().isNotEmpty ?? false)
            ? existing.gender
            : (p.gender.trim().isEmpty ? null : p.gender.trim().toLowerCase()),
        birthDate: existing.birthDate ?? p.birthDate,
        heightCm: existing.heightCm ?? p.heightCm,
        weightKg: existing.weightKg ?? p.weightKg,
        waistCm: existing.waistCm,
        fitnessLevel: (existing.fitnessLevel?.trim().isNotEmpty ?? false)
            ? existing.fitnessLevel
            : mapActivityLevelToFitnessLevel(p.activityLevel),
        handDominance: existing.handDominance,
        exerciseTarget: (existing.exerciseTarget?.trim().isNotEmpty ?? false)
            ? existing.exerciseTarget
            : mapGoalToExerciseTarget(p.goal),
        bmi: existing.bmi,
      );
    } catch (_) {
      return existing;
    }
  }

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
      final personalization = _personalizationRepository ??
          AppBindings.production().personalizationRepository;
      final cached = await personalization.getProfileCached();
      final current = cached.data;
      final mappedActivity =
          mapFitnessLevelToActivityLevel(input.fitnessLevel) ??
          (current.activityLevel.isNotEmpty ? current.activityLevel : 'moderate');
      final mappedGoal =
          mapExerciseTargetToGoal(input.exerciseTarget) ??
          (current.goal.isNotEmpty ? current.goal : 'maintain');
      await personalization.saveProfile(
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
          goal: mappedGoal,
          locale: current.locale,
          bio: current.bio,
          avatarUrl: current.avatarUrl,
        ),
      );
    } catch (_) {
      // Best-effort: body profile is the source of truth for this save.
    }
  }

  Future<void> _stateFrom(BodyProfile profile) {
    // Reuse the base controller's loader contract without a second request.
    return loadWith(() async => profile);
  }
}
