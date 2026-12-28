import 'package:flutter/services.dart';

class WearBridgeService {
  static const _channel = MethodChannel('fitsense/wear');

  Future<List<Map<String, String>>> pending() async {
    final items = await _channel.invokeListMethod<Map>('getPending') ?? const [];
    return items.map((item) => item.map((k, v) => MapEntry(k.toString(), v.toString()))).toList();
  }

  Future<void> ack(String uri) => _channel.invokeMethod('ack', {'uri': uri});

  Future<void> publish(String path, String json) =>
      _channel.invokeMethod('publish', {'path': path, 'json': json});
}
