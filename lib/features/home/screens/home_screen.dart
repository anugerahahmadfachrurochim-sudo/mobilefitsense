import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/home/models/home_model.dart';
import 'package:mobile/data/models/api_failure.dart';
import 'package:mobile/data/models/async_controller.dart';
import 'package:mobile/data/models/cached_result.dart';
import 'package:mobile/bindings/app_bindings.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/localization/language_picker.dart';
import 'package:mobile/utils/theme/app_theme.dart';
import 'package:mobile/utils/theme/theme_picker.dart';
import 'package:mobile/features/progress/screens/progress_screen.dart';
import 'package:mobile/features/workout/screens/workout_screen.dart';
import 'package:mobile/features/activity/screens/activity_screen.dart';
import 'package:mobile/features/insights/screens/insights_screen.dart';
import 'package:mobile/features/health/screens/health_summary_screen.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/app_asset_image.dart';
import 'package:mobile/common/widgets/app_bottom_nav.dart';
import 'package:mobile/common/widgets/fit_sense_section_header.dart';
import 'package:mobile/common/widgets/insight_card.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/common/widgets/offline_notice.dart';

typedef HomeLoader = Future<HomeModel> Function();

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = (widget.user.displayName ?? l10n.appName).split(' ').first;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        title: Text(
          l10n.appName,
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.5),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: widget.user.photoURL == null
                  ? null
                  : NetworkImage(widget.user.photoURL!),
              child: widget.user.photoURL == null
                  ? const AppAssetImage('assets/logo/logo.png', size: 24)
                  : null,
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: Theme.of(context).brightness == Brightness.dark
                ? const [
                    Color(0xFF0A1222),
                    Color(0xFF14233B),
                    Color(0xFF0A1222),
                  ]
                : const [
                    Color(0xFFFFF3EC),
                    Color(0xFFF7F7F5),
                    Color(0xFFFFE9DD),
                  ],
          ),
        ),
        child: SafeArea(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              _HomeContent(
                name: name,
                loader: widget.homeLoader,
                cachedLoader: widget.cachedHomeLoader,
              ),
              const WorkoutScreen(),
              const ActivityScreen(),
              const ProgressScreen(),
              _ProfileContent(user: widget.user),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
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
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent({required this.name, this.loader, this.cachedLoader});

  final String name;
  final HomeLoader? loader;
  final CachedAsyncLoader<HomeModel>? cachedLoader;

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  HomeModel? _home;
  bool _loading = true;
  bool _error = false;
  bool _fromCache = false;
  DateTime? _savedAt;
  int _pendingWrites = 0;
  bool _started = false;
  CachedAsyncLoader<HomeModel>? _resolvedCachedLoader;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolvedCachedLoader =
        widget.cachedLoader ??
        (widget.loader == null
            ? AppBindingsScope.maybeOf(context)?.homeRepository.getHomeCached
            : null);
    if (!_started) {
      _started = true;
      _load();
    }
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
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 32),
        children: [
          Text(
            l10n.goodMorning,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.name} 👋',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1),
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
        home: home,
        fromCache: _fromCache,
        savedAt: _savedAt,
        pendingWrites: _pendingWrites,
      ),
    );
  }
}

class _HomeLoadedContent extends StatelessWidget {
  const _HomeLoadedContent({
    required this.name,
    required this.home,
    this.fromCache = false,
    this.savedAt,
    this.pendingWrites = 0,
  });

  final String name;
  final HomeModel home;
  final bool fromCache;
  final DateTime? savedAt;
  final int pendingWrites;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final consistency = home.consistencyPercent.clamp(0, 100);
    final insight = home.insights.isEmpty ? null : home.insights.first;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 32),
      children: [
        if (fromCache || pendingWrites > 0) ...[
          FitSenseOfflineNotice(
            fromCache: fromCache,
            savedAt: savedAt,
            pendingWrites: pendingWrites,
          ),
          const SizedBox(height: 16),
        ],
        Text(
          l10n.goodMorning,
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 15),
        ),
        const SizedBox(height: 4),
        Text(
          '$name 👋',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1),
        ),
        const SizedBox(height: 24),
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
                        fontWeight: FontWeight.w900,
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
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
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
        InsightCard(
          title: insight?.title ?? l10n.firstInsight,
          summary: insight?.summary ?? l10n.completeWorkout,
          evidence: insight == null
              ? null
              : insight.evidence.isEmpty
              ? insight.disclaimer
              : insight.evidence.join(' • '),
          priority: switch (insight?.priority) {
            'high' => InsightPriority.high,
            'low' => InsightPriority.low,
            _ => InsightPriority.normal,
          },
          actionLabel: l10n.seeAll,
          onAction: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const InsightsScreen()),
            );
          },
        ),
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
      ],
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          l10n.profile,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 28,
              backgroundImage: user.photoURL == null
                  ? null
                  : NetworkImage(user.photoURL!),
              child: user.photoURL == null
                  ? const Icon(Icons.person_outline)
                  : null,
            ),
            title: Text(
              user.displayName ?? l10n.appName,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(user.email ?? l10n.googleAccount),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: Text(l10n.appearance),
            subtitle: Text('${l10n.light}, ${l10n.night}, ${l10n.system}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showFitSenseThemePicker(context),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.translate_outlined),
            title: Text(l10n.language),
            subtitle: Text(l10n.isIndonesian ? l10n.indonesian : l10n.english),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showFitSenseLanguagePicker(context),
          ),
        ),
      ],
    );
  }
}
