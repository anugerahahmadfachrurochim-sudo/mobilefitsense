import 'package:flutter/services.dart';

/// Bridges to the small amount of device settings the app needs.
///
/// Android exposes an "add account" screen; the app cannot add a Google
/// account itself, but it can take the user straight to that screen.
class DeviceSettingsService {
  const DeviceSettingsService();

  static const _channel = MethodChannel('fitsense/device_settings');

  /// Returns true when the account settings screen was opened.
  Future<bool> addGoogleAccount() async {
    try {
      final opened = await _channel.invokeMethod<bool>('addGoogleAccount');
      return opened ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      // Other platforms have no such screen wired up.
      return false;
    }
  }
}
