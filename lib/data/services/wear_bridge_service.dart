import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class WearBridgeService {
  static const _channel = MethodChannel('fitsense/wear');
  static const _eventsChannel = EventChannel('fitsense/wear_events');

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Emits changed `/fitsense/...` Data Layer paths in real time whenever
  /// the paired phone or watch publishes new data.
  Stream<String> changes() {
    if (!_isAndroid) return const Stream.empty();
    return _eventsChannel
        .receiveBroadcastStream()
        .where((event) => event is String)
        .cast<String>();
  }

  Future<List<Map<String, String>>> pending() async {
    if (!_isAndroid) return const [];
    try {
      final items =
          await _channel.invokeListMethod<Map>('getPending') ?? const [];
      return items
          .map(
            (item) =>
                item.map((k, v) => MapEntry(k.toString(), v.toString())),
          )
          .toList();
    } on MissingPluginException {
      return const [];
    }
  }

  Future<void> ack(String uri) async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('ack', {'uri': uri});
    } on MissingPluginException {
      // Unavailable on non-Android hosts or tests.
    }
  }

  Future<void> publish(String path, String json) async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('publish', {'path': path, 'json': json});
    } on MissingPluginException {
      // Unavailable on non-Android hosts or tests.
    }
  }

  /// Sends a direct low-latency message to every connected Wear OS / phone
  /// node over Bluetooth or Wi-Fi via Play Services `MessageClient`.
  /// Returns the number of connected nodes targeted.
  Future<int> sendMessage(String path, [String json = '']) async {
    if (!_isAndroid) return 0;
    try {
      return await _channel.invokeMethod<int>('sendMessage', {
            'path': path,
            'json': json,
          }) ??
          0;
    } on MissingPluginException {
      return 0;
    } on PlatformException {
      return 0;
    }
  }

  Future<String?> getState(String path) async {
    if (!_isAndroid) return null;
    try {
      return await _channel
          .invokeMethod<String>('getState', {'path': path})
          .timeout(const Duration(seconds: 2), onTimeout: () => null);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Returns paired Wear OS / phone nodes currently connected over the
  /// Wearable Data Layer.
  Future<List<Map<String, dynamic>>> connectedNodes() async {
    if (!_isAndroid) return const [];
    try {
      final items =
          await _channel.invokeListMethod<Map>('getConnectedNodes') ?? const [];
      return items
          .map((item) => item.map((k, v) => MapEntry(k.toString(), v)))
          .toList(growable: false);
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }
}
