import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/insight_card.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/data/repositories/insights_repository.dart';
import 'package:mobile/features/insights/models/insight_models.dart';
import 'package:mobile/features/insights/insight_detail.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

/// Personal insights backed by the ML-generated feed from the backend.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, this.loader});

  /// Optional loader for tests; production resolves the repository from
  /// [AppBindingsScope].
  final Future<InsightFeedModel> Function()? loader;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen>
    with ReloadOnLocaleChange<InsightsScreen> {
  InsightFeedModel? _feed;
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
    final InsightsRepository? repository = loader == null
        ? AppBindingsScope.maybeOf(context)?.insightsRepository
        : null;
    if (loader == null && repository == null) {
      setState(() {
        _loading = false;
        _error = true;
      });
      return;
    }
    setState(() {
      _loading = _feed == null;
      _error = false;
    });
    try {
      final feed = loader != null
          ? await loader()
          : (await repository!.getFeedCached()).data;
      if (!mounted) return;
      setState(() {
        _feed = feed;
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.personalInsights)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
        children: [
          Text(
            l10n.insightDisclaimer,
            style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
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
        FitSenseLoadingSkeleton(height: 130, radius: 24),
        SizedBox(height: 12),
        FitSenseLoadingSkeleton(height: 130, radius: 24),
      ];
    }
    if (_error) {
      return [
        FitSenseErrorState(
          title: l10n.personalInsights,
          message: l10n.loadFailedMessage,
          retryLabel: l10n.retry,
          onRetry: _load,
        ),
      ];
    }
    final items = _feed?.items ?? const [];
    if (items.isEmpty) {
      return [
        FitSenseEmptyState(
          icon: Icons.auto_awesome_outlined,
          title: l10n.personalInsights,
          message: l10n.completeWorkout,
        ),
      ];
    }
    return [
      for (final item in items) ...[
        InsightCard(
          title: item.title,
          summary: item.summary,
          evidence: item.evidence.isEmpty
              ? item.disclaimer
              : item.evidence.join(' • '),
          priority: item.priority,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => insightDetail(item, l10n),
            ),
          ),
          actionLabel: item.recommendedActions.isEmpty ? null : l10n.viewDetail,
          onAction: item.recommendedActions.isEmpty
              ? null
              : () => showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(item.title),
                    content: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final action in item.recommendedActions)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text('• $action'),
                            ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: Text(l10n.close),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }
}
