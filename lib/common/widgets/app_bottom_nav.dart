import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:mobile/utils/theme/app_theme.dart';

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

/// Icon-only navigation with the middle destination raised as a floating
/// action button and a dot indicator while it is selected.
///
/// The active tab is marked by the accent colour and a gentle scale-up, and
/// every tap gives a light haptic tick. No labels are shown.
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = FitSenseTheme.orange;
    final idleColor = (isDark ? Colors.white : FitSenseTheme.ink).withValues(
      alpha: 0.45,
    );
    final middle = items.length ~/ 2;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: _NavButton(
                    item: items[index],
                    selected: index == selectedIndex,
                    activeColor: activeColor,
                    idleColor: idleColor,
                    elevated: index == middle,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onSelected(index);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.activeColor,
    required this.idleColor,
    required this.onTap,
    this.elevated = false,
  });

  final AppBottomNavItem item;
  final bool selected;
  final Color activeColor;
  final Color idleColor;
  final VoidCallback onTap;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (elevated) {
      return Semantics(
        label: item.label,
        selected: selected,
        button: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Transform.translate(
            offset: const Offset(0, -14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(item.icon, color: scheme.onPrimary, size: 26),
                  ),
                ),
                if (selected)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }
    final icon = selected
        ? item.selectedIconWidget ??
              Icon(item.selectedIcon ?? item.icon, size: 24, color: activeColor)
        : item.iconWidget ?? Icon(item.icon, size: 24, color: idleColor);
    return Semantics(
      label: item.label,
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Center(
          child: AnimatedScale(
            scale: selected ? 1.1 : 1,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: icon,
          ),
        ),
      ),
    );
  }
}
