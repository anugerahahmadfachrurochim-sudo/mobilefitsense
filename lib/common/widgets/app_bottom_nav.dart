import 'dart:ui';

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

/// Icon-only frosted-capsule navigation.
///
/// The capsule blurs whatever scrolls behind it (very light tint, thin light
/// border), the active tab is marked by the accent colour and a gentle
/// scale-up of its filled icon variant, and every tap gives a light haptic
/// tick. No labels.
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

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: (isDark ? FitSenseTheme.darkCard : Colors.white)
                    .withValues(alpha: isDark ? 0.22 : 0.14),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.45),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  for (var index = 0; index < items.length; index++)
                    Expanded(
                      child: _NavButton(
                        item: items[index],
                        selected: index == selectedIndex,
                        activeColor: activeColor,
                        idleColor: idleColor,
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
  });

  final AppBottomNavItem item;
  final bool selected;
  final Color activeColor;
  final Color idleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
