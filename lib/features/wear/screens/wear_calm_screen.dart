import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../mindfulness/models/mindfulness_models.dart';
import '../wear_scaffold.dart';

/// Compact round-screen Calm / guided breathing pacer for Wear OS.
class WearCalmScreen extends StatefulWidget {
  const WearCalmScreen({super.key});

  @override
  State<WearCalmScreen> createState() => _WearCalmScreenState();
}

class _WearCalmScreenState extends State<WearCalmScreen> {
  BreathingPattern _pattern = BreathingPattern.box;
  bool _running = false;
  bool _saving = false;
  Timer? _timer;
  int _elapsedSeconds = 0;
  int _cycles = 0;
  int _phaseIndex = 0;
  int _phaseRemaining = 4;
  DateTime? _startedAt;
  String? _status;

  List<({String kind, int seconds})> _phases(BreathingPattern p) => [
    (kind: 'inhale', seconds: p.inhale),
    if (p.holdIn > 0) (kind: 'hold', seconds: p.holdIn),
    (kind: 'exhale', seconds: p.exhale),
    if (p.holdOut > 0) (kind: 'hold', seconds: p.holdOut),
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
      _status = null;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final list = _phases(_pattern);
      setState(() {
        _elapsedSeconds++;
        _phaseRemaining--;
        if (_phaseRemaining <= 0) {
          _phaseIndex = (_phaseIndex + 1) % list.length;
          if (_phaseIndex == 0) _cycles++;
          _phaseRemaining = list[_phaseIndex].seconds;
          HapticFeedback.selectionClick();
        }
      });
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    final duration = _elapsedSeconds < 10 ? 10 : _elapsedSeconds;
    setState(() {
      _running = false;
      _saving = true;
    });
    try {
      if (bindings != null) {
        await bindings.mindfulnessRepository.logSession(
          MindfulnessSessionInput(
            kind: _pattern.apiValue,
            title: _patternLabel(_pattern, l10n),
            durationSeconds: duration,
            cycles: _cycles,
            source: 'wearable',
            startedAt: _startedAt ?? DateTime.now().toUtc(),
          ),
        );
      }
      if (!mounted) return;
      setState(() => _status = l10n.wellnessCalmSaved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _status = l10n.wellnessCalmQueued);
    } finally {
      if (mounted) setState(() => _saving = false);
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
    final phases = _phases(_pattern);
    final phase = phases[_phaseIndex % phases.length];
    final scale = !_running
        ? 0.82
        : (phase.kind == 'inhale'
              ? 1.0
              : (phase.kind == 'exhale' ? 0.68 : 0.92));

    return WearScaffold(
      title: l10n.wellnessCalmTitle,
      showBackButton: true,
      children: [
        Center(
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 850),
            curve: Curves.easeInOut,
            child: Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.teal.withValues(alpha: 0.2),
                border: Border.all(color: Colors.tealAccent, width: 2.5),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _running
                        ? _phaseLabel(phase.kind, l10n)
                        : l10n.wellnessCalmReady,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (_running)
                    Text(
                      '$_phaseRemaining',
                      style: const TextStyle(
                        color: Colors.tealAccent,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (!_running)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final p in BreathingPattern.values)
                ChoiceChip(
                  label: Text(
                    _patternLabel(p, l10n),
                    style: const TextStyle(fontSize: 9),
                  ),
                  selected: _pattern == p,
                  visualDensity: VisualDensity.compact,
                  onSelected: (selected) {
                    if (selected) setState(() => _pattern = p);
                  },
                ),
            ],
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
          label: _running ? l10n.wellnessCalmStop : l10n.wellnessCalmStart,
          icon: _running ? Icons.stop : Icons.self_improvement,
          backgroundColor: _running ? FitSenseTheme.orange : Colors.tealAccent,
          foregroundColor: FitSenseTheme.ink,
          onPressed: _saving ? null : (_running ? _finish : _start),
        ),
      ],
    );
  }
}
