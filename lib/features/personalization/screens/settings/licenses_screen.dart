import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../data/models/settings_content.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../utils/constants/app_sizes.dart';
import 'settings_content_widgets.dart';

/// Open source licenses plus the app copyright notice.
///
/// Header, intro, and copyright texts are served by the backend content
/// catalog (`/api/content/settings?page=licenses`) in the active language,
/// with a bundled EN/ID fallback while offline. The license texts themselves
/// come from [LicenseRegistry].
class LicensesScreen extends StatefulWidget {
  const LicensesScreen({super.key, this.contentLoader});

  static const appVersion = '1.0.0';

  final SettingsContentRepositoryBuilder? contentLoader;

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  late final Future<List<({String package, List<String> blocks})>> _licenses =
      _load();

  Future<List<({String package, List<String> blocks})>> _load() async {
    final grouped = <String, List<String>>{};
    await for (final entry in LicenseRegistry.licenses) {
      final blocks = <String>[];
      for (final paragraph in entry.paragraphs) {
        if (paragraph.indent == LicenseParagraph.centeredIndent) {
          blocks.add(paragraph.text);
        } else {
          final indent = '    ' * paragraph.indent;
          blocks.add('$indent${paragraph.text}'.trimRight());
        }
      }
      final text = blocks.join('\n\n');
      for (final package in entry.packages) {
        grouped.putIfAbsent(package, () => []).add(text);
      }
    }
    final names = grouped.keys.toList()..sort();
    return [for (final name in names) (package: name, blocks: grouped[name]!)];
  }

  @override
  Widget build(BuildContext context) {
    return SettingsContentPageView(
      page: 'licenses',
      repository: widget.contentLoader,
      builder: (context, content) {
        final l10n = AppLocalizations.of(context);
        final fallback = SettingsContentFallback.forPage(
          'licenses',
          english: !l10n.isIndonesian,
        );
        final hero = content.hero ?? fallback.hero!;
        final copyright =
            content.item('licenses.copyright') ??
            fallback.item('licenses.copyright')!;
        return Scaffold(
          appBar: AppBar(title: Text(hero.title)),
          body: FutureBuilder(
            future: _licenses,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final licenses = snapshot.data!;
              return ListView.separated(
                padding: AppSizes.pagePadding,
                itemCount: licenses.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _CopyrightCard(
                      version: LicensesScreen.appVersion,
                      title: copyright.title,
                      intro: hero.body ?? '',
                      copyright: copyright.body ?? '',
                    );
                  }
                  final license = licenses[index - 1];
                  return _LicenseCard(
                    package: license.package,
                    blocks: license.blocks,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _CopyrightCard extends StatelessWidget {
  const _CopyrightCard({
    required this.version,
    required this.title,
    required this.intro,
    required this.copyright,
  });

  final String version;
  final String title;
  final String intro;
  final String copyright;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FitSense $version',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (intro.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(intro, style: const TextStyle(height: 1.45)),
          ],
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            copyright,
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LicenseCard extends StatelessWidget {
  const _LicenseCard({required this.package, required this.blocks});

  final String package;
  final List<String> blocks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final count = blocks.length;
    final unit = l10n.isIndonesian
        ? 'lisensi'
        : (count == 1 ? 'license' : 'licenses');
    return AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 18),
        childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        title: Text(
          package,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '$count $unit',
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
        children: [
          for (final block in blocks)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SelectableText(
                  block,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
