import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../bindings/app_bindings.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../sleep/models/sleep_models.dart';
import '../services/wear_local_store.dart';
import '../wear_scaffold.dart';

/// Compact round-screen Sleep Cycle tracker on Wear OS.
class WearSleepScreen extends StatefulWidget {
  const WearSleepScreen({super.key, this.localStore});

  final WearLocalStore? localStore;

  @override
  State<WearSleepScreen> createState() => _WearSleepScreenState();
}

class _WearSleepScreenState extends State<WearSleepScreen> {
  static const _activeBedtimeKey = 'fitsense_wear_active_sleep_bedtime';
  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();
  DateTime? _bedtime;
  SleepSession? _latest;
  bool _saving = false;
  String? _status;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final bindings = AppBindingsScope.maybeOf(context);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_activeBedtimeKey);
    final bedtime = raw == null ? null : DateTime.tryParse(raw);
    SleepSession? latest;
    if (bindings != null) {
      try {
        latest = (await bindings.sleepRepository.getSummary(days: 7)).latest;
      } catch (_) {
        // Optional when offline.
      }
    }
    if (!mounted) return;
    setState(() {
      _bedtime = bedtime;
      _latest = latest;
    });
    if (bedtime != null) {
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now().toUtc();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeBedtimeKey, now.toIso8601String());
    if (!mounted) return;
    setState(() {
      _bedtime = now;
      _status = l10n.wellnessWearSleepStarted;
    });
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _stop() async {
    final start = _bedtime;
    if (start == null || _saving) return;
    final l10n = AppLocalizations.of(context);
    final wake = DateTime.now().toUtc();
    final mins = wake.difference(start).inMinutes.clamp(1, 1440);
    setState(() => _saving = true);
    final bindings = AppBindingsScope.maybeOf(context);
    String message = l10n.wellnessSleepQueued;
    try {
      if (bindings != null) {
        final saved = await bindings.sleepRepository.logSession(
          SleepSessionInput(
            bedtime: start,
            wakeTime: wake,
            durationMinutes: mins,
            source: 'wearable',
          ),
        );
        _latest = saved;
        message = l10n.wellnessSleepSaved;
      } else {
        await _localStore.saveHealthSnapshot(
          measuredAt: wake,
          sleepMinutes: mins,
        );
      }
    } catch (_) {
      await _localStore.saveHealthSnapshot(
        measuredAt: wake,
        sleepMinutes: mins,
      );
      message = l10n.wellnessSleepQueued;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeBedtimeKey);
    _ticker?.cancel();
    if (!mounted) return;
    setState(() {
      _bedtime = null;
      _saving = false;
      _status = message;
    });
  }

  String _elapsed(DateTime start) {
    final diff = DateTime.now().toUtc().difference(start);
    return '${diff.inHours}h ${diff.inMinutes.remainder(60)}m';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final latest = _latest;
    return WearScaffold(
      title: l10n.wellnessSleepTitle,
      showBackButton: true,
      children: [
        WearCard(
          child: Column(
            children: [
              const Icon(
                Icons.bedtime_outlined,
                color: Colors.lightBlueAccent,
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                _bedtime != null
                    ? _elapsed(_bedtime!)
                    : (latest != null ? latest.durationLabel : '--'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                _bedtime != null
                    ? l10n.wellnessSleepActive
                    : (latest != null
                          ? '${l10n.wellnessSleepQuality}: ${latest.qualityScore}/100'
                          : l10n.wellnessSleepEmpty),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: FitSenseTheme.muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        if (_status != null) ...[
          const SizedBox(height: 6),
          Text(
            _status!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.lime, fontSize: 10),
          ),
        ],
        const SizedBox(height: 8),
        WearActionButton(
          label: _bedtime == null
              ? l10n.wellnessSleepStart
              : l10n.wellnessSleepStop,
          icon: _bedtime == null
              ? Icons.nights_stay_outlined
              : Icons.wb_sunny_outlined,
          backgroundColor: _bedtime == null
              ? Colors.lightBlueAccent
              : FitSenseTheme.lime,
          foregroundColor: FitSenseTheme.ink,
          onPressed: _saving ? null : (_bedtime == null ? _start : _stop),
        ),
      ],
    );
  }
}
