import 'package:material_ui/material_ui.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/utils/constants/app_sizes.dart';
import 'package:mobile/common/widgets/app_button.dart';
import 'package:mobile/common/widgets/app_snackbar.dart';
import 'package:mobile/common/widgets/app_text_field.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/features/health/controllers/health_controller.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/data/services/health_api.dart';
import 'package:mobile/common/widgets/health_alert_card.dart';
import 'package:mobile/utils/validators/app_validators.dart';
import 'health_sync_screen.dart';

/// Legacy poster signature kept so existing callers and tests keep working.
typedef MeasurementPoster = Future<List<HealthAlertModel>> Function({
  required DateTime measuredAt,
  int? heartRate,
  int? restingHeartRate,
  double? weightKg,
  int? sleepMinutes,
});

/// Offline-aware submitter that reports whether the write was queued.
typedef MeasurementSubmitter = Future<HealthSubmissionResult> Function({
  required DateTime measuredAt,
  int? heartRate,
  int? restingHeartRate,
  double? weightKg,
  int? sleepMinutes,
});

class LogHealthMeasurementScreen extends StatefulWidget {
  const LogHealthMeasurementScreen({super.key, this.poster, this.submitter});

  final MeasurementPoster? poster;
  final MeasurementSubmitter? submitter;

  @override
  State<LogHealthMeasurementScreen> createState() =>
      _LogHealthMeasurementScreenState();
}

class _LogHealthMeasurementScreenState
    extends State<LogHealthMeasurementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _restingController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _weightController = TextEditingController();
  final _sleepController = TextEditingController();
  bool _saving = false;
  bool _saved = false;
  bool _queued = false;
  List<HealthAlertModel> _alerts = const [];
  HealthController? _healthController;
  bool _resolved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_resolved) return;
    _resolved = true;
    final bindings = AppBindingsScope.maybeOf(context);
    _healthController = HealthController(
      api: bindings?.healthApi,
      measurementPoster: widget.poster,
      measurementSubmitter:
          widget.submitter ??
          (widget.poster == null ? bindings?.healthApi.submitMeasurement : null),
    );
  }

  @override
  void dispose() {
    _healthController?.dispose();
    for (final controller in [
      _restingController,
      _heartRateController,
      _weightController,
      _sleepController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.addMeasurement))),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: AppSizes.pagePadding,
                children: [
                  if (_saved) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              _queued
                                  ? Icons.cloud_upload_outlined
                                  : Icons.check_circle_outline,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _queued
                                    ? l10n.measurementQueued
                                    : l10n.measurementSaved,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.medium),
                  ],
                  Text(
                    l10n.noHealthDataMessage,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.watch_outlined),
                      title: Text(l10n.healthSync),
                      subtitle: Text(
                        l10n.healthSyncSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const HealthSyncScreen(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.large),
                  AppTextField(
                    controller: _restingController,
                    label: l10n.restingHeartRate,
                    icon: Icons.favorite_border,
                    keyboardType: TextInputType.number,
                    validator: (value) => _validateInt(
                      value,
                      requiredField: true,
                      min: 30,
                      max: 200,
                    ),
                  ),
                  const SizedBox(height: AppSizes.medium),
                  AppTextField(
                    controller: _heartRateController,
                    label: l10n.heartRate,
                    icon: Icons.monitor_heart_outlined,
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        _validateInt(value, min: 30, max: 240),
                  ),
                  const SizedBox(height: AppSizes.medium),
                  AppTextField(
                    controller: _weightController,
                    label: l10n.weight,
                    icon: Icons.scale_outlined,
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        _validateDouble(value, min: 25, max: 350),
                  ),
                  const SizedBox(height: AppSizes.medium),
                  AppTextField(
                    controller: _sleepController,
                    label: l10n.sleepMinutesLabel,
                    icon: Icons.bedtime_outlined,
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        _validateInt(value, min: 0, max: 1440),
                  ),
                  ..._alerts.map(
                    (alert) => Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: HealthAlertCard(alert: alert),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: AppButton(
              label: l10n.saveMeasurement,
              icon: Icons.check,
              loading: _saving,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }

  String? _validateInt(
    String? value, {
    bool requiredField = false,
    required int min,
    required int max,
  }) {
    final l10n = AppLocalizations.of(context);
    if (requiredField) {
      final missing = AppValidators.required(value, message: l10n.fillRequired);
      if (missing != null) return missing;
    }
    return AppValidators.integer(
      value,
      min: min,
      max: max,
      message: l10n.invalidNumber,
    );
  }

  String? _validateDouble(
    String? value, {
    required double min,
    required double max,
  }) {
    final l10n = AppLocalizations.of(context);
    return AppValidators.decimal(
      value,
      min: min,
      max: max,
      message: l10n.invalidNumber,
    );
  }

  int? _optionalInt(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : int.tryParse(text);
  }

  double? _optionalDouble(TextEditingController controller) {
    final text = controller.text.trim().replaceAll(',', '.');
    return text.isEmpty ? null : double.tryParse(text);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final controller = _healthController;
    if (controller == null) return;
    setState(() => _saving = true);
    await controller.submitMeasurement(
      measuredAt: DateTime.now(),
      heartRate: _optionalInt(_heartRateController),
      restingHeartRate: _optionalInt(_restingController),
      weightKg: _optionalDouble(_weightController),
      sleepMinutes: _optionalInt(_sleepController),
    );
    if (!mounted) return;
    final alertsState = controller.alertsState;
    if (alertsState.hasError) {
      setState(() => _saving = false);
      AppSnackBar.show(context, AppLocalizations.of(context).saveFailed);
      return;
    }
    setState(() {
      _saving = false;
      _saved = true;
      _queued = controller.lastSubmissionQueued;
      _alerts = alertsState.data ?? const [];
    });
  }
}
