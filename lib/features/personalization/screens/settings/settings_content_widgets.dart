import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../bindings/app_bindings.dart';
import '../../../../common/widgets/app_card.dart';
import '../../../../common/widgets/pressable_glass.dart';
import '../../../../data/models/settings_content.dart';
import '../../../../data/repositories/settings_content_repository.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../utils/constants/app_sizes.dart';

class SettingsContentPageView extends StatefulWidget {
  const SettingsContentPageView({
    super.key,
    required this.page,
    required this.builder,
    this.repository,
  });

  final String page;
  final SettingsContentRepositoryBuilder? repository;
  final Widget Function(BuildContext context, SettingsContentPage content)
  builder;

  @override
  State<SettingsContentPageView> createState() =>
      _SettingsContentPageViewState();
}

typedef SettingsContentRepositoryBuilder =
    Future<SettingsContentPage> Function({
      required String page,
      required String locale,
    });

class _SettingsContentPageViewState extends State<SettingsContentPageView> {
  SettingsContentPage? _content;
  SettingsContentRepository? _resolvedRepository;
  String? _loadedLocale;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = _localeCode(context);
    if (_started && _loadedLocale == locale) {
      return;
    }

    _started = true;
    _loadedLocale = locale;
    final bindings = AppBindingsScope.maybeOf(context);
    _resolvedRepository = widget.repository == null
        ? bindings?.settingsContentRepository
        : null;
    final repository = widget.repository;
    if (repository != null) {
      unawaited(_loadWith(repository, locale));
    } else if (_resolvedRepository != null) {
      unawaited(_loadWithResolved(_resolvedRepository!, locale));
    }
  }

  Future<void> _loadWith(
    SettingsContentRepositoryBuilder loader,
    String locale,
  ) async {
    try {
      final loaded = await loader(page: widget.page, locale: locale);
      if (!mounted || loaded.items.isEmpty) return;
      setState(() => _content = loaded);
    } catch (_) {
      // The bundled locale catalog remains visible when the network is down.
    }
  }

  Future<void> _loadWithResolved(
    SettingsContentRepository repository,
    String locale,
  ) async {
    try {
      final loaded = await repository.getPageCached(
        page: widget.page,
        locale: locale,
      );
      if (!mounted || loaded.data.items.isEmpty) return;
      setState(() => _content = loaded.data);
    } catch (_) {
      // The bundled locale catalog remains visible when the network is down.
    }
  }

  @override
  Widget build(BuildContext context) {
    final content =
        _content ??
        SettingsContentFallback.forPage(
          widget.page,
          english: !_isIndonesian(context),
        );
    return widget.builder(context, content);
  }
}

class SettingsContentHero extends StatelessWidget {
  const SettingsContentHero({super.key, required this.item, this.onPointTap});

  final SettingsContentItem item;

  /// When set, each numbered point becomes tappable.
  final ValueChanged<int>? onPointTap;

  @override
  Widget build(BuildContext context) {
    return SettingsContentCard(
      item: item,
      emphasized: true,
      icon: Icons.auto_awesome_outlined,
      onPointTap: onPointTap,
    );
  }
}

class SettingsContentCard extends StatelessWidget {
  const SettingsContentCard({
    super.key,
    required this.item,
    this.onTap,
    this.icon,
    this.destructive = false,
    this.emphasized = false,
    this.onPointTap,
    this.trailing,
    this.onHeaderTap,
  });

  final SettingsContentItem item;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool destructive;
  final bool emphasized;
  final ValueChanged<int>? onPointTap;

  /// Replaces the chevron, for example with a progress indicator while an
  /// action on the card is running.
  final Widget? trailing;

  /// Taps the title row only, leaving the card background inert. Use this when
  /// the card also contains independently tappable points.
  final VoidCallback? onHeaderTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = destructive ? colors.error : colors.primary;
    return PressableGlass(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context, colors, accent),
            if (item.subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                item.subtitle!,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],
            if (item.body != null) ...[
              const SizedBox(height: 12),
              Text(item.body!, style: const TextStyle(height: 1.45)),
            ],
            if (item.points.isNotEmpty) ...[
              const SizedBox(height: 14),
              for (var index = 0; index < item.points.length; index++)
                Padding(
                  padding: EdgeInsets.only(
                    top: index == 0 ? 0 : AppSizes.small,
                  ),
                  child: onPointTap == null
                      ? _NumberedPoint(
                          number: index + 1,
                          point: item.points[index],
                        )
                      : GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onPointTap!(index),
                          child: Row(
                            children: [
                              Expanded(
                                child: _NumberedPoint(
                                  number: index + 1,
                                  point: item.points[index],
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
    );
  }

  Widget _header(BuildContext context, ColorScheme colors, Color accent) {
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, color: accent, size: emphasized ? 28 : 22),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            item.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: destructive ? accent : null,
            ),
          ),
        ),
        if (trailing != null)
          trailing!
        else if (onTap != null || onHeaderTap != null)
          Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
      ],
    );
    if (onHeaderTap == null) return header;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onHeaderTap,
      child: header,
    );
  }
}

class SettingsContentSwitch extends StatelessWidget {
  const SettingsContentSwitch({
    super.key,
    required this.item,
    required this.value,
    required this.onChanged,
  });

  final SettingsContentItem item;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        title: Text(item.title),
        subtitle: Text(
          [
            if (item.subtitle != null) item.subtitle!,
            if (item.body != null) item.body!,
          ].join('\n'),
        ),
        secondary: const Icon(Icons.notifications_none_outlined),
      ),
    );
  }
}

class _NumberedPoint extends StatelessWidget {
  const _NumberedPoint({required this.number, required this.point});

  final int number;
  final SettingsContentPoint point;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: colors.primaryContainer,
          child: Text(
            '$number',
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
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (point.body.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(point.body, style: const TextStyle(height: 1.35)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

String _localeCode(BuildContext context) =>
    _isIndonesian(context) ? 'id' : 'en';

bool _isIndonesian(BuildContext context) {
  return AppLocalizations.of(context).isIndonesian;
}
