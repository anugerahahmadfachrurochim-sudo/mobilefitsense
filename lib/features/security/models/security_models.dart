/// One device session returned by `/api/sessions`.
class UserSessionModel {
  const UserSessionModel({
    required this.id,
    this.deviceName = '',
    this.platform = '',
    this.ipAddress,
    this.createdAt,
    this.lastSeenAt,
    this.revokedAt,
  });

  final String id;
  final String deviceName;
  final String platform;
  final String? ipAddress;
  final DateTime? createdAt;
  final DateTime? lastSeenAt;
  final DateTime? revokedAt;

  factory UserSessionModel.fromJson(Map<String, dynamic> json) {
    return UserSessionModel(
      id: json['id'] as String? ?? '',
      deviceName: json['deviceName'] as String? ?? '',
      platform: json['platform'] as String? ?? '',
      ipAddress: json['ipAddress'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      lastSeenAt: DateTime.tryParse(json['lastSeenAt'] as String? ?? ''),
      revokedAt: DateTime.tryParse(json['revokedAt'] as String? ?? ''),
    );
  }
}
