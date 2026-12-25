import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/app_options_sheet.dart';
import 'package:mobile/features/activity/activity_labels.dart';
import 'package:mobile/data/repositories/repository_support.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/localization/app_localizations.dart';

/// Manual activity entry that actually persists: the form is validated, turned
/// into an [ActivityLogInput], and saved through the activity repository
/// (queued offline when the network is down).
class LogActivityScreen extends StatefulWidget {
  const LogActivityScreen({super.key, this.saver});

  /// Optional save hook for tests; production resolves the repository from
  /// [AppBindingsScope].
  final Future<void> Function(ActivityLogInput input)? saver;

  @override
  State<LogActivityScreen> createState() => _LogActivityScreenState();
}

class _LogActivityScreenState extends State<LogActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  String _activity = ActivityKind.walking.apiValue;
  bool _saving = false;

  @override
  void dispose() {
    _durationController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  ActivityKind get _kind => ActivityKind.values.firstWhere(
    (kind) => kind.apiValue == _activity,
    orElse: () => ActivityKind.other,
  );

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    final kind = _kind;
    final input = ActivityLogInput(
      kind: kind,
      title: activityKindLabel(kind, l10n),
      startedAt: DateTime.now(),
      durationMinutes: int.parse(_durationController.text.trim()),
      calories: double.tryParse(_caloriesController.text.trim()),
    );
    final saver = widget.saver;
    final repository = saver == null
        ? AppBindingsScope.maybeOf(context)?.activityRepository
        : null;
    if (saver == null && repository == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.activitySaveFailed)));
      return;
    }
    setState(() => _saving = true);
    var saved = true;
    var queued = false;
    try {
      if (saver != null) {
        await saver(input);
      } else {
        await repository!.logActivity(input);
      }
    } on QueuedWriteException {
      // Stored on the device and synced later: still a successful save.
      queued = true;
    } catch (_) {
      saved = false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          !saved
              ? l10n.activitySaveFailed
              : queued
              ? l10n.changesQueued
              : l10n.activitySaved,
        ),
      ),
    );
    if (saved) Navigator.of(context).maybePop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.logActivityTitle))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
          children: [
            const SizedBox(height: 14),
            AppSelectField<String>(
              label: l10n.activityType,
              value: _activity,
              icon: Icons.directions_run_outlined,
              searchHint: l10n.search,
              noResultsLabel: l10n.noResults,
              options: [
                for (final kind in [
                  ActivityKind.walking,
                  ActivityKind.outdoorWalking,
                  ActivityKind.outdoorRunning,
                  ActivityKind.nordicWalking,
                  ActivityKind.hiking,
                  ActivityKind.cycling,
                  ActivityKind.roadCycling,
                  ActivityKind.mountainBiking,
                  ActivityKind.indoorWalking,
                  ActivityKind.indoorRunning,
                  ActivityKind.elliptical,
                  ActivityKind.stairStepper,
                ])
                  AppOption(
                    value: kind.apiValue,
                    label: activityKindLabel(kind, l10n),
                  ),
              ],
              onChanged: (value) => setState(() => _activity = value),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.durationMinutes,
                prefixIcon: const Icon(Icons.schedule_outlined),
              ),
              validator: (value) {
                final minutes = int.tryParse((value ?? '').trim());
                if (minutes == null || minutes < 1 || minutes > 24 * 60) {
                  return l10n.durationInvalid;
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _caloriesController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.caloriesBurned,
                prefixIcon: const Icon(Icons.local_fire_department_outlined),
              ),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return null;
                final calories = double.tryParse(text);
                if (calories == null || calories < 0 || calories > 5000) {
                  return l10n.caloriesInvalid;
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.saveActivity),
            ),
          ],
        ),
      ),
    );
  }
}
