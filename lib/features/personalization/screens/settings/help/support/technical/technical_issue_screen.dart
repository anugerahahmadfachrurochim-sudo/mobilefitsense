import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../../bindings/app_bindings.dart';
import '../../../../../../../common/widgets/app_card.dart';
import '../../../../../../../config/app_config.dart';
import '../../../../../../../data/models/support_models.dart';
import '../../../../../../../localization/app_localizations.dart';
import '../../../../../../../utils/constants/app_sizes.dart';
import '../support_form.dart';

/// Technical support: live backend check, copyable diagnostics, and a report
/// form that stores the message in the backend database.
class TechnicalIssueScreen extends StatefulWidget {
  const TechnicalIssueScreen({super.key, this.submit});

  /// Delivery override for tests; production uses [AppBindings].
  final Future<void> Function(SupportRequestInput input)? submit;

  @override
  State<TechnicalIssueScreen> createState() => _TechnicalIssueScreenState();
}

class _TechnicalIssueScreenState extends State<TechnicalIssueScreen> {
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

  Future<void> _submit(SupportRequestInput input) async {
    final override = widget.submit;
    if (override != null) return override(input);
    final repository = AppBindingsScope.maybeOf(context)?.supportRepository;
    if (repository == null) {
      throw StateError('Support repository is unavailable.');
    }
    await repository.submit(input);
  }

  String _diagnostics(AppLocalizations l10n) {
    return [
      '${l10n.supportPlatform}: ${defaultTargetPlatform.name}',
      '${l10n.supportAppVersion}: 1.0.0',
      '${l10n.language}: ${l10n.locale.languageCode}',
      '${l10n.notifServerAddress}: ${AppConfig.apiBaseUrl}',
    ].join('\n');
  }

  Future<void> _copyDiagnostics(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: _diagnostics(l10n)));
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.supportDiagnosticsCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.supportCategoryTechnical))),
      body: ListView(
        padding: AppSizes.pagePadding,
        children: [
          AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: _checking
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      _ok == true ? Icons.cloud_done_outlined : Icons.cloud_off,
                      color: _ok == true ? colors.primary : colors.error,
                    ),
              title: Text(
                _checking
                    ? l10n.connecting
                    : _ok == true
                    ? l10n.notifConnectionOk
                    : l10n.notifConnectionFailed,
              ),
              subtitle: Text(AppConfig.apiBaseUrl),
              trailing: TextButton(
                onPressed: _checking ? null : _check,
                child: Text(l10n.retry),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.medium),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.supportDiagnostics,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.supportCopyDiagnostics,
                      onPressed: () => _copyDiagnostics(l10n),
                      icon: const Icon(Icons.copy_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.compact),
                Text(_diagnostics(l10n), style: const TextStyle(height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.medium),
          AppCard(
            child: SupportForm(
              initialCategory: 'technical',
              showCategory: false,
              onSubmit: _submit,
            ),
          ),
        ],
      ),
    );
  }
}
