import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/home/controllers/home_controller.dart';
import 'package:mobile/features/home/models/home_model.dart';
import 'package:mobile/data/models/async_controller.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/app_sheets.dart';
import 'package:mobile/features/authentication/actions/auth_event_action.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/theme/app_theme.dart';
import 'package:mobile/features/personalization/screens/profile_screen.dart';
import 'package:mobile/features/personalization/screens/edit_profile/edit_profile_screen.dart';
import 'package:mobile/features/personalization/screens/settings/settings_screen.dart';
import 'package:mobile/features/progress/screens/progress_screen.dart';
import 'package:mobile/features/body_assessment/screens/body_assessment_screen.dart';
import 'package:mobile/features/goals/screens/recommended_goal_screen.dart';
import 'package:mobile/features/activity/screens/activity_screen.dart';
import 'package:mobile/features/body_metrics/screens/body_metrics_screen.dart';
import 'package:mobile/features/goals/screens/goals_screen.dart';
import 'package:mobile/features/health_intelligence/screens/health_assessment_screen.dart';
import 'package:mobile/features/health_intelligence/screens/symptom_checker_screen.dart';
import 'package:mobile/features/nutrition/screens/nutrition_screen.dart';
import 'package:mobile/features/mindfulness/screens/calm_screen.dart';
import 'package:mobile/features/sleep/screens/sleep_screen.dart';
import 'package:mobile/features/insights/insight_detail.dart';
import 'package:mobile/features/insights/models/insight_models.dart';
import 'package:mobile/features/insights/screens/insights_screen.dart';
import 'package:mobile/features/health/screens/health_summary_screen.dart';
import 'package:mobile/features/health/screens/health_sync_screen.dart';
import 'package:mobile/features/health/services/watch_summary_loader.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/app_card.dart';
import 'package:mobile/common/widgets/app_bottom_nav.dart';
import 'package:mobile/common/widgets/fit_sense_section_header.dart';
import 'package:mobile/common/widgets/glass_search_field.dart';
import 'package:mobile/common/widgets/insight_card.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/common/widgets/offline_notice.dart';
import 'package:mobile/common/widgets/profile_avatar.dart';
import 'package:mobile/common/widgets/standalone_tab_scaffold.dart';
import 'package:mobile/common/widgets/wear_summary_card.dart';
import 'package:mobile/data/models/account_identity.dart';
import 'package:mobile/data/services/auth_service.dart';
import 'package:mobile/data/services/device_settings_service.dart';
import 'package:mobile/data/services/preferences_service.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';
import 'package:mobile/data/repositories/notification_repository.dart';
import 'package:mobile/features/notifications/models/app_notification.dart';
import 'package:mobile/features/notifications/screens/notification_detail_screen.dart';
import 'package:mobile/features/notifications/screens/notifications_screen.dart';
import 'package:mobile/common/widgets/notification_banner.dart';

typedef HomeLoader = Future<HomeModel> Function();

/// Full detail page for one insight returned by the home endpoint.
Widget _homeInsightDetail(BuildContext context, InsightModel insight) {
  return insightDetail(
    InsightItem(
      id: insight.id,
      title: insight.title,
      summary: insight.summary,
      evidence: insight.evidence,
      recommendedActions: insight.recommendedActions,
      priority: switch (insight.priority) {
        'high' => InsightPriority.high,
        'low' => InsightPriority.low,
        _ => InsightPriority.normal,
      },
      disclaimer: insight.disclaimer,
    ),
    AppLocalizations.of(context),
  );
}

/// Time-of-day greeting: pagi 04-11, siang 11-15, sore 15-18, malam 18-04.
String _greetingFor(DateTime time, AppLocalizations l10n) {
  final hour = time.hour;
  if (hour >= 4 && hour < 11) return l10n.goodMorning;
  if (hour >= 11 && hour < 15) return l10n.goodAfternoon;
  if (hour >= 15 && hour < 18) return l10n.goodEvening;
  return l10n.goodNight;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.user,
    this.homeLoader,
    this.cachedHomeLoader,
  });

  final User user;

  /// Plain loader kept for tests and legacy callers.
  final HomeLoader? homeLoader;

  /// Offline-first loader that reports cache and pending-write metadata.
  final CachedAsyncLoader<HomeModel>? cachedHomeLoader;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String? _avatarUrl;
  bool _profileLoadStarted = false;
  List<AppNotification> _notifications = const [];
  bool _quietHours = false;
  bool _notificationsLoadStarted = false;
  bool _bannerDismissed = false;

  String? get _resolvedAvatar => (_avatarUrl ?? '').trim().isNotEmpty
      ? _avatarUrl
      : AccountIdentity.photoUrl(widget.user);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_profileLoadStarted) {
      _profileLoadStarted = true;
      final service = AppBindingsScope.maybeOf(context)?.profileService;
      if (service != null) {
        unawaited(
          service
              .getProfileCached()
              .then((result) {
                if (mounted) setState(() => _avatarUrl = result.data.avatarUrl);
              })
              .catchError((_) {}),
        );
      }
    }
    if (!_notificationsLoadStarted) {
      _notificationsLoadStarted = true;
      unawaited(_loadNotifications());
    }
  }

  /// Index of the profile/avatar item in the bottom navigation.
  static const _profileIndex = 4;

  Timer? _avatarTapTimer;

  @override
  void dispose() {
    _avatarTapTimer?.cancel();
    _avatarTapTimer = null;
    super.dispose();
  }

  /// One tap on the avatar opens the profile tab, two taps switch account.
  /// The first tap waits briefly so a second one can cancel it.
  void _onNavSelected(int index) {
    if (index != _profileIndex) {
      setState(() => _selectedIndex = index);
      return;
    }
    if (_avatarTapTimer?.isActive ?? false) {
      _avatarTapTimer!.cancel();
      _avatarTapTimer = null;
      _signInAnotherAccount();
      return;
    }
    _avatarTapTimer = Timer(const Duration(milliseconds: 300), () {
      _avatarTapTimer = null;
      if (mounted) setState(() => _selectedIndex = _profileIndex);
    });
  }

  /// Long-press on the avatar opens the account sheet.
  void _onNavLongPress(int index) {
    if (index == _profileIndex) _showAccountSheet();
  }

  /// Runs the Google account picker and moves the app to the chosen account.
  Future<void> _signInAnotherAccount() async {
    final l10n = AppLocalizations.of(context);
    final authService =
        AppBindingsScope.maybeOf(context)?.authService ?? AuthService();
    try {
      final account = await authService.signInWithGoogleAccount();
      final user = account.credential.user;
      if (user == null || !mounted) return;
      announceSignIn(
        context,
        email: account.email,
        displayName: account.displayName,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => HomeScreen(user: user)),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.loginFailed)));
    }
  }

  /// Firebase sometimes has no email on the user; the backend profile does.
  Future<String> _resolveAccountEmail() async {
    final direct = AccountIdentity.email(widget.user).trim();
    if (direct.isNotEmpty) return direct;
    final service = AppBindingsScope.maybeOf(context)?.profileService;
    if (service == null) return '';
    try {
      // Never let a slow backend hide the sheet: one second at most.
      final result = await service.getProfileCached().timeout(
        const Duration(seconds: 1),
      );
      return result.data.email.trim();
    } catch (_) {
      return '';
    }
  }

  Future<void> _showAccountSheet() async {
    final l10n = AppLocalizations.of(context);
    final email = await _resolveAccountEmail();
    if (!mounted) return;
    final name = (widget.user.displayName ?? '').trim();
    final action = await showAppSheet<String>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.accountSheetTitle,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: ProfileAvatar(
                avatarUrl: _resolvedAvatar,
                radius: 20,
                fallbackIcon: Icons.person_outline,
              ),
              title: Text(
                name.isNotEmpty ? name : (email.isEmpty ? l10n.appName : email),
              ),
              subtitle: Text(email.isEmpty ? l10n.signedInAs : email),
            ),
            const SizedBox(height: 8),
            ListTile(
              onTap: () => Navigator.pop(context, 'add'),
              leading: const Icon(Icons.person_add_alt_1_outlined),
              title: Text(l10n.addAnotherAccount),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action != 'add') return;
    await _addGoogleAccount();
  }

  /// Opens Android's Google account screen instead of a browser tab.
  Future<void> _addGoogleAccount() async {
    final opened = await const DeviceSettingsService().addGoogleAccount();
    if (!mounted || opened) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.addGoogleAccountFailed)));
  }

  Future<void> _loadNotifications() async {
    final NotificationRepository? repository = AppBindingsScope.maybeOf(context)
        ?.notificationRepository;
    if (repository == null) return;
    try {
      final feed = await repository.list(unreadOnly: true);
      final quiet = await PreferencesService().isQuietHoursActive();
      if (mounted) {
        setState(() {
          _notifications = feed.items;
          _quietHours = quiet;
        });
      }
    } catch (_) {
      // The bell simply stays empty when the inbox cannot be reached.
    }
  }

  Future<void> _openNotificationDetail(AppNotification notification) async {
    final repository = AppBindingsScope.maybeOf(context)
        ?.notificationRepository;
    if (repository == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationDetailScreen(
          notification: notification,
          repository: repository,
        ),
      ),
    );
    if (mounted) await _loadNotifications();
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
    );
    if (mounted) await _loadNotifications();
  }

  Future<void> _openEditProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditProfileScreen(user: widget.user),
      ),
    );
    if (!mounted) return;
    final service = AppBindingsScope.maybeOf(context)?.profileService;
    if (service == null) return;
    try {
      final result = await service.getProfileCached();
      if (mounted) setState(() => _avatarUrl = result.data.avatarUrl);
    } catch (_) {
      // Keep the last known avatar when the profile cannot be refreshed.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = (widget.user.displayName ?? l10n.appName).trim();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            IndexedStack(
              index: _selectedIndex,
              children: [
                _HomeContent(
                  name: name,
                  header: _HomeHeader(
                    avatarUrl: _resolvedAvatar,
                    hasNotifications: _notifications.isNotEmpty,
                    onNotifications: _openNotifications,
                    onAvatar: _openEditProfile,
                  ),
                  loader: widget.homeLoader,
                  cachedLoader: widget.cachedHomeLoader,
                ),
                const BodyAssessmentScreen(embedded: true),
                const ActivityScreen(),
                const ProgressScreen(),
                ProfileScreen(
                  user: widget.user,
                  onAvatarChanged: (avatar) =>
                      setState(() => _avatarUrl = avatar),
                ),
              ],
            ),
            if (_notifications.isNotEmpty && !_bannerDismissed && !_quietHours)
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: NotificationBanner(
                  notification: _notifications.first,
                  onTap: () => _openNotificationDetail(_notifications.first),
                  onDismiss: () => setState(() => _bannerDismissed = true),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: _selectedIndex,
        onSelected: _onNavSelected,
        onLongPress: _onNavLongPress,
        items: [
          AppBottomNavItem(
            icon: Icons.grid_view_outlined,
            selectedIcon: Icons.grid_view,
            label: l10n.today,
          ),
          AppBottomNavItem(
            icon: Icons.auto_awesome_outlined,
            selectedIcon: Icons.auto_awesome,
            label: l10n.adaptiveGoalTitle,
          ),
          AppBottomNavItem(
            icon: Icons.directions_run_outlined,
            selectedIcon: Icons.directions_run,
            label: l10n.activity,
          ),
          AppBottomNavItem(
            icon: Icons.insights_outlined,
            selectedIcon: Icons.insights,
            label: l10n.yourProgress,
          ),
          AppBottomNavItem(
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            label: l10n.profile,
            iconWidget: ProfileAvatar(
              avatarUrl: _resolvedAvatar,
              radius: 12,
              fallbackIcon: Icons.person_outline,
            ),
            selectedIconWidget: ProfileAvatar(
              avatarUrl: _resolvedAvatar,
              radius: 12,
              fallbackIcon: Icons.person,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent({
    required this.name,
    required this.header,
    this.loader,
    this.cachedLoader,
  });

  final String name;
  final Widget header;
  final HomeLoader? loader;
  final CachedAsyncLoader<HomeModel>? cachedLoader;

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent>
    with ReloadOnLocaleChange<_HomeContent> {
  HomeController? _controller;
  HomeModel? _home;
  bool _loading = true;
  bool _error = false;
  bool _fromCache = false;
  DateTime? _savedAt;
  int _pendingWrites = 0;
  String _searchQuery = '';
  WatchSummaryData? _watchSummary;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!shouldReloadForLocale(context)) return;
    _load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  HomeController? _ensureController(AppBindings? bindings) {
    if (_controller != null) return _controller;
    final loader = widget.loader;
    final cachedLoader = widget.cachedLoader;
    if (loader == null && cachedLoader == null && bindings == null) {
      return null;
    }
    return _controller = HomeController(
      loader: loader ?? (cachedLoader == null ? null : () async => (await cachedLoader()).data),
      cachedLoader: cachedLoader,
      repository: bindings?.homeRepository,
      fitnessApi: (loader == null && cachedLoader == null) ? bindings?.fitnessApi : null,
    );
  }

  Future<void> _load() async {
    final watchBindings = AppBindingsScope.maybeOf(context);
    final controller = _ensureController(watchBindings);
    if (controller == null) {
      setState(() {
        _loading = false;
        _error = true;
      });
      return;
    }

    setState(() {
      _loading = _home == null;
      _error = false;
    });
    await controller.loadCached();
    if (!mounted) return;
    final state = controller.state;
    if (state.isSuccess && state.data != null) {
      final data = state.data!;
      setState(() {
        _home = data;
        _fromCache = state.fromCache;
        _savedAt = state.savedAt;
        _pendingWrites = state.pendingWrites;
        _loading = false;
        _error = false;
      });
      if (watchBindings != null) {
        unawaited(_publishWatchSummary(watchBindings, data));
      }
      return;
    }
    setState(() {
      _error = true;
      _loading = false;
    });
  }

  Future<void> _publishWatchSummary(
    AppBindings bindings,
    HomeModel home,
  ) async {
    WatchSummaryData summary;
    try {
      summary = await loadWatchSummary(bindings: bindings, home: home);
    } catch (_) {
      summary = WatchSummaryData(
        heartRate: home.averageHeartRate > 0 ? home.averageHeartRate : null,
        calories: home.caloriesBurned > 0 ? home.caloriesBurned : null,
        activeMinutes: home.activeMinutes > 0 ? home.activeMinutes : null,
        weightKg: home.weightKg,
        activeMinuteTarget: home.activeMinuteTarget,
        calorieTarget: home.calorieTarget,
      );
    }
    if (mounted) {
      setState(() => _watchSummary = summary);
    }
    try {
      final watchFields = summary.toSummaryPayload();
      await bindings.wearSyncRepository.publishSummary({
        'date': home.date.toIso8601String().split('T').first,
        'activeMinutes': home.activeMinutes,
        'caloriesBurned': home.caloriesBurned,
        'averageHeartRate': home.averageHeartRate,
        'streakDays': home.streakDays,
        if (home.activeMinuteTarget > 0)
          'activeMinuteTarget': home.activeMinuteTarget,
        if (home.weeklyWorkoutTarget > 0)
          'weeklyWorkoutTarget': home.weeklyWorkoutTarget,
        'weeklyWorkouts': home.completedWorkouts,
        // Steps, sleep, distance, SpO2 and watch-sourced vitals.
        ...watchFields,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (_) {
      // Wear OS companion is optional; ignore publish failures.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 120),
        children: [
          widget.header,
          Text(
            _greetingFor(DateTime.now(), l10n),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.name,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -1),
          ),
          const SizedBox(height: 24),
          const FitSenseLoadingSkeleton(height: 190, radius: 28),
          const SizedBox(height: 16),
          const FitSenseLoadingSkeleton(height: 92, radius: 24),
          const SizedBox(height: 12),
          const FitSenseLoadingSkeleton(height: 92, radius: 24),
        ],
      );
    }
    if (_error) {
      return FitSenseErrorState(
        title: l10n.homeLoadFailedTitle,
        message: l10n.loadFailedMessage,
        retryLabel: l10n.retry,
        onRetry: _load,
      );
    }
    final home = _home!;
    return RefreshIndicator(
      onRefresh: _load,
      child: _HomeLoadedContent(
        name: widget.name,
        header: widget.header,
        home: home,
        fromCache: _fromCache,
        savedAt: _savedAt,
        pendingWrites: _pendingWrites,
        searchQuery: _searchQuery,
        watchSummary: _watchSummary,
        onSearchChanged: (value) => setState(() => _searchQuery = value),
      ),
    );
  }
}

class _HomeLoadedContent extends StatelessWidget {
  const _HomeLoadedContent({
    required this.name,
    required this.header,
    required this.home,
    this.fromCache = false,
    this.savedAt,
    this.pendingWrites = 0,
    this.watchSummary,
    required this.searchQuery,
    required this.onSearchChanged,
  });

  final String name;
  final Widget header;
  final HomeModel home;
  final bool fromCache;
  final DateTime? savedAt;
  final int pendingWrites;
  final WatchSummaryData? watchSummary;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final consistency = home.consistencyPercent.clamp(0, 100);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 120),
      children: [
        header,
        if (fromCache || pendingWrites > 0) ...[
          FitSenseOfflineNotice(
            fromCache: fromCache,
            savedAt: savedAt,
            pendingWrites: pendingWrites,
          ),
          const SizedBox(height: 16),
        ],
        Text(
          _greetingFor(DateTime.now(), l10n),
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 15),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -1),
        ),
        const SizedBox(height: 4),
        Text(
          AppFormatters.date(home.date),
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
        ),
        const SizedBox(height: 16),
        GlassSearchField(hint: l10n.searchHint, onChanged: onSearchChanged),
        const SizedBox(height: 20),
        if (searchQuery.trim().isEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.activityGoal(consistency),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        l10n.snapshot,
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: consistency / 100,
                      minHeight: 6,
                      backgroundColor: scheme.surfaceContainerHighest,
                      valueColor: const AlwaysStoppedAnimation(
                        FitSenseTheme.orange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _RoundMenu(),
          const SizedBox(height: 12),
          WearSummaryCard(
            summary:
                watchSummary ??
                WatchSummaryData(
                  heartRate: home.averageHeartRate > 0
                      ? home.averageHeartRate
                      : null,
                  calories: home.caloriesBurned > 0
                      ? home.caloriesBurned
                      : null,
                  activeMinutes: home.activeMinutes > 0
                      ? home.activeMinutes
                      : null,
                  weightKg: home.weightKg,
                  activeMinuteTarget: home.activeMinuteTarget,
                  calorieTarget: home.calorieTarget,
                ),
            onSyncTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HealthSyncScreen(),
              ),
            ),
            onStepsTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StandaloneTabScaffold(
                  title: l10n.activity,
                  child: const ActivityScreen(),
                ),
              ),
            ),
            onHeartRateTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HealthSummaryScreen(),
              ),
            ),
            onSleepTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SleepScreen(),
              ),
            ),
            onCaloriesTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StandaloneTabScaffold(
                  title: l10n.activity,
                  child: const ActivityScreen(),
                ),
              ),
            ),
            onDistanceTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StandaloneTabScaffold(
                  title: l10n.activity,
                  child: const ActivityScreen(),
                ),
              ),
            ),
            onSpo2Tap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HealthSummaryScreen(),
              ),
            ),
            onActiveMinutesTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StandaloneTabScaffold(
                  title: l10n.activity,
                  child: const ActivityScreen(),
                ),
              ),
            ),
            onWeightTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const BodyMetricsScreen(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FitSenseSectionHeader(
            title: l10n.yourMetrics,
            actionLabel: l10n.seeAll,
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StandaloneTabScaffold(
                  title: l10n.yourProgress,
                  child: const ProgressScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MetricStatCard(
                  icon: Icons.local_fire_department_outlined,
                  value: home.caloriesBurned.toStringAsFixed(0),
                  label: l10n.kcalBurned,
                  tint: const Color(0xFFFFE8D2),
                  square: true,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: MetricStatCard(
                  icon: Icons.favorite_border,
                  value: home.averageHeartRate == 0
                      ? '--'
                      : '${home.averageHeartRate}',
                  label: l10n.bpmAverage,
                  tint: const Color(0xFFFFE0E7),
                  square: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: MetricStatCard(
                  icon: Icons.directions_run_outlined,
                  value: '${home.activeMinutes}',
                  label: l10n.activeMinutes,
                  tint: const Color(0xFFE2F4FF),
                  square: true,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: MetricStatCard(
                  icon: Icons.flag_outlined,
                  value: '${home.completedWorkouts}',
                  label: l10n.workouts,
                  tint: const Color(0xFFE9FBC4),
                  square: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.yourProgress,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => StandaloneTabScaffold(
                              title: l10n.yourProgress,
                              child: const ProgressScreen(),
                            ),
                          ),
                        ),
                        child: Text(l10n.seeAll),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _SummaryLine(
                    icon: Icons.calendar_today_outlined,
                    text: '${home.activeDays}/7 ${l10n.activeDays}',
                  ),
                  _SummaryLine(
                    icon: Icons.fitness_center,
                    text: '${home.completedWorkouts} ${l10n.workouts}',
                  ),
                  _SummaryLine(
                    icon: Icons.favorite_border,
                    text: home.averageHeartRate == 0
                        ? l10n.noHealthData
                        : '${home.averageHeartRate} ${l10n.bpmAverage}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _DailyTargetsCard(home: home),
          const SizedBox(height: 8),
          _QuickActionsRow(),
          const SizedBox(height: 8),
          _BodyStreakCard(home: home),
          const SizedBox(height: 12),
          FitSenseSectionHeader(
            title: l10n.personalInsights,
            actionLabel: l10n.seeAll,
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const InsightsScreen()),
            ),
          ),
          const SizedBox(height: 10),
          if (home.insights.isEmpty)
            InsightCard(
              title: l10n.firstInsight,
              summary: l10n.completeWorkout,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const InsightsScreen(),
                  ),
                );
              },
            )
          else
            for (final item in home.insights.take(2)) ...[
              InsightCard(
                title: item.title,
                summary: item.summary,
                evidence: item.evidence.isEmpty
                    ? item.disclaimer
                    : item.evidence.join(' • '),
                priority: switch (item.priority) {
                  'high' => InsightPriority.high,
                  'low' => InsightPriority.low,
                  _ => InsightPriority.normal,
                },
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => _homeInsightDetail(context, item),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(Icons.favorite_border, color: scheme.error),
              title: Text(l10n.healthAndHeart),
              subtitle: Text(
                home.averageHeartRate == 0
                    ? l10n.noHealthData
                    : '${home.averageHeartRate} bpm ${l10n.bpmAverage}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const HealthSummaryScreen(),
                ),
              ),
            ),
          ),
        ] else
          _HomeSearchResults(query: searchQuery, home: home),
      ],
    );
  }
}

List<({IconData icon, String label, WidgetBuilder builder, Color color})>
_menuItems(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return [
    (
      icon: Icons.monitor_heart_outlined,
      label: titleCase(l10n.healthAssessment),
      builder: (_) => const HealthAssessmentScreen(),
      color: const Color(0xFFE5484D),
    ),
    (
      icon: Icons.sick_outlined,
      label: titleCase(l10n.symptomChecker),
      builder: (_) => const SymptomCheckerScreen(),
      color: const Color(0xFFF97316),
    ),
    (
      icon: Icons.restaurant_outlined,
      label: titleCase(l10n.nutrition),
      builder: (_) => const NutritionScreen(),
      color: const Color(0xFF16A34A),
    ),
    (
      icon: Icons.bedtime_outlined,
      label: titleCase(l10n.wellnessSleepTitle),
      builder: (_) => const SleepScreen(),
      color: const Color(0xFF4F46E5),
    ),
    (
      icon: Icons.self_improvement_outlined,
      label: titleCase(l10n.wellnessCalmTitle),
      builder: (_) => const CalmScreen(),
      color: const Color(0xFF0D9488),
    ),
    (
      icon: Icons.accessibility_new,
      label: titleCase(l10n.bodyMetrics),
      builder: (_) => const BodyMetricsScreen(),
      color: const Color(0xFF2563EB),
    ),
    (
      icon: Icons.flag_outlined,
      label: titleCase(l10n.goalsAndTargets),
      builder: (_) => const GoalsScreen(),
      color: const Color(0xFF7C3AED),
    ),
    (
      icon: Icons.auto_awesome_motion_outlined,
      label: titleCase(l10n.goalPlanProgramTitle),
      builder: (_) => const RecommendedGoalScreen(),
      color: const Color(0xFF6366F1),
    ),
    (
      icon: Icons.directions_run_outlined,
      label: titleCase(l10n.activity),
      builder: (_) => StandaloneTabScaffold(
        title: l10n.activity,
        child: const ActivityScreen(),
      ),
      color: const Color(0xFF0D9488),
    ),
    (
      icon: Icons.auto_awesome_outlined,
      label: titleCase(l10n.adaptiveGoalTitle),
      builder: (_) => const BodyAssessmentScreen(),
      color: const Color(0xFF4F46E5),
    ),
    (
      icon: Icons.insights_outlined,
      label: titleCase(l10n.yourProgress),
      builder: (_) => StandaloneTabScaffold(
        title: l10n.yourProgress,
        child: const ProgressScreen(),
      ),
      color: const Color(0xFFCA8A04),
    ),
    (
      icon: Icons.auto_awesome_outlined,
      label: titleCase(l10n.personalInsights),
      builder: (_) => const InsightsScreen(),
      color: const Color(0xFF0891B2),
    ),
    (
      icon: Icons.favorite_border,
      label: titleCase(l10n.healthMenu),
      builder: (_) => const HealthSummaryScreen(),
      color: const Color(0xFFDB2777),
    ),
    (
      icon: Icons.watch_outlined,
      label: titleCase(l10n.healthSync),
      builder: (_) => const HealthSyncScreen(),
      color: const Color(0xFF0EA5E9),
    ),
    (
      icon: Icons.settings_outlined,
      label: titleCase(l10n.settings),
      builder: (_) => const SettingsScreen(),
      color: const Color(0xFF475569),
    ),
  ];
}

class _RoundMenu extends StatelessWidget {
  const _RoundMenu();

  @override
  Widget build(BuildContext context) {
    final items = _menuItems(context);
    return SizedBox(
      height: 98,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final item = items[index];
          return SizedBox(
            width: 72,
            child: Column(
              children: [
                Material(
                  color: item.color.withValues(alpha: .14),
                  shape: CircleBorder(
                    side: BorderSide(color: item.color.withValues(alpha: .45)),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: item.builder)),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(item.icon, color: item.color, size: 22),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1.15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}



/// Progress toward the user's daily and weekly goals.
class _DailyTargetsCard extends StatelessWidget {
  const _DailyTargetsCard({required this.home});

  final HomeModel home;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = <Widget>[
      if (home.activeMinuteTarget > 0)
        _TargetRow(
          icon: Icons.directions_run_outlined,
          label: l10n.activeMinutes,
          value: home.activeMinutes.toDouble(),
          target: home.activeMinuteTarget.toDouble(),
          color: const Color(0xFF2563EB),
        ),
      if (home.calorieTarget > 0)
        _TargetRow(
          icon: Icons.restaurant_outlined,
          label: l10n.caloriesIntake,
          value: home.caloriesConsumed,
          target: home.calorieTarget.toDouble(),
          color: const Color(0xFF16A34A),
        ),
      if (home.weeklyWorkoutTarget > 0)
        _TargetRow(
          icon: Icons.fitness_center,
          label: l10n.workouts,
          value: home.completedWorkouts.toDouble(),
          target: home.weeklyWorkoutTarget.toDouble(),
          color: const Color(0xFFEA580C),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.dailyTargets,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.target,
    required this.color,
  });

  final IconData icon;
  final String label;
  final double value;
  final double target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = target <= 0 ? 0.0 : (value / target).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(label)),
            Text(
              '${value.round()} / ${target.round()}',
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            color: color,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}

/// Streak, latest body weight (with BMI), and the last completed workout.
class _BodyStreakCard extends StatelessWidget {
  const _BodyStreakCard({required this.home});

  final HomeModel home;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final bmi = home.bmi;
    final weight = home.weightKg;
    final lastWorkout = home.lastWorkoutAt;
    final title = home.lastWorkoutTitle;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.local_fire_department_outlined,
              color: scheme.tertiary,
            ),
            title: Text('${home.streakDays} ${l10n.dayStreak}'),
            subtitle: Text(l10n.streakHint),
          ),
          if (weight != null) ...[
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.monitor_weight_outlined,
                color: scheme.primary,
              ),
              title: Text('${weight.toStringAsFixed(1)} kg'),
              subtitle: Text(l10n.latestWeight),
              trailing: bmi == null
                  ? null
                  : Text('BMI ${bmi.toStringAsFixed(1)}'),
            ),
          ],
          if (title != null && title.isNotEmpty) ...[
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.fitness_center, color: scheme.primary),
              title: Text(title),
              subtitle: Text(l10n.lastWorkout),
              trailing: lastWorkout == null
                  ? null
                  : Text(AppFormatters.date(lastWorkout)),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live results for the home search: app features (menu destinations) and
/// personal insights, both filtered by the typed query.
class _HomeSearchResults extends StatelessWidget {
  const _HomeSearchResults({required this.query, required this.home});

  final String query;
  final HomeModel home;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final needle = query.trim().toLowerCase();
    final menu = [
      for (final item in _menuItems(context))
        if (item.label.toLowerCase().contains(needle)) item,
    ];
    final insights = [
      for (final insight in home.insights)
        if (insight.title.toLowerCase().contains(needle) ||
            insight.summary.toLowerCase().contains(needle))
          insight,
    ];
    if (menu.isEmpty && insights.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          l10n.searchNoResults(query.trim()),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (menu.isNotEmpty) ...[
          FitSenseSectionHeader(title: l10n.searchFeatures),
          const SizedBox(height: 10),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var index = 0; index < menu.length; index++) ...[
                  if (index > 0) const Divider(height: 1),
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: menu[index].color.withValues(alpha: .14),
                      child: Icon(
                        menu[index].icon,
                        color: menu[index].color,
                        size: 20,
                      ),
                    ),
                    title: Text(menu[index].label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: menu[index].builder),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (insights.isNotEmpty) ...[
          const SizedBox(height: 20),
          FitSenseSectionHeader(title: l10n.personalInsights),
          const SizedBox(height: 10),
          for (final insight in insights) ...[
            InsightCard(
              title: insight.title,
              summary: insight.summary,
              evidence: insight.evidence.isEmpty
                  ? insight.disclaimer
                  : insight.evidence.join(' • '),
              priority: switch (insight.priority) {
                'high' => InsightPriority.high,
                'low' => InsightPriority.low,
                _ => InsightPriority.normal,
              },
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => _homeInsightDetail(context, insight),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

/// Quick actions like Google Fit's "Track" shortcuts (log, sync, browse).
class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _QuickActionChip(
            icon: Icons.favorite_border,
            label: l10n.heartRateDetail,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const HealthSummaryScreen()),
            ),
          ),
          const SizedBox(width: 8),
          _QuickActionChip(
            icon: Icons.watch_outlined,
            label: l10n.healthSync,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const HealthSyncScreen()),
            ),
          ),
          const SizedBox(width: 8),
          _QuickActionChip(
            icon: Icons.accessibility_new,
            label: l10n.bodyMetrics,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const BodyMetricsScreen()),
            ),
          ),
          const SizedBox(width: 8),
          _QuickActionChip(
            icon: Icons.restaurant_outlined,
            label: l10n.nutrition,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const NutritionScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ActionChip(
      avatar: Icon(icon, size: 16, color: scheme.primary),
      label: Text(label),
      onPressed: onTap,
      side: BorderSide(color: scheme.outlineVariant),
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}

/// Brand header row at the top of the home tab. It lives inside the scroll
/// view, so it scrolls away with the content instead of staying pinned.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.avatarUrl,
    required this.hasNotifications,
    required this.onNotifications,
    required this.onAvatar,
  });

  final String? avatarUrl;
  final bool hasNotifications;
  final VoidCallback onNotifications;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.appName,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          IconButton(
            tooltip: l10n.notifications,
            onPressed: onNotifications,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (hasNotifications)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onAvatar,
            child: ProfileAvatar(
              avatarUrl: avatarUrl,
              radius: 12,
              fallbackIcon: Icons.person_outline,
            ),
          ),
        ],
      ),
    );
  }
}
