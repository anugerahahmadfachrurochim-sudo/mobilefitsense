/// Legacy compatibility types. Strava tracking UI now lives in features/activity.
class StravaStatus {
  const StravaStatus({
    this.provider = 'strava',
    this.configured = false,
    this.connected = false,
    this.externalUserId,
    this.connectedAt,
    this.lastSyncedAt,
  });

  final String provider;
  final bool configured;
  final bool connected;
  final String? externalUserId;
  final DateTime? connectedAt;
  final DateTime? lastSyncedAt;

  factory StravaStatus.fromJson(Map<String, dynamic> json) => StravaStatus(
    provider: json['provider'] as String? ?? 'strava',
    configured: json['configured'] as bool? ?? false,
    connected: json['connected'] as bool? ?? false,
    externalUserId: json['externalUserId'] as String?,
    connectedAt: DateTime.tryParse(json['connectedAt'] as String? ?? ''),
    lastSyncedAt: DateTime.tryParse(json['lastSyncedAt'] as String? ?? ''),
  );
}
