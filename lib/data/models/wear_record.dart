import "dart:convert";

class WearRecord {
  const WearRecord({
    required this.uri,
    required this.id,
    required this.type,
    required this.ownerUid,
    required this.payload,
  });

  final String uri;
  final String id;
  final String type;
  final String ownerUid;
  final Map<String, dynamic> payload;

  factory WearRecord.fromBridgeItem(Map<String, String> item) {
    final jsonText = item["json"] ?? "{}";
    final map = json.decode(jsonText) as Map<String, dynamic>;
    final payload = (map["payload"] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    return WearRecord(
      uri: item["uri"] ?? "",
      id: (map["id"] ?? "").toString(),
      type: (map["type"] ?? "").toString(),
      ownerUid: (map["ownerUid"] ?? "").toString(),
      payload: payload,
    );
  }
}
