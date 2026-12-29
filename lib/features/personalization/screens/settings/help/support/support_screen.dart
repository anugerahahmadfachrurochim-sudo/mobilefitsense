import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../bindings/app_bindings.dart';
import '../../../../../../common/widgets/app_card.dart';
import '../../../../../../data/models/settings_content.dart';
import '../../../../../../data/models/support_models.dart';
import '../../../../../../localization/app_localizations.dart';
import '../../../../../../utils/constants/app_sizes.dart';
import '../../health_data_settings_screen.dart';
import '../../settings_content_widgets.dart';
import 'support_form.dart';
import 'technical/technical_issue_screen.dart';

/// Support information from the backend help catalog, the address to copy,
/// and a form that stores a support message in the backend database.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key, this.contentLoader});

  final SettingsContentRepositoryBuilder? contentLoader;

  static const fallbackEmail = 'support@fitsense.app';

  static final _emailPattern = RegExp(r'[\w.+-]+@[\w-]+(?:\.[\w-]+)+');

  /// Each checklist point opens the surface it talks about.
  void _openPoint(BuildContext context, int index) {
    if (index == 0) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const TechnicalIssueScreen()),
      );
      return;
    }
    if (index == 1) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const HealthDataSettingsScreen(),
        ),
      );
    }
  }

  /// Stores the message through the backend repository.
  Future<void> _submit(BuildContext context, SupportRequestInput input) async {
    final repository = AppBindingsScope.maybeOf(context)?.supportRepository;
    if (repository == null) {
      throw StateError('Support repository is unavailable.');
    }
    await repository.submit(input);
  }

  static String _emailFor(SettingsContentItem item, {String fallback = fallbackEmail}) {
    final text = [
      item.title,
      item.subtitle ?? '',
      item.body ?? '',
      for (final point in item.points) '${point.title} ${point.body}',
    ].join(' ');
    return _emailPattern.firstMatch(text)?.group(0) ?? fallback;
  }

  @override
  Widget build(BuildContext context) {
    return SettingsContentPageView(
      page: 'help',
      repository: contentLoader,
      builder: (context, content) {
        final fallback = SettingsContentFallback.forPage(
          'help',
          english: !AppLocalizations.of(context).isIndonesian,
        );
        final support =
            content.item('help.support') ?? fallback.item('help.support')!;
        final configuredEmail =
            AppBindingsScope.maybeOf(context)?.remoteConfigService.supportEmail;
        final email = _emailFor(
          support,
          fallback: (configuredEmail != null && configuredEmail.isNotEmpty)
              ? configuredEmail
              : fallbackEmail,
        );
        final l10n = AppLocalizations.of(context);
        final colors = Theme.of(context).colorScheme;
        return Scaffold(
          appBar: AppBar(title: Text(titleCase(support.title))),
          body: ListView(
            padding: AppSizes.pagePadding,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (support.subtitle != null)
                      Text(
                        support.subtitle!,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    if (support.body != null) ...[
                      const SizedBox(height: AppSizes.small),
                      Text(support.body!, style: const TextStyle(height: 1.5)),
                    ],
                    for (final (index, point) in support.points.indexed) ...[
                      const SizedBox(height: AppSizes.small),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _openPoint(context, index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 11,
                                backgroundColor: colors.primaryContainer,
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    color: colors.onPrimaryContainer,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      point.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (point.body.isNotEmpty)
                                      Text(
                                        point.body,
                                        style: const TextStyle(height: 1.35),
                                      ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: colors.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.medium),
              AppCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: SelectableText(email),
                  subtitle: Text(l10n.copyEmail),
                  trailing: IconButton(
                    tooltip: l10n.copyEmail,
                    icon: const Icon(Icons.copy_outlined),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: email));
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.emailCopied)),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.medium),
              AppCard(
                child: SupportForm(
                  onSubmit: (input) => _submit(context, input),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
