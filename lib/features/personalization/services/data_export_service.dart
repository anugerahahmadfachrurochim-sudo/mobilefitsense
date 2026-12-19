import 'package:firebase_auth/firebase_auth.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/data/services/preferences_service.dart';
import 'package:mobile/features/home/models/home_model.dart';
import 'package:mobile/features/notifications/models/app_notification.dart';

/// Collects everything the app stores for the signed-in user into one
/// JSON-serialisable bundle.
///
/// Every section is loaded independently: a failure (offline, expired
/// session, empty backend) only marks that section, it never aborts the
/// whole export.
class DataExportService {
  DataExportService({required this.bindings, this.user});

  final AppBindings bindings;
  final User? user;

  Future<Map<String, dynamic>> collect() async {
    final sections = <String, dynamic>{};

    await _add(sections, 'profile', () async {
      final result = await bindings.profileService.getProfileCached();
      return result.data.toJson();
    });

    await _add(sections, 'preferences', () async {
      final prefs = PreferencesService();
      return {
        'themeMode': (await prefs.loadThemeMode()).name,
        'locale': (await prefs.loadLocale()).languageCode,
        'notifications': {
          'workout': await prefs.loadFlag(
            PreferencesService.notificationWorkoutKey,
          ),
          'health': await prefs.loadFlag(
            PreferencesService.notificationHealthKey,
          ),
          'insights': await prefs.loadFlag(
            PreferencesService.notificationInsightsKey,
          ),
          'marketing': await prefs.loadFlag(
            PreferencesService.notificationMarketingKey,
          ),
          'center': await prefs.loadFlag(
            PreferencesService.notificationCenterKey,
          ),
        },
      };
    });

    await _add(sections, 'home', () async {
      final result = await bindings.homeRepository.getHomeCached();
      return _homeToJson(result.data);
    });

    await _add(sections, 'activity', () async {
      final result = await bindings.activityRepository.getOverviewCached();
      return result.data.toJson();
    });

    await _add(sections, 'progress', () async {
      final result = await bindings.progressRepository.getOverviewCached();
      return result.data.toJson();
    });

    await _add(sections, 'goals', () async {
      final result = await bindings.goalsRepository.getGoalsCached();
      return result.data.toJson();
    });

    await _add(sections, 'notifications', () async {
      final feed = await bindings.notificationRepository.list();
      return [for (final item in feed.items) _notificationToJson(item)];
    });

    final uid = user?.uid ?? bindings.uidProvider();
    if (uid != null) {
      await _add(sections, 'pendingOfflineWrites', () async {
        final operations = await bindings.syncService.pending(uid: uid);
        return [for (final operation in operations) operation.toJson()];
      });

      // Raw server payloads for every resource cached on this device
      // (workouts, nutrition, body metrics, insights, health, ...).
      await _add(sections, 'serverData', () async {
        return await bindings.cacheService.readAll(uid: uid);
      });
    }

    return {
      'app': 'FitSense',
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'account': {
        'userId': user?.uid,
        'email': user?.email,
        'displayName': user?.displayName,
        'phoneNumber': user?.phoneNumber,
        'photoUrl': user?.photoURL,
        'createdAt': user?.metadata.creationTime?.toIso8601String(),
        'lastSignInAt': user?.metadata.lastSignInTime?.toIso8601String(),
      },
      'sections': sections,
    };
  }

  Future<void> _add(
    Map<String, dynamic> sections,
    String name,
    Future<Object?> Function() load,
  ) async {
    try {
      sections[name] = await load();
    } catch (error) {
      sections[name] = {'error': error.toString()};
    }
  }

  Map<String, Object?> _homeToJson(HomeModel home) => {
    'date': home.date.toIso8601String(),
    'activeMinutes': home.activeMinutes,
    'caloriesBurned': home.caloriesBurned,
    'completedWorkouts': home.completedWorkouts,
    'activeDays': home.activeDays,
    'averageHeartRate': home.averageHeartRate,
    'consistencyPercent': home.consistencyPercent,
    'insights': [
      for (final insight in home.insights)
        {
          'id': insight.id,
          'category': insight.category,
          'priority': insight.priority,
          'title': insight.title,
          'summary': insight.summary,
          'evidence': insight.evidence,
          'recommendedActions': insight.recommendedActions,
          'disclaimer': insight.disclaimer,
          'modelVersion': insight.modelVersion,
        },
    ],
  };

  Map<String, Object?> _notificationToJson(AppNotification item) => {
    'id': item.id,
    'category': item.category,
    'title': item.title,
    'body': item.body,
    'route': item.route,
    'isRead': item.isRead,
    'createdAt': item.createdAt?.toIso8601String(),
    'readAt': item.readAt?.toIso8601String(),
  };
}
