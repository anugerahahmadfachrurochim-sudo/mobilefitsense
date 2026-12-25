import 'package:material_ui/material_ui.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/utils/constants/app_sizes.dart';
import 'package:mobile/common/widgets/app_button.dart';
import 'package:mobile/common/widgets/app_snackbar.dart';
import 'package:mobile/common/widgets/app_text_field.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/data/services/health_api.dart';
import 'package:mobile/common/widgets/health_alert_card.dart';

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
  MeasurementSubmitter? _resolvedSubmitter;
  bool _resolved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_resolved) return;
    _resolved = true;
    final bindings = AppBindingsScope.maybeOf(context);
    _resolvedSubmitter =
        widget.submitter ?? bindings?.healthApi.submitMeasurement;
  }

  @override
  void dispose() {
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
                  Text(
                    l10n.noHealthDataMessage,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                  if (_saved) ...[
                    const SizedBox(height: AppSizes.large),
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
                  ],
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
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return requiredField ? l10n.fillRequired : null;
    }
    final parsed = int.tryParse(text);
    if (parsed == null || parsed < min || parsed > max) {
      return l10n.invalidNumber;
    }
    return null;
  }

  String? _validateDouble(
    String? value, {
    required double min,
    required double max,
  }) {
    final l10n = AppLocalizations.of(context);
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final parsed = double.tryParse(text.replaceAll(',', '.'));
    if (parsed == null || parsed < min || parsed > max) {
      return l10n.invalidNumber;
    }
    return null;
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
    setState(() => _saving = true);
    try {
      final result = await _submitMeasurement(
        measuredAt: DateTime.now(),
        heartRate: _optionalInt(_heartRateController),
        restingHeartRate: _optionalInt(_restingController),
        weightKg: _optionalDouble(_weightController),
        sleepMinutes: _optionalInt(_sleepController),
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = true;
        _queued = result.queued;
        _alerts = result.alerts;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackBar.show(context, AppLocalizations.of(context).saveFailed);
    }
  }

  Future<HealthSubmissionResult> _submitMeasurement({
    required DateTime measuredAt,
    int? heartRate,
    int? restingHeartRate,
    double? weightKg,
    int? sleepMinutes,
  }) async {
    final poster = widget.poster;
    if (poster != null) {
      final alerts = await poster(
        measuredAt: measuredAt,
        heartRate: heartRate,
        restingHeartRate: restingHeartRate,
        weightKg: weightKg,
        sleepMinutes: sleepMinutes,
      );
      return HealthSubmissionResult(alerts: alerts);
    }
    final submitter = _resolvedSubmitter;
    if (submitter != null) {
      return submitter(
        measuredAt: measuredAt,
        heartRate: heartRate,
        restingHeartRate: restingHeartRate,
        weightKg: weightKg,
        sleepMinutes: sleepMinutes,
      );
    }
    return HealthApi().submitMeasurement(
      measuredAt: measuredAt,
      heartRate: heartRate,
      restingHeartRate: restingHeartRate,
      weightKg: weightKg,
      sleepMinutes: sleepMinutes,
    );
  }
}
