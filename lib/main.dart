import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'bindings/app_bindings.dart';
import 'config/app_config.dart';
import 'data/services/preferences_service.dart';
import 'data/services/remote_config_service.dart';
import 'data/services/wear_device_service.dart';
import 'firebase_options.dart';

export 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _initializeAppCheck();
  await GoogleSignIn.instance.initialize();
  await Supabase.initialize(
    url: 'https://ennzrbtckewnomqblhcs.supabase.co',
    publishableKey: 'sb_publishable_0DzZmuf5FXyETW4uRfYWow_hUdvcHRC',
  );
  final preferences = PreferencesService();
  final initialThemeMode = await preferences.loadThemeMode();
  final initialLocale = await preferences.loadLocale();
  // A phone on the same network can point at the PC's LAN address without a
  // rebuild; the value is stored from Account settings.
  AppConfig.setRuntimeApiBaseUrl(await preferences.loadApiBaseUrl());
  final remoteConfig = RemoteConfigService();
  await remoteConfig.initialize();
  final wearDeviceService = const WearDeviceService();
  final wearDeviceInfo = await wearDeviceService.getDeviceInfo();
  runApp(
    FitSenseApp(
      initialThemeMode: initialThemeMode,
      initialLocale: initialLocale,
      preferences: preferences,
      bindings: AppBindings.production(remoteConfigService: remoteConfig),
      wearDeviceInfo: wearDeviceInfo,
      wearDeviceService: wearDeviceService,
    ),
  );
}

/// Activates Firebase App Check before any other Firebase service is used.
///
/// Debug builds use a registered debug token so emulators and CI can pass
/// attestation. Pass it at run time instead of committing it:
/// `flutter run --dart-define=APP_CHECK_DEBUG_TOKEN=<token>`.
///
/// Web needs a reCAPTCHA site key:
/// `--dart-define=APP_CHECK_RECAPTCHA_SITE_KEY=<site-key>`.
Future<void> _initializeAppCheck() async {
  const debugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');
  const recaptchaSiteKey = String.fromEnvironment(
    'APP_CHECK_RECAPTCHA_SITE_KEY',
  );

  if (kIsWeb) {
    if (recaptchaSiteKey.isEmpty) return;
    await FirebaseAppCheck.instance.activate(
      providerWeb: ReCaptchaEnterpriseProvider(recaptchaSiteKey),
    );
    return;
  }

  if (defaultTargetPlatform != TargetPlatform.android &&
      defaultTargetPlatform != TargetPlatform.iOS &&
      defaultTargetPlatform != TargetPlatform.macOS) {
    return;
  }

  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? AndroidDebugProvider(
            debugToken: debugToken.isEmpty ? null : debugToken,
          )
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? AppleDebugProvider(debugToken: debugToken.isEmpty ? null : debugToken)
        : const AppleAppAttestWithDeviceCheckFallbackProvider(),
  );
}
