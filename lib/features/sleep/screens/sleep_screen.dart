import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../bindings/app_bindings.dart';
import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/app_sheets.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../data/repositories/repository_support.dart';
import '../../../data/services/platform_health_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/formatters/app_formatters.dart';
import '../models/sleep_models.dart';

/// Sleep Cycle module on mobile:
/// - Live overnight sleep timer (persisted locally so closing the app never
///   loses an active session).
/// - Smart Wake-Up window selector (15 / 30 / 45 min).
/// - Manual sleep session logging & deletion.
/// - Sleep Quality & Consistency summary + 7-day history.
/// - Optional one-tap Health Connect sleep import.
class SleepScreen extends StatefulWidget {
  const SleepScreen({super.key, this.loader, this.healthService});

  final Future<SleepSummary> Function()? loader;
  final PlatformHealthService? healthService;

  @override
  State<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends State<SleepScreen> {
  static const _activeBedtimeKey = 'fitsense_active_sleep_bedtime';
  static const _activeWindowKey = 'fitsense_active_sleep_window';

  SleepSummary _summary = const SleepSummary();
  String? _mlSummary;
  bool _loading = true;
  bool _saving = false;
  DateTime? _activeBedtime;
  int _smartWakeWindow = 30;
  Timer? _ticker;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restoreActiveSession();
      _load();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _restoreActiveSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_activeBedtimeKey);
    final window = prefs.getInt(_activeWindowKey) ?? 30;
    final parsed = raw == null ? null : DateTime.tryParse(raw);
    if (!mounted) return;
    setState(() {
      _activeBedtime = parsed;
      _smartWakeWindow = window;
    });
    if (parsed != null) _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final bindings = AppBindingsScope.maybeOf(context);
      final summary = widget.loader != null
          ? await widget.loader!()
          : await (bindings?.sleepRepository.getSummary() ??
                Future.value(const SleepSummary()));
      String? mlSummary;
      if (widget.loader == null && bindings != null) {
        try {
          final analysis = await bindings.sleepRepository.getAnalysis();
          final text = analysis['summary']?.toString().trim();
          if (text != null && text.isNotEmpty) mlSummary = text;
        } catch (_) {
          // Optional ML guidance endpoint.
        }
      }
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _mlSummary = mlSummary;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _startSleep() async {
    final now = DateTime.now().toUtc();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeBedtimeKey, now.toIso8601String());
    await prefs.setInt(_activeWindowKey, _smartWakeWindow);
    if (!mounted) return;
    setState(() {
      _activeBedtime = now;
      _statusMessage = null;
    });
    _startTicker();
  }

  Future<void> _stopSleep() async {
    final bedtime = _activeBedtime;
    if (bedtime == null || _saving) return;
    final wakeTime = DateTime.now().toUtc();
    final mins = wakeTime.difference(bedtime).inMinutes.clamp(1, 1440);
    await _saveSession(
      SleepSessionInput(
        bedtime: bedtime,
        wakeTime: wakeTime,
        durationMinutes: mins,
        smartWakeWindowMinutes: _smartWakeWindow,
        source: 'manual',
      ),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeBedtimeKey);
    _ticker?.cancel();
    if (!mounted) return;
    setState(() => _activeBedtime = null);
  }

  Future<void> _saveSession(SleepSessionInput input) async {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    setState(() => _saving = true);
    try {
      await bindings.sleepRepository.logSession(input);
      if (!mounted) return;
      setState(() => _statusMessage = l10n.wellnessSleepSaved);
      await _load();
    } on QueuedWriteException {
      if (!mounted) return;
      setState(() => _statusMessage = l10n.wellnessSleepQueued);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logManual() async {
    final input = await showAppSheet<SleepSessionInput>(
      context: context,
      builder: (_) => _ManualSleepSheet(defaultWindow: _smartWakeWindow),
    );
    if (input == null || !mounted) return;
    await _saveSession(input);
  }

  Future<void> _importFromHealthConnect() async {
    final l10n = AppLocalizations.of(context);
    final service = widget.healthService ?? PlatformHealthService();
    try {
      if (!await service.isAvailable()) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.healthSyncUnavailable)));
        return;
      }
      final granted = await service.requestAccess();
      if (!granted) return;
      final snap = await service.readToday();
      if (snap.sleepMinutes <= 0) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.wellnessSleepEmpty)));
        return;
      }
      final wake = DateTime.now().toUtc();
      await _saveSession(
        SleepSessionInput(
          bedtime: wake.subtract(Duration(minutes: snap.sleepMinutes)),
          wakeTime: wake,
          durationMinutes: snap.sleepMinutes,
          smartWakeWindowMinutes: _smartWakeWindow,
          source: 'health_connect',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.loadFailedMessage)));
    }
  }

  Future<void> _deleteSession(SleepSession session) async {
    final bindings = AppBindingsScope.maybeOf(context);
    final l10n = AppLocalizations.of(context);
    if (bindings == null) return;
    try {
      await bindings.sleepRepository.deleteSession(session.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.wellnessDeleted)));
      await _load();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }

  String _formatElapsed(DateTime start) {
    final diff = DateTime.now().toUtc().difference(start);
    final h = diff.inHours;
    final m = diff.inMinutes.remainder(60);
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final latest = _summary.latest;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.wellnessSleepTitle)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.indigo.withValues(alpha: 0.14),
                        child: const Icon(
                          Icons.bedtime_outlined,
                          color: Colors.indigo,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _activeBedtime != null
                                  ? l10n.wellnessSleepActive
                                  : l10n.wellnessSleepSubtitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            if (_activeBedtime != null)
                              Text(
                                _formatElapsed(_activeBedtime!),
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: scheme.primary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.wellnessSleepSmartWake,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final minutes in const [15, 30, 45])
                        ChoiceChip(
                          label: Text('$minutes min'),
                          selected: _smartWakeWindow == minutes,
                          onSelected: (selected) async {
                            if (!selected) return;
                            setState(() => _smartWakeWindow = minutes);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setInt(_activeWindowKey, minutes);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving
                          ? null
                          : (_activeBedtime == null ? _startSleep : _stopSleep),
                      icon: Icon(
                        _activeBedtime == null
                            ? Icons.nights_stay_outlined
                            : Icons.wb_sunny_outlined,
                      ),
                      label: Text(
                        _activeBedtime == null
                            ? l10n.wellnessSleepStart
                            : l10n.wellnessSleepStop,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _saving ? null : _logManual,
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: Text(l10n.wellnessSleepLogManual),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: l10n.wellnessSleepImportHc,
                        onPressed: _saving ? null : _importFromHealthConnect,
                        icon: const Icon(Icons.health_and_safety_outlined),
                      ),
                    ],
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _statusMessage!,
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_mlSummary != null) ...[
              AppCard(
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome_outlined, color: scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _mlSummary!,
                        style: const TextStyle(fontSize: 12, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: _MiniMetric(
                    label: l10n.wellnessSleepQuality,
                    value: latest == null ? '--' : '${latest.qualityScore}/100',
                    icon: Icons.star_outline,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniMetric(
                    label: l10n.wellnessSleepAvg,
                    value: _summary.averageDurationMinutes == 0
                        ? '--'
                        : '${_summary.averageDurationMinutes ~/ 60}h ${_summary.averageDurationMinutes % 60}m',
                    icon: Icons.schedule,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniMetric(
                    label: l10n.wellnessSleepConsistency,
                    value: _summary.sessionsCount == 0
                        ? '--'
                        : '${_summary.consistencyScore}%',
                    icon: Icons.trending_up,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.wellnessSleepHistory,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_summary.sessions.isEmpty)
              FitSenseEmptyState(
                title: l10n.wellnessSleepEmpty,
                message: l10n.wellnessSleepDisclaimer,
                icon: Icons.bedtime_outlined,
              )
            else
              for (final session in _summary.sessions) ...[
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${session.qualityScore}'),
                    ),
                    title: Text(session.durationLabel),
                    subtitle: Text(
                      '${AppFormatters.date(session.wakeTime)} • '
                      '${AppFormatters.time(session.bedtime)}–${AppFormatters.time(session.wakeTime)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: l10n.wellnessDeleteConfirm,
                      onPressed: () => _deleteSession(session),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            const SizedBox(height: 8),
            Text(
              l10n.wellnessSleepDisclaimer,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _ManualSleepSheet extends StatefulWidget {
  const _ManualSleepSheet({required this.defaultWindow});

  final int defaultWindow;

  @override
  State<_ManualSleepSheet> createState() => _ManualSleepSheetState();
}

class _ManualSleepSheetState extends State<_ManualSleepSheet> {
  final _durationCtrl = TextEditingController(text: '450');
  final _awakeningsCtrl = TextEditingController(text: '0');
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _durationCtrl.dispose();
    _awakeningsCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final mins = int.tryParse(_durationCtrl.text.trim()) ?? 0;
    if (mins < 1 || mins > 1440) return;
    final awakenings = int.tryParse(_awakeningsCtrl.text.trim()) ?? 0;
    final wake = DateTime.now().toUtc();
    Navigator.of(context).pop(
      SleepSessionInput(
        bedtime: wake.subtract(Duration(minutes: mins)),
        wakeTime: wake,
        durationMinutes: mins,
        smartWakeWindowMinutes: widget.defaultWindow,
        awakenings: awakenings.clamp(0, 100),
        note: _noteCtrl.text.trim(),
        source: 'manual',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.wellnessSleepLogManual,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _durationCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.wellnessSleepDurationMin,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _awakeningsCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.wellnessSleepAwakenings,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteCtrl,
            decoration: InputDecoration(labelText: l10n.wellnessSleepNote),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submit,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
