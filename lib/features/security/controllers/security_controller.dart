import 'package:flutter/foundation.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../data/services/preferences_service.dart';
import '../models/security_models.dart';

/// Registers this device's session and loads every active session.
class SecurityController extends AsyncController<List<UserSessionModel>> {
  SecurityController({
    AsyncLoader<List<UserSessionModel>>? loader,
    SessionRepository? repository,
    PreferencesService? preferences,
  }) : _repository = repository,
       super(
         loader ??
             () async {
               final repo =
                   repository ?? AppBindings.production().sessionRepository;
               final prefs = preferences ?? PreferencesService();
               final deviceId = await prefs.loadOrCreateDeviceId();
               final platform = _platformName();
               await repo.touch(
                 deviceId: deviceId,
                 deviceName: _deviceLabel(platform),
                 platform: platform,
               );
               return repo.list();
             },
       );

  final SessionRepository? _repository;

  Future<void> revoke(String id) async {
    final repo = _repository ?? AppBindings.production().sessionRepository;
    await repo.revoke(id);
    await load();
  }

  static String _platformName() {
    if (kIsWeb) return 'web';
    return defaultTargetPlatform.name;
  }

  static String _deviceLabel(String platform) {
    return switch (platform) {
      'android' => 'Android',
      'ios' => 'iPhone / iPad',
      'macos' => 'macOS',
      'windows' => 'Windows',
      'linux' => 'Linux',
      'web' => 'Web',
      _ => platform,
    };
  }
}
