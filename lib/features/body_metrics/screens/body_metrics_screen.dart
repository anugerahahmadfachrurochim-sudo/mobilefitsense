import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/app_snackbar.dart';
import '../../../common/widgets/app_sheets.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/error_state.dart';
import '../../../common/widgets/loading_skeleton.dart';
import '../../../common/widgets/metric_stat_card.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/formatters/app_formatters.dart';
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

  Future<BodyMetricInput?> _openForm([BodyMetric? metric]) =>
      showAppSheet<BodyMetricInput>(
        context: context,
        builder: (_) => _BodyMetricFormSheet(metric: metric),
      );

  Future<void> _add() async {
    final input = await _openForm();
    if (input == null || !mounted) return;
    try {
      await _controller.addMetric(input);
      if (mounted) {
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).bodyMetricSaved,
          type: AppSnackBarType.success,
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).bodyMetricSaveFailed,
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _edit(BodyMetric metric) async {
    final input = await _openForm(metric);
    if (input == null || !mounted) return;
    try {
      await _controller.updateMetric(metric.id, input);
      if (mounted) {
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).bodyMetricUpdated,
          type: AppSnackBarType.success,
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).bodyMetricUpdateFailed,
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _delete(BodyMetric metric) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmSheet(
      context: context,
      title: l10n.deleteLabel,
      message: l10n.bodyMetricDeleteConfirm,
      confirmLabel: l10n.deleteLabel,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    try {
      await _controller.deleteMetric(metric.id);
      if (mounted) {
        AppSnackBar.show(
          context,
          l10n.bodyMetricDeleted,
          type: AppSnackBarType.success,
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(
          context,
          l10n.bodyMetricDeleteFailed,
          type: AppSnackBarType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.bodyMetrics))),
      floatingActionButton: FloatingActionButton(
        onPressed: _controller.saving ? null : _add,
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
              actionLabel: l10n.logBodyMetric,
              onAction: _add,
              icon: Icons.monitor_weight_outlined,
            );
          }
          return RefreshIndicator(
            onRefresh: _controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              children: [
                _Summary(items: items),
                const SizedBox(height: 20),
                Text(
                  l10n.bodyMetricHistory,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final metric in items) ...[
                  _MetricCard(
                    metric: metric,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => bodyMetricDetail(
                          metric,
                          l10n,
                          onEdit: () => _edit(metric),
                          onDelete: () => _delete(metric),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.items});

  final List<BodyMetric> items;

  String _value(double? value, String unit) =>
      value == null ? '--' : '${value.toStringAsFixed(1)} $unit';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final latest = items.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.bodyMetricSummary, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: MetricStatCard(
                value: _value(latest.weightKg, 'kg'),
                label: l10n.bodyMetricLatestWeight,
                icon: Icons.monitor_weight_outlined,
                tint: const Color(0xFFFFE8D2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetricStatCard(
                value: _value(latest.bodyFatPercent, '%'),
                label: l10n.bodyMetricLatestFat,
                icon: Icons.percent,
                tint: const Color(0xFFE2F4FF),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: MetricStatCard(
                value: _value(latest.muscleMassKg, 'kg'),
                label: l10n.bodyMetricLatestMuscle,
                icon: Icons.fitness_center_outlined,
                tint: const Color(0xFFE8F5E9),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetricStatCard(
                value: _value(latest.waistCm, 'cm'),
                label: l10n.bodyMetricLatestWaist,
                icon: Icons.straighten_outlined,
                tint: const Color(0xFFF3E5F5),
              ),
            ),
          ],
        ),
        if (latest.measuredAt != null) ...[
          const SizedBox(height: 8),
          Text(
            AppFormatters.dateTime(latest.measuredAt),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric, required this.onTap});

  final BodyMetric metric;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parts = <String>[
      if (metric.weightKg != null) '${metric.weightKg!.toStringAsFixed(1)} kg',
      if (metric.bodyFatPercent != null)
        '${metric.bodyFatPercent!.toStringAsFixed(1)}% ${l10n.bodyFatPercent}',
      if (metric.muscleMassKg != null)
        '${metric.muscleMassKg!.toStringAsFixed(1)} kg ${l10n.muscleMassKg}',
      if (metric.waistCm != null)
        '${metric.waistCm!.toStringAsFixed(1)} cm ${l10n.waistCm}',
    ];
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.monitor_weight_outlined)),
        title: Text(parts.join(' · ')),
        subtitle: Text(
          metric.measuredAt == null
              ? l10n.lastMeasured
              : AppFormatters.dateTime(metric.measuredAt),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _BodyMetricFormSheet extends StatefulWidget {
  const _BodyMetricFormSheet({this.metric});

  final BodyMetric? metric;

  @override
  State<_BodyMetricFormSheet> createState() => _BodyMetricFormSheetState();
}

class _BodyMetricFormSheetState extends State<_BodyMetricFormSheet> {
  late final TextEditingController _weight;
  late final TextEditingController _fat;
  late final TextEditingController _muscle;
  late final TextEditingController _waist;
  late DateTime _measuredAt;
  String? _error;

  @override
  void initState() {
    super.initState();
    final metric = widget.metric;
    _weight = TextEditingController(text: _text(metric?.weightKg));
    _fat = TextEditingController(text: _text(metric?.bodyFatPercent));
    _muscle = TextEditingController(text: _text(metric?.muscleMassKg));
    _waist = TextEditingController(text: _text(metric?.waistCm));
    _measuredAt = metric?.measuredAt?.toLocal() ?? DateTime.now();
  }

  String _text(double? value) => value == null ? '' : value.toString();

  @override
  void dispose() {
    _weight.dispose();
    _fat.dispose();
    _muscle.dispose();
    _waist.dispose();
    super.dispose();
  }

  double? _value(TextEditingController controller) {
    final text = controller.text.trim().replaceAll(',', '.');
    return text.isEmpty ? null : double.tryParse(text);
  }

  BodyMetricInput get _input => BodyMetricInput(
    weightKg: _value(_weight),
    bodyFatPercent: _value(_fat),
    muscleMassKg: _value(_muscle),
    waistCm: _value(_waist),
    measuredAt: _measuredAt,
  );

  String? _messageFor(String? key, AppLocalizations l10n) => switch (key) {
    'validation_body_metric_required' => l10n.bodyMetricValidationRequired,
    'validation_weight_range' => l10n.bodyMetricValidationWeight,
    'validation_body_fat_range' => l10n.bodyMetricValidationFat,
    'validation_muscle_range' => l10n.bodyMetricValidationMuscle,
    'validation_waist_range' => l10n.bodyMetricValidationWaist,
    _ => key == null ? null : l10n.bodyMetricValidationRequired,
  };

  Future<void> _pickDate() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showAppDatePickerSheet(
      context: context,
      title: l10n.measuredAt,
      initialDate: _measuredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      saveLabel: l10n.save,
      cancelLabel: l10n.cancel,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _measuredAt = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _measuredAt.hour,
        _measuredAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showAppTimePickerSheet(
      context: context,
      title: l10n.measuredAt,
      initialTime: TimeOfDay.fromDateTime(_measuredAt),
      saveLabel: l10n.save,
      cancelLabel: l10n.cancel,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _measuredAt = DateTime(
        _measuredAt.year,
        _measuredAt.month,
        _measuredAt.day,
        selected.hour,
        selected.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final input = _input;
    final isEditing = widget.metric != null;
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
            isEditing ? l10n.editBodyMetric : l10n.logBodyMetric,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _field(_weight, l10n.weightKg),
                  _field(_fat, l10n.bodyFatPercent),
                  _field(_muscle, l10n.muscleMassKg),
                  _field(_waist, l10n.waistCm),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(AppFormatters.date(_measuredAt)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickTime,
                          icon: const Icon(Icons.schedule_outlined),
                          label: Text(AppFormatters.time(_measuredAt)),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _error!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                  ],
                ],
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
                  onPressed: input.validationErrorKey == null
                      ? () => Navigator.pop(context, input)
                      : () => setState(
                          () => _error = _messageFor(
                            input.validationErrorKey,
                            l10n,
                          ),
                        ),
                  child: Text(l10n.save),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      onChanged: (_) => setState(() {}),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
    );
  }
}
