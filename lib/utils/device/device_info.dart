import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';

class DeviceInfoSnapshot {
  const DeviceInfoSnapshot({
    required this.platform,
    required this.isWeb,
    required this.isDarkMode,
  });

  final String platform;
  final bool isWeb;
  final bool isDarkMode;

  factory DeviceInfoSnapshot.fromContext(BuildContext context) {
    final brightness = MediaQuery.platformBrightnessOf(context);
    return DeviceInfoSnapshot(
      platform: _platformName(),
      isWeb: kIsWeb,
      isDarkMode: brightness == Brightness.dark,
    );
  }

  static String _platformName() {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
  }
}
