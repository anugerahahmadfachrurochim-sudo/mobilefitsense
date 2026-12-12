part of 'app_localizations.dart';

// Activity sync text.

const Map<String, String> activitySyncId = {
  'activity_sync.connected': 'Sinkronisasi aktivitas terhubung',
  'activity_sync.not_connected': 'Sinkronisasi aktivitas belum terhubung',
  'activity_sync.configured_message':
      'Sinkronkan aktivitas dari layanan pelacakanmu.',
  'activity_sync.not_configured_message':
      'Server belum dikonfigurasi untuk sinkronisasi aktivitas.',
  'activity_sync.connect': 'Hubungkan',
  'activity_sync.sync_activities': 'Sinkronkan aktivitas',
  'activity_sync.disconnect': 'Putuskan koneksi',
  'activity_sync.last_synced': 'Sinkron terakhir',
  'activity_sync.connect_instructions': 'Buka URL berikut di browser, izinkan akses, lalu tempel kode otorisasi yang diterima.',
  'activity_sync.authorization_code': 'Kode otorisasi',
};

const Map<String, String> activitySyncEn = {
  'activity_sync.connected': 'Activity sync connected',
  'activity_sync.not_connected': 'Activity sync not connected',
  'activity_sync.configured_message':
      'Sync activities from your tracking service.',
  'activity_sync.not_configured_message':
      'The server is not configured for activity sync.',
  'activity_sync.connect': 'Connect',
  'activity_sync.sync_activities': 'Sync activities',
  'activity_sync.disconnect': 'Disconnect',
  'activity_sync.last_synced': 'Last synced',
  'activity_sync.connect_instructions': 'Open this URL in a browser, allow access, then paste the authorization code you receive.',
  'activity_sync.authorization_code': 'Authorization code',
};

extension ActivitySyncText on AppLocalizations {
  String get activitySyncConnected =>
      _text('activity_sync.connected', activitySyncId, activitySyncEn);
  String get activitySyncNotConnected =>
      _text('activity_sync.not_connected', activitySyncId, activitySyncEn);
  String get activitySyncConfiguredMessage =>
      _text('activity_sync.configured_message', activitySyncId, activitySyncEn);
  String get activitySyncNotConfiguredMessage => _text(
    'activity_sync.not_configured_message',
    activitySyncId,
    activitySyncEn,
  );
  String get connectActivitySync =>
      _text('activity_sync.connect', activitySyncId, activitySyncEn);
  String get syncActivities =>
      _text('activity_sync.sync_activities', activitySyncId, activitySyncEn);
  String get disconnect =>
      _text('activity_sync.disconnect', activitySyncId, activitySyncEn);
  String get lastSynced =>
      _text('activity_sync.last_synced', activitySyncId, activitySyncEn);
  String get activitySyncConnectInstructions => _text(
    'activity_sync.connect_instructions',
    activitySyncId,
    activitySyncEn,
  );
  String get authorizationCode =>
      _text('activity_sync.authorization_code', activitySyncId, activitySyncEn);
}
