import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

/// Risk predictions produced by the ML / neural-network registry.
///
/// Shows only the entries the backend actually returned, with their localized
/// interpretation, and nothing at all when the registry had nothing to say.
class ModelRiskCard extends StatelessWidget {
  const ModelRiskCard({super.key, required this.models});

  final Map<String, dynamic> models;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final predictions = models['predictions'];
    if (predictions is! Map<String, dynamic>) return const SizedBox.shrink();
    final rows = <Widget>[];
    for (final entry in predictions.entries) {
      final value = entry.value;
      if (value is! Map) continue;
      final label = _label(entry.key, l10n);
      final display = _value(value);
      if (label == null || display == null) continue;
      rows.add(
        ListTile(
          dense: true,
          title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          // Long interpretations live in the subtitle: a trailing widget
          // would squeeze the title to a single character per line.
          subtitle: Text(display),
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

  static String? _label(String key, AppLocalizations l10n) => switch (key) {
    'cardiovascularScreening' => l10n.cardiovascularRisk,
    'metabolicScreening' => l10n.diabetesRisk,
    'symptomRisk' => l10n.symptomChecker,
    'intensity' => l10n.mlIntensity,
    'fitness' => l10n.mlScore,
    'calories' => l10n.calories,
    'caloriesNeural' => l10n.mlNeuralCalories,
    _ => null,
  };

  static String? _value(Map value) {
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
