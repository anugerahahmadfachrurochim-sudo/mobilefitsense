import 'package:firebase_auth/firebase_auth.dart';
import 'package:health/health.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/repositories/repository_support.dart';
import '../../../data/services/platform_health_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../activity/activity_labels.dart';
import '../../activity/models/activity_models.dart';
import '../services/wear_local_store.dart';
import '../wear_scaffold.dart';

/// Displays completed workout metrics and saves them online (with offline
/// queue) or locally when signed out.
class WearWorkoutSummaryScreen extends StatefulWidget {
  const WearWorkoutSummaryScreen({
    super.key,
    required this.kind,
    required this.startedAt,
    required this.elapsed,
    required this.calories,
    this.averageHeartRate,
    this.distanceMeters,
    this.steps,
    this.localStore,
  });

  final ActivityKind kind;
  final DateTime startedAt;
  final Duration elapsed;
  final double calories;
  final int? averageHeartRate;
  final double? distanceMeters;
  final int? steps;
  final WearLocalStore? localStore;

  @override
  State<WearWorkoutSummaryScreen> createState() =>
      _WearWorkoutSummaryScreenState();
}

class _WearWorkoutSummaryScreenState extends State<WearWorkoutSummaryScreen> {
  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();
  bool _saving = false;
  String? _status;

  bool get _canSave => widget.elapsed.inSeconds >= 60;

  User? _currentUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<void> _save() async {
    if (!_canSave || _saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _status = null;
    });

    final durationMinutes = widget.elapsed.inMinutes.clamp(1, 1440);
    final input = ActivityLogInput(
      kind: widget.kind,
      title: activityKindLabel(widget.kind, l10n),
      startedAt: widget.startedAt,
      durationMinutes: durationMinutes,
      calories: double.parse(widget.calories.toStringAsFixed(1)),
      averageHeartRate: widget.averageHeartRate,
      distanceMeters: widget.distanceMeters,
      source: 'wearable',
    );
    final idempotencyKey = 'wear_wo_${widget.startedAt.microsecondsSinceEpoch}';

    final bindings = AppBindingsScope.maybeOf(context);
    final user = _currentUser();
    final linked = await _localStore.loadLinkedAccount();
    final isAuthenticated = user != null || (linked != null && linked.isValid);
    final ownerUid = user?.uid ?? linked?.uid ?? '';
    String message = l10n.wearWorkoutQueued;

    try {
      if (bindings != null && isAuthenticated) {
        try {
          await bindings.activityRepository.logActivity(
            input,
            idempotencyKey: idempotencyKey,
          );
          await _localStore.recordLocalDailyTotals(
            minutes: durationMinutes,
            calories: input.calories ?? 0,
            heartRate: input.averageHeartRate,
          );
          message = l10n.wearWorkoutSaved;
        } on QueuedWriteException {
          await _localStore.recordLocalDailyTotals(
            minutes: durationMinutes,
            calories: input.calories ?? 0,
            heartRate: input.averageHeartRate,
          );
          message = l10n.wearWorkoutQueued;
        }
      } else {
        await _localStore.saveWorkout(
          input: input,
          idempotencyKey: idempotencyKey,
          ownerUid: ownerUid,
        );
        message = l10n.wearWorkoutQueued;
      }

      // Best-effort export to Health Connect / Apple Health.
      try {
        await PlatformHealthService().writeWorkout(
          activityType: _healthWorkoutType(widget.kind),
          start: widget.startedAt,
          end: widget.startedAt.add(widget.elapsed),
          title: input.title,
          calories: input.calories,
          distanceMeters: input.distanceMeters,
        );
      } catch (_) {
        // Optional OS health store export.
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _status = l10n.wearWorkoutSaveFailed;
      });
    }
  }

  HealthWorkoutActivityType _healthWorkoutType(ActivityKind kind) =>
      switch (kind) {
        ActivityKind.walking ||
        ActivityKind.outdoorWalking ||
        ActivityKind.indoorWalking ||
        ActivityKind.nordicWalking => HealthWorkoutActivityType.WALKING,
        ActivityKind.running ||
        ActivityKind.outdoorRunning ||
        ActivityKind.jogging => HealthWorkoutActivityType.RUNNING,
        ActivityKind.indoorRunning =>
          HealthWorkoutActivityType.RUNNING_TREADMILL,
        ActivityKind.cycling ||
        ActivityKind.roadCycling ||
        ActivityKind.mountainBiking => HealthWorkoutActivityType.BIKING,
        ActivityKind.hiking => HealthWorkoutActivityType.HIKING,
        ActivityKind.yoga => HealthWorkoutActivityType.YOGA,
        ActivityKind.swimming => HealthWorkoutActivityType.SWIMMING,
        ActivityKind.strength ||
        ActivityKind.gym => HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING,
        _ => HealthWorkoutActivityType.OTHER,
      };

  String _formatDuration(Duration duration) {
    final m = duration.inMinutes;
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WearScaffold(
      title: l10n.wearWorkoutSummary,
      children: [
        WearCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    activityKindIcon(widget.kind),
                    color: FitSenseTheme.orange,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      activityKindLabel(widget.kind, l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _Row(l10n.wearDuration, _formatDuration(widget.elapsed)),
              _Row(
                l10n.wearCalories,
                '${widget.calories.round()} ${l10n.caloriesUnit}',
              ),
              if (widget.averageHeartRate != null)
                _Row(l10n.wearAvgBpm, '${widget.averageHeartRate} bpm'),
              if (widget.distanceMeters != null)
                _Row(
                  l10n.wearDistance,
                  widget.distanceMeters! < 1000
                      ? '${widget.distanceMeters!.round()} m'
                      : '${(widget.distanceMeters! / 1000).toStringAsFixed(2)} km',
                ),
              if (widget.steps != null)
                _Row(l10n.wearSteps, '${widget.steps}'),
            ],
          ),
        ),
        if (!_canSave) ...[
          const SizedBox(height: 8),
          Text(
            l10n.wearWorkoutTooShort,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.orange, fontSize: 11),
          ),
        ],
        if (_status != null) ...[
          const SizedBox(height: 6),
          Text(
            _status!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFFF453A), fontSize: 11),
          ),
        ],
        const SizedBox(height: 10),
        if (_canSave)
          WearActionButton(
            label: l10n.wearSave,
            icon: Icons.check,
            backgroundColor: FitSenseTheme.lime,
            foregroundColor: FitSenseTheme.ink,
            onPressed: _saving ? null : _save,
          ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearDiscard,
          icon: Icons.delete_outline,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white70,
          onPressed: _saving
              ? null
              : () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: FitSenseTheme.muted, fontSize: 11),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
