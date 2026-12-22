import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/intelligence_metadata_card.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import '../../health_intelligence/models/health_intelligence_models.dart';
import '../controllers/data_quality_controller.dart';

/// Explains why a screening result is complete, stale, or limited, using the
/// ML envelope returned by the backend.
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
                      trailing: Text(intelligence.modelVersion ?? '--'),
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
              if (result.assessment != null) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.organSystems,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        for (final system in result.assessment!.systems)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '${system.organ}: ${system.status}',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
