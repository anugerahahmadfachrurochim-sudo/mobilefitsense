import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/app_snackbar.dart';
import '../../../common/widgets/app_sheets.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/error_state.dart';
import '../../../common/widgets/loading_skeleton.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/formatters/app_formatters.dart';
import '../../../utils/locale/reload_on_locale.dart';
import '../controllers/body_profile_controller.dart';
import '../models/body_metric_models.dart';

class BodyMetricsScreen extends StatefulWidget {
  const BodyMetricsScreen({super.key, this.loader});

  final Future<BodyProfile?> Function()? loader;

  @override
  State<BodyMetricsScreen> createState() => _BodyMetricsScreenState();
}

class _BodyMetricsScreenState extends State<BodyMetricsScreen>
    with ReloadOnLocaleChange<BodyMetricsScreen> {
  late final BodyProfileController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BodyProfileController(loader: widget.loader);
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

  Future<void> _edit([BodyProfile? profile]) async {
    final input = await showAppSheet<BodyProfileInput>(
      context: context,
      builder: (_) => _BodyProfileFormSheet(profile: profile),
    );
    if (input == null || !mounted) return;
    try {
      await _controller.save(input);
      if (mounted) {
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).bodyProfileSaved,
          type: AppSnackBarType.success,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.bodyProfileTitle))),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final state = _controller.state;
          if (state.isLoading || state.isIdle) {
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
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _controller.load,
            );
          }
          final profile = state.data;
          if (profile == null) {
            return FitSenseEmptyState(
              title: l10n.noBodyMetrics,
              message: l10n.noBodyMetricsMessage,
              actionLabel: l10n.logBodyMetric,
              onAction: _edit,
              icon: Icons.accessibility_new_outlined,
            );
          }
          return RefreshIndicator(
            onRefresh: _controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                Text(
                  l10n.bodyProfileSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                _ProfileSummary(profile: profile),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _controller.saving ? null : () => _edit(profile),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.editBodyMetric),
                ),
              ],
            ),
          );
        },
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
    final values = <(String, String)>[
      (l10n.genderLabel, profile.gender ?? '--'),
      (l10n.bodyProfileBirthDate, profile.birthDate == null
          ? '--'
          : AppFormatters.date(profile.birthDate!)),
      (l10n.heightCm, _number(profile.heightCm, 'cm')),
      (l10n.weightKg, _number(profile.weightKg, 'kg')),
      (l10n.waistCm, _number(profile.waistCm, 'cm')),
      (l10n.fitnessLevel, profile.fitnessLevel ?? '--'),
      (l10n.handDominance, profile.handDominance ?? '--'),
      (l10n.exerciseTarget, profile.exerciseTarget ?? '--'),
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
                    value: profile.exerciseTarget ?? '--',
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

  static String _number(double? value, String unit) =>
      value == null ? '--' : '${value.toStringAsFixed(1)}${unit.isEmpty ? '' : ' $unit'}';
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
    _gender = profile?.gender;
    _fitnessLevel = profile?.fitnessLevel;
    _handDominance = profile?.handDominance;
    _exerciseTarget = profile?.exerciseTarget;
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
              style: Theme.of(context).textTheme.headlineSmall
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
              label: Text('${l10n.bodyProfileBirthDate}: ${AppFormatters.date(_birthDate)}'),
            ),
            _field(_height, l10n.heightCm),
            _field(_weight, l10n.weightKg),
            _field(_waist, l10n.waistCm),
            DropdownButtonFormField<String>(
              initialValue: _fitnessLevel,
              decoration: InputDecoration(labelText: l10n.fitnessLevel),
              items: [
                DropdownMenuItem(value: 'beginner', child: Text(l10n.fitnessBeginner)),
                DropdownMenuItem(value: 'moderate', child: Text(l10n.fitnessModerate)),
                DropdownMenuItem(value: 'advanced', child: Text(l10n.fitnessAdvanced)),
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
                DropdownMenuItem(value: 'ambidextrous', child: Text(l10n.handAmbidextrous)),
              ],
              onChanged: (value) => setState(() => _handDominance = value),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _exerciseTarget,
              decoration: InputDecoration(labelText: l10n.exerciseTarget),
              items: [
                DropdownMenuItem(value: 'improve_endurance', child: Text(l10n.targetEndurance)),
                DropdownMenuItem(value: 'build_strength', child: Text(l10n.targetStrength)),
                DropdownMenuItem(value: 'manage_weight', child: Text(l10n.targetWeight)),
                DropdownMenuItem(value: 'maintain_fitness', child: Text(l10n.targetGeneral)),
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
