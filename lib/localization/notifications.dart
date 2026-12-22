part of 'app_localizations.dart';

// Notification detail pages text.

const Map<String, String> notificationsId = {
  'notif.permission_title': 'Izin sistem',
  'notif.permission_body':
      'Pastikan izin notifikasi aplikasi aktif di pengaturan perangkat.',
  'notif.battery_title': 'Baterai',
  'notif.battery_body':
      'Mode hemat baterai ekstrem dapat menunda pengingat terjadwal.',
  'notif.connection_title': 'Koneksi',
  'notif.connection_body':
      'Push notification memerlukan koneksi dan konfigurasi layanan yang tersedia.',
  'notif.open_settings': 'Buka pengaturan',
  'notif.settings_unavailable': 'Pengaturan tidak bisa dibuka di perangkat ini.',
  'notif.connection_ok': 'Backend terhubung.',
  'notif.connection_failed': 'Backend tidak terjangkau.',
  'notif.check_again': 'Periksa lagi',
  'notif.server_address': 'Alamat server',
  'notif.quiet_title': 'Jam tenang',
  'notif.quiet_body': 'Tunda notifikasi non-darurat pada waktu istirahat.',
  'notif.quiet_start': 'Mulai',
  'notif.quiet_end': 'Selesai',
  'notif.quiet_saved': 'Jam tenang disimpan.',
  'notif.quiet_enabled': 'Aktifkan jam tenang',
  'notif.emergency_title': 'Tetap waspada',
  'notif.emergency_body':
      'Untuk kondisi darurat, hubungi layanan darurat secara langsung.',
  'notif.emergency_numbers': 'Darurat: 112 · Ambulans: 119',
};

const Map<String, String> notificationsEn = {
  'notif.permission_title': 'System permission',
  'notif.permission_body':
      'Make sure the app notification permission is enabled in the device settings.',
  'notif.battery_title': 'Battery',
  'notif.battery_body':
      'Extreme battery saver can delay scheduled reminders.',
  'notif.connection_title': 'Connection',
  'notif.connection_body':
      'Push notifications need a working connection and service configuration.',
  'notif.open_settings': 'Open settings',
  'notif.settings_unavailable':
      'Settings cannot be opened on this device.',
  'notif.connection_ok': 'Backend reachable.',
  'notif.connection_failed': 'Backend unreachable.',
  'notif.check_again': 'Check again',
  'notif.server_address': 'Server address',
  'notif.quiet_title': 'Quiet hours',
  'notif.quiet_body': 'Hold non-urgent notifications during rest time.',
  'notif.quiet_start': 'Start',
  'notif.quiet_end': 'End',
  'notif.quiet_saved': 'Quiet hours saved.',
  'notif.quiet_enabled': 'Enable quiet hours',
  'notif.emergency_title': 'Stay alert',
  'notif.emergency_body':
      'In an emergency, contact emergency services directly.',
  'notif.emergency_numbers': 'Emergency: 112 · Ambulance: 119',
};

extension NotificationsText on AppLocalizations {
  String get notifPermissionTitle =>
      _text('notif.permission_title', notificationsId, notificationsEn);
  String get notifPermissionBody =>
      _text('notif.permission_body', notificationsId, notificationsEn);
  String get notifBatteryTitle =>
      _text('notif.battery_title', notificationsId, notificationsEn);
  String get notifBatteryBody =>
      _text('notif.battery_body', notificationsId, notificationsEn);
  String get notifConnectionTitle =>
      _text('notif.connection_title', notificationsId, notificationsEn);
  String get notifConnectionBody =>
      _text('notif.connection_body', notificationsId, notificationsEn);
  String get notifOpenSettings =>
      _text('notif.open_settings', notificationsId, notificationsEn);
  String get notifSettingsUnavailable =>
      _text('notif.settings_unavailable', notificationsId, notificationsEn);
  String get notifConnectionOk =>
      _text('notif.connection_ok', notificationsId, notificationsEn);
  String get notifConnectionFailed =>
      _text('notif.connection_failed', notificationsId, notificationsEn);
  String get notifCheckAgain =>
      _text('notif.check_again', notificationsId, notificationsEn);
  String get notifServerAddress =>
      _text('notif.server_address', notificationsId, notificationsEn);
  String get notifQuietTitle =>
      _text('notif.quiet_title', notificationsId, notificationsEn);
  String get notifQuietBody =>
      _text('notif.quiet_body', notificationsId, notificationsEn);
  String get notifQuietStart =>
      _text('notif.quiet_start', notificationsId, notificationsEn);
  String get notifQuietEnd =>
      _text('notif.quiet_end', notificationsId, notificationsEn);
  String get notifQuietSaved =>
      _text('notif.quiet_saved', notificationsId, notificationsEn);
  String get notifQuietEnabled =>
      _text('notif.quiet_enabled', notificationsId, notificationsEn);
  String get notifEmergencyTitle =>
      _text('notif.emergency_title', notificationsId, notificationsEn);
  String get notifEmergencyBody =>
      _text('notif.emergency_body', notificationsId, notificationsEn);
  String get notifEmergencyNumbers =>
      _text('notif.emergency_numbers', notificationsId, notificationsEn);
}
