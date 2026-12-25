import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/app_sheets.dart';
import 'package:mobile/data/services/preferences_service.dart';
import 'package:mobile/localization/app_localizations.dart';

/// Quiet-hours window stored on this device.
class QuietHoursScreen extends StatefulWidget {
  const QuietHoursScreen({super.key, this.preferences});

  final PreferencesService? preferences;

  @override
  State<QuietHoursScreen> createState() => _QuietHoursScreenState();
}

class _QuietHoursScreenState extends State<QuietHoursScreen> {
  late final PreferencesService _preferences =
      widget.preferences ?? PreferencesService();
  TimeOfDay _start = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 7, minute: 0);
  bool _enabled = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await _preferences.loadQuietHours();
    final enabled = await _preferences.loadQuietHoursEnabled();
    if (!mounted) return;
    setState(() {
      if (saved != null) {
        _start = TimeOfDay(hour: saved.$1 ~/ 60, minute: saved.$1 % 60);
        _end = TimeOfDay(hour: saved.$2 ~/ 60, minute: saved.$2 % 60);
      }
      _enabled = enabled;
      _loaded = true;
    });
  }

  Future<void> _pick({required bool start}) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppTimePickerSheet(
      context: context,
      title: start ? l10n.notifQuietStart : l10n.notifQuietEnd,
      initialTime: start ? _start : _end,
      saveLabel: l10n.save,
      cancelLabel: l10n.cancel,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (start) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
    await _preferences.saveQuietHours(
      _start.hour * 60 + _start.minute,
      _end.hour * 60 + _end.minute,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.notifQuietSaved)));
  }

  String _label(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.notifQuietTitle))),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              children: [
                Text(l10n.notifQuietBody, style: const TextStyle(height: 1.5)),
                const SizedBox(height: 20),
                Card(
                  child: SwitchListTile(
                    value: _enabled,
                    onChanged: (value) async {
                      setState(() => _enabled = value);
                      await _preferences.saveQuietHoursEnabled(value);
                    },
                    secondary: const Icon(Icons.do_not_disturb_on_outlined),
                    title: Text(l10n.notifQuietEnabled),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        enabled: _enabled,
                        leading: const Icon(Icons.bedtime_outlined),
                        title: Text(l10n.notifQuietStart),
                        trailing: Text(
                          _label(_start),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        onTap: _enabled ? () => _pick(start: true) : null,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        enabled: _enabled,
                        leading: const Icon(Icons.wb_sunny_outlined),
                        title: Text(l10n.notifQuietEnd),
                        trailing: Text(
                          _label(_end),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        onTap: _enabled ? () => _pick(start: false) : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
