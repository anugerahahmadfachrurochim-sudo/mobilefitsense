import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

/// One label/value row inside a [DetailSection].
class DetailItem {
  const DetailItem({
    required this.label,
    required this.value,
    this.icon,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final IconData? icon;
  final bool emphasized;
}

/// One grouped card of read-only details.
class DetailSection {
  const DetailSection({
    required this.title,
    this.items = const [],
    this.text,
    this.accent = false,
  });

  final String title;
  final List<DetailItem> items;

  /// Free-form paragraph shown under the rows.
  final String? text;

  /// Highlights the section (for example red flags).
  final bool accent;
}

/// Generic read-only detail page for a list item.
///
/// One visual language for details that do not need a bespoke screen, and it
/// shows every field the backend actually returned instead of a placeholder.
class EntityDetailScreen extends StatelessWidget {
  const EntityDetailScreen({
    super.key,
    required this.title,
    this.header,
    this.sections = const [],
    this.footer,
    this.singleSurface = false,
  });

  final String title;
  final Widget? header;
  final List<DetailSection> sections;
  final Widget? footer;

  /// Puts every section inside one card, divided by thin lines, instead of
  /// one card per section.
  final bool singleSurface;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(title))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          ?header,
          if (singleSurface)
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final section in sections)
                    _SectionBody(section: section),
                ],
              ),
            )
          else
            for (final section in sections) ...[
              _SectionCard(section: section),
              const SizedBox(height: 12),
            ],
          ?footer,
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});

  final DetailSection section;

  @override
  Widget build(BuildContext context) {
    return Card(child: _SectionBody(section: section));
  }
}

class _SectionBody extends StatelessWidget {
  const _SectionBody({required this.section});

  final DetailSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = section.accent ? theme.colorScheme.error : null;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          if (section.items.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final item in section.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.icon != null) ...[
                      Icon(
                        item.icon,
                        size: 18,
                        color: color ?? theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            item.value,
                            style: TextStyle(
                              height: 1.35,
                              fontWeight: item.emphasized
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (section.text != null && section.text!.isNotEmpty) ...[
            if (section.items.isNotEmpty) const SizedBox(height: 4),
            Text(section.text!, style: TextStyle(height: 1.4, color: color)),
          ],
        ],
      ),
    );
  }
}
