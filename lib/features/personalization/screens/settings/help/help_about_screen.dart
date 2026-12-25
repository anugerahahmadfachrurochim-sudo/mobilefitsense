import 'package:material_ui/material_ui.dart';

import '../../../../../common/widgets/app_card.dart';
import '../../../../../common/widgets/app_sheets.dart';
import '../../../../../common/widgets/pressable_glass.dart';
import '../../../../../data/models/settings_content.dart';
import '../../../../../localization/app_localizations.dart';
import '../../../../../utils/constants/app_sizes.dart';
import '../licenses_screen.dart';
import '../settings_content_widgets.dart';
import 'help_detail_screen.dart';
import 'help_topics.dart';
import 'support/support_screen.dart';

class HelpAboutScreen extends StatelessWidget {
  const HelpAboutScreen({super.key, this.contentLoader});

  static const _appVersion = '1.0.0';

  final SettingsContentRepositoryBuilder? contentLoader;

  /// Opens one backend item (a FAQ answer, support, and so on) as its own page.
  void _openItem(BuildContext context, SettingsContentItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HelpDetailScreen(
          itemId: item.key,
          fallbackTitle: item.title,
          fallbackBody: item.body ?? item.subtitle ?? '',
          contentLoader: contentLoader,
        ),
      ),
    );
  }

  /// Opens one numbered point on its useful screen.
  void _openPoint(BuildContext context, SettingsContentItem item, int index) {
    final topic = helpPointTopicFor(item.key, index);
    if (topic != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => topic.destination(contentLoader: contentLoader),
        ),
      );
      return;
    }
    final point = index >= 0 && index < item.points.length
        ? item.points[index]
        : null;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HelpDetailScreen(
          itemId: item.key,
          pointIndex: index,
          fallbackTitle: point?.title ?? item.title,
          fallbackBody: point?.body ?? item.body ?? item.subtitle ?? '',
          contentLoader: contentLoader,
        ),
      ),
    );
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
          appBar: AppBar(
            title: Text(
              titleCase(AppLocalizations.of(context).settingsSupportAndAbout),
            ),
          ),
          body: SingleChildScrollView(
            padding: AppSizes.pagePadding,
            child: Column(
              children: [
                SettingsContentHero(
                  item: hero,
                  onPointTap: (index) => _openPoint(context, hero, index),
                ),
                const SizedBox(height: AppSizes.medium),
                SettingsContentCard(
                  item: center,
                  icon: Icons.help_outline,
                  onPointTap: (index) => _openPoint(context, center, index),
                ),
                const SizedBox(height: AppSizes.medium),
                SettingsContentCard(
                  item: faqHeading,
                  icon: Icons.question_answer_outlined,
                  onPointTap: (index) => _openPoint(context, faqHeading, index),
                ),
                const SizedBox(height: AppSizes.small),
                _FaqCard(
                  item: profile,
                  onTap: () => _openItem(context, profile),
                ),
                const SizedBox(height: AppSizes.small),
                _FaqCard(
                  item: notifications,
                  onTap: () => _openItem(context, notifications),
                ),
                const SizedBox(height: AppSizes.small),
                _FaqCard(item: health, onTap: () => _openItem(context, health)),
                const SizedBox(height: AppSizes.small),
                _FaqCard(
                  item: privacy,
                  onTap: () => _openItem(context, privacy),
                ),
                const SizedBox(height: AppSizes.medium),
                _HelpActionCard(
                  item: support,
                  icon: Icons.email_outlined,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          HelpSupportScreen(contentLoader: contentLoader),
                    ),
                  ),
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
                  onTap: () {
                    final l10n = AppLocalizations.of(context);
                    showAppAboutSheet(
                      context: context,
                      appName: l10n.appName,
                      version: _appVersion,
                      legalese: '© 2026 FitSense. All rights reserved.',
                      closeLabel: l10n.close,
                      body: [
                        if (version.subtitle != null) version.subtitle!,
                        if (version.body != null) version.body!,
                      ].join('\n\n'),
                    );
                  },
                ),
                const SizedBox(height: AppSizes.large),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.item, required this.onTap});

  final SettingsContentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        title: Text(item.title),
        subtitle: item.subtitle == null ? null : Text(item.subtitle!),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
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
