import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'package:mobile/config/app_config.dart';
import 'package:mobile/features/home/models/home_model.dart';
import 'package:mobile/utils/http/api_client.dart';

import '../models/cached_result.dart';
import '../repositories/home_repository.dart';
import '../repositories/repository_support.dart';
import '../services/cache_service.dart';
import '../services/sync_service.dart';

/// Compatibility wrapper kept while screens still construct [FitnessApi].
class FitnessApi {
  FitnessApi({
    FirebaseAuth? auth,
    http.Client? client,
    String? baseUrl,
    ApiClient? apiClient,
    CacheService? cacheService,
    SyncService? syncService,
    UidProvider? uidProvider,
  }) : _repository = HomeRepository(
         apiClient:
             apiClient ??
             ApiClient(
               baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
               client: client,
               tokenProvider: () async {
                 final resolvedAuth = auth ?? FirebaseAuth.instance;
                 return resolvedAuth.currentUser?.getIdToken();
               },
             ),
         cacheService: cacheService,
         syncService: syncService,
         uidProvider: uidProvider,
       );

  final HomeRepository _repository;

  Future<HomeModel> getHome() => _repository.getHome();

  Future<CachedResult<HomeModel>> getHomeCached() =>
      _repository.getHomeCached();
}
