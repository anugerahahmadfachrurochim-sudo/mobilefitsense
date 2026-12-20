import 'package:material_ui/material_ui.dart';

/// [ExpansionTile] that behaves well inside one rounded card.
///
/// The Material default paints its own top and bottom border lines when
/// expanded. Inside a [Card] (or any rounded background) those lines overlap
/// the card outline, which is the doubled-line artifact. This variant removes
/// the inner borders, keeps the background transparent, and aligns expanded
/// content to the start.
class AppExpansionTile extends StatelessWidget {
  const AppExpansionTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.children = const [],
    this.childrenPadding,
    this.tilePadding,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final List<Widget> children;
  final EdgeInsetsGeometry? childrenPadding;
  final EdgeInsetsGeometry? tilePadding;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: title,
      subtitle: subtitle,
      leading: leading,
      trailing: trailing,
      childrenPadding: childrenPadding,
      tilePadding: tilePadding,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      shape: const Border(),
      collapsedShape: const Border(),
      backgroundColor: Colors.transparent,
      collapsedBackgroundColor: Colors.transparent,
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
