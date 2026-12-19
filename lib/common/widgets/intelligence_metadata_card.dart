import 'package:material_ui/material_ui.dart';

import '../../../data/models/intelligence_result.dart';
import '../../../localization/app_localizations.dart';
import '../../features/health_intelligence/intelligence_labels.dart';

/// Shared metadata panel for every intelligence result: status, data quality,
/// confidence, provenance, safety flags, and bounded limitations.
class IntelligenceMetadataCard extends StatelessWidget {
  const IntelligenceMetadataCard({super.key, required this.intelligence});

  final IntelligenceResult intelligence;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MetaChip(
                  label: intelligenceStatusLabel(l10n, intelligence.status),
                ),
                _MetaChip(
                  label:
                      '${l10n.intelligenceDataQuality}: '
                      '${intelligenceQualityLabel(l10n, intelligence.dataQuality)}',
                ),
                _MetaChip(
                  label:
                      '${l10n.intelligenceConfidence}: '
                      '${intelligenceConfidenceLabel(intelligence)}',
                ),
              ],
            ),
            if (intelligence.sources.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.intelligenceSource, style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final source in intelligence.sources)
                    Chip(label: Text(intelligenceSourceLabel(l10n, source))),
                ],
              ),
            ],
            if (intelligence.safetyFlagKeys.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final flag in intelligence.safetyFlagKeys)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 18,
                              color: theme.colorScheme.onErrorContainer,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                intelligenceSafetyLabel(l10n, flag),
                                style: TextStyle(
                                  color: theme.colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (intelligence.limitationKeys.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.intelligenceLimitations,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              for (final key in intelligence.limitationKeys)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${intelligenceLimitationLabel(l10n, key)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(label));
  }
}
