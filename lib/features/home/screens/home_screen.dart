import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/home/models/home_model.dart';
import 'package:mobile/data/models/api_failure.dart';
import 'package:mobile/data/models/async_controller.dart';
import 'package:mobile/data/models/cached_result.dart';
import 'package:mobile/bindings/app_bindings.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/theme/app_theme.dart';
import 'package:mobile/features/personalization/screens/profile_screen.dart';
import 'package:mobile/features/personalization/screens/edit_profile/edit_profile_screen.dart';
import 'package:mobile/features/personalization/screens/settings/settings_screen.dart';
import 'package:mobile/features/progress/screens/progress_screen.dart';
import 'package:mobile/features/fitness/screens/fitness_screen.dart';
import 'package:mobile/features/gym/screens/gym_screen.dart';
import 'package:mobile/features/workout/screens/workout_screen.dart';
import 'package:mobile/features/activity/screens/activity_screen.dart';
import 'package:mobile/features/body_metrics/screens/body_metrics_screen.dart';
import 'package:mobile/features/goals/screens/goals_screen.dart';
import 'package:mobile/features/health_intelligence/screens/health_assessment_screen.dart';
import 'package:mobile/features/health_intelligence/screens/symptom_checker_screen.dart';
import 'package:mobile/features/nutrition/screens/nutrition_screen.dart';
import 'package:mobile/features/insights/screens/insights_screen.dart';
import 'package:mobile/features/health/screens/health_summary_screen.dart';
import 'package:mobile/features/health/screens/health_sync_screen.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/app_card.dart';
import 'package:mobile/common/widgets/app_asset_image.dart';
import 'package:mobile/common/widgets/app_bottom_nav.dart';
import 'package:mobile/common/widgets/fit_sense_section_header.dart';
import 'package:mobile/common/widgets/glass_search_field.dart';
import 'package:mobile/common/widgets/insight_card.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/common/widgets/offline_notice.dart';
import 'package:mobile/common/widgets/profile_avatar.dart';
import 'package:mobile/common/widgets/progress_ring.dart';
import 'package:mobile/common/widgets/standalone_tab_scaffold.dart';
import 'package:mobile/data/models/account_identity.dart';
import 'package:mobile/data/services/auth_service.dart';
import 'package:mobile/data/services/device_settings_service.dart';
import 'package:mobile/data/services/saved_accounts_service.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';
import 'package:mobile/data/repositories/notification_repository.dart';
import 'package:mobile/features/notifications/models/app_notification.dart';
import 'package:mobile/features/notifications/screens/notification_detail_screen.dart';
import 'package:mobile/features/notifications/screens/notifications_screen.dart';
import 'package:mobile/common/widgets/notification_banner.dart';

typedef HomeLoader = Future<HomeModel> Function();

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

  DateTime? _lastAvatarTap;

  /// One tap on the avatar opens the account sheet; a double tap switches
  /// account instead. The sheet is delayed briefly to tell them apart.
  void _onNavSelected(int index) {
    if (index != _profileIndex) {
      setState(() => _selectedIndex = index);
      return;
    }
    final now = DateTime.now();
    final last = _lastAvatarTap;
    if (last != null &&
        now.difference(last) < const Duration(milliseconds: 300)) {
      _lastAvatarTap = null;
      _signInAnotherAccount();
      return;
    }
    _lastAvatarTap = now;
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      if (!mounted || _lastAvatarTap != now) return;
      _lastAvatarTap = null;
      _showAccountSheet();
    });
  }

  /// Firebase sometimes has no email on the user; the backend profile does.
  Future<String> _resolveAccountEmail() async {
    final direct = AccountIdentity.email(widget.user).trim();
    if (direct.isNotEmpty) return direct;
    final service = AppBindingsScope.maybeOf(context)?.profileService;
    if (service == null) return '';
    try {
      // Never let a slow backend hide the sheet: one second at most.
      final result = await service
          .getProfileCached()
          .timeout(const Duration(seconds: 1));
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
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.accountSheetTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: ProfileAvatar(
                  avatarUrl: _resolvedAvatar,
                  radius: 20,
                  fallbackIcon: Icons.person_outline,
                ),
                title: Text(
                  name.isNotEmpty
                      ? name
                      : (email.isEmpty ? l10n.appName : email),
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
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'add') {
      await _addGoogleAccount();
    } else {
      await _signInAnotherAccount();
    }
  }

  /// Opens Android's Google account screen instead of a browser tab.
  Future<void> _addGoogleAccount() async {
    final opened = await const DeviceSettingsService().addGoogleAccount();
    if (!mounted || opened) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.addGoogleAccountFailed)),
    );
  }

  /// Runs the Google account picker again and moves the app to the chosen
  /// account, so adding and switching use the same real flow.
  Future<void> _signInAnotherAccount() async {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    final authService = bindings?.authService ?? AuthService();
    try {
      // Device Google UI only: no browser tab.
      final account = await authService.signInWithGoogleAccount();
      final user = account.credential.user;
      if (user == null || !mounted) return;
      await SavedAccountsService().add(
        SavedAccount(
          uid: user.uid,
          email: account.email ?? user.email ?? '',
          displayName: account.displayName ?? user.displayName ?? '',
          photoUrl: account.photoUrl ?? user.photoURL ?? '',
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => HomeScreen(user: user)),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.loginFailed)));
    }
  }

  Future<void> _loadNotifications() async {
    final NotificationRepository? repository = AppBindingsScope.maybeOf(context)
        ?.notificationRepository;
    if (repository == null) return;
    try {
      final feed = await repository.list(unreadOnly: true);
      if (mounted) setState(() => _notifications = feed.items);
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
                const WorkoutScreen(),
                const ActivityScreen(),
                const ProgressScreen(),
                ProfileScreen(
                  user: widget.user,
                  onAvatarChanged: (avatar) =>
                      setState(() => _avatarUrl = avatar),
                ),
              ],
            ),
            if (_notifications.isNotEmpty && !_bannerDismissed)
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
        items: [
          AppBottomNavItem(
            icon: Icons.grid_view_outlined,
            selectedIcon: Icons.grid_view,
            label: l10n.today,
          ),
          AppBottomNavItem(
            icon: Icons.fitness_center_outlined,
            selectedIcon: Icons.fitness_center,
            label: l10n.workouts,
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
  HomeModel? _home;
  bool _loading = true;
  bool _error = false;
  bool _fromCache = false;
  DateTime? _savedAt;
  int _pendingWrites = 0;
  CachedAsyncLoader<HomeModel>? _resolvedCachedLoader;
  String _searchQuery = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolvedCachedLoader =
        widget.cachedLoader ??
        (widget.loader == null
            ? AppBindingsScope.maybeOf(context)?.homeRepository.getHomeCached
            : null);
    if (!shouldReloadForLocale(context)) return;
    _load();
  }

  Future<void> _load() async {
    final loader = widget.loader;
    final cachedLoader = _resolvedCachedLoader;
    if (loader == null && cachedLoader == null) {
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
    try {
      final result = loader != null
          ? CachedResult(data: await loader())
          : await cachedLoader!();
      if (!mounted) return;
      setState(() {
        _home = result.data;
        _fromCache = result.fromCache;
        _savedAt = result.savedAt;
        _pendingWrites = result.pendingWrites;
        _loading = false;
      });
    } on ApiFailure {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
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
    required this.searchQuery,
    required this.onSearchChanged,
  });

  final String name;
  final Widget header;
  final HomeModel home;
  final bool fromCache;
  final DateTime? savedAt;
  final int pendingWrites;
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
          const _RoundMenu(),
          const SizedBox(height: 20),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [FitSenseTheme.orange, Color(0xFFFF9A5C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AppPhoto(
                    'assets/images/photos/home_hero.jpg',
                    radius: 0,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          FitSenseTheme.orange.withValues(alpha: .94),
                          FitSenseTheme.orange.withValues(alpha: .35),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.snapshot,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .9),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.smallSteps,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          height: 1.08,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 22),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: consistency / 100,
                          minHeight: 9,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation(
                            Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.activityGoal(consistency),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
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
                  tint: Color(0xFFFFE8D2),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: MetricStatCard(
                  icon: Icons.favorite_border,
                  value: home.averageHeartRate == 0
                      ? '--'
                      : '${home.averageHeartRate}',
                  label: l10n.bpmAverage,
                  tint: Color(0xFFFFE0E7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricStatCard(
                  icon: Icons.directions_run_outlined,
                  value: '${home.activeMinutes}',
                  label: l10n.activeMinutes,
                  tint: Color(0xFFE2F4FF),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: MetricStatCard(
                  icon: Icons.flag_outlined,
                  value: '${home.completedWorkouts}',
                  label: l10n.workouts,
                  tint: Color(0xFFE9FBC4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  ProgressRing(
                    value: consistency / 100,
                    centerLabel: '$consistency%',
                    caption: l10n.consistency,
                    size: 104,
                    strokeWidth: 10,
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.yourProgress,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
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
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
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
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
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
              actionLabel: l10n.seeAll,
              onAction: () {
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
                actionLabel: l10n.viewDetail,
                onAction: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const InsightsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 16),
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
      label: l10n.healthAssessment,
      builder: (_) => const HealthAssessmentScreen(),
      color: const Color(0xFFE5484D),
    ),
    (
      icon: Icons.sick_outlined,
      label: l10n.symptomChecker,
      builder: (_) => const SymptomCheckerScreen(),
      color: const Color(0xFFF97316),
    ),
    (
      icon: Icons.restaurant_outlined,
      label: l10n.nutrition,
      builder: (_) => const NutritionScreen(),
      color: const Color(0xFF16A34A),
    ),
    (
      icon: Icons.accessibility_new,
      label: l10n.bodyMetrics,
      builder: (_) => const BodyMetricsScreen(),
      color: const Color(0xFF2563EB),
    ),
    (
      icon: Icons.flag_outlined,
      label: l10n.goalsAndTargets,
      builder: (_) => const GoalsScreen(),
      color: const Color(0xFF7C3AED),
    ),
    (
      icon: Icons.directions_run_outlined,
      label: l10n.activity,
      builder: (_) => StandaloneTabScaffold(
        title: l10n.activity,
        child: const ActivityScreen(),
      ),
      color: const Color(0xFF0D9488),
    ),
    (
      icon: Icons.fitness_center_outlined,
      label: l10n.workoutsTitle,
      builder: (_) => StandaloneTabScaffold(
        title: l10n.workoutsTitle,
        child: const WorkoutScreen(),
      ),
      color: const Color(0xFF4F46E5),
    ),
    (
      icon: Icons.sports_gymnastics,
      label: l10n.gymTitle,
      builder: (_) =>
          StandaloneTabScaffold(title: l10n.gymTitle, child: const GymScreen()),
      color: const Color(0xFF7C3AED),
    ),
    (
      icon: Icons.self_improvement,
      label: l10n.fitnessTitle,
      builder: (_) => StandaloneTabScaffold(
        title: l10n.fitnessTitle,
        child: const FitnessScreen(),
      ),
      color: const Color(0xFFDB2777),
    ),
    (
      icon: Icons.insights_outlined,
      label: l10n.yourProgress,
      builder: (_) => StandaloneTabScaffold(
        title: l10n.yourProgress,
        child: const ProgressScreen(),
      ),
      color: const Color(0xFFCA8A04),
    ),
    (
      icon: Icons.auto_awesome_outlined,
      label: l10n.personalInsights,
      builder: (_) => const InsightsScreen(),
      color: const Color(0xFF0891B2),
    ),
    (
      icon: Icons.favorite_border,
      label: l10n.healthMenu,
      builder: (_) => const HealthSummaryScreen(),
      color: const Color(0xFFDB2777),
    ),
    (
      icon: Icons.watch_outlined,
      label: l10n.healthSync,
      builder: (_) => const HealthSyncScreen(),
      color: const Color(0xFF0EA5E9),
    ),
    (
      icon: Icons.settings_outlined,
      label: l10n.settings,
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
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 4),
        itemBuilder: (context, index) {
          final item = items[index];
          return SizedBox(
            width: 56,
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
              actionLabel: l10n.viewDetail,
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const InsightsScreen()),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ],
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
