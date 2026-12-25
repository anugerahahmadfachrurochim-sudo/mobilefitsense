import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../config/app_config.dart';
import '../../features/personalization/models/profile_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import '../models/cached_result.dart';
import '../repositories/personalization_repository.dart';
import '../repositories/repository_support.dart';
import '../services/cache_service.dart';
import '../services/sync_service.dart';

/// Profile boundary used by the onboarding and edit-profile screens.
///
/// Reads stay on the canonical `/api/users/me` endpoint. Writes go through
/// [PersonalizationRepository] so they inherit offline queueing and cache
/// refreshes instead of issuing a bare HTTP call.
class ProfileService {
  factory ProfileService({
    FirebaseAuth? auth,
    http.Client? client,
    String? baseUrl,
    ApiClient? apiClient,
    CacheService? cacheService,
    SyncService? syncService,
    UidProvider? uidProvider,
    PersonalizationRepository? repository,
  }) {
    final resolvedApi =
        apiClient ??
        ApiClient(
          baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
          client: client,
          tokenProvider: () async {
            final resolvedAuth = auth ?? FirebaseAuth.instance;
            return resolvedAuth.currentUser?.getIdToken();
          },
        );
    return ProfileService._(
      resolvedApi,
      repository ??
          PersonalizationRepository(
            apiClient: resolvedApi,
            cacheService: cacheService,
            syncService: syncService,
            uidProvider: uidProvider,
          ),
    );
  }

  ProfileService._(this._api, this._repository);

  final ApiClient _api;
  final PersonalizationRepository _repository;

  Future<bool> hasProfile(String uid) async {
    try {
      await _api.getJson('/api/users/me');
      return true;
    } on ApiFailure catch (failure) {
      if (failure.statusCode == 404) return false;
      if (failure.code == 'network_error' || failure.code == 'timeout') {
        // Offline onboarding can still continue when this device already
        // cached a profile for the signed-in account.
        await getProfileCached();
        return true;
      }
      rethrow;
    }
  }

  Future<CachedResult<ProfileDraft>> getProfileCached() {
    return _repository.getProfileCached();
  }

  Future<WriteResult> saveProfile({
    required User user,
    String email = '',
    required String firstName,
    required String middleName,
    required String lastName,
    required String username,
    required String birthPlace,
    required DateTime birthDate,
    required String gender,
    required double heightCM,
    required double weightKG,
    required String activityLevel,
    required String goal,
    required String locale,
    required String bio,
    String avatarUrl = '',
  }) {
    // The UID is part of the canonical contract through the bearer token; the
    // `user` argument is kept for compatibility with existing callers.
    assert(user.uid.isNotEmpty, 'A signed-in user is required.');
    return _repository.saveProfile(
      ProfileDraft(
        email: email,
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
        username: username,
        birthPlace: birthPlace,
        birthDate: birthDate,
        gender: gender,
        heightCm: heightCM,
        weightKg: weightKG,
        activityLevel: activityLevel,
        goal: goal,
        locale: locale,
        bio: bio,
        avatarUrl: avatarUrl,
      ),
    );
  }
}
