import 'package:material_ui/material_ui.dart';

import '../../../../../common/widgets/app_card.dart';
import '../../../../../data/models/settings_content.dart';
import '../../../../../localization/app_localizations.dart';
import '../../../../../utils/constants/app_sizes.dart';
import '../settings_content_widgets.dart';
import 'help_detail_screen.dart';

/// Every FAQ answer, loaded from the backend help catalog.
class HelpFaqScreen extends StatelessWidget {
  const HelpFaqScreen({super.key, this.contentLoader});

  final SettingsContentRepositoryBuilder? contentLoader;

  static const _fallbackKeys = [
    'help.faq.profile',
    'help.faq.notifications',
    'help.faq.health',
    'help.faq.privacy',
  ];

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
        final heading =
            content.item('help.faq.heading') ??
            fallback.item('help.faq.heading')!;
        final items = content.items
            .where((item) => item.contentType == 'faq')
            .toList(growable: false);
        final answers = items.isNotEmpty
            ? items
            : [
                for (final key in _fallbackKeys)
                  if (fallback.item(key) != null) fallback.item(key)!,
              ];
        final colors = Theme.of(context).colorScheme;
        return Scaffold(
          appBar: AppBar(title: Text(titleCase(heading.title))),
          body: ListView(
            padding: AppSizes.pagePadding,
            children: [
              if (heading.subtitle != null)
                Text(
                  heading.subtitle!,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              if (heading.body != null) ...[
                const SizedBox(height: AppSizes.small),
                Text(heading.body!, style: const TextStyle(height: 1.5)),
              ],
              const SizedBox(height: AppSizes.medium),
              for (final item in answers) ...[
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    title: Text(item.title),
                    subtitle: item.subtitle == null
                        ? null
                        : Text(item.subtitle!),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => HelpDetailScreen(
                          itemId: item.key,
                          fallbackTitle: item.title,
                          fallbackBody: item.body ?? item.subtitle ?? '',
                          contentLoader: contentLoader,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.small),
              ],
            ],
          ),
        );
      },
    );
  }
}
