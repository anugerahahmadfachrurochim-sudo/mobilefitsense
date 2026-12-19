import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

/// Banner that explains why the screen may be showing saved data and how many
/// local changes are still waiting to reach the backend.
class FitSenseOfflineNotice extends StatelessWidget {
  const FitSenseOfflineNotice({
    super.key,
    this.fromCache = false,
    this.savedAt,
    this.pendingWrites = 0,
    this.staleLabel,
  });

  final bool fromCache;
  final DateTime? savedAt;
  final int pendingWrites;

  /// Optional override for the stale-data headline. Health screens pass a
  /// domain-specific label here.
  final String? staleLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final title = fromCache ? staleLabel ?? l10n.staleHealthData : null;
    final message = fromCache
        ? l10n.offlineCachedData
        : l10n.pendingSyncWrites(pendingWrites);
    return Card(
      color: scheme.secondaryContainer.withValues(alpha: .6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              fromCache ? Icons.cloud_off_outlined : Icons.sync_outlined,
              color: scheme.onSecondaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    message,
                    style: TextStyle(color: scheme.onSecondaryContainer),
                  ),
                  if (fromCache && pendingWrites > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      l10n.pendingSyncWrites(pendingWrites),
                      style: TextStyle(color: scheme.onSecondaryContainer),
                    ),
                  ],
                  if (fromCache && savedAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _formatSavedAt(savedAt!),
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSecondaryContainer.withValues(
                          alpha: .75,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatSavedAt(DateTime savedAt) {
    final local = savedAt.toLocal();
    final minute = local.minute.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    return '${local.day}/${local.month}/${local.year} $hour:$minute';
  }
}
