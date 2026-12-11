class SyncOperation {
  const SyncOperation({
    required this.id,
    required this.uid,
    required this.operation,
    required this.path,
    required this.body,
    required this.idempotencyKey,
    required this.attempts,
    required this.createdAt,
    this.lastAttemptAt,
  });

  final String id;
  final String uid;
  final String operation;
  final String path;
  final Map<String, dynamic> body;
  final String idempotencyKey;
  final int attempts;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;

  factory SyncOperation.fromJson(Map<String, dynamic> json) {
    final rawBody = json['body'];
    return SyncOperation(
      id: json['id'] as String? ?? '',
      uid: json['uid'] as String? ?? '',
      operation: json['operation'] as String? ?? '',
      path: json['path'] as String? ?? '',
      body: rawBody is Map
          ? Map<String, dynamic>.from(rawBody)
          : <String, dynamic>{},
      idempotencyKey: json['idempotencyKey'] as String? ?? '',
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      lastAttemptAt: DateTime.tryParse(json['lastAttemptAt'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uid': uid,
    'operation': operation,
    'path': path,
    'body': body,
    'idempotencyKey': idempotencyKey,
    'attempts': attempts,
    'createdAt': createdAt.toUtc().toIso8601String(),
    if (lastAttemptAt != null)
      'lastAttemptAt': lastAttemptAt!.toUtc().toIso8601String(),
  };

  SyncOperation copyWith({int? attempts, DateTime? lastAttemptAt}) {
    return SyncOperation(
      id: id,
      uid: uid,
      operation: operation,
      path: path,
      body: body,
      idempotencyKey: idempotencyKey,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
    );
  }
}
