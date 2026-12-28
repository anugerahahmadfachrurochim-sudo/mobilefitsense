import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Describes the host device's Wear OS capabilities.
class WearDeviceInfo {
  const WearDeviceInfo({
    this.isWatch = false,
    this.isRound = false,
    this.hasHeartRateSensor = false,
    this.hasStepCounter = false,
    this.sdkInt = 0,
  });

  final bool isWatch;
  final bool isRound;
  final bool hasHeartRateSensor;
  final bool hasStepCounter;
  final int sdkInt;

  factory WearDeviceInfo.fromMap(Map<Object?, Object?>? map) {
    if (map == null) return const WearDeviceInfo();
    return WearDeviceInfo(
      isWatch: map['isWatch'] == true,
      isRound: map['isRound'] == true,
      hasHeartRateSensor: map['hasHeartRateSensor'] == true,
      hasStepCounter: map['hasStepCounter'] == true,
      sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 0,
    );
  }
}

/// One live heart-rate sample from Android's `Sensor.TYPE_HEART_RATE`.
class WearHeartRateReading {
  const WearHeartRateReading({
    required this.bpm,
    required this.accuracy,
    required this.timestamp,
  });

  final int bpm;
  final int accuracy;
  final DateTime timestamp;

  factory WearHeartRateReading.fromMap(Map<Object?, Object?> map) {
    final ts = (map['timestampMs'] as num?)?.toInt();
    return WearHeartRateReading(
      bpm: (map['bpm'] as num?)?.round() ?? 0,
      accuracy: (map['accuracy'] as num?)?.toInt() ?? 0,
      timestamp: ts == null
          ? DateTime.now()
          : DateTime.fromMillisecondsSinceEpoch(ts),
    );
  }
}

/// One step counter reading from Android's `Sensor.TYPE_STEP_COUNTER`.
class WearStepReading {
  const WearStepReading({
    required this.total,
    required this.delta,
    required this.timestamp,
  });

  final int total;
  final int delta;
  final DateTime timestamp;

  factory WearStepReading.fromMap(Map<Object?, Object?> map) {
    final ts = (map['timestampMs'] as num?)?.toInt();
    return WearStepReading(
      total: (map['total'] as num?)?.round() ?? 0,
      delta: (map['delta'] as num?)?.round() ?? 0,
      timestamp: ts == null
          ? DateTime.now()
          : DateTime.fromMillisecondsSinceEpoch(ts),
    );
  }
}

/// Client for the native `WearSensorBridge` channels on Android/Wear OS.
///
/// Every method degrades safely on non-Android platforms and in widget tests
/// where the native channels are absent.
class WearDeviceService {
  const WearDeviceService({
    MethodChannel? deviceChannel,
    EventChannel? heartRateChannel,
    EventChannel? stepsChannel,
  }) : _deviceChannel = deviceChannel ?? _defaultDeviceChannel,
       _heartRateChannel = heartRateChannel ?? _defaultHeartRateChannel,
       _stepsChannel = stepsChannel ?? _defaultStepsChannel;

  static const _defaultDeviceChannel = MethodChannel('fitsense/wear_device');
  static const _defaultHeartRateChannel = EventChannel(
    'fitsense/wear_heart_rate',
  );
  static const _defaultStepsChannel = EventChannel('fitsense/wear_steps');

  final MethodChannel _deviceChannel;
  final EventChannel _heartRateChannel;
  final EventChannel _stepsChannel;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<WearDeviceInfo> getDeviceInfo() async {
    const forceWear = bool.fromEnvironment('FORCE_WEAR_MODE');
    if (!_isAndroid) {
      return WearDeviceInfo(isWatch: forceWear);
    }
    try {
      final result = await _deviceChannel.invokeMapMethod<Object?, Object?>(
        'getDeviceInfo',
      );
      final info = WearDeviceInfo.fromMap(result);
      if (forceWear && !info.isWatch) {
        return WearDeviceInfo(
          isWatch: true,
          isRound: info.isRound,
          hasHeartRateSensor: info.hasHeartRateSensor,
          hasStepCounter: info.hasStepCounter,
          sdkInt: info.sdkInt,
        );
      }
      return info;
    } on PlatformException {
      return WearDeviceInfo(isWatch: forceWear);
    } on MissingPluginException {
      return WearDeviceInfo(isWatch: forceWear);
    }
  }

  Future<bool> checkHeartRatePermission() =>
      _invokeBool('checkHeartRatePermission');

  Future<bool> requestHeartRatePermission() =>
      _invokeBool('requestHeartRatePermission');

  Future<bool> checkActivityPermission() =>
      _invokeBool('checkActivityPermission');

  Future<bool> requestActivityPermission() =>
      _invokeBool('requestActivityPermission');

  Future<void> setKeepScreenOn(bool enabled) async {
    if (!_isAndroid) return;
    try {
      await _deviceChannel.invokeMethod<bool>('setKeepScreenOn', {
        'enabled': enabled,
      });
    } on PlatformException {
      // Non-critical UI preference.
    } on MissingPluginException {
      // Unavailable in tests / non-Android hosts.
    }
  }

  Stream<WearHeartRateReading> heartRateStream() {
    if (!_isAndroid) return const Stream.empty();
    return _heartRateChannel
        .receiveBroadcastStream()
        .where((event) => event is Map)
        .map(
          (event) =>
              WearHeartRateReading.fromMap(event as Map<Object?, Object?>),
        );
  }

  Stream<WearStepReading> stepsStream() {
    if (!_isAndroid) return const Stream.empty();
    return _stepsChannel
        .receiveBroadcastStream()
        .where((event) => event is Map)
        .map((event) => WearStepReading.fromMap(event as Map<Object?, Object?>));
  }

  Future<bool> _invokeBool(String method) async {
    if (!_isAndroid) return false;
    try {
      return await _deviceChannel.invokeMethod<bool>(method) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
