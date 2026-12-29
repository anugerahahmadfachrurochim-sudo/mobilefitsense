import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/error_state.dart';
import '../../../common/widgets/loading_skeleton.dart';
import '../../../common/widgets/model_risk_card.dart';
import '../../health/screens/health_sync_screen.dart';
import '../../health/screens/log_health_measurement_screen.dart';
import '../../../localization/app_localizations.dart';
import '../intelligence_labels.dart';
import '../../../utils/locale/reload_on_locale.dart';
import '../../../bindings/app_bindings.dart';
import '../controllers/health_assessment_controller.dart';
import '../controllers/health_screening_controller.dart';
import '../models/health_intelligence_models.dart';

import 'package:mobile/common/widgets/app_expansion_tile.dart';
import 'package:mobile/common/widgets/intelligence_metadata_card.dart';

class HealthAssessmentScreen extends StatefulWidget {
  const HealthAssessmentScreen({super.key, this.loader});

  final Future<HealthScreeningResult> Function()? loader;

  @override
  State<HealthAssessmentScreen> createState() => _HealthAssessmentScreenState();
}

class _HealthAssessmentScreenState extends State<HealthAssessmentScreen>
    with ReloadOnLocaleChange<HealthAssessmentScreen> {
  late final HealthScreeningController _controller;
  HealthAssessmentController? _fallbackController;
  bool _triedFallback = false;

  @override
  void initState() {
    super.initState();
    _controller = HealthScreeningController(loader: widget.loader);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repo = widget.loader == null
        ? AppBindingsScope.maybeOf(context)?.healthIntelligenceRepository
        : null;
    if (_fallbackController == null && repo != null) {
      _fallbackController = HealthAssessmentController(repository: repo);
    }
    if (shouldReloadForLocale(context)) {
      _triedFallback = false;
      _loadAll();
    }
  }

  Future<void> _loadAll() async {
    await _controller.load();
    if (!mounted) return;
    final screening = _controller.state.data;
    final fallback = _fallbackController;
    if (!_triedFallback &&
        fallback != null &&
        (screening == null || screening.assessment == null)) {
      _triedFallback = true;
      await fallback.load();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _fallbackController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.healthAssessment))),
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
                  FitSenseLoadingSkeleton(height: 90),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 140),
                ],
              ),
            );
          }
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _loadAll,
            );
          }
          final screening = state.data;
          if (screening == null) return const SizedBox.shrink();
          final metadata = IntelligenceMetadataCard(
            intelligence: screening.intelligence,
          );
          final assessment =
              screening.assessment ?? _fallbackController?.state.data;
          if (assessment == null) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                metadata,
                const SizedBox(height: 12),
                Text(l10n.intelligenceInsufficientData),
              ],
            );
          }
          return _AssessmentView(
            assessment: assessment,
            header: metadata,
            models: screening.intelligence.models,
            modelRecommendations: modelRecommendations(screening.intelligence),
          );
        },
      ),
    );
  }
}

class _AssessmentView extends StatelessWidget {
  const _AssessmentView({
    required this.assessment,
    this.header,
    this.models = const {},
    this.modelRecommendations = const [],
  });

  final HealthAssessment assessment;
  final Widget? header;
  final Map<String, dynamic> models;
  final List<String> modelRecommendations;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        if (header != null) ...[header!, const SizedBox(height: 12)],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  child: Text(
                    ((assessment.bmi ?? 0)).toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.bmiLabel} · ${_bmiLabel(assessment.bmiCategory, l10n)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (assessment.idealMinKg != null && assessment.idealMaxKg != null)
                            ? ':  -  kg'
                            : l10n.notMeasuredYet,
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _VitalTile(
          icon: Icons.favorite_outline,
          label: l10n.heartRateLabel,
          value: assessment.heartRate.latestBpm == null
              ? l10n.notMeasuredYet
              : '${assessment.heartRate.latestBpm} bpm',
          detail: assessment.heartRate.restingBpm == null
              ? null
              : l10n.heartRateDetailValue(
                  assessment.heartRate.restingBpm,
                  assessment.heartRate.maxBpm,
                ),
        ),
        _VitalTile(
          icon: Icons.water_drop_outlined,
          label: l10n.bloodPressureLabel,
          value: assessment.bloodPressure.value == null
              ? l10n.notMeasuredYet
              : '${assessment.bloodPressure.value}/${assessment.bloodPressure.secondary ?? '-'} mmHg',
          detail: assessment.bloodPressure.label,
        ),
        _VitalTile(
          icon: Icons.bloodtype_outlined,
          label: l10n.bloodGlucoseLabel,
          value: assessment.bloodGlucose.value == null
              ? l10n.notMeasuredYet
              : '${assessment.bloodGlucose.value} mg/dL',
          detail: assessment.bloodGlucose.label,
        ),
        _VitalTile(
          icon: Icons.air,
          label: l10n.oxygenSaturationLabel,
          value: assessment.oxygenSaturation.value == null
              ? l10n.notMeasuredYet
              : '${assessment.oxygenSaturation.value}%',
          detail: assessment.oxygenSaturation.category,
        ),
        _VitalTile(
          icon: Icons.thermostat_outlined,
          label: l10n.bodyTemperatureLabel,
          value: assessment.bodyTemperature.value == null
              ? l10n.notMeasuredYet
              : '${assessment.bodyTemperature.value} °C',
          detail: assessment.bodyTemperature.category,
        ),
        if (assessment.heartRate.latestBpm == null ||
            assessment.bloodPressure.value == null ||
            assessment.bloodGlucose.value == null ||
            assessment.oxygenSaturation.value == null ||
            assessment.bodyTemperature.value == null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.mlCompleteDataTitle,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.mlCompleteDataBody),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const LogHealthMeasurementScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addMeasurement),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const HealthSyncScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.sync),
                          label: Text(l10n.healthSync),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          l10n.riskPrediction,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        for (final risk in assessment.risks) _RiskCard(risk: risk),
        ModelRiskCard(models: models),
        const SizedBox(height: 20),
        Text(
          l10n.organSystems,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (assessment.systems.isNotEmpty)
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, system) in assessment.systems.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  AppExpansionTile(
                    leading: Icon(_systemIcon(system.system)),
                    title: Text(organSystemLabel(l10n, system.system)),
                    subtitle: Text(organStatusLabel(l10n, system.status)),
                    childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    children: [
                      for (final signal in system.signals)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text('• $signal'),
                        ),
                      if (system.advice.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          system.advice,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 20),
        Text(
          l10n.recommendations,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ({...assessment.recommendations, ...modelRecommendations}
                    .isEmpty)
                  Text(
                    l10n.mlNoRecommendations,
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  )
                else
                  for (final item in {
                    ...assessment.recommendations,
                    ...modelRecommendations,
                  })
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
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
        ),
        const SizedBox(height: 12),
        Text(
          assessment.disclaimer.isEmpty
              ? l10n.medicalDisclaimer
              : assessment.disclaimer,
          style: TextStyle(
            fontSize: 12,
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  static String _bmiLabel(String category, AppLocalizations l10n) {
    return switch (category) {
      'underweight' => l10n.riskLow,
      'ideal' => l10n.statusGood,
      'overweight' => l10n.statusAttention,
      'obese' => l10n.statusWarning,
      _ => l10n.notMeasuredYet,
    };
  }

  static IconData _systemIcon(String system) {
    return switch (system) {
      'cardiovascular' => Icons.favorite_outline,
      'metabolic' || 'endocrine' => Icons.bloodtype_outlined,
      'respiratory' => Icons.air,
      'renal' => Icons.water_drop_outlined,
      'digestive' => Icons.restaurant_outlined,
      'musculoskeletal' => Icons.accessibility_new,
      'mental_health' || 'neurological' => Icons.psychology_outlined,
      'immune' || 'hematologic' => Icons.shield_outlined,
      _ => Icons.monitor_heart_outlined,
    };
  }
}

class _VitalTile extends StatelessWidget {
  const _VitalTile({
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Machine placeholders such as "unknown" are not shown as if they were
    // a measured category.
    final shownDetail = detail == null ||
            detail!.isEmpty ||
            detail == 'unknown'
        ? null
        : detail;
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(label),
        subtitle: shownDetail == null
            ? null
            : Text(
                shownDetail,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _RiskCard extends StatelessWidget {
  const _RiskCard({required this.risk});

  final RiskScore risk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = risk.kind == 'cardiovascular'
        ? l10n.cardiovascularRisk
        : l10n.diabetesRisk;
    final level = switch (risk.level) {
      'low' => l10n.riskLow,
      'moderate' => l10n.riskModerate,
      'high' => l10n.riskHigh,
      _ => l10n.riskVeryHigh,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  '${risk.score}% · $level',
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: risk.score / 100, minHeight: 8),
            if (risk.factors.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                l10n.contributingFactors,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              for (final factor in risk.factors)
                Text('• $factor', style: const TextStyle(fontSize: 12)),
            ],
          ],
        ),
      ),
    );
  }
}
