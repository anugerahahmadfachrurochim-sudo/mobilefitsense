import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'bindings/app_bindings.dart';
import 'data/services/preferences_service.dart';
import 'firebase_options.dart';

export 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GoogleSignIn.instance.initialize();
  await Supabase.initialize(
    url: 'https://ennzrbtckewnomqblhcs.supabase.co',
    publishableKey: 'sb_publishable_0DzZmuf5FXyETW4uRfYWow_hUdvcHRC',
  );
  final preferences = PreferencesService();
  final initialThemeMode = await preferences.loadThemeMode();
  final initialLocale = await preferences.loadLocale();
  runApp(
    FitSenseApp(
      initialThemeMode: initialThemeMode,
      initialLocale: initialLocale,
      preferences: preferences,
      bindings: AppBindings.production(),
    ),
  );
}
