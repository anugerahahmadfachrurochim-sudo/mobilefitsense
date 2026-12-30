import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../data/repositories/repository_support.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/formatters/app_formatters.dart';
import '../models/mindfulness_models.dart';

/// Calm / Mindfulness module on mobile:
/// - Animated guided breathing pacer (Box 4-4-4-4, 4-7-8 Relax, 5-5 Coherent).
/// - Haptic cue on each phase transition (inhale / hold / exhale).
/// - Pre/post stress check-in (1–10).
/// - Daily minutes, streak, and session history backed by `/api/mindfulness`.
class CalmScreen extends StatefulWidget {
  const CalmScreen({super.key, this.loader});

  final Future<MindfulnessSummary> Function()? loader;

  @override
  State<CalmScreen> createState() => _CalmScreenState();
}

class _CalmScreenState extends State<CalmScreen> {
  BreathingPattern _pattern = BreathingPattern.box;
  MindfulnessSummary _summary = const MindfulnessSummary();
  String? _mlSummary;
  bool _loading = true;
  bool _running = false;
  bool _saving = false;
  Timer? _timer;
  int _elapsedSeconds = 0;
  int _cycles = 0;
  int _phaseIndex = 0;
  int _phaseRemaining = 4;
  int _stressBefore = 5;
  int _stressAfter = 3;
  DateTime? _startedAt;
  String? _statusMessage;

  List<({String kind, int seconds})> _phases(BreathingPattern p) => [
    (kind: 'inhale', seconds: p.inhale),
    if (p.holdIn > 0) (kind: 'hold', seconds: p.holdIn),
    (kind: 'exhale', seconds: p.exhale),
    if (p.holdOut > 0) (kind: 'hold', seconds: p.holdOut),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final bindings = AppBindingsScope.maybeOf(context);
      final summary = widget.loader != null
          ? await widget.loader!()
          : await (bindings?.mindfulnessRepository.getSummary() ??
                Future.value(const MindfulnessSummary()));
      String? mlSummary;
      if (widget.loader == null && bindings != null) {
        try {
          final analysis = await bindings.mindfulnessRepository.getAnalysis();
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

  void _start() {
    final phases = _phases(_pattern);
    HapticFeedback.mediumImpact();
    setState(() {
      _running = true;
      _elapsedSeconds = 0;
      _cycles = 0;
      _phaseIndex = 0;
      _phaseRemaining = phases.first.seconds;
      _startedAt = DateTime.now().toUtc();
      _statusMessage = null;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final currentPhases = _phases(_pattern);
      setState(() {
        _elapsedSeconds++;
        _phaseRemaining--;
        if (_phaseRemaining <= 0) {
          _phaseIndex = (_phaseIndex + 1) % currentPhases.length;
          if (_phaseIndex == 0) _cycles++;
          _phaseRemaining = currentPhases[_phaseIndex].seconds;
          HapticFeedback.selectionClick();
        }
      });
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final duration = _elapsedSeconds < 10 ? 10 : _elapsedSeconds;
    final startedAt = _startedAt ?? DateTime.now().toUtc();
    setState(() {
      _running = false;
      _saving = true;
    });
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) {
      setState(() => _saving = false);
      return;
    }
    try {
      await bindings.mindfulnessRepository.logSession(
        MindfulnessSessionInput(
          kind: _pattern.apiValue,
          title: _patternLabel(_pattern, l10n),
          durationSeconds: duration,
          cycles: _cycles,
          stressBefore: _stressBefore,
          stressAfter: _stressAfter,
          source: 'manual',
          startedAt: startedAt,
        ),
      );
      if (!mounted) return;
      setState(() => _statusMessage = l10n.wellnessCalmSaved);
      await _load();
    } on QueuedWriteException {
      if (!mounted) return;
      setState(() => _statusMessage = l10n.wellnessCalmQueued);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteSession(MindfulnessSession session) async {
    final bindings = AppBindingsScope.maybeOf(context);
    final l10n = AppLocalizations.of(context);
    if (bindings == null) return;
    try {
      await bindings.mindfulnessRepository.deleteSession(session.id);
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

  String _patternLabel(BreathingPattern p, AppLocalizations l10n) => switch (p) {
    BreathingPattern.box => l10n.wellnessCalmBox,
    BreathingPattern.relax478 => l10n.wellnessCalm478,
    BreathingPattern.coherent => l10n.wellnessCalmCoherent,
  };

  String _phaseLabel(String kind, AppLocalizations l10n) => switch (kind) {
    'inhale' => l10n.wellnessCalmInhale,
    'exhale' => l10n.wellnessCalmExhale,
    _ => l10n.wellnessCalmHold,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final phases = _phases(_pattern);
    final currentPhase = phases[_phaseIndex % phases.length];
    final targetScale = !_running
        ? 0.78
        : (currentPhase.kind == 'inhale'
              ? 1.0
              : (currentPhase.kind == 'exhale' ? 0.65 : 0.92));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.wellnessCalmTitle)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final pattern in BreathingPattern.values)
                  ChoiceChip(
                    label: Text(_patternLabel(pattern, l10n)),
                    selected: _pattern == pattern,
                    onSelected: _running
                        ? null
                        : (selected) {
                            if (selected) setState(() => _pattern = pattern);
                          },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                children: [
                  SizedBox(
                    height: 180,
                    child: Center(
                      child: AnimatedScale(
                        scale: targetScale,
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeInOut,
                        child: Container(
                          width: 156,
                          height: 156,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.teal.withValues(alpha: 0.16),
                            border: Border.all(
                              color: Colors.teal,
                              width: 3,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _running
                                    ? _phaseLabel(currentPhase.kind, l10n)
                                    : l10n.wellnessCalmReady,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              if (_running) ...[
                                const SizedBox(height: 4),
                                Text(
                                  '$_phaseRemaining',
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.teal,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_running)
                    Text(
                      '${_elapsedSeconds ~/ 60}:${(_elapsedSeconds % 60).toString().padLeft(2, '0')} • '
                      '${l10n.wellnessCalmCycles(_cycles)}',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l10n.wellnessCalmStressBefore}: $_stressBefore',
                              style: const TextStyle(fontSize: 11),
                            ),
                            Slider(
                              value: _stressBefore.toDouble(),
                              min: 1,
                              max: 10,
                              divisions: 9,
                              onChanged: (v) =>
                                  setState(() => _stressBefore = v.round()),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l10n.wellnessCalmStressAfter}: $_stressAfter',
                              style: const TextStyle(fontSize: 11),
                            ),
                            Slider(
                              value: _stressAfter.toDouble(),
                              min: 1,
                              max: 10,
                              divisions: 9,
                              onChanged: (v) =>
                                  setState(() => _stressAfter = v.round()),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving
                          ? null
                          : (_running ? _finish : _start),
                      icon: Icon(_running ? Icons.stop : Icons.self_improvement),
                      label: Text(
                        _running ? l10n.wellnessCalmStop : l10n.wellnessCalmStart,
                      ),
                    ),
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
                  child: AppCard(
                    child: Column(
                      children: [
                        Text(
                          '${_summary.todayMinutes} min',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          l10n.wellnessCalmTodayMin,
                          style: TextStyle(
                            fontSize: 11,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppCard(
                    child: Column(
                      children: [
                        Text(
                          '${_summary.streakDays} ${l10n.wearDays}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          l10n.wellnessCalmStreak,
                          style: TextStyle(
                            fontSize: 11,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.wellnessCalmHistory,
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
                title: l10n.wellnessCalmEmpty,
                message: l10n.wellnessCalmSubtitle,
                icon: Icons.self_improvement_outlined,
              )
            else
              for (final session in _summary.sessions) ...[
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.spa_outlined),
                    ),
                    title: Text(session.title),
                    subtitle: Text(
                      '${session.durationMinutes} min • '
                      '${l10n.wellnessCalmCycles(session.cycles)}'
                      '${session.startedAt != null ? ' • ${AppFormatters.date(session.startedAt!)}' : ''}',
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
          ],
        ),
      ),
    );
  }
}
