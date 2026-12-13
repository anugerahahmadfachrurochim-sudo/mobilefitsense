import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/common/widgets/app_options_sheet.dart';

class LogActivityScreen extends StatefulWidget {
  const LogActivityScreen({super.key});

  @override
  State<LogActivityScreen> createState() => _LogActivityScreenState();
}

class _LogActivityScreenState extends State<LogActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _notesController = TextEditingController();
  String _activity = 'walking';

  @override
  void dispose() {
    _durationController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.logActivityTitle)),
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
                AppOption(value: 'walking', label: l10n.walking),
                AppOption(value: 'jogging', label: l10n.jogging),
                AppOption(value: 'running', label: l10n.running),
                AppOption(value: 'cycling', label: l10n.cycling),
                AppOption(value: 'fitness', label: l10n.fitness),
                AppOption(value: 'gym', label: l10n.gym),
                AppOption(value: 'home_workout', label: l10n.homeWorkout),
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
              validator: (value) =>
                  value == null || value.trim().isEmpty ? l10n.required : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _caloriesController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.caloriesBurned,
                prefixIcon: const Icon(Icons.local_fire_department_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesController,
              maxLines: 4,
              decoration: InputDecoration(labelText: l10n.optionalNotes),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  Navigator.of(context).pop(true);
                }
              },
              child: Text(l10n.saveActivity),
            ),
          ],
        ),
      ),
    );
  }
}
