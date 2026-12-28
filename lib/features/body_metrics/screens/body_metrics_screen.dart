import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../common/widgets/app_snackbar.dart';
import '../../../common/widgets/app_sheets.dart';
import '../../../common/widgets/error_state.dart';
import '../../../common/widgets/loading_skeleton.dart';
import '../../../data/repositories/repository_support.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/formatters/app_formatters.dart';
import '../../../utils/locale/reload_on_locale.dart';
import '../controllers/body_metrics_controller.dart';
import '../controllers/body_profile_controller.dart';
import '../models/body_metric_models.dart';

class BodyMetricsScreen extends StatefulWidget {
  const BodyMetricsScreen({
    super.key,
    this.profileLoader,
    this.metricsLoader,
  });

  final Future<BodyProfile?> Function()? profileLoader;
  final Future<List<BodyMetric>> Function()? metricsLoader;

  @override
  State<BodyMetricsScreen> createState() => _BodyMetricsScreenState();
}

class _BodyMetricsScreenState extends State<BodyMetricsScreen>
    with ReloadOnLocaleChange<BodyMetricsScreen> {
  BodyProfileController? _profileController;
  BodyMetricsController? _metricsController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_profileController == null || _metricsController == null) {
      final bindings = AppBindingsScope.maybeOf(context);
      _profileController = BodyProfileController(
        loader: widget.profileLoader,
        repository: bindings?.bodyProfileRepository,
        personalizationRepository: bindings?.personalizationRepository,
      );
      _metricsController = BodyMetricsController(
        loader: widget.metricsLoader,
        repository: bindings?.bodyMetricsRepository,
      );
    }
    if (shouldReloadForLocale(context)) {
      _profileController?.load();
      _metricsController?.load();
    }
  }

  @override
  void dispose() {
    _profileController?.dispose();
    _metricsController?.dispose();
    super.dispose();
  }

  Future<void> _editProfile([BodyProfile? profile]) async {
    final controller = _profileController;
    if (controller == null) return;
    final input = await showAppSheet<BodyProfileInput>(
      context: context,
      builder: (_) => _BodyProfileFormSheet(profile: profile),
    );
    if (input == null || !mounted) return;
    try {
      await controller.save(input);
      if (mounted) {
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).bodyProfileSaved,
          type: AppSnackBarType.success,
        );
      }
    } on QueuedWriteException {
      if (mounted) {
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).wearWorkoutQueued,
          type: AppSnackBarType.info,
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).bodyProfileSaveFailed,
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _logMetric([BodyMetric? metric]) async {
    final controller = _metricsController;
    if (controller == null) return;
    final input = await showAppSheet<BodyMetricInput>(
      context: context,
      builder: (_) => _BodyMetricFormSheet(metric: metric),
    );
    if (input == null || !mounted) return;
    try {
      if (metric == null) {
        await controller.addMetric(input);
      } else {
        await controller.updateMetric(metric.id, input);
      }
      if (mounted) {
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).bodyMetricSaved,
          type: AppSnackBarType.success,
        );
      }
    } on QueuedWriteException {
      if (mounted) {
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).wearWorkoutQueued,
          type: AppSnackBarType.info,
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

  Future<void> _deleteMetric(BodyMetric metric) async {
    final controller = _metricsController;
    if (controller == null) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteLabel),
        content: Text(l10n.bodyMetricDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteLabel),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await controller.deleteMetric(metric.id);
      if (mounted) {
        AppSnackBar.show(context, l10n.bodyMetricDeleted,
            type: AppSnackBarType.success);
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(context, l10n.bodyMetricDeleteFailed,
            type: AppSnackBarType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profileController = _profileController;
    final metricsController = _metricsController;
    if (profileController == null || metricsController == null) {
      return Scaffold(
        appBar: AppBar(title: Text(titleCase(l10n.bodyProfileTitle))),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.bodyProfileTitle))),
      body: AnimatedBuilder(
        animation: Listenable.merge([profileController, metricsController]),
        builder: (context, _) {
          final profileState = profileController.state;
          final metricsState = metricsController.state;
          final loading = profileState.isLoading ||
              profileState.isIdle ||
              metricsState.isLoading ||
              metricsState.isIdle;
          if (loading) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  FitSenseLoadingSkeleton(height: 120),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 180),
                ],
              ),
            );
          }
          if (profileState.hasError && profileState.data == null) {
            return FitSenseErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: () {
                profileController.load();
                metricsController.load();
              },
            );
          }

          final profile = profileState.data;
          final metrics = metricsState.data ?? const <BodyMetric>[];
          final latest = metrics.isNotEmpty ? metrics.first : null;

          return RefreshIndicator(
            onRefresh: () async {
              await Future.wait([
                profileController.load(),
                metricsController.load(),
              ]);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                Text(
                  l10n.bodyProfileSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                if (profile == null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.noBodyMetrics,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text(l10n.noBodyMetricsMessage),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: profileController.saving
                                  ? null
                                  : () => _editProfile(profile),
                              icon: const Icon(Icons.person_outline),
                              label: Text(l10n.adaptiveGoalCompleteProfile),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  _ProfileSummary(profile: profile),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: profileController.saving
                          ? null
                          : () => _editProfile(profile),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(l10n.adaptiveGoalCompleteProfile),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  l10n.bodyMetricHistory,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed:
                        metricsController.saving ? null : () => _logMetric(),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.adaptiveGoalUpdateMeasurements),
                  ),
                ),
                const SizedBox(height: 10),
                if (latest != null) _LatestMetricCard(metric: latest),
                if (latest != null) const SizedBox(height: 8),
                if (metrics.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.straighten_outlined,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.noBodyMetricsMessage,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final metric in metrics)
                    Card(
                      child: ListTile(
                        title: Text(_metricTitle(metric, l10n)),
                        subtitle: Text(
                          metric.measuredAt == null
                              ? '-'
                              : AppFormatters.date(metric.measuredAt!),
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') _logMetric(metric);
                            if (value == 'delete') _deleteMetric(metric);
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(value: 'edit', child: Text(l10n.editBodyMetric)),
                            PopupMenuItem(
                                value: 'delete', child: Text(l10n.deleteLabel)),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _metricTitle(BodyMetric metric, AppLocalizations l10n) {
    final parts = <String>[];
    if (metric.weightKg != null) {
      parts.add('${l10n.weightKg}: ${metric.weightKg!.toStringAsFixed(1)} kg');
    }
    if (metric.bodyFatPercent != null) {
      parts.add(
          '${l10n.bodyFatPercent}: ${metric.bodyFatPercent!.toStringAsFixed(1)} %');
    }
    if (metric.muscleMassKg != null) {
      parts.add(
          '${l10n.muscleMassKg}: ${metric.muscleMassKg!.toStringAsFixed(1)} kg');
    }
    if (metric.waistCm != null) {
      parts.add('${l10n.waistCm}: ${metric.waistCm!.toStringAsFixed(1)} cm');
    }
    return parts.isEmpty ? '-' : parts.join(' · ');
  }
}

class _LatestMetricCard extends StatelessWidget {
  const _LatestMetricCard({required this.metric});
  final BodyMetric metric;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String fmt(double? v, String unit) =>
        v == null ? '--' : '${v.toStringAsFixed(1)} $unit';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.bodyMetricSummary,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _MetricChip(
                    label: l10n.bodyMetricLatestWeight,
                    value: fmt(metric.weightKg, 'kg')),
                _MetricChip(
                    label: l10n.bodyMetricLatestFat,
                    value: fmt(metric.bodyFatPercent, '%')),
                _MetricChip(
                    label: l10n.bodyMetricLatestMuscle,
                    value: fmt(metric.muscleMassKg, 'kg')),
                _MetricChip(
                    label: l10n.bodyMetricLatestWaist,
                    value: fmt(metric.waistCm, 'cm')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.profile});

  final BodyProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gender = _genderLabel(profile.gender, l10n);
    final fitness = _fitnessLabel(profile.fitnessLevel, l10n);
    final hand = _handLabel(profile.handDominance, l10n);
    final target = _targetLabel(profile.exerciseTarget, l10n);
    final values = <(String, String)>[
      (l10n.genderLabel, gender),
      (
        l10n.bodyProfileBirthDate,
        profile.birthDate == null ? '--' : AppFormatters.date(profile.birthDate!),
      ),
      (l10n.heightCm, _number(profile.heightCm, 'cm')),
      (l10n.weightKg, _number(profile.weightKg, 'kg')),
      (l10n.waistCm, _number(profile.waistCm, 'cm')),
      (l10n.fitnessLevel, fitness),
      (l10n.handDominance, hand),
      (l10n.exerciseTarget, target),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.bodyMetricSummary,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SummaryValue(
                    label: l10n.bmi,
                    value: _number(profile.bmi, ''),
                    icon: Icons.monitor_weight_outlined,
                  ),
                ),
                Expanded(
                  child: _SummaryValue(
                    label: l10n.exerciseTarget,
                    value: target,
                    icon: Icons.flag_outlined,
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            for (final (label, value) in values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(label)),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(value, textAlign: TextAlign.end),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _number(double? value, String unit) => value == null
      ? '--'
      : '${value.toStringAsFixed(1)}${unit.isEmpty ? '' : ' $unit'}';
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 24),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(value, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
      ],
    );
  }
}

class _BodyProfileFormSheet extends StatefulWidget {
  const _BodyProfileFormSheet({this.profile});

  final BodyProfile? profile;

  @override
  State<_BodyProfileFormSheet> createState() => _BodyProfileFormSheetState();
}

class _BodyProfileFormSheetState extends State<_BodyProfileFormSheet> {
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _waist;
  late DateTime _birthDate;
  String? _gender;
  String? _fitnessLevel;
  String? _handDominance;
  String? _exerciseTarget;
  String? _error;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _height = TextEditingController(text: _text(profile?.heightCm));
    _weight = TextEditingController(text: _text(profile?.weightKg));
    _waist = TextEditingController(text: _text(profile?.waistCm));
    _birthDate = profile?.birthDate ?? DateTime(2000, 1, 1);
    _gender = _allowed(profile?.gender, const {'male', 'female', 'other'});
    _fitnessLevel = _allowed(
      profile?.fitnessLevel,
      const {'beginner', 'moderate', 'advanced'},
    );
    _handDominance = _allowed(
      profile?.handDominance,
      const {'left', 'right', 'ambidextrous'},
    );
    _exerciseTarget = _allowed(
      profile?.exerciseTarget,
      const {
        'improve_endurance',
        'build_strength',
        'manage_weight',
        'maintain_fitness',
      },
    );
  }

  static String? _allowed(String? value, Set<String> options) {
    final normalized = value?.trim().toLowerCase();
    if (normalized == null || !options.contains(normalized)) return null;
    return normalized;
  }

  String _text(double? value) => value == null ? '' : value.toString();

  @override
  void dispose() {
    _height.dispose();
    _weight.dispose();
    _waist.dispose();
    super.dispose();
  }

  double? _value(TextEditingController controller) {
    final text = controller.text.trim().replaceAll(',', '.');
    return text.isEmpty ? null : double.tryParse(text);
  }

  BodyProfileInput get _input => BodyProfileInput(
        gender: _gender,
        birthDate: _birthDate,
        heightCm: _value(_height),
        weightKg: _value(_weight),
        waistCm: _value(_waist),
        fitnessLevel: _fitnessLevel,
        handDominance: _handDominance,
        exerciseTarget: _exerciseTarget,
      );

  String? _messageFor(String? key, AppLocalizations l10n) => switch (key) {
        'validation_height_range' => l10n.bodyProfileValidationHeight,
        'validation_weight_range' => l10n.bodyMetricValidationWeight,
        'validation_waist_range' => l10n.bodyMetricValidationWaist,
        'validation_birth_date' => l10n.bodyProfileValidationBirthDate,
        _ => key == null ? null : l10n.bodyProfileValidationRequired,
      };

  Future<void> _pickBirthDate() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showAppDatePickerSheet(
      context: context,
      title: l10n.bodyProfileBirthDate,
      initialDate: _birthDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      saveLabel: l10n.save,
      cancelLabel: l10n.cancel,
    );
    if (selected == null || !mounted) return;
    setState(() => _birthDate = selected);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final input = _input;
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 4,
        bottom: 24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.bodyProfileTitle,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _gender,
              decoration: InputDecoration(labelText: l10n.genderLabel),
              items: [
                DropdownMenuItem(value: 'male', child: Text(l10n.genderMale)),
                DropdownMenuItem(value: 'female', child: Text(l10n.genderFemale)),
                DropdownMenuItem(value: 'other', child: Text(l10n.genderOther)),
              ],
              onChanged: (value) => setState(() => _gender = value),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickBirthDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                  '${l10n.bodyProfileBirthDate}: ${AppFormatters.date(_birthDate)}'),
            ),
            _field(_height, l10n.heightCm),
            _field(_weight, l10n.weightKg),
            _field(_waist, l10n.waistCm),
            DropdownButtonFormField<String>(
              initialValue: _fitnessLevel,
              decoration: InputDecoration(labelText: l10n.fitnessLevel),
              items: [
                DropdownMenuItem(
                    value: 'beginner', child: Text(l10n.fitnessBeginner)),
                DropdownMenuItem(
                    value: 'moderate', child: Text(l10n.fitnessModerate)),
                DropdownMenuItem(
                    value: 'advanced', child: Text(l10n.fitnessAdvanced)),
              ],
              onChanged: (value) => setState(() => _fitnessLevel = value),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _handDominance,
              decoration: InputDecoration(labelText: l10n.handDominance),
              items: [
                DropdownMenuItem(value: 'left', child: Text(l10n.handLeft)),
                DropdownMenuItem(value: 'right', child: Text(l10n.handRight)),
                DropdownMenuItem(
                    value: 'ambidextrous', child: Text(l10n.handAmbidextrous)),
              ],
              onChanged: (value) => setState(() => _handDominance = value),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _exerciseTarget,
              decoration: InputDecoration(labelText: l10n.exerciseTarget),
              items: [
                DropdownMenuItem(
                    value: 'improve_endurance',
                    child: Text(l10n.targetEndurance)),
                DropdownMenuItem(
                    value: 'build_strength', child: Text(l10n.targetStrength)),
                DropdownMenuItem(
                    value: 'manage_weight', child: Text(l10n.targetWeight)),
                DropdownMenuItem(
                    value: 'maintain_fitness', child: Text(l10n.targetGeneral)),
              ],
              onChanged: (value) => setState(() => _exerciseTarget = value),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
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
                    onPressed: () {
                      final error = _messageFor(input.validationErrorKey, l10n);
                      if (error != null) {
                        setState(() => _error = error);
                        return;
                      }
                      Navigator.pop(context, input);
                    },
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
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
  late final TextEditingController _bodyFat;
  late final TextEditingController _muscle;
  late final TextEditingController _waist;
  late DateTime _measuredAt;
  String? _error;

  @override
  void initState() {
    super.initState();
    final m = widget.metric;
    _weight = TextEditingController(text: _text(m?.weightKg));
    _bodyFat = TextEditingController(text: _text(m?.bodyFatPercent));
    _muscle = TextEditingController(text: _text(m?.muscleMassKg));
    _waist = TextEditingController(text: _text(m?.waistCm));
    _measuredAt = m?.measuredAt ?? DateTime.now();
  }

  String _text(double? v) => v == null ? '' : v.toString();

  @override
  void dispose() {
    _weight.dispose();
    _bodyFat.dispose();
    _muscle.dispose();
    _waist.dispose();
    super.dispose();
  }

  double? _value(TextEditingController c) {
    final t = c.text.trim().replaceAll(',', '.');
    return t.isEmpty ? null : double.tryParse(t);
  }

  BodyMetricInput get _input => BodyMetricInput(
        weightKg: _value(_weight),
        bodyFatPercent: _value(_bodyFat),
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
        _ => key,
      };

  Future<void> _pickDate() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showAppDatePickerSheet(
      context: context,
      title: l10n.measuredAt,
      initialDate: _measuredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      saveLabel: l10n.save,
      cancelLabel: l10n.cancel,
    );
    if (selected == null || !mounted) return;
    setState(() => _measuredAt = selected);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 4,
        bottom: 24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.logBodyMetric,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label:
                  Text('${l10n.measuredAt}: ${AppFormatters.date(_measuredAt)}'),
            ),
            _field(_weight, l10n.weightKg),
            _field(_bodyFat, l10n.bodyFatPercent),
            _field(_muscle, l10n.muscleMassKg),
            _field(_waist, l10n.waistCm),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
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
                    onPressed: () {
                      final err = _messageFor(_input.validationErrorKey, l10n);
                      if (err != null) {
                        setState(() => _error = err);
                        return;
                      }
                      Navigator.pop(context, _input);
                    },
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

String _genderLabel(String? value, AppLocalizations l10n) =>
    switch (value?.trim().toLowerCase()) {
      'male' => l10n.genderMale,
      'female' => l10n.genderFemale,
      'other' => l10n.genderOther,
      _ => '--',
    };

String _fitnessLabel(String? value, AppLocalizations l10n) =>
    switch (value?.trim().toLowerCase()) {
      'beginner' => l10n.fitnessBeginner,
      'moderate' => l10n.fitnessModerate,
      'advanced' => l10n.fitnessAdvanced,
      _ => '--',
    };

String _handLabel(String? value, AppLocalizations l10n) =>
    switch (value?.trim().toLowerCase()) {
      'left' => l10n.handLeft,
      'right' => l10n.handRight,
      'ambidextrous' => l10n.handAmbidextrous,
      _ => '--',
    };

String _targetLabel(String? value, AppLocalizations l10n) =>
    switch (value?.trim().toLowerCase()) {
      'improve_endurance' => l10n.targetEndurance,
      'build_strength' => l10n.targetStrength,
      'manage_weight' => l10n.targetWeight,
      'maintain_fitness' => l10n.targetGeneral,
      _ => '--',
    };
