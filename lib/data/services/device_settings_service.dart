import 'package:flutter/services.dart';

/// Bridges to the small amount of device settings the app needs.
///
/// Android exposes an "add account" screen; the app cannot add a Google
/// account itself, but it can take the user straight to that screen.
class DeviceSettingsService {
  const DeviceSettingsService();

  static const _channel = MethodChannel('fitsense/device_settings');

  /// Returns true when the account settings screen was opened.
  Future<bool> addGoogleAccount() => _invoke('addGoogleAccount');

  /// Opens this app's notification settings.
  Future<bool> openNotificationSettings() =>
      _invoke('openNotificationSettings');

  /// Opens the system battery-optimization list.
  Future<bool> openBatteryOptimization() => _invoke('openBatteryOptimization');

  Future<bool> _invoke(String method) async {
    try {
      final opened = await _channel.invokeMethod<bool>(method);
      return opened ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      // Other platforms have no such screen wired up.
      return false;
    }
  }
}
