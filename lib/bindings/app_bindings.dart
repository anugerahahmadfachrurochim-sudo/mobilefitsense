import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../data/repositories/activity_repository.dart';
import '../data/repositories/wear_link_repository.dart';
import '../data/repositories/wear_sync_repository.dart';
import '../data/services/wear_bridge_service.dart';
import '../features/wear/services/wear_local_store.dart';
import '../data/repositories/app_text_repository.dart';
import '../data/repositories/body_metrics_repository.dart';
import '../data/repositories/body_profile_repository.dart';
import '../data/repositories/goals_repository.dart';
import '../data/repositories/goal_plan_repository.dart';
import '../data/repositories/health_intelligence_repository.dart';
import '../data/repositories/home_repository.dart';
import '../data/repositories/insights_repository.dart';
import '../data/repositories/motion_prediction_repository.dart';
import '../data/repositories/nutrition_repository.dart';
import '../data/repositories/mindfulness_repository.dart';
import '../data/repositories/sleep_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/repositories/personalization_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../data/repositories/session_repository.dart';
import '../data/repositories/repository_support.dart';
import '../data/repositories/settings_content_repository.dart';
import '../data/repositories/support_repository.dart';
import '../data/services/auth_event_service.dart';
import '../data/services/auth_service.dart';
import '../data/services/cache_service.dart';
import '../data/services/fitness_api.dart';
import '../data/services/health_api.dart';
import '../data/services/platform_health_service.dart';
import '../data/repositories/profile_service.dart';
import '../data/services/remote_config_service.dart';
import '../data/services/saved_accounts_service.dart';
import '../data/services/sync_service.dart';
import '../localization/app_text_store.dart';
import '../utils/http/api_client.dart';
import '../utils/logging/app_logger.dart';

/// Composition root for the mobile application.
///
/// Screens do not construct HTTP clients or repositories directly. Production
/// code can use [AppBindings.production], while tests can inject fakes into
/// feature controllers without initializing Firebase.
class AppBindings {
  factory AppBindings({
    AuthService? authService,
    ApiClient? apiClient,
    CacheService? cacheService,
    SyncService? syncService,
    UidProvider? uidProvider,
    FitnessApi? fitnessApi,
    HealthApi? healthApi,
    PlatformHealthService? platformHealthService,
    ProfileService? profileService,
    RemoteConfigService? remoteConfigService,
    SavedAccountsService? savedAccountsService,
    AppLogger? logger,
  }) {
    final resolvedApiClient = apiClient ?? _productionApiClient();
    final resolvedCache = cacheService ?? CacheService();
    // Cached server payloads are localized, so the cache follows the language
    // that produced them. The closure reads the current locale at call time.
    resolvedCache.localeProvider = () =>
        resolvedApiClient.localeProvider?.call();
    final resolvedSync = syncService ?? SyncService();
    final resolvedUid = uidProvider ?? _firebaseUid;
    return AppBindings._(
      authService: authService ?? AuthService(),
      apiClient: resolvedApiClient,
      cacheService: resolvedCache,
      syncService: resolvedSync,
      uidProvider: resolvedUid,
      fitnessApi:
          fitnessApi ??
          FitnessApi(
            apiClient: resolvedApiClient,
            cacheService: resolvedCache,
            syncService: resolvedSync,
            uidProvider: resolvedUid,
          ),
      healthApi:
          healthApi ??
          HealthApi(
            apiClient: resolvedApiClient,
            cacheService: resolvedCache,
            syncService: resolvedSync,
            uidProvider: resolvedUid,
          ),
      platformHealthService: platformHealthService,
      profileService:
          profileService ??
          ProfileService(
            apiClient: resolvedApiClient,
            cacheService: resolvedCache,
            syncService: resolvedSync,
            uidProvider: resolvedUid,
          ),
      remoteConfigService: remoteConfigService ?? RemoteConfigService(),
      savedAccountsService: savedAccountsService ?? SavedAccountsService(),
      logger: logger ?? AppLogger(),
    );
  }

  AppBindings._({
    required this.authService,
    required this.apiClient,
    required this.cacheService,
    required this.syncService,
    required this.uidProvider,
    required this.fitnessApi,
    required this.healthApi,
    required this.profileService,
    required this.remoteConfigService,
    required this.savedAccountsService,
    required this.logger,
    PlatformHealthService? platformHealthService,
  }) : _platformHealth = platformHealthService;

  final AuthService authService;
  final ApiClient apiClient;
  final CacheService cacheService;
  final SyncService syncService;
  final UidProvider uidProvider;
  final FitnessApi fitnessApi;
  final HealthApi healthApi;
  final ProfileService profileService;
  final RemoteConfigService remoteConfigService;
  final SavedAccountsService savedAccountsService;
  final AppLogger logger;
  PlatformHealthService? _platformHealth;

  /// Platform health store bridge (Health Connect / Apple Health). Created
  /// lazily because the plugin touches platform channels in its constructor
  /// and screens that never read wearable data must not pay that cost.
  PlatformHealthService get platformHealthService =>
      _platformHealth ??= PlatformHealthService();

  /// Session-wide bilingual UI catalog shared by the localization delegate.
  late final AppTextStore appTextStore = AppTextStore(
    repository: AppTextRepository(apiClient: apiClient),
  );

  ActivityRepository get activityRepository => ActivityRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
  );

  MotionPredictionRepository get motionPredictionRepository =>
      MotionPredictionRepository(apiClient: apiClient);

  WearBridgeService get wearBridgeService => WearBridgeService();

  WearLinkRepository get wearLinkRepository =>
      WearLinkRepository(apiClient: apiClient);

  WearSyncRepository get wearSyncRepository => WearSyncRepository(
    bridge: wearBridgeService,
    activityRepository: activityRepository,
    apiClient: apiClient,
  );


  HomeRepository get homeRepository => HomeRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
  );


  ProgressRepository get progressRepository => ProgressRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
  );

  InsightsRepository get insightsRepository => InsightsRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
  );

  PersonalizationRepository get personalizationRepository =>
      PersonalizationRepository(
        apiClient: apiClient,
        cacheService: cacheService,
        syncService: syncService,
        uidProvider: uidProvider,
      );

  GoalsRepository get goalsRepository => GoalsRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
  );

  NutritionRepository get nutritionRepository => NutritionRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
  );

  SleepRepository get sleepRepository => SleepRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
  );

  MindfulnessRepository get mindfulnessRepository => MindfulnessRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
  );

  NotificationRepository get notificationRepository =>
      NotificationRepository(apiClient: apiClient);

  SessionRepository get sessionRepository =>
      SessionRepository(apiClient: apiClient);

  SupportRepository get supportRepository =>
      SupportRepository(apiClient: apiClient);

  AuthEventService get authEventService =>
      AuthEventService(apiClient: apiClient);

  BodyMetricsRepository get bodyMetricsRepository => BodyMetricsRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
  );

  BodyProfileRepository get bodyProfileRepository => BodyProfileRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
  );

  GoalPlanRepository get goalPlanRepository => GoalPlanRepository(
    apiClient: apiClient,
    cacheService: cacheService,
    syncService: syncService,
    uidProvider: uidProvider,
    profileCompleteProvider: hasCompleteBodyProfile,
  );

  /// Height and weight can live in the dedicated body profile, the latest
  /// body metric, or the canonical user profile. All three count as filled.
  Future<bool> hasCompleteBodyProfile() async {
    double? pos(double? v) => (v != null && v > 0) ? v : null;
    double? height;
    double? weight;
    try {
      final profile = await bodyProfileRepository.get();
      height = pos(profile?.heightCm);
      weight = pos(profile?.weightKg);
    } catch (_) {
      // Offline or service error: fall through to other local sources.
    }
    try {
      final metrics = await bodyMetricsRepository.list();
      if (metrics.isNotEmpty) {
        final sorted = [...metrics];
        sorted.sort((a, b) {
          final at = a.measuredAt;
          final bt = b.measuredAt;
          if (at == null && bt == null) return 0;
          if (at == null) return 1;
          if (bt == null) return -1;
          return bt.compareTo(at);
        });
        weight ??= pos(sorted.first.weightKg);
      }
    } catch (_) {
      // Ignore and try the cached canonical profile next.
    }
    if (height != null && weight != null) return true;
    try {
      final cached = await personalizationRepository.getProfileCached();
      height ??= pos(cached.data.heightCm);
      weight ??= pos(cached.data.weightKg);
      return height != null && weight != null;
    } catch (_) {
      return false;
    }
  }
  SettingsContentRepository get settingsContentRepository =>
      SettingsContentRepository(
        apiClient: apiClient,
        cacheService: cacheService,
        syncService: syncService,
        uidProvider: uidProvider,
      );

  HealthIntelligenceRepository get healthIntelligenceRepository =>
      HealthIntelligenceRepository(
        apiClient: apiClient,
        cacheService: cacheService,
        syncService: syncService,
        uidProvider: uidProvider,
      );

  /// Replays writes that were queued while offline. Every queued operation
  /// keeps its original idempotency key so a retry cannot duplicate a record.
  Future<SyncFlushResult> flushPendingWrites() async {
    final uid = uidProvider();
    if (uid == null) {
      return const SyncFlushResult(completed: 0, failed: 0, pending: 0);
    }
    final result = await syncService.flush(
      uid: uid,
      execute: (operation) async {
        final request = switch (operation.operation) {
          'POST' => apiClient.postJson(
            operation.path,
            body: operation.body,
            idempotencyKey: operation.idempotencyKey,
          ),
          'PUT' => apiClient.putJson(
            operation.path,
            body: operation.body,
            idempotencyKey: operation.idempotencyKey,
          ),
          _ => Future<void>.error(
            StateError('Unsupported sync operation ${operation.operation}'),
          ),
        };
        await request;
      },
    );
    if (result.failed > 0) {
      logger.warning(
        'Offline sync flush had failures',
        data: {
          'completed': result.completed,
          'failed': result.failed,
          'pending': result.pending,
        },
      );
    }
    return result;
  }

  /// Clears cached data and queued writes for the signed-in user. Call this on
  /// sign-out so another account on the device cannot read stale data.
  Future<void> clearLocalData({String? uid}) async {
    final userId = uid ?? uidProvider();
    if (userId == null) return;
    await Future.wait([
      cacheService.clearUser(uid: userId),
      syncService.clear(uid: userId),
    ]);
  }

  static AppBindings? _production;

  /// Shared composition root for code that cannot read [AppBindingsScope]
  /// from a build context. Keeping one instance means every caller uses the
  /// same authenticated [ApiClient] (including its active locale), cache, and
  /// offline sync queue instead of silently building parallel ones.
  static AppBindings production({RemoteConfigService? remoteConfigService}) {
    return _production ??= AppBindings(
      remoteConfigService: remoteConfigService,
    );
  }

  static String? _firebaseUid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      // Firebase may not be initialized in widget tests.
      return null;
    }
  }

  static ApiClient _productionApiClient() {
    return ApiClient(
      baseUrl: AppConfig.apiBaseUrl,
      tokenProvider: () async {
        try {
          final token = await FirebaseAuth.instance.currentUser?.getIdToken();
          if (token != null && token.isNotEmpty) return token;
        } catch (_) {
          // Firebase may have no user on Wear OS; fall back to linked token.
        }
        try {
          final linked = await WearLocalStore().loadLinkedAccount();
          if (linked != null && linked.isValid) {
            return linked.deviceToken;
          }
        } catch (_) {
          // Storage unavailable.
        }
        return null;
      },
    );
  }
}

/// Exposes the composition root to screens without passing every service
/// through constructor parameters. Tests that build a screen in isolation can
/// still inject fake loaders/services directly.
class AppBindingsScope extends InheritedWidget {
  const AppBindingsScope({
    super.key,
    required this.bindings,
    required super.child,
  });

  final AppBindings bindings;

  static AppBindings? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppBindingsScope>()
        ?.bindings;
  }

  static AppBindings of(BuildContext context) {
    final bindings = maybeOf(context);
    assert(bindings != null, 'AppBindingsScope is missing above this widget.');
    return bindings!;
  }

  @override
  bool updateShouldNotify(AppBindingsScope oldWidget) =>
      bindings != oldWidget.bindings;
}
