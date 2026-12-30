import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../health/models/health_model.dart';
import '../../insights/models/insight_models.dart';
import '../wear_scaffold.dart';

/// Displays personal health insights and active heart-rate/vital alerts
/// directly on Wear OS.
class WearInsightsScreen extends StatefulWidget {
  const WearInsightsScreen({super.key});

  @override
  State<WearInsightsScreen> createState() => _WearInsightsScreenState();
}

class _WearInsightsScreenState extends State<WearInsightsScreen> {
  List<InsightItem> _insights = const [];
  List<HealthAlertModel> _alerts = const [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    setState(() => _loading = true);
    try {
      List<InsightItem> insights = const [];
      List<HealthAlertModel> alerts = const [];
      try {
        insights = (await bindings.insightsRepository.getFeedCached()).data.items;
      } catch (_) {}
      try {
        alerts = (await bindings.healthApi.getSummary()).alerts;
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _insights = insights.take(6).toList(growable: false);
        _alerts = alerts.take(4).toList(growable: false);
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WearScaffold(
      title: l10n.wearInsights,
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
        else ...[
          Text(
            l10n.wearAlerts,
            style: const TextStyle(
              color: FitSenseTheme.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          if (_alerts.isEmpty)
            WearCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: FitSenseTheme.lime,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.wearNoAlerts,
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
              ),
            )
          else
            for (final alert in _alerts) ...[
              WearCard(
                borderColor: const Color(0xFFFF453A).withValues(alpha: 0.45),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.title,
                      style: const TextStyle(
                        color: Color(0xFFFF453A),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      alert.message,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],
          const SizedBox(height: 8),
          Text(
            l10n.wearInsights,
            style: const TextStyle(
              color: FitSenseTheme.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          if (_insights.isEmpty)
            WearCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(
                l10n.wearInsightsEmpty,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: FitSenseTheme.muted,
                  fontSize: 11,
                ),
              ),
            )
          else
            for (final item in _insights) ...[
              WearCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: FitSenseTheme.lime,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.summary,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],
          const SizedBox(height: 6),
          Text(
            l10n.wearMedicalDisclaimer,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.muted, fontSize: 9),
          ),
        ],
      ],
    );
  }
}
