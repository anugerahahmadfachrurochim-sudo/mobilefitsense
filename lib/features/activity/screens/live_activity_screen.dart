import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../common/widgets/glass_card.dart';
import '../../../data/repositories/repository_support.dart';
import '../../../localization/app_localizations.dart';
import '../controllers/live_activity_controller.dart';
import '../models/activity_models.dart';
import '../services/activity_ml_service.dart';

class LiveActivityScreen extends StatefulWidget {
  const LiveActivityScreen({super.key});

  @override
  State<LiveActivityScreen> createState() => _LiveActivityScreenState();
}

class _LiveActivityScreenState extends State<LiveActivityScreen> {
  final _tracker = LiveActivityController();
  final _ml = const ActivityMlService();
  final _mapController = MapController();
  ActivityKind _kind = ActivityKind.running;
  int _lastFittedPoints = 0;
  bool _saving = false;

  static const _kinds = [
    ActivityKind.walking,
    ActivityKind.outdoorWalking,
    ActivityKind.jogging,
    ActivityKind.running,
    ActivityKind.outdoorRunning,
    ActivityKind.cycling,
    ActivityKind.fitness,
    ActivityKind.gym,
    ActivityKind.workout,
  ];

  @override
  void initState() {
    super.initState();
    _tracker.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tracker.removeListener(_refresh);
    _tracker.dispose();
    super.dispose();
  }

  String _label(ActivityKind kind, AppLocalizations l10n) => switch (kind) {
    ActivityKind.walking => l10n.walking,
    ActivityKind.outdoorWalking => l10n.outdoorWalking,
    ActivityKind.jogging => l10n.jogging,
    ActivityKind.running => l10n.running,
    ActivityKind.outdoorRunning => l10n.outdoorRunning,
    ActivityKind.cycling => l10n.cycling,
    ActivityKind.fitness => l10n.fitness,
    ActivityKind.gym => l10n.gym,
    ActivityKind.homeWorkout => l10n.homeWorkout,
    ActivityKind.workout => l10n.homeWorkout,
    _ => l10n.activity,
  };

  IconData _kindIcon(ActivityKind kind) => switch (kind) {
    ActivityKind.walking ||
    ActivityKind.outdoorWalking => Icons.directions_walk,
    ActivityKind.jogging => Icons.directions_run,
    ActivityKind.running || ActivityKind.outdoorRunning => Icons.speed,
    ActivityKind.cycling => Icons.pedal_bike,
    ActivityKind.fitness => Icons.favorite,
    ActivityKind.gym => Icons.fitness_center,
    ActivityKind.homeWorkout => Icons.sports_gymnastics,
    ActivityKind.workout => Icons.sports_gymnastics,
    _ => Icons.fitness_center,
  };

  String _duration(Duration duration) {
    final h = duration.inHours.toString().padLeft(2, '0');
    final m = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final s = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _intensityLabel(String intensity, AppLocalizations l10n) =>
      switch (intensity) {
        'high' => l10n.intensityHigh,
        'moderate' => l10n.intensityModerate,
        _ => l10n.intensityLight,
      };

  String _recommendationLabel(String key, AppLocalizations l10n) =>
      switch (key) {
        'recommendation_hydrate_recover' => l10n.recommendationHydrateRecover,
        _ => l10n.recommendationIncreaseGradually,
      };

  Future<void> _finish() async {
    if (_saving) return;
    final input = _tracker.stop();
    if (input == null) return;
    await _save(input);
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
      appBar: AppBar(title: Text(l10n.activity)),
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
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final kind in _kinds)
              ChoiceChip(
                avatar: Icon(_kindIcon(kind), size: 18),
                label: Text(_label(kind, l10n)),
                selected: _kind == kind,
                onSelected: (_) => setState(() => _kind = kind),
              ),
          ],
        ),
        const SizedBox(height: 20),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.startActivity,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              for (final item in [
                l10n.liveGpsFeature,
                l10n.openStreetMapFeature,
                l10n.routeLineFeature,
                '${l10n.distance}: ${l10n.distanceMeters} / ${l10n.distanceKilometers}',
                '${l10n.pace} · ${l10n.speed} · ${l10n.elevation}',
                '${l10n.calories} · HR · GPS',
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
    final prediction = _ml.predict(session: session);
    final points = session.route
        .map((point) => LatLng(point['latitude']!, point['longitude']!))
        .toList(growable: false);
    _fitRoute(points);
    return Column(
      children: [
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
                        '© OpenStreetMap contributors',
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
        Row(
          children: [
            Expanded(
              child: Text(
                _label(session.kind, l10n),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _gpsChip(l10n),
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
                children: [
                  _metric(l10n.distance, session.distanceLabel),
                  _metric(l10n.pace, session.paceLabel),
                  _metric(l10n.averageSpeed, session.speedLabel),
                  _metric(l10n.maxSpeed, session.maxSpeedLabel),
                  _metric(l10n.elevation, session.elevationGainLabel),
                  _metric(l10n.calories, '${session.calories.round()} kcal'),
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
                            '${l10n.mlIntensity}: '
                            '${_intensityLabel(prediction.intensity, l10n)} · '
                            '${l10n.mlScore} '
                            '${prediction.performanceScore.round()}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${_recommendationLabel(prediction.recommendation, l10n)} '
                            '${l10n.mlConfidence} '
                            '${(prediction.confidence * 100).round()}%',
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
