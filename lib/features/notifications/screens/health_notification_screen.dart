import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import '../controllers/health_notification_controller.dart';

/// Saved health alerts, always framed as reminders to review data and never
/// as a diagnosis.
class HealthNotificationScreen extends StatefulWidget {
  const HealthNotificationScreen({super.key, this.loader});

  /// Optional loader for tests; production uses the bindings.
  final Future<List<HealthAlertModel>> Function()? loader;

  @override
  State<HealthNotificationScreen> createState() =>
      _HealthNotificationScreenState();
}

class _HealthNotificationScreenState extends State<HealthNotificationScreen>
    with ReloadOnLocaleChange<HealthNotificationScreen> {
  late final HealthNotificationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HealthNotificationController(loader: widget.loader);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.notificationHealthTitle))),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final state = _controller.state;
          if (state.isLoading || state.isIdle) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  FitSenseLoadingSkeleton(height: 80),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 80),
                ],
              ),
            );
          }
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.notificationHealthTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _controller.load,
            );
          }
          final alerts = state.data ?? const <HealthAlertModel>[];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.notificationHealthBody,
                    style: const TextStyle(height: 1.45),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (alerts.isEmpty)
                FitSenseEmptyState(
                  icon: Icons.verified_outlined,
                  title: l10n.notificationHealthTitle,
                  message: l10n.notificationNoAlerts,
                )
              else
                for (final alert in alerts) ...[
                  _AlertCard(alert: alert),
                  const SizedBox(height: 10),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final HealthAlertModel alert;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (alert.severity) {
      HealthAlertSeverity.emergency || HealthAlertSeverity.high => scheme.error,
      HealthAlertSeverity.normal => scheme.primary,
      _ => scheme.onSurfaceVariant,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    alert.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(alert.message, style: const TextStyle(height: 1.4)),
            if (alert.recommendedAction.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                alert.recommendedAction,
                style: TextStyle(color: scheme.primary, height: 1.4),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              AppFormatters.dateTime(alert.detectedAt),
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
            if (alert.disclaimer.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                alert.disclaimer,
                style: TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
