import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../activity/activity_labels.dart';
import '../../activity/models/activity_models.dart';
import '../services/wear_local_store.dart';
import '../wear_scaffold.dart';

/// Activity & Workout history on Wear OS, merging synced backend activities
/// with locally queued watch sessions.
class WearHistoryScreen extends StatefulWidget {
  const WearHistoryScreen({super.key, this.localStore});

  final WearLocalStore? localStore;

  @override
  State<WearHistoryScreen> createState() => _WearHistoryScreenState();
}

class _WearHistoryScreenState extends State<WearHistoryScreen> {
  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();
  List<ActivityRecord> _synced = const [];
  List<ActivityRecord> _queued = const [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final bindings = AppBindingsScope.maybeOf(context);
    setState(() => _loading = true);
    try {
      final pending = await _localStore.pending();
      final queued = pending
          .where((item) => item['type'] == 'workout' && item['payload'] is Map)
          .map((item) {
            final p = Map<String, dynamic>.from(item['payload'] as Map);
            return ActivityRecord(
              id: (item['id'] ?? '').toString(),
              kind: ActivityKind.fromApi(p['kind']?.toString()),
              title: (p['title'] ?? p['kind'] ?? 'Workout').toString(),
              startedAt:
                  DateTime.tryParse(p['startedAt']?.toString() ?? '') ??
                  DateTime.now().toUtc(),
              durationMinutes: (p['durationMinutes'] as num?)?.toInt() ?? 1,
              calories: (p['calories'] as num?)?.toDouble() ?? 0,
              averageHeartRate: (p['averageHeartRate'] as num?)?.toInt(),
              source: 'wearable',
            );
          })
          .toList(growable: false);

      List<ActivityRecord> synced = const [];
      if (bindings != null) {
        try {
          final overview = await bindings.activityRepository.getOverviewCached();
          synced = overview.data.activities;
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _queued = queued.reversed.toList(growable: false);
        _synced = synced.take(20).toList(growable: false);
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WearScaffold(
      title: l10n.wearHistory,
      showBackButton: true,
      children: [
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: FitSenseTheme.lime,
                ),
              ),
            ),
          )
        else if (_queued.isEmpty && _synced.isEmpty)
          WearCard(
            child: Text(
              l10n.wearHistoryEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(color: FitSenseTheme.muted, fontSize: 11),
            ),
          )
        else ...[
          for (final item in _queued) ...[
            _ActivityHistoryCard(
              record: item,
              badge: l10n.wearHistoryPendingBadge,
              badgeColor: FitSenseTheme.orange,
              l10n: l10n,
            ),
            const SizedBox(height: 6),
          ],
          for (final item in _synced) ...[
            _ActivityHistoryCard(record: item, l10n: l10n),
            const SizedBox(height: 6),
          ],
        ],
      ],
    );
  }
}

class _ActivityHistoryCard extends StatelessWidget {
  const _ActivityHistoryCard({
    required this.record,
    required this.l10n,
    this.badge,
    this.badgeColor,
  });

  final ActivityRecord record;
  final AppLocalizations l10n;
  final String? badge;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final bpmText = record.averageHeartRate != null
        ? ' · ${record.averageHeartRate} bpm'
        : '';
    return WearCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Icon(
            activityKindIcon(record.kind),
            color: FitSenseTheme.orange,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        record.title.isNotEmpty
                            ? record.title
                            : activityKindLabel(record.kind, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (badge != null)
                      Text(
                        badge!,
                        style: TextStyle(
                          color: badgeColor ?? FitSenseTheme.lime,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${record.durationMinutes} min · ${record.calories.round()} ${l10n.caloriesUnit}$bpmText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: FitSenseTheme.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
