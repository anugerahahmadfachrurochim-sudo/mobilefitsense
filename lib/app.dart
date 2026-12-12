import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'bindings/app_bindings.dart';
import 'data/services/preferences_service.dart';
import 'features/authentication/screens/splash_screen.dart';
import 'localization/app_localizations.dart';
import 'localization/app_text_store.dart';
import 'localization/locale_controller.dart';
import 'utils/theme/app_theme.dart';
import 'utils/theme/theme_controller.dart';

class FitSenseApp extends StatefulWidget {
  const FitSenseApp({
    super.key,
    this.initialThemeMode = FitSenseThemeMode.system,
    this.initialLocale = const Locale('id'),
    this.preferences,
    this.bindings,
  });

  final FitSenseThemeMode initialThemeMode;
  final Locale initialLocale;
  final PreferencesService? preferences;
  final AppBindings? bindings;

  @override
  State<FitSenseApp> createState() => _FitSenseAppState();
}

class _FitSenseAppState extends State<FitSenseApp> with WidgetsBindingObserver {
  late final ThemeController _themeController;
  late final LocaleController _localeController;
  AppTextStore? _textStore;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final preferences = widget.preferences;
    _themeController = ThemeController(
      initialMode: widget.initialThemeMode,
      persist: preferences == null
          ? null
          : (mode) => unawaited(preferences.saveThemeMode(mode)),
    );
    _localeController = LocaleController(
      initialLocale: widget.initialLocale,
      persist: preferences == null
          ? null
          : (locale) => unawaited(preferences.saveLocale(locale)),
    );
    widget.bindings?.apiClient.localeProvider = () =>
        _localeController.locale.languageCode;
    _textStore = widget.bindings?.appTextStore;
    final textStore = _textStore;
    if (textStore != null) unawaited(textStore.load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _themeController.dispose();
    _localeController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_flushPendingWrites());
    }
  }

  Future<void> _flushPendingWrites() async {
    try {
      await widget.bindings?.flushPendingWrites();
    } catch (_) {
      // A failed flush stays queued for the next resume.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FitSenseThemeScope(
      controller: _themeController,
      child: FitSenseLocaleScope(
        controller: _localeController,
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _themeController,
            _localeController,
            _textStore,
          ]),
          builder: (context, _) {
            final textStore = _textStore;
            final app = MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'FitSense',
              theme: FitSenseTheme.data,
              darkTheme: FitSenseTheme.darkData,
              themeMode: _themeController.mode.materialMode,
              locale: _localeController.locale,
              localizationsDelegates: [
                textStore == null
                    ? AppLocalizations.delegate
                    : AppLocalizations.delegateFor(
                        textStore,
                        textStore.revision,
                      ),
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const SplashScreen(),
            );
            final bindings = widget.bindings;
            if (bindings == null) return app;
            return AppBindingsScope(bindings: bindings, child: app);
          },
        ),
      ),
    );
  }
}
