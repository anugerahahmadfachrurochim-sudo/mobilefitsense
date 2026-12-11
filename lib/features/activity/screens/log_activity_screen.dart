import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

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
            DropdownButtonFormField<String>(
              initialValue: _activity,
              decoration: InputDecoration(labelText: l10n.activityType),
              items: [
                DropdownMenuItem(value: 'walking', child: Text(l10n.walking)),
                DropdownMenuItem(value: 'jogging', child: Text(l10n.jogging)),
                DropdownMenuItem(value: 'running', child: Text(l10n.running)),
                DropdownMenuItem(value: 'cycling', child: Text(l10n.cycling)),
                DropdownMenuItem(value: 'fitness', child: Text(l10n.fitness)),
                DropdownMenuItem(value: 'gym', child: Text(l10n.gym)),
                DropdownMenuItem(
                  value: 'home_workout',
                  child: Text(l10n.homeWorkout),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _activity = value);
              },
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
