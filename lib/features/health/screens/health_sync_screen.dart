import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/app_card.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/data/services/platform_health_service.dart';
import 'package:mobile/localization/app_localizations.dart';

/// Reads wearable data (smartwatch, phone sensors) from the platform health
/// store and lets the user push it into the FitSense backend.
class HealthSyncScreen extends StatefulWidget {
  const HealthSyncScreen({super.key, this.service});

  /// Injectable for tests; production uses the platform plugin.
  final PlatformHealthService? service;

  @override
  State<HealthSyncScreen> createState() => _HealthSyncScreenState();
}

class _HealthSyncScreenState extends State<HealthSyncScreen> {
  late final PlatformHealthService _service =
      widget.service ?? PlatformHealthService();

  bool _loading = false;
  bool _available = true;
  bool _connected = false;
  bool _sending = false;
  PlatformHealthSnapshot? _snapshot;
  String? _error;

  Future<void> _connect() async {
    if (_loading) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final available = await _service.isAvailable();
      if (!available) {
        if (!mounted) return;
        setState(() {
          _available = false;
          _loading = false;
        });
        return;
      }
      final granted = await _service.requestAccess();
      final snapshot = granted ? await _service.readToday() : null;
      if (!mounted) return;
      setState(() {
        _connected = granted;
        _snapshot = snapshot;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = l10n.healthSyncFailed;
        _loading = false;
      });
    }
  }

  Future<void> _sendToFitSense() async {
    final snapshot = _snapshot;
    final bindings = AppBindingsScope.maybeOf(context);
    if (snapshot == null || bindings == null || _sending) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _sending = true);
    try {
      await bindings.healthApi.submitMeasurement(
        measuredAt: DateTime.now(),
        heartRate: snapshot.heartRate,
        weightKg: snapshot.weightKg,
        sleepMinutes: snapshot.sleepMinutes > 0 ? snapshot.sleepMinutes : null,
        oxygenSaturation: snapshot.oxygenSaturation,
        steps: snapshot.steps > 0 ? snapshot.steps : null,
        calories: snapshot.calories > 0 ? snapshot.calories : null,
        distanceMeters:
            snapshot.distanceMeters > 0 ? snapshot.distanceMeters : null,
        source: 'health_connect',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.healthSyncSent)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.healthSyncSendFailed)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final snapshot = _snapshot;
    final canSend =
        snapshot != null &&
        (snapshot.heartRate != null ||
            snapshot.weightKg != null ||
            snapshot.sleepMinutes > 0 ||
            snapshot.oxygenSaturation != null ||
            snapshot.steps > 0 ||
            snapshot.calories > 0 ||
            snapshot.distanceMeters > 0);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.healthSync))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.healthSyncSubtitle,
                  style: const TextStyle(height: 1.45),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.healthSyncSourceNote,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _loading || !_available ? null : _connect,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(_connected ? Icons.refresh : Icons.watch_outlined),
            label: Text(
              !_available
                  ? l10n.healthSyncUnavailable
                  : _connected
                  ? l10n.healthSyncRefresh
                  : l10n.healthSyncConnect,
            ),
          ),
          if (_connected) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.check_circle, size: 16, color: scheme.primary),
                const SizedBox(width: 6),
                Text(
                  l10n.healthSyncConnected,
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: scheme.error)),
          ],
          if (snapshot != null) ...[
            const SizedBox(height: 20),
            if (snapshot.isEmpty)
              Text(
                l10n.healthSyncEmpty,
                style: TextStyle(color: scheme.onSurfaceVariant),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.directions_walk,
                      value: '${snapshot.steps}',
                      label: l10n.healthSyncSteps,
                      tint: const Color(0xFFE2F4FF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.favorite_border,
                      value: snapshot.heartRate == null
                          ? '--'
                          : '${snapshot.heartRate}',
                      label: l10n.bpmAverage,
                      tint: const Color(0xFFFFE0E7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.bedtime_outlined,
                      value: '${snapshot.sleepMinutes}',
                      label: l10n.sleepMinutesLabel,
                      tint: const Color(0xFFEFE4FF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.local_fire_department_outlined,
                      value: snapshot.calories.toStringAsFixed(0),
                      label: l10n.kcalBurned,
                      tint: const Color(0xFFFFE8D2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: canSend && !_sending ? _sendToFitSense : null,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_upload_outlined),
                label: Text(l10n.healthSyncSend),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
