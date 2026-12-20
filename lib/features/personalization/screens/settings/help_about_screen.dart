import 'package:material_ui/material_ui.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../common/widgets/app_expansion_tile.dart';
import '../../../../common/widgets/pressable_glass.dart';
import '../../../../data/models/settings_content.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../utils/constants/app_sizes.dart';
import 'settings_content_widgets.dart';
import 'licenses_screen.dart';

class HelpAboutScreen extends StatelessWidget {
  const HelpAboutScreen({super.key, this.contentLoader});

  static const _appVersion = '1.0.0';

  final SettingsContentRepositoryBuilder? contentLoader;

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
        final hero = content.hero ?? fallback.hero!;
        final center =
            content.item('help.center') ?? fallback.item('help.center')!;
        final faqHeading =
            content.item('help.faq.heading') ??
            fallback.item('help.faq.heading')!;
        final profile =
            content.item('help.faq.profile') ??
            fallback.item('help.faq.profile')!;
        final notifications =
            content.item('help.faq.notifications') ??
            fallback.item('help.faq.notifications')!;
        final health =
            content.item('help.faq.health') ??
            fallback.item('help.faq.health')!;
        final privacy =
            content.item('help.faq.privacy') ??
            fallback.item('help.faq.privacy')!;
        final support =
            content.item('help.support') ?? fallback.item('help.support')!;
        final licenses =
            content.item('help.licenses') ?? fallback.item('help.licenses')!;
        final version =
            content.item('help.version') ?? fallback.item('help.version')!;

        return Scaffold(
          appBar: AppBar(title: Text(AppLocalizations.of(context).settings)),
          body: SingleChildScrollView(
            padding: AppSizes.pagePadding,
            child: Column(
              children: [
                SettingsContentHero(item: hero),
                const SizedBox(height: AppSizes.medium),
                SettingsContentCard(item: center, icon: Icons.help_outline),
                const SizedBox(height: AppSizes.medium),
                SettingsContentCard(
                  item: faqHeading,
                  icon: Icons.question_answer_outlined,
                ),
                const SizedBox(height: AppSizes.small),
                _FaqCard(item: profile),
                const SizedBox(height: AppSizes.small),
                _FaqCard(item: notifications),
                const SizedBox(height: AppSizes.small),
                _FaqCard(item: health),
                const SizedBox(height: AppSizes.small),
                _FaqCard(item: privacy),
                const SizedBox(height: AppSizes.medium),
                _HelpActionCard(
                  item: support,
                  icon: Icons.email_outlined,
                  onTap: () => _showSupport(context, support),
                ),
                const SizedBox(height: AppSizes.small),
                _HelpActionCard(
                  item: licenses,
                  icon: Icons.workspace_premium_outlined,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LicensesScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.small),
                _HelpActionCard(
                  item: version,
                  icon: Icons.info_outline,
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: AppLocalizations.of(context).appName,
                    applicationVersion: _appVersion,
                    applicationLegalese:
                        '© 2026 FitSense. All rights reserved.',
                    children: [
                      Text(
                        [
                          if (version.subtitle != null) version.subtitle!,
                          if (version.body != null) version.body!,
                        ].join('\n\n'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.large),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showSupport(BuildContext context, SettingsContentItem item) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(item.title),
        content: Text(item.body ?? item.subtitle ?? ''),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context).close),
          ),
        ],
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.item});

  final SettingsContentItem item;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        title: Text(item.title),
        subtitle: item.subtitle == null ? null : Text(item.subtitle!),
        children: [
          if (item.body != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(item.body!, style: const TextStyle(height: 1.4)),
            ),
          for (final point in item.points)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.small),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${point.title}: ${point.body}',
                  style: const TextStyle(height: 1.35),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HelpActionCard extends StatelessWidget {
  const _HelpActionCard({
    required this.item,
    required this.icon,
    required this.onTap,
  });

  final SettingsContentItem item;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableGlass(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(icon),
        title: Text(item.title),
        subtitle: item.subtitle == null ? null : Text(item.subtitle!),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
