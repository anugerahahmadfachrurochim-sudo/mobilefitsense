import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../common/widgets/app_expansion_tile.dart';
import '../../../../common/widgets/glass_search_field.dart';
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
///
/// Many packages share the exact same license document (standard BSD/Apache
/// boilerplate), so entries are grouped by unique license text instead of by
/// package: every card is genuinely different, and each card lists the
/// packages that use it. A search field filters by package name or text.
class LicensesScreen extends StatefulWidget {
  const LicensesScreen({super.key, this.contentLoader});

  static const appVersion = '1.0.0';

  final SettingsContentRepositoryBuilder? contentLoader;

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  String _query = '';

  late final Future<List<({String text, List<String> packages})>> _licenses =
      _load();

  Future<List<({String text, List<String> packages})>> _load() async {
    final byText = <String, Set<String>>{};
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
      final text = blocks.join('\n\n').trim();
      if (text.isEmpty) continue;
      byText.putIfAbsent(text, () => <String>{}).addAll(entry.packages);
    }
    final grouped = [
      for (final entry in byText.entries)
        (text: entry.key, packages: entry.value.toList()..sort()),
    ];
    grouped.sort((a, b) {
      final byCount = b.packages.length.compareTo(a.packages.length);
      if (byCount != 0) return byCount;
      return (a.packages.firstOrNull ?? '').compareTo(
        b.packages.firstOrNull ?? '',
      );
    });
    return grouped;
  }

  String _title(String text) {
    final line = text
        .split('\n')
        .map((value) => value.trim())
        .firstWhere((value) => value.isNotEmpty, orElse: () => 'License');
    return line.length > 80 ? '${line.substring(0, 80)}…' : line;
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
          appBar: AppBar(title: Text(titleCase(hero.title))),
          body: FutureBuilder(
            future: _licenses,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final all = snapshot.data!;
              final query = _query;
              final visible = query.isEmpty
                  ? all
                  : [
                      for (final license in all)
                        if (license.text.toLowerCase().contains(query) ||
                            license.packages.any(
                              (name) => name.toLowerCase().contains(query),
                            ))
                          license,
                    ];
              return ListView.separated(
                padding: AppSizes.pagePadding,
                itemCount: visible.length + 2,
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
                  if (index == 1) {
                    return GlassSearchField(
                      hint: l10n.isIndonesian
                          ? 'Cari paket atau lisensi…'
                          : 'Search packages or licenses…',
                      onChanged: (value) =>
                          setState(() => _query = value.trim().toLowerCase()),
                    );
                  }
                  if (visible.isEmpty) {
                    return Text(
                      l10n.isIndonesian
                          ? 'Tidak ada lisensi yang cocok.'
                          : 'No matching licenses.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    );
                  }
                  final license = visible[index - 2];
                  return _LicenseCard(
                    title: _title(license.text),
                    packages: license.packages,
                    text: license.text,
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
  const _LicenseCard({
    required this.title,
    required this.packages,
    required this.text,
  });

  final String title;
  final List<String> packages;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final count = packages.length;
    final unit = l10n.isIndonesian
        ? 'paket'
        : (count == 1 ? 'package' : 'packages');
    return AppCard(
      padding: EdgeInsets.zero,
      child: AppExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 18),
        childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '$count $unit',
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final package in packages)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      package,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: scheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: SelectableText(
              text,
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
