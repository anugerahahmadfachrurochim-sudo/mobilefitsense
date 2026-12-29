import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:health/health.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../common/widgets/glass_card.dart';
import '../../../data/repositories/repository_support.dart';
import '../../../data/services/platform_health_service.dart';
import '../../../localization/app_localizations.dart';
import '../../health_intelligence/intelligence_labels.dart';
import '../activity_labels.dart';
import '../controllers/live_activity_controller.dart';
import '../models/activity_ml_models.dart';
import '../models/activity_models.dart';
import '../models/motion_models.dart';
import '../services/activity_ml_service.dart';
import '../services/tflite_motion_model_runner.dart';

class LiveActivityScreen extends StatefulWidget {
  const LiveActivityScreen({super.key});

  @override
  State<LiveActivityScreen> createState() => _LiveActivityScreenState();
}

class _LiveActivityScreenState extends State<LiveActivityScreen> {
  final _tracker = LiveActivityController();
  final _mapController = MapController();
  ActivityKind _kind = ActivityKind.running;
  int _lastFittedPoints = 0;
  bool _saving = false;
  ActivityMlPrediction? _prediction;
  OnDeviceActivityPrediction? _localPrediction;
  bool _predicting = false;
  DateTime _lastPredictionAt = DateTime.fromMillisecondsSinceEpoch(0);

  static const _outdoorWalkRun = [
    ActivityKind.walking,
    ActivityKind.outdoorWalking,
    ActivityKind.outdoorRunning,
    ActivityKind.nordicWalking,
    ActivityKind.hiking,
  ];
  static const _outdoorCycling = [
    ActivityKind.cycling,
    ActivityKind.roadCycling,
    ActivityKind.mountainBiking,
  ];
  static const _indoorWalkRun = [
    ActivityKind.indoorWalking,
    ActivityKind.indoorRunning,
    ActivityKind.elliptical,
    ActivityKind.stairStepper,
  ];

  bool _outdoor = true;

  bool _motionConfigured = false;

  @override
  void initState() {
    super.initState();
    _tracker.addListener(_refresh);
    _loadMotionModel();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motionConfigured) return;
    _motionConfigured = true;
    _tracker.configureFallbackPredictor(
      AppBindingsScope.maybeOf(context)?.motionPredictionRepository,
    );
  }

  Future<void> _loadMotionModel() async {
    try {
      final runner = await TfliteMotionModelRunner.load();
      if (!mounted) {
        runner.close();
        return;
      }
      _tracker.configureMotionModel(
        runner.run,
        disposeModel: runner.close,
      );
    } catch (_) {
      // The deterministic local classifier remains active when no model asset
      // has been shipped for the current build.
    }
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {
      _localPrediction = _tracker.motionPrediction;
    });
    _maybePredict();
  }

  /// Sends the live session to the backend ML service at most every 10 s.
  /// Failures keep the last successful prediction and retry on a later tick.
  Future<void> _maybePredict() async {
    final session = _tracker.session;
    if (session == null || _predicting) return;
    final now = DateTime.now();
    if (now.difference(_lastPredictionAt) < const Duration(seconds: 10)) {
      return;
    }
    final repository = AppBindingsScope.maybeOf(context)
        ?.healthIntelligenceRepository;
    if (repository == null) return;
    _lastPredictionAt = now;
    _predicting = true;
    try {
      final prediction = await ActivityMlService(repository: repository)
          .predict(
            session: session,
            locale: Localizations.localeOf(context).languageCode,
          );
      if (mounted) setState(() => _prediction = prediction);
    } catch (_) {
      // Keep the last successful prediction; the next tick retries.
    } finally {
      _predicting = false;
    }
  }

  double? get _predictedCalories => _prediction?.calories;

  String _intelligenceHeadline(AppLocalizations l10n) {
    final intensity = _prediction?.intensity;
    if (intensity == null && _localPrediction != null) {
      final tag = _localPrediction!.source == 'on_device'
          ? 'on-device'
          : _localPrediction!.source;
      return '${l10n.activity}: '
          '${activityKindLabel(_localPrediction!.kind, l10n)} ($tag)';
    }
    if (intensity == null) return l10n.intelligenceInsufficientData;
    return '${l10n.mlIntensity}: ${_intensityLabel(intensity, l10n)}';
  }

  String _intelligenceDetail(AppLocalizations l10n) {
    final prediction = _prediction;
    if (prediction == null && _localPrediction != null) {
      final label = _localPrediction!.source == 'on_device'
          ? 'On-device'
          : _localPrediction!.source;
      return '$label · '
          '${(_localPrediction!.confidence * 100).round()}% confidence';
    }
    if (prediction == null) return l10n.intelligenceInsufficientData;
    final parts = <String>[
      '${l10n.intelligenceConfidence} ${(prediction.confidence * 100).round()}%',
      '${l10n.intelligenceDataQuality} '
          '${intelligenceQualityLabel(l10n, prediction.dataQuality)}',
    ];
    final calories = prediction.calories;
    if (calories != null) {
      parts.add('${l10n.calories}: ${calories.round()} ${l10n.kcalUnit}');
    }
    final recommendation = prediction.recommendation;
    if (recommendation != null && recommendation.isNotEmpty) {
      parts.add(recommendation);
    }
    return parts.join(' ┬╖ ');
  }

  @override
  void dispose() {
    _tracker.removeListener(_refresh);
    _tracker.dispose();
    super.dispose();
  }

  Widget _groupHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _activityTile(ActivityKind kind, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: () => setState(() => _kind = kind),
      leading: Icon(
        _kind == kind
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked,
        color: _kind == kind ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Text(activityKindLabel(kind, l10n)),
      trailing: CircleAvatar(
        backgroundColor: scheme.surfaceContainerHighest,
        child: Icon(activityKindIcon(kind)),
      ),
    );
  }

  String _duration(Duration duration) {
    final h = duration.inHours.toString().padLeft(2, '0');
    final m = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final s = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _intensityLabel(String intensity, AppLocalizations l10n) =>
      switch (intensity) {
        'high' || 'vigorous' => l10n.intensityHigh,
        'moderate' => l10n.intensityModerate,
        'light' || 'low' => l10n.intensityLight,
        _ => l10n.intelligenceInsufficientData,
      };

  Future<void> _finish() async {
    if (_saving) return;
    final stopped = _tracker.stop();
    if (stopped == null) return;
    final predicted = _predictedCalories;
    await _save(
      predicted == null
          ? stopped
          : ActivityLogInput(
              kind: stopped.kind,
              title: stopped.title,
              startedAt: stopped.startedAt,
              durationMinutes: stopped.durationMinutes,
              calories: predicted,
              averageHeartRate: stopped.averageHeartRate,
              distanceMeters: stopped.distanceMeters,
              elevationGainMeters: stopped.elevationGainMeters,
              route: stopped.route,
            ),
    );
  }

  Future<void> _save(ActivityLogInput input) async {
    final l10n = AppLocalizations.of(context);
    final repository = AppBindingsScope.maybeOf(context)?.activityRepository;
    var saved = true;
    var queued = false;
    if (repository != null) {
      setState(() => _saving = true);
      try {
        await repository.logActivity(input);
      } on QueuedWriteException {
        // Stored on the device and synced later: still a successful save.
        queued = true;
      } catch (_) {
        saved = false;
      } finally {
        if (mounted) setState(() => _saving = false);
      }
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (saved) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(queued ? l10n.changesQueued : l10n.activitySaved),
        ),
      );
      unawaited(_writeToPlatformHealth(input));
      Navigator.of(context).pop(true);
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.activitySaveFailed),
        action: SnackBarAction(
          label: l10n.retry,
          onPressed: () => _save(input),
        ),
      ),
    );
  }

  /// Best effort: mirror the finished activity into Health Connect / HealthKit
  /// so it appears in the OS health app and on synced smartwatches.
  Future<void> _writeToPlatformHealth(ActivityLogInput input) async {
    try {
      await PlatformHealthService().writeWorkout(
        activityType: _healthWorkoutType(input.kind),
        start: input.startedAt,
        end: DateTime.now(),
        title: input.title,
        calories: input.calories,
        distanceMeters: input.distanceMeters,
      );
    } catch (_) {
      // Missing permissions or an unsupported type must never block saving.
    }
  }

  static HealthWorkoutActivityType _healthWorkoutType(ActivityKind kind) =>
      switch (kind) {
        ActivityKind.walking ||
        ActivityKind.outdoorWalking ||
        ActivityKind.nordicWalking ||
        ActivityKind.hiking ||
        ActivityKind.indoorWalking => HealthWorkoutActivityType.WALKING,
        ActivityKind.jogging ||
        ActivityKind.running ||
        ActivityKind.outdoorRunning ||
        ActivityKind.indoorRunning => HealthWorkoutActivityType.RUNNING,
        ActivityKind.cycling ||
        ActivityKind.roadCycling ||
        ActivityKind.mountainBiking => HealthWorkoutActivityType.BIKING,
        ActivityKind.elliptical ||
        ActivityKind.stairStepper => HealthWorkoutActivityType.OTHER,
        ActivityKind.swimming => HealthWorkoutActivityType.SWIMMING_POOL,
        ActivityKind.yoga => HealthWorkoutActivityType.YOGA,
        ActivityKind.fitness ||
        ActivityKind.gym ||
        ActivityKind.strength ||
        ActivityKind.homeWorkout ||
        ActivityKind.workout =>
          HealthWorkoutActivityType.FUNCTIONAL_STRENGTH_TRAINING,
        ActivityKind.other => HealthWorkoutActivityType.OTHER,
      };

  void _fitRoute(List<LatLng> points) {
    if (points.length < 2) return;
    final shouldFit =
        _lastFittedPoints == 0 || points.length - _lastFittedPoints >= 20;
    if (!shouldFit) return;
    _lastFittedPoints = points.length;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || points.length < 2) return;
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: const EdgeInsets.all(36),
          maxZoom: 17,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = _tracker.session;
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.activity))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: session == null
            ? _startView(l10n)
            : _trackingView(session, l10n),
      ),
    );
  }

  Widget _startView(AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Text(
          l10n.chooseSport,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, label: Text(l10n.groupOutdoor)),
            ButtonSegment(value: false, label: Text(l10n.groupIndoor)),
          ],
          selected: {_outdoor},
          onSelectionChanged: (selection) {
            setState(() {
              _outdoor = selection.first;
              final available = _outdoor
                  ? [..._outdoorWalkRun, ..._outdoorCycling]
                  : _indoorWalkRun;
              if (!available.contains(_kind)) _kind = available.first;
            });
          },
        ),
        const SizedBox(height: 16),
        _groupHeader(l10n.groupWalkRun),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final kind in _outdoor ? _outdoorWalkRun : _indoorWalkRun)
                _activityTile(kind, l10n),
            ],
          ),
        ),
        if (_outdoor) ...[
          _groupHeader(l10n.groupCycling),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final kind in _outdoorCycling)
                  _activityTile(kind, l10n),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        GlassCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.startActivity,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              for (final item in _kind.isOutdoor
                  ? [
                      l10n.liveGpsFeature,
                      l10n.openStreetMapFeature,
                      l10n.routeLineFeature,
                      '${l10n.distance}: ${l10n.distanceMeters} / ${l10n.distanceKilometers}',
                      '${l10n.pace} ┬╖ ${l10n.speed} ┬╖ ${l10n.elevation}',
                      '${l10n.calories} ┬╖ ${l10n.heartRate} ┬╖ GPS',
                    ]
                  : [
                      l10n.duration,
                      '${l10n.pace} ┬╖ ${l10n.speed}',
                      '${l10n.calories} ┬╖ ${l10n.heartRate}',
                      l10n.mlIntensity,
                    ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, size: 16, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _tracker.start(_kind),
          icon: const Icon(Icons.play_arrow),
          label: Text(l10n.startActivity),
        ),
      ],
    );
  }

  Widget _trackingView(LiveActivitySession session, AppLocalizations l10n) {
    final points = session.route
        .map((point) => LatLng(point['latitude']!, point['longitude']!))
        .toList(growable: false);
    _fitRoute(points);
    return Column(
      children: [
        if (session.kind.isOutdoor) ...[
        SizedBox(
          height: 250,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: points.isEmpty
                    ? const LatLng(-6.2, 106.816)
                    : points.last,
                initialZoom: 15,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.fitsense.mobile',
                ),
                if (points.length > 1)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: points,
                        strokeWidth: 10,
                        color: Colors.black.withValues(alpha: .18),
                      ),
                      Polyline(
                        points: points,
                        strokeWidth: 6,
                        color: const Color(0xFFFF6B2C),
                        borderStrokeWidth: 2,
                        borderColor: Colors.white,
                      ),
                    ],
                  ),
                if (points.isNotEmpty)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: points.first,
                        width: 34,
                        height: 34,
                        child: _pin(Colors.green, Icons.flag),
                      ),
                      if (points.length > 1)
                        Marker(
                          point: points.last,
                          width: 34,
                          height: 34,
                          child: _pin(
                            const Color(0xFFFF6B2C),
                            Icons.navigation,
                          ),
                        ),
                      for (
                        var index = 0;
                        index < session.splits.length;
                        index++
                      )
                        if (_splitPoint(points, session.splits.length, index)
                            case final point?)
                          Marker(
                            point: point,
                            width: 44,
                            height: 22,
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFFF6B2C),
                                ),
                              ),
                              child: Text(
                                '${index + 1} km',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                    ],
                  ),
                const Align(
                  alignment: Alignment.bottomRight,
                  child: ColoredBox(
                    color: Colors.white70,
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: Text(
                        '┬⌐ OpenStreetMap contributors',
                        style: TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                activityKindLabel(session.kind, l10n),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            session.kind.isOutdoor ? _gpsChip(l10n) : _indoorChip(l10n),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          _duration(session.elapsed),
          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: session.kind.isOutdoor
                    ? [
                        _metric(l10n.distance, session.distanceLabel),
                        _metric(l10n.pace, session.paceLabel),
                        _metric(l10n.averageSpeed, session.speedLabel),
                        _metric(l10n.maxSpeed, session.maxSpeedLabel),
                        _metric(l10n.elevation, session.elevationGainLabel),
                        _metric(
                          l10n.calories,
                          '${session.calories.round()} ${l10n.kcalUnit}',
                        ),
                      ]
                    : [
                        _metric(
                          l10n.calories,
                          '${session.calories.round()} ${l10n.kcalUnit}',
                        ),
                        _metric(
                          l10n.duration,
                          '${session.elapsed.inMinutes} ${l10n.minutes}',
                        ),
                      ],
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(12),
                radius: 18,
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_graph,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _intelligenceHeadline(l10n),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            _intelligenceDetail(l10n),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_predicting)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: session.isPaused ? _tracker.resume : _tracker.pause,
                icon: Icon(session.isPaused ? Icons.play_arrow : Icons.pause),
                label: Text(session.isPaused ? l10n.resume : l10n.pause),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _saving ? null : _finish,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.stop),
                label: Text(l10n.finish),
              ),
            ),
          ],
        ),
      ],
    );
  }

  LatLng? _splitPoint(List<LatLng> points, int splits, int index) {
    if (points.length < 2 || splits == 0) return null;
    final position = (points.length * (index + 1) / (splits + 1)).round();
    return points[position.clamp(0, points.length - 1)];
  }

  Widget _pin(Color color, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }

  Widget _gpsChip(AppLocalizations l10n) {
    final status = _tracker.gpsStatus;
    final label = switch (status) {
      'ready' => l10n.gpsReady,
      'permission_denied' => l10n.gpsPermissionDenied,
      'service_disabled' => l10n.gpsServiceDisabled,
      'unavailable' => l10n.gpsUnavailable,
      _ => l10n.gpsSearching,
    };
    final color = status == 'ready'
        ? Colors.green
        : Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.gps_fixed, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _indoorChip(AppLocalizations l10n) {
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.home_outlined, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            l10n.groupIndoor,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value) {
    final width = (MediaQuery.sizeOf(context).width - 40 - 20) / 3;
    return SizedBox(
      width: width,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        radius: 16,
        blur: 12,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
