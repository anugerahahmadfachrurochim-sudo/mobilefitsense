import 'package:material_ui/material_ui.dart';

import 'glass_card.dart';

class AppBottomNavItem {
  const AppBottomNavItem({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.iconWidget,
    this.selectedIconWidget,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final Widget? iconWidget;
  final Widget? selectedIconWidget;
}

/// Floating pill navigation built from Flutter's own vector icons.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppBottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: GlassCard(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        radius: 28,
        blur: 22,
        child: Row(
          children: [
            for (var index = 0; index < items.length; index++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onSelected(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: index == selectedIndex
                          ? colors.primary.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Semantics(
                      label: items[index].label,
                      selected: index == selectedIndex,
                      button: true,
                      child:
                          (index == selectedIndex
                              ? items[index].selectedIconWidget
                              : items[index].iconWidget) ??
                          Icon(
                            index == selectedIndex
                                ? items[index].selectedIcon ?? items[index].icon
                                : items[index].icon,
                            size: 26,
                            color: index == selectedIndex
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
