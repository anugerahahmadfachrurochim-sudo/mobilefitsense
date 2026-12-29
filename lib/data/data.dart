/// Data layer: transport models, feature repositories, and services.
library;

export 'models/api_failure.dart';
export 'models/intelligence_result.dart';
export 'models/async_controller.dart';
export 'models/async_state.dart';
export 'models/cached_result.dart';
export 'models/sync_operation.dart';
export 'repositories/activity_repository.dart';
export 'repositories/body_metrics_repository.dart';
export 'repositories/goals_repository.dart';
export 'repositories/health_intelligence_repository.dart';
export 'repositories/home_repository.dart';
export 'repositories/insights_repository.dart';
export 'repositories/motion_prediction_repository.dart';
export 'repositories/nutrition_repository.dart';
export 'repositories/personalization_repository.dart';
export 'repositories/profile_service.dart';
export 'repositories/progress_repository.dart';
export 'repositories/repository_support.dart';
export 'services/auth_service.dart';
export 'services/cache_service.dart';
export 'services/fitness_api.dart';
export 'services/health_api.dart';
export 'services/preferences_service.dart';
export 'services/remote_config_service.dart';
export 'services/saved_accounts_service.dart';
export 'services/sync_service.dart';
