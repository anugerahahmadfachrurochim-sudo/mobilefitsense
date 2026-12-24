import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/app_sheets.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/error_state.dart';
import '../../../common/widgets/loading_skeleton.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/locale/reload_on_locale.dart';
import '../body_metric_detail.dart';
import '../controllers/body_metrics_controller.dart';
import '../models/body_metric_models.dart';

class BodyMetricsScreen extends StatefulWidget {
  const BodyMetricsScreen({super.key, this.loader});

  final Future<List<BodyMetric>> Function()? loader;

  @override
  State<BodyMetricsScreen> createState() => _BodyMetricsScreenState();
}

class _BodyMetricsScreenState extends State<BodyMetricsScreen>
    with ReloadOnLocaleChange<BodyMetricsScreen> {
  late final BodyMetricsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BodyMetricsController(loader: widget.loader);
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

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    final input = await showAppSheet<BodyMetricInput>(
      context: context,
      builder: (_) => const _AddBodyMetricSheet(),
    );
    if (input == null || !mounted) return;
    try {
      await _controller.addMetric(input);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.bodyMetrics))),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final state = _controller.state;
          if (state.isLoading || state.isIdle) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  FitSenseLoadingSkeleton(height: 80),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 64),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 64),
                ],
              ),
            );
          }
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _controller.load,
            );
          }
          final items = state.data ?? const [];
          if (items.isEmpty) {
            return FitSenseEmptyState(
              title: l10n.noBodyMetrics,
              message: l10n.noBodyMetricsMessage,
              icon: Icons.monitor_weight_outlined,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final metric = items[index];
              final parts = <String>[
                if (metric.weightKg != null)
                  '${metric.weightKg!.toStringAsFixed(1)} kg',
                if (metric.bodyFatPercent != null)
                  '${metric.bodyFatPercent!.toStringAsFixed(1)}% ${l10n.bodyFatPercent}',
                if (metric.muscleMassKg != null)
                  '${metric.muscleMassKg!.toStringAsFixed(1)} kg ${l10n.muscleMassKg}',
                if (metric.waistCm != null)
                  '${metric.waistCm!.toStringAsFixed(1)} cm ${l10n.waistCm}',
              ];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.monitor_weight_outlined),
                  ),
                  title: Text(
                    parts.isEmpty ? l10n.addMeasurement : parts.join(' · '),
                  ),
                  subtitle: Text(
                    metric.measuredAt?.toString() ?? l10n.lastMeasured,
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => bodyMetricDetail(metric, l10n),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AddBodyMetricSheet extends StatefulWidget {
  const _AddBodyMetricSheet();

  @override
  State<_AddBodyMetricSheet> createState() => _AddBodyMetricSheetState();
}

class _AddBodyMetricSheetState extends State<_AddBodyMetricSheet> {
  final _weight = TextEditingController();
  final _fat = TextEditingController();
  final _muscle = TextEditingController();
  final _waist = TextEditingController();

  @override
  void dispose() {
    _weight.dispose();
    _fat.dispose();
    _muscle.dispose();
    _waist.dispose();
    super.dispose();
  }

  double? _value(TextEditingController controller) =>
      controller.text.trim().isEmpty
      ? null
      : double.tryParse(controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final input = BodyMetricInput(
      weightKg: _value(_weight),
      bodyFatPercent: _value(_fat),
      muscleMassKg: _value(_muscle),
      waistCm: _value(_waist),
      measuredAt: DateTime.now(),
    );
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 4,
        bottom: 24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.logBodyMetric,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Builder(
                builder: (context) {
                  final colors = Theme.of(context).colorScheme;
                  final fields = [
                    TextField(
                      controller: _weight,
                      onChanged: (_) => setState(() {}),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.weightKg),
                    ),
                    TextField(
                      controller: _fat,
                      onChanged: (_) => setState(() {}),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.bodyFatPercent,
                      ),
                    ),
                    TextField(
                      controller: _muscle,
                      onChanged: (_) => setState(() {}),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.muscleMassKg),
                    ),
                    TextField(
                      controller: _waist,
                      onChanged: (_) => setState(() {}),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.waistCm),
                    ),
                  ];
                  return Theme(
                    // One shared surface: borderless fields split by thin dividers.
                    data: Theme.of(context).copyWith(
                      inputDecorationTheme: const InputDecorationTheme(
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: .45,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.outline),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (
                            var index = 0;
                            index < fields.length;
                            index++
                          ) ...[
                            if (index > 0) const Divider(height: 1),
                            fields[index],
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: input.hasValue
                      ? () => Navigator.pop(context, input)
                      : null,
                  child: Text(l10n.save),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
