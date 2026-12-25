import 'package:material_ui/material_ui.dart';

import '../../../../../common/widgets/app_card.dart';
import '../../../../../localization/app_localizations.dart';
import '../../../../../utils/constants/app_sizes.dart';
import '../settings_content_widgets.dart';
import 'help_topics.dart';

/// One help page, driven by the backend settings catalog.
///
/// The page resolves its item (and optionally one numbered point) from the
/// same `/api/content/settings?page=help` response as the help hub, so the
/// server text wins when it is available and the passed fallback covers
/// offline first launches.
class HelpDetailScreen extends StatelessWidget {
  const HelpDetailScreen({
    super.key,
    required this.itemId,
    required this.fallbackTitle,
    required this.fallbackBody,
    this.pointIndex,
    this.contentLoader,
  });

  final String itemId;
  final int? pointIndex;
  final String fallbackTitle;
  final String fallbackBody;
  final SettingsContentRepositoryBuilder? contentLoader;

  @override
  Widget build(BuildContext context) {
    return SettingsContentPageView(
      page: 'help',
      repository: contentLoader,
      builder: (context, content) {
        final item = content.item(itemId);
        final point =
            item != null &&
                pointIndex != null &&
                pointIndex! >= 0 &&
                pointIndex! < item.points.length
            ? item.points[pointIndex!]
            : null;
        final title = point?.title ?? item?.title ?? fallbackTitle;
        final body =
            point?.body ?? item?.body ?? item?.subtitle ?? fallbackBody;
        final topic = helpTopicFor(itemId, pointIndex);
        final l10n = AppLocalizations.of(context);
        final topicLabel = topic == null ? null : helpTopicLabel(topic, l10n);
        return Scaffold(
          appBar: AppBar(
            title: Text(titleCase(title), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          body: ListView(
            padding: AppSizes.pagePadding,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (body.isNotEmpty) ...[
                      const SizedBox(height: AppSizes.small),
                      Text(body, style: const TextStyle(height: 1.5)),
                    ],
                  ],
                ),
              ),
              if (topic != null && topicLabel != null) ...[
                const SizedBox(height: AppSizes.medium),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          topic.destination(contentLoader: contentLoader),
                    ),
                  ),
                  icon: Icon(topic.icon),
                  label: Text(topicLabel),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
