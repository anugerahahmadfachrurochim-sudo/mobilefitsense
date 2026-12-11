import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../controllers/live_activity_controller.dart';
import '../models/activity_models.dart';
import '../services/activity_ml_service.dart';
import '../../../localization/app_localizations.dart';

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

  @override
  void initState() {
    super.initState();
    _tracker.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _tracker.removeListener(_refresh);
    _tracker.dispose();
    super.dispose();
  }

  String _label(ActivityKind kind, AppLocalizations l10n) => switch (kind) {
    ActivityKind.running => l10n.running,
    ActivityKind.walking => l10n.walking,
    ActivityKind.cycling => l10n.cycling,
    _ => l10n.jogging,
  };

  String _duration(Duration duration) {
    final h = duration.inHours.toString().padLeft(2, '0');
    final m = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final s = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = _tracker.session;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.stravaLikeActivity)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: session == null ? _startView(l10n) : _trackingView(session, l10n),
      ),
    );
  }

  Widget _startView(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.chooseSport,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        SegmentedButton<ActivityKind>(
          segments: [
            ButtonSegment(value: ActivityKind.running, label: Text(l10n.running)),
            ButtonSegment(value: ActivityKind.walking, label: Text(l10n.walking)),
            ButtonSegment(value: ActivityKind.cycling, label: Text(l10n.cycling)),
          ],
          selected: {_kind},
          onSelectionChanged: (values) => setState(() => _kind = values.first),
        ),
        const SizedBox(height: 12),
        ChoiceChip(
          label: Text(l10n.jogging),
          selected: _kind == ActivityKind.workout,
          onSelected: (_) => setState(() => _kind = ActivityKind.workout),
        ),
        const Spacer(),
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
    final lastPoint = session.route.isEmpty
        ? null
        : LatLng(
            session.route.last['latitude']!,
            session.route.last['longitude']!,
          );
    if (lastPoint != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _mapController.move(lastPoint, 17);
      });
    }
    return Column(
      children: [
        SizedBox(
          height: 280,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: session.route.isEmpty
                    ? const LatLng(-6.2, 106.816)
                    : LatLng(
                        session.route.last['latitude']!,
                        session.route.last['longitude']!,
                      ),
                initialZoom: 15,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.fitsense.mobile',
                ),
                if (session.route.length > 1)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: session.route
                            .map(
                              (point) => LatLng(
                                point['latitude']!,
                                point['longitude']!,
                              ),
                            )
                            .toList(),
                        strokeWidth: 5,
                        color: Colors.deepOrange,
                        borderColor: Colors.white,
                        borderStrokeWidth: 1,
                      ),
                    ],
                  ),
                if (session.route.isNotEmpty)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(
                          session.route.last['latitude']!,
                          session.route.last['longitude']!,
                        ),
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                          size: 36,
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
        const SizedBox(height: 20),
        Text(
          _label(session.kind, l10n),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        Text(_duration(session.elapsed),
            style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _metric(l10n.distance, session.distanceLabel),
            _metric(l10n.pace, session.paceLabel),
            _metric(l10n.speed, '${session.speedKmh.toStringAsFixed(1)} km/j'),
            _metric(l10n.elevation, '${session.elevationGainMeters.toStringAsFixed(0)} m'),
            _metric(l10n.calories, '${session.calories.round()} kcal'),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.auto_graph),
            title: Text(
              'ML: ${prediction.intensity} · skor ${prediction.performanceScore.round()}',
            ),
            subtitle: Text(
              '${prediction.recommendation} '
              'Keyakinan ${(prediction.confidence * 100).round()}%',
            ),
          ),
        ),
        const Spacer(),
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
                onPressed: () => _tracker.stop(),
                icon: const Icon(Icons.stop),
                 label: Text(l10n.finish),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metric(String label, String value) => Column(
    children: [
      Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}
