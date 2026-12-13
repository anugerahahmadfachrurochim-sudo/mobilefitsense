import 'package:firebase_remote_config/firebase_remote_config.dart';

/// Feature flags dan pengaturan yang bisa diubah dari Firebase Console tanpa
/// merilis ulang aplikasi.
///
/// Selalu sediakan nilai default lokal: saat perangkat offline atau parameter
/// belum dibuat di console, getter mengembalikan nilai di [defaults].
class RemoteConfigService {
  RemoteConfigService([this._remoteConfig]);

  FirebaseRemoteConfig? _remoteConfig;
  bool _initialized = false;

  /// Key parameter. Pakai konstanta ini supaya tidak salah ketik.
  static const String maintenanceModeKey = 'maintenance_mode';
  static const String supportEmailKey = 'support_email';
  static const String enableHealthSyncKey = 'enable_health_sync';

  /// Nilai cadangan lokal. Key harus sama dengan yang dibuat di console.
  static const Map<String, Object> defaults = <String, Object>{
    maintenanceModeKey: false,
    supportEmailKey: 'support@fitsense.app',
    enableHealthSyncKey: true,
  };

  bool get isInitialized => _initialized;

  /// Mengambil konfigurasi terbaru dari Firebase Remote Config.
  ///
  /// Aman dipanggil saat offline: kalau fetch gagal, aplikasi tetap berjalan
  /// dengan nilai default. Panggil sekali saat startup.
  Future<void> initialize({
    Duration fetchTimeout = const Duration(seconds: 10),
    Duration? minimumFetchInterval,
  }) async {
    if (_initialized) return;

    final remoteConfig = FirebaseRemoteConfig.instance;
    await remoteConfig.setDefaults(defaults);
    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: fetchTimeout,
        minimumFetchInterval:
            minimumFetchInterval ??
            (_isRelease ? const Duration(hours: 1) : Duration.zero),
      ),
    );
    _remoteConfig = remoteConfig;
    _initialized = true;

    try {
      await remoteConfig.fetchAndActivate();
    } catch (_) {
      // Offline atau server tidak dapat dihubungi: pakai nilai default.
    }
  }

  bool getBool(String key) {
    final fallback = defaults[key];
    return _remoteConfig?.getBool(key) ?? (fallback is bool ? fallback : false);
  }

  String getString(String key) {
    final fallback = defaults[key];
    return _remoteConfig?.getString(key) ??
        (fallback is String ? fallback : '');
  }

  int getInt(String key) {
    final fallback = defaults[key];
    return _remoteConfig?.getInt(key) ?? (fallback is int ? fallback : 0);
  }

  double getDouble(String key) {
    final fallback = defaults[key];
    return _remoteConfig?.getDouble(key) ?? (fallback is double ? fallback : 0);
  }

  bool get maintenanceMode => getBool(maintenanceModeKey);
  String get supportEmail => getString(supportEmailKey);
  bool get healthSyncEnabled => getBool(enableHealthSyncKey);

  static const bool _isRelease = bool.fromEnvironment('dart.vm.product');
}
