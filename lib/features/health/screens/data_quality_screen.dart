import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/app_expansion_tile.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/intelligence_metadata_card.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import '../../health_intelligence/intelligence_labels.dart';
import '../../health_intelligence/models/health_intelligence_models.dart';
import '../controllers/data_quality_controller.dart';

/// Explains why a screening result is complete, stale, or limited, and shows
/// the health values the ML service analysed.
class DataQualityScreen extends StatefulWidget {
  const DataQualityScreen({super.key, this.loader});

  /// Optional loader for tests; production uses the bindings.
  final Future<HealthScreeningResult> Function()? loader;

  @override
  State<DataQualityScreen> createState() => _DataQualityScreenState();
}

class _DataQualityScreenState extends State<DataQualityScreen>
    with ReloadOnLocaleChange<DataQualityScreen> {
  late final DataQualityController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DataQualityController(loader: widget.loader);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldReloadForLocale(context)) _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.healthDataQualityTitle)),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final state = _controller.state;
          if (state.isLoading || state.isIdle) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  FitSenseLoadingSkeleton(height: 90),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 120),
                ],
              ),
            );
          }
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.healthDataQualityTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _controller.load,
            );
          }
          final result = state.data;
          if (result == null) return const SizedBox.shrink();
          final intelligence = result.intelligence;
          final assessment = result.assessment;
          final modelVersion =
              intelligence.modelVersion ??
              intelligence.models['modelVersion']?.toString() ??
              '--';
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Text(
                l10n.healthDataQualityBody,
                style: const TextStyle(height: 1.45),
              ),
              const SizedBox(height: 16),
              IntelligenceMetadataCard(intelligence: intelligence),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.memory_outlined),
                      title: Text(l10n.healthModelVersion),
                      trailing: Text(modelVersion),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.rule_outlined),
                      title: Text(l10n.healthRuleVersion),
                      trailing: Text(intelligence.ruleVersion ?? '--'),
                    ),
                  ],
                ),
              ),
              if (assessment != null) ...[
                const SizedBox(height: 16),
                _BmiCard(assessment: assessment, l10n: l10n),
                const SizedBox(height: 12),
                _VitalsCard(assessment: assessment, l10n: l10n),
                if (assessment.systems.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _SystemsCard(assessment: assessment, l10n: l10n),
                ],
              ],
              const SizedBox(height: 12),
              _RiskCard(models: intelligence.models, l10n: l10n),
              if (_recommendations(result).isNotEmpty) ...[
                const SizedBox(height: 12),
                _RecommendationsCard(
                  recommendations: _recommendations(result),
                  title: l10n.recommendations,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Rules recommendations plus the ones the model registry produced.
List<String> _recommendations(HealthScreeningResult result) {
  final items = <String>[
    ...?result.assessment?.recommendations,
  ];
  final raw = result.intelligence.models['recommendations'];
  if (raw is List) {
    for (final entry in raw) {
      if (entry is Map && entry['text'] is String) {
        items.add(entry['text'] as String);
      }
    }
  }
  return items.toSet().toList(growable: false);
}

class _RiskCard extends StatelessWidget {
  const _RiskCard({required this.models, required this.l10n});

  final Map<String, dynamic> models;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final predictions = models['predictions'];
    if (predictions is! Map<String, dynamic>) return const SizedBox.shrink();
    final rows = <Widget>[];
    for (final entry in predictions.entries) {
      final value = entry.value;
      if (value is! Map) continue;
      final label = _label(entry.key);
      final display = _value(value);
      if (label == null || display == null) continue;
      rows.add(
        ListTile(
          dense: true,
          title: Text(label),
          trailing: Text(
            display,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      );
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Text(
              l10n.riskPrediction,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          ...rows,
        ],
      ),
    );
  }

  String? _label(String key) => switch (key) {
    'cardiovascularScreening' => l10n.cardiovascularRisk,
    'metabolicScreening' => l10n.diabetesRisk,
    'symptomRisk' => l10n.symptomChecker,
    'intensity' => l10n.mlIntensity,
    'fitness' => l10n.mlScore,
    'calories' => l10n.calories,
    'caloriesNeural' => l10n.mlNeuralCalories,
    _ => null,
  };

  String? _value(Map value) {
    final interpretation = value['interpretation'];
    if (interpretation is String && interpretation.isNotEmpty) {
      return interpretation;
    }
    final labelText = value['labelText'];
    if (labelText is String && labelText.isNotEmpty) return labelText;
    final label = value['label'];
    if (label != null) return '$label';
    final number = value['value'];
    if (number is num) return number.round().toString();
    return null;
  }
}

class _BmiCard extends StatelessWidget {
  const _BmiCard({required this.assessment, required this.l10n});

  final HealthAssessment assessment;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              child: Text(
                assessment.bmi.toStringAsFixed(1),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.bmiLabel,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${l10n.idealWeightLabel}: '
                    '${assessment.idealMinKg.toStringAsFixed(1)} - '
                    '${assessment.idealMaxKg.toStringAsFixed(1)} kg',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VitalsCard extends StatelessWidget {
  const _VitalsCard({required this.assessment, required this.l10n});

  final HealthAssessment assessment;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final vitals = <Widget>[
      _vital(
        Icons.favorite_outline,
        l10n.heartRateLabel,
        assessment.heartRate.latestBpm == null
            ? l10n.notMeasuredYet
            : '${assessment.heartRate.latestBpm} bpm',
      ),
      _vital(
        Icons.water_drop_outlined,
        l10n.bloodPressureLabel,
        assessment.bloodPressure.value == null
            ? l10n.notMeasuredYet
            : '${assessment.bloodPressure.value}/${assessment.bloodPressure.secondary ?? '-'} mmHg',
      ),
      _vital(
        Icons.bloodtype_outlined,
        l10n.bloodGlucoseLabel,
        assessment.bloodGlucose.value == null
            ? l10n.notMeasuredYet
            : '${assessment.bloodGlucose.value} mg/dL',
      ),
      _vital(
        Icons.air,
        l10n.oxygenSaturationLabel,
        assessment.oxygenSaturation.value == null
            ? l10n.notMeasuredYet
            : '${assessment.oxygenSaturation.value}%',
      ),
      _vital(
        Icons.thermostat_outlined,
        l10n.bodyTemperatureLabel,
        assessment.bodyTemperature.value == null
            ? l10n.notMeasuredYet
            : '${assessment.bodyTemperature.value} °C',
      ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(children: vitals),
      ),
    );
  }

  Widget _vital(IconData icon, String label, String value) {
    return ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

class _SystemsCard extends StatelessWidget {
  const _SystemsCard({required this.assessment, required this.l10n});

  final HealthAssessment assessment;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, system) in assessment.systems.indexed) ...[
            if (index > 0) const Divider(height: 1),
            AppExpansionTile(
              leading: const Icon(Icons.monitor_heart_outlined),
              title: Text(organSystemLabel(l10n, system.system)),
              subtitle: Text(organStatusLabel(l10n, system.status)),
              childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              children: [
                for (final signal in system.signals)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $signal'),
                  ),
                if (system.advice.isNotEmpty)
                  Text(
                    system.advice,
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

}

class _RecommendationsCard extends StatelessWidget {
  const _RecommendationsCard({required this.recommendations, required this.title});

  final List<String> recommendations;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            for (final item in recommendations)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
