import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/progress_ring.dart';
import 'package:mobile/data/repositories/progress_repository.dart';
import 'package:mobile/features/progress/models/progress_models.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

/// Progress tab backed by the real progress overview from the backend.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, this.loader});

  /// Optional loader for tests; production resolves the repository from
  /// [AppBindingsScope].
  final Future<ProgressOverview> Function()? loader;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with ReloadOnLocaleChange<ProgressScreen> {
  ProgressOverview? _overview;
  bool _loading = true;
  bool _error = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!shouldReloadForLocale(context)) return;
    _load();
  }

  Future<void> _load() async {
    final loader = widget.loader;
    final ProgressRepository? repository = loader == null
        ? AppBindingsScope.maybeOf(context)?.progressRepository
        : null;
    if (loader == null && repository == null) {
      setState(() {
        _loading = false;
        _error = true;
      });
      return;
    }
    setState(() {
      _loading = _overview == null;
      _error = false;
    });
    try {
      final overview = loader != null
          ? await loader()
          : (await repository!.getOverviewCached()).data;
      if (!mounted) return;
      setState(() {
        _overview = overview;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
        children: [
          Text(
            l10n.progressSummary,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.keepGoing,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          ..._body(context, l10n),
        ],
      ),
    );
  }

  List<Widget> _body(BuildContext context, AppLocalizations l10n) {
    if (_loading) {
      return const [
        FitSenseLoadingSkeleton(height: 140, radius: 24),
        SizedBox(height: 16),
        FitSenseLoadingSkeleton(height: 190, radius: 24),
        SizedBox(height: 16),
        FitSenseLoadingSkeleton(height: 92, radius: 24),
      ];
    }
    if (_error) {
      return [
        FitSenseErrorState(
          title: l10n.progressSummary,
          message: l10n.loadFailedMessage,
          retryLabel: l10n.retry,
          onRetry: _load,
        ),
      ];
    }
    final overview = _overview ?? const ProgressOverview();
    final consistency = overview.consistencyPercent.clamp(0, 100);
    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              ProgressRing(
                value: consistency / 100,
                centerLabel: '$consistency%',
                caption: l10n.goal,
                size: 104,
                strokeWidth: 10,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  l10n.keepGoing,
                  style: const TextStyle(height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.thisWeek,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              if (overview.days.isEmpty)
                Text(
                  l10n.noActivity,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final day in overview.days)
                      _ProgressBar(
                        day: _dayLabel(day.date, l10n),
                        value: (day.goalPercent / 100).clamp(0.05, 1),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _SummaryCard(
              value: '$consistency%',
              label: l10n.consistency,
              icon: Icons.trending_up,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryCard(
              value: '${overview.completedWorkouts}',
              label: l10n.completed,
              icon: Icons.check_circle_outline,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _SummaryCard(
              value: overview.caloriesBurned.toStringAsFixed(0),
              label: l10n.calories,
              icon: Icons.local_fire_department_outlined,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryCard(
              value: '${overview.activeDays}',
              label: l10n.activeDays,
              icon: Icons.calendar_today_outlined,
            ),
          ),
        ],
      ),
    ];
  }

  static String _dayLabel(DateTime date, AppLocalizations l10n) {
    final index = date.weekday - 1;
    const en = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const id = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
    return (l10n.isIndonesian ? id : en)[index.clamp(0, 6)];
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.day, required this.value});

  final String day;
  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: 22,
          height: 116 * value + 12,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(height: 8),
        Text(day, style: TextStyle(color: scheme.onSurfaceVariant)),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: 14),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(label, style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
