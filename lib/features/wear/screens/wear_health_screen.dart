import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/services/platform_health_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../services/wear_local_store.dart';
import '../wear_heart_rate_zone.dart';
import '../wear_scaffold.dart';

/// General body health summary on Wear OS (steps, heart rate, sleep, calories,
/// distance, SpO2, weight, and BMI when available).
class WearHealthScreen extends StatefulWidget {
  const WearHealthScreen({super.key, this.healthService});

  final PlatformHealthService? healthService;

  @override
  State<WearHealthScreen> createState() => _WearHealthScreenState();
}

class _WearHealthScreenState extends State<WearHealthScreen> {
  late final PlatformHealthService _health =
      widget.healthService ?? PlatformHealthService();
  PlatformHealthSnapshot? _snapshot;
  bool _loading = false;
  bool _unavailable = false;
  bool _sending = false;
  String? _error;

  User? _currentUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<void> _readHealth() async {
    if (_loading) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
      _unavailable = false;
    });
    try {
      final available = await _health.isAvailable();
      if (!available) {
        if (!mounted) return;
        setState(() {
          _unavailable = true;
          _loading = false;
        });
        return;
      }
      final granted = await _health.requestAccess();
      final snapshot = granted ? await _health.readToday() : null;
      if (!mounted) return;
      setState(() {
        _snapshot = snapshot;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = l10n.wearHealthUnavailable;
        _loading = false;
      });
    }
  }

  Future<void> _sendToFitSense() async {
    final snapshot = _snapshot;
    final bindings = AppBindingsScope.maybeOf(context);
    final l10n = AppLocalizations.of(context);
    if (snapshot == null || _sending) return;
    final user = _currentUser();
    final linked = await WearLocalStore().loadLinkedAccount();
    final isAuthenticated = user != null || (linked != null && linked.isValid);
    final ownerUid = user?.uid ?? linked?.uid ?? '';
    final now = DateTime.now().toUtc();
    if (bindings == null || !isAuthenticated) {
      await WearLocalStore().saveHealthSnapshot(
        measuredAt: now,
        heartRate: snapshot.heartRate,
        weightKg: snapshot.weightKg,
        sleepMinutes: snapshot.sleepMinutes > 0 ? snapshot.sleepMinutes : null,
        oxygenSaturation: snapshot.oxygenSaturation,
        steps: snapshot.steps > 0 ? snapshot.steps : null,
        calories: snapshot.calories > 0 ? snapshot.calories : null,
        distanceMeters:
            snapshot.distanceMeters > 0 ? snapshot.distanceMeters : null,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wearWorkoutQueued)),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      final result = await bindings.healthApi.submitMeasurement(
        measuredAt: now,
        heartRate: snapshot.heartRate,
        weightKg: snapshot.weightKg,
        sleepMinutes: snapshot.sleepMinutes > 0 ? snapshot.sleepMinutes : null,
        oxygenSaturation: snapshot.oxygenSaturation,
        steps: snapshot.steps > 0 ? snapshot.steps : null,
        calories: snapshot.calories > 0 ? snapshot.calories : null,
        distanceMeters:
            snapshot.distanceMeters > 0 ? snapshot.distanceMeters : null,
        source: 'wearable',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.queued ? l10n.wearWorkoutQueued : l10n.wearHrSaved,
          ),
        ),
      );
    } catch (_) {
      await WearLocalStore().saveHealthSnapshot(
        measuredAt: now,
        heartRate: snapshot.heartRate,
        weightKg: snapshot.weightKg,
        sleepMinutes: snapshot.sleepMinutes > 0 ? snapshot.sleepMinutes : null,
        oxygenSaturation: snapshot.oxygenSaturation,
        steps: snapshot.steps > 0 ? snapshot.steps : null,
        calories: snapshot.calories > 0 ? snapshot.calories : null,
        distanceMeters:
            snapshot.distanceMeters > 0 ? snapshot.distanceMeters : null,
        ownerUid: ownerUid,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wearWorkoutQueued)),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _formatSleep(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final snap = _snapshot;
    final canSend = snap != null &&
        (snap.heartRate != null ||
            snap.weightKg != null ||
            snap.sleepMinutes > 0 ||
            snap.oxygenSaturation != null ||
            snap.steps > 0 ||
            snap.calories > 0 ||
            snap.distanceMeters > 0);

    return WearScaffold(
      title: l10n.wearBodyHealth,
      showBackButton: true,
      children: [
        if (_unavailable)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.wearHealthUnavailable,
              textAlign: TextAlign.center,
              style: const TextStyle(color: FitSenseTheme.muted, fontSize: 11),
            ),
          )
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: FitSenseTheme.orange, fontSize: 11),
            ),
          )
        else if (snap == null || snap.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.wearHealthEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(color: FitSenseTheme.muted, fontSize: 11),
            ),
          )
        else ...[
          _StatTile(
            icon: Icons.directions_walk,
            color: FitSenseTheme.lime,
            label: l10n.wearSteps,
            value: '${snap.steps}',
          ),
          const SizedBox(height: 6),
          if (snap.heartRate != null) ...[
            _StatTile(
              icon: Icons.favorite,
              color: wearHeartRateZoneColor(wearHeartRateZone(snap.heartRate!)),
              label: l10n.wearHeartRate,
              value:
                  '${snap.heartRate} bpm · ${wearHeartRateZoneLabel(wearHeartRateZone(snap.heartRate!), l10n)}',
            ),
            const SizedBox(height: 6),
          ],
          _StatTile(
            icon: Icons.local_fire_department,
            color: FitSenseTheme.orange,
            label: l10n.wearCalories,
            value: '${snap.calories.round()} kcal',
          ),
          const SizedBox(height: 6),
          if (snap.sleepMinutes > 0) ...[
            _StatTile(
              icon: Icons.bedtime_outlined,
              color: Colors.lightBlueAccent,
              label: l10n.wearSleep,
              value: _formatSleep(snap.sleepMinutes),
            ),
            const SizedBox(height: 6),
          ],
          if (snap.distanceMeters > 0) ...[
            _StatTile(
              icon: Icons.straighten,
              color: FitSenseTheme.lime,
              label: l10n.wearDistance,
              value: '${(snap.distanceMeters / 1000).toStringAsFixed(2)} km',
            ),
            const SizedBox(height: 6),
          ],
          if (snap.oxygenSaturation != null) ...[
            _StatTile(
              icon: Icons.air,
              color: Colors.cyanAccent,
              label: l10n.wearSpo2,
              value: '${snap.oxygenSaturation!.round()}%',
            ),
            const SizedBox(height: 6),
          ],
          if (snap.weightKg != null) ...[
            _StatTile(
              icon: Icons.monitor_weight_outlined,
              color: Colors.white70,
              label: l10n.wearWeight,
              value: '${snap.weightKg!.toStringAsFixed(1)} kg',
            ),
            const SizedBox(height: 6),
          ],
        ],
        WearActionButton(
          label: l10n.wearHealthRefresh,
          icon: Icons.refresh,
          onPressed: _loading ? null : _readHealth,
        ),
        if (canSend) ...[
          const SizedBox(height: 6),
          WearActionButton(
            label: l10n.wearHealthSend,
            icon: Icons.cloud_upload_outlined,
            backgroundColor: FitSenseTheme.lime,
            foregroundColor: FitSenseTheme.ink,
            onPressed: _sending ? null : _sendToFitSense,
          ),
        ],
        const SizedBox(height: 8),
        Text(
          l10n.wearMedicalDisclaimer,
          textAlign: TextAlign.center,
          style: const TextStyle(color: FitSenseTheme.muted, fontSize: 9),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return WearCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: FitSenseTheme.muted,
                    fontSize: 10,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
