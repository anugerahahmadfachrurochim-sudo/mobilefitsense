import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'bindings/app_bindings.dart';
import 'data/services/preferences_service.dart';
import 'data/services/wear_device_service.dart';
import 'features/authentication/screens/splash_screen.dart';
import 'features/wear/screens/wear_home_screen.dart';
import 'features/wear/services/wear_local_store.dart';
import 'features/wear/wear_mode_scope.dart';
import 'localization/app_localizations.dart';
import 'localization/app_text_store.dart';
import 'localization/locale_controller.dart';
import 'router/router.dart';
import 'utils/theme/app_theme.dart';
import 'utils/theme/theme_controller.dart';

class FitSenseApp extends StatefulWidget {
  const FitSenseApp({
    super.key,
    this.initialThemeMode = FitSenseThemeMode.system,
    this.initialLocale = const Locale('en'),
    this.preferences,
    this.bindings,
    this.wearDeviceInfo = const WearDeviceInfo(),
    this.wearDeviceService,
  });

  final FitSenseThemeMode initialThemeMode;
  final Locale initialLocale;
  final PreferencesService? preferences;
  final AppBindings? bindings;
  final WearDeviceInfo wearDeviceInfo;
  final WearDeviceService? wearDeviceService;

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
              themeMode: widget.wearDeviceInfo.isWatch
                  ? ThemeMode.dark
                  : _themeController.mode.materialMode,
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
              onGenerateRoute: AppRouter.onGenerateRoute,
              builder: (context, child) {
                final maintenance =
                    widget.bindings?.remoteConfigService.maintenanceMode ??
                    false;
                final content = _WearSyncBootstrapper(
                  bindings: widget.bindings,
                  localeController: _localeController,
                  isWatch: widget.wearDeviceInfo.isWatch,
                  child: child ?? const SizedBox.shrink(),
                );
                return _AppBackground(
                  child: maintenance
                      ? _MaintenanceBannerHost(child: content)
                      : content,
                );
              },
              home: widget.wearDeviceInfo.isWatch
                  ? const WearHomeScreen()
                  : const SplashScreen(),
            );
            final scoped = WearModeScope(
              info: widget.wearDeviceInfo,
              deviceService:
                  widget.wearDeviceService ?? const WearDeviceService(),
              child: app,
            );
            final bindings = widget.bindings;
            if (bindings == null) return scoped;
            return AppBindingsScope(bindings: bindings, child: scoped);
          },
        ),
      ),
    );
  }
}

/// App-wide gradient backdrop so every page is glassy: scaffolds and app
/// bars are transparent and their translucent cards float above it.
class _AppBackground extends StatelessWidget {
  const _AppBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!isDark) {
      return ColoredBox(color: Colors.white, child: child);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF0B0C10), Color(0xFF17181D), Color(0xFF0B0C10)]
              : const [Color(0xFFFFF3EC), Color(0xFFF7F7F5), Color(0xFFFFE9DD)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -140,
            left: -90,
            child: _Glow(
              size: 440,
              color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFFFD3B8),
            ),
          ),
          Positioned(
            top: 300,
            right: -160,
            child: _Glow(
              size: 420,
              color: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFE7F9BE),
            ),
          ),
          Positioned(
            bottom: -180,
            left: -80,
            child: _Glow(
              size: 480,
              color: isDark ? const Color(0xFF181818) : const Color(0xFFFFDCC2),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Soft radial colour spot that gives the frosted surfaces something to blur.
class _MaintenanceBannerHost extends StatelessWidget {
  const _MaintenanceBannerHost({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Material(
          color: colors.errorContainer,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.build_circle_outlined,
                    size: 18,
                    color: colors.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.maintenanceBanner,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onErrorContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.75), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}


class _WearSyncBootstrapper extends StatefulWidget {
  const _WearSyncBootstrapper({
    required this.bindings,
    required this.localeController,
    required this.isWatch,
    required this.child,
  });

  final AppBindings? bindings;
  final LocaleController localeController;
  final bool isWatch;
  final Widget child;

  @override
  State<_WearSyncBootstrapper> createState() => _WearSyncBootstrapperState();
}

class _WearSyncBootstrapperState extends State<_WearSyncBootstrapper>
    with WidgetsBindingObserver {
  StreamSubscription<String>? _wearChangesSub;
  StreamSubscription<User?>? _authSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sync();
      _listenToWearChanges();
      _listenToAuthChanges();
    });
  }

  void _listenToAuthChanges() {
    try {
      _authSub?.cancel();
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          unawaited(_sync());
        }
      });
    } catch (_) {
      // Firebase may be unavailable in tests.
    }
  }

  void _listenToWearChanges() {
    final bindings = widget.bindings;
    if (bindings == null) return;
    _wearChangesSub?.cancel();
    _wearChangesSub = bindings.wearSyncRepository.bridge.changes().listen(
      (path) {
        if (path.startsWith('/fitsense/outbox') ||
            path == '/fitsense/request/session') {
          unawaited(_sync());
        } else if (path == '/fitsense/state/session') {
          unawaited(_applyCompanionSession());
        } else if (path == '/fitsense/state/unlink') {
          unawaited(WearLocalStore().clearLinkedAccount());
        }
      },
      onError: (_) {
        // Optional live Data Layer listener.
      },
    );
  }

  Future<void> _applyCompanionSession() async {
    final bindings = widget.bindings;
    if (bindings == null) return;
    try {
      final session = await bindings.wearSyncRepository.readSession();
      final lang = session?['language']?.toString().toLowerCase();
      if (lang == 'id' || lang == 'en') {
        if (widget.localeController.locale.languageCode != lang) {
          widget.localeController.setLocale(Locale(lang!));
        }
      }
      final deviceToken = session?['deviceToken']?.toString() ?? '';
      final ownerUid = session?['ownerUid']?.toString() ?? '';
      if (widget.isWatch && deviceToken.isNotEmpty && ownerUid.isNotEmpty) {
        await WearLocalStore().saveLinkedAccount(
          LinkedWearAccount(
            deviceId: session?['deviceId']?.toString() ?? 'wear_dl',
            deviceToken: deviceToken,
            uid: ownerUid,
            email: session?['email']?.toString() ?? '',
            displayName: session?['displayName']?.toString() ?? '',
            linkedAt: DateTime.now().toUtc(),
          ),
        );
      }
    } catch (_) {
      // Optional companion session read.
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _wearChangesSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  @override
  void didUpdateWidget(covariant _WearSyncBootstrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.localeController.locale.languageCode !=
        widget.localeController.locale.languageCode) {
      _sync();
    }
  }

  Future<void> _sync() async {
    final bindings = widget.bindings;
    if (bindings == null) return;
    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {
      return;
    }
    final store = WearLocalStore();
    if (user == null) {
      if (widget.isWatch) {
        await _applyCompanionSession();
      }
      final linked = await store.loadLinkedAccount();
      if (linked == null || !linked.isValid) {
        if (widget.isWatch) {
          try {
            await bindings.wearSyncRepository.requestSession();
          } catch (_) {
            // Best-effort request to paired phone over Data Layer.
          }
        }
        return;
      }
      try {
        await store.flushToBackend(
          activityRepository: bindings.activityRepository,
          healthApi: bindings.healthApi,
        );
      } catch (_) {
        // Best-effort sync with linked Wear OS token.
      }
      return;
    }
    try {
      await store.flushToBackend(
        activityRepository: bindings.activityRepository,
        healthApi: bindings.healthApi,
      );
      await bindings.wearSyncRepository.syncPending(ownerUid: user.uid);
      await bindings.wearSyncRepository.pushAccountOverWearLayer(
        ownerUid: user.uid,
        language: widget.localeController.locale.languageCode,
        email: user.email,
        displayName: user.displayName,
      );
      try {
        final cachedHome = await bindings.homeRepository.getHomeCached();
        final home = cachedHome.data;
        await bindings.wearSyncRepository.publishSummary({
          'activeMinutes': home.activeMinutes,
          if (home.activeMinuteTarget > 0)
            'activeMinuteTarget': home.activeMinuteTarget,
          'caloriesBurned': home.caloriesBurned,
          'averageHeartRate': home.averageHeartRate,
          'streakDays': home.streakDays,
          if (home.weightKg != null && home.weightKg! > 0)
            'weightKg': home.weightKg,
          if (home.heightCm != null && home.heightCm! > 0)
            'heightCm': home.heightCm,
          'updatedAt': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (_) {
        // Optional summary push when home data is unavailable.
      }
    } catch (_) {
      // Best-effort background sync.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
