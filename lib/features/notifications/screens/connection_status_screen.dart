import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/config/app_config.dart';
import 'package:mobile/localization/app_localizations.dart';

/// Live check of the backend reachability shown to the user.
class ConnectionStatusScreen extends StatefulWidget {
  const ConnectionStatusScreen({super.key});

  @override
  State<ConnectionStatusScreen> createState() => _ConnectionStatusScreenState();
}

class _ConnectionStatusScreenState extends State<ConnectionStatusScreen> {
  bool _started = false;
  bool _checking = false;
  bool? _ok;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _check();
  }

  Future<void> _check() async {
    final client = AppBindingsScope.maybeOf(context)?.apiClient;
    setState(() => _checking = true);
    var ok = false;
    if (client != null) {
      try {
        await client.getJson('/health');
        ok = true;
      } catch (_) {
        ok = false;
      }
    }
    if (mounted) {
      setState(() {
        _ok = ok;
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.notifConnectionTitle))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Text(l10n.notifConnectionBody, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: Icon(Icons.dns_outlined, color: scheme.primary),
              title: Text(l10n.notifServerAddress),
              subtitle: Text(AppConfig.apiBaseUrl),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: _checking
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      _ok == true ? Icons.cloud_done_outlined : Icons.cloud_off,
                      color: _ok == true ? scheme.primary : scheme.error,
                    ),
              title: Text(
                _checking
                    ? l10n.connecting
                    : _ok == true
                    ? l10n.notifConnectionOk
                    : l10n.notifConnectionFailed,
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: _checking ? null : _check,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.notifCheckAgain),
          ),
        ],
      ),
    );
  }
}
