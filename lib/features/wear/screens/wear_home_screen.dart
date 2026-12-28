import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/services/wear_device_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../home/models/home_model.dart';
import '../services/wear_local_store.dart';
import '../wear_mode_scope.dart';
import '../wear_scaffold.dart';
import '../widgets/wear_activity_rings.dart';
import 'wear_health_screen.dart';
import 'wear_heart_rate_screen.dart';
import 'wear_settings_screen.dart';
import 'wear_workout_picker_screen.dart';

/// Main dashboard rendered when FitSense runs on a Wear OS watch.
///
/// Inspired by Google Fit and watchOS Activity rings so users can read
/// daily movement, calories, steps, and heart rate at a single glance.
class WearHomeScreen extends StatefulWidget {
  const WearHomeScreen({super.key, this.localStore});

  final WearLocalStore? localStore;

  @override
  State<WearHomeScreen> createState() => _WearHomeScreenState();
}

class _WearHomeScreenState extends State<WearHomeScreen> {
  static const int _defaultCalorieTarget = 500;
  static const int _defaultStepTarget = 8000;

  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();
  HomeModel? _home;
  Map<String, dynamic>? _companionSummary;
  WearLocalSummary _local = const WearLocalSummary();
  StreamSubscription<WearStepReading>? _stepSub;
  StreamSubscription<String>? _wearChangesSub;
  int _liveSteps = 0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
      _startStepStream();
      _listenCompanionChanges();
    });
  }

  void _listenCompanionChanges() {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    _wearChangesSub?.cancel();
    _wearChangesSub = bindings.wearSyncRepository.bridge.changes().listen(
      (path) {
        if (!mounted) return;
        if (path == '/fitsense/state/summary' ||
            path == '/fitsense/state/session') {
          _load();
        }
      },
      onError: (_) {
        // Optional live Data Layer listener.
      },
    );
  }

  @override
  void dispose() {
    _wearChangesSub?.cancel();
    _stepSub?.cancel();
    super.dispose();
  }

  Future<void> _startStepStream() async {
    final service =
        WearModeScope.maybeOf(context)?.deviceService ??
        const WearDeviceService();
    try {
      final info = await service.getDeviceInfo();
      if (!info.hasStepCounter || !mounted) return;
      final granted = await service.checkActivityPermission();
      if (!granted || !mounted) return;
      _stepSub?.cancel();
      _stepSub = service.stepsStream().listen(
        (reading) {
          if (!mounted) return;
          setState(() => _liveSteps = reading.delta);
        },
        onError: (_) {
          // Step stream is optional; home summary remains usable.
        },
      );
    } catch (_) {
      // Optional hardware sensor.
    }
  }

  User? _currentUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    if (_loading) return;
    final bindings = AppBindingsScope.maybeOf(context);
    setState(() => _loading = true);
    try {
      final local = await _localStore.loadSummary();
      HomeModel? home;
      Map<String, dynamic>? companionSummary;
      final user = _currentUser();
      if (bindings != null && user != null) {
        try {
          final cached = await bindings.homeRepository.getHomeCached();
          home = cached.data;
        } catch (_) {
          // Offline or no cached home; keep showing local/companion metrics.
        }
      }
      if (home == null && bindings != null) {
        try {
          companionSummary = await bindings.wearSyncRepository.readSummary();
        } catch (_) {
          // Companion Data Layer summary is optional.
        }
      }
      if (!mounted) return;
      setState(() {
        _local = local;
        _home = home;
        _companionSummary = companionSummary;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final home = _home;
    final companion = _companionSummary;
    final baseActiveMinutes =
        home?.activeMinutes ?? (companion?['activeMinutes'] as num?)?.toInt() ?? 0;
    final activeMinutes =
        baseActiveMinutes +
        (_local.pendingCount > 0 ? _local.activeMinutes : 0);
    final activeTarget =
        (home?.activeMinuteTarget ??
                (companion?['activeMinuteTarget'] as num?)?.toInt() ??
                30)
            .clamp(1, 999);
    final baseCalories =
        home?.caloriesBurned ??
        (companion?['caloriesBurned'] as num?)?.toDouble() ??
        0.0;
    final calories =
        baseCalories +
        (_local.pendingCount > 0 ? _local.caloriesBurned : 0);
    final companionBpm = (companion?['averageHeartRate'] as num?)?.toInt();
    final bpm = home != null && home.averageHeartRate > 0
        ? home.averageHeartRate
        : (companionBpm != null && companionBpm > 0
              ? companionBpm
              : _local.lastHeartRate);
    final streak =
        home?.streakDays ?? (companion?['streakDays'] as num?)?.toInt() ?? 0;
    final steps = _liveSteps;
    final activeProgress = (activeMinutes / activeTarget).clamp(0.0, 1.0);
    final caloriesProgress = (calories / _defaultCalorieTarget).clamp(0.0, 1.0);
    final stepsProgress = (steps / _defaultStepTarget).clamp(0.0, 1.0);
    final user = _currentUser();

    return WearScaffold(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo/logo-foreground.png',
              width: 20,
              height: 20,
            ),
            const SizedBox(width: 6),
            Text(
              l10n.appName,
              style: const TextStyle(
                color: FitSenseTheme.lime,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          l10n.wearToday,
          textAlign: TextAlign.center,
          style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _load,
          child: Center(
            child: WearActivityRings(
              activeMinutesProgress: activeProgress,
              caloriesProgress: caloriesProgress,
              stepsProgress: stepsProgress,
              size: 112,
              strokeWidth: 8.5,
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$activeMinutes',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    '/$activeTarget min',
                    style: const TextStyle(
                      color: FitSenseTheme.muted,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            _RingDot(
              color: WearActivityRings.activeMinutesColor,
              label: l10n.wearRingMove,
            ),
            _RingDot(
              color: WearActivityRings.caloriesColor,
              label: l10n.wearRingCalories,
            ),
            _RingDot(
              color: WearActivityRings.stepsColor,
              label: l10n.wearRingSteps,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: WearCard(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Column(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: FitSenseTheme.orange,
                      size: 15,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${calories.round()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'kcal',
                      style: TextStyle(
                        color: FitSenseTheme.muted,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: WearCard(
                onTap: () => _open(const WearHeartRateScreen()),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Column(
                  children: [
                    const Icon(
                      Icons.favorite,
                      color: Color(0xFFFF453A),
                      size: 15,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bpm == null ? '--' : '$bpm',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'bpm',
                      style: TextStyle(
                        color: FitSenseTheme.muted,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: WearCard(
                onTap: () => _open(const WearHealthScreen()),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Column(
                  children: [
                    const Icon(
                      Icons.directions_walk,
                      color: WearActivityRings.stepsColor,
                      size: 15,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$steps',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.wearSteps,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: FitSenseTheme.muted,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (streak > 0) ...[
          const SizedBox(height: 6),
          WearCard(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.bolt,
                  color: FitSenseTheme.lime,
                  size: 15,
                ),
                const SizedBox(width: 4),
                Text(
                  '$streak ${l10n.wearDays}',
                  style: const TextStyle(
                    color: FitSenseTheme.lime,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        WearActionButton(
          label: l10n.wearStartWorkout,
          icon: Icons.directions_run,
          onPressed: () => _open(const WearWorkoutPickerScreen()),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearMeasureHr,
          icon: Icons.favorite_outline,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white,
          onPressed: () => _open(const WearHeartRateScreen()),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearBodyHealth,
          icon: Icons.monitor_heart_outlined,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: FitSenseTheme.lime,
          onPressed: () => _open(const WearHealthScreen()),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearSettings,
          icon: Icons.settings_outlined,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white70,
          onPressed: () => _open(const WearSettingsScreen()),
        ),
        if (_local.pendingCount > 0) ...[
          const SizedBox(height: 8),
          Text(
            l10n.wearSyncPending(_local.pendingCount),
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.orange, fontSize: 10),
          ),
        ] else if (user == null) ...[
          const SizedBox(height: 8),
          Text(
            l10n.wearSignedOutHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
          ),
        ],
      ],
    );
  }
}

class _RingDot extends StatelessWidget {
  const _RingDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            color: FitSenseTheme.muted,
            fontSize: 9,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
