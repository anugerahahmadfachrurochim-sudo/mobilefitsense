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

/// Icon-only navigation drawn directly on the page background.
///
/// The row is vertically centred between the content and the system gesture
/// area, the active tab is marked by the accent colour and a gentle
/// scale-up, and every tap gives a light haptic tick. No labels.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.onLongPress,
  });

  final List<AppBottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Long-press handler per item, for shortcuts such as the account sheet.
  final ValueChanged<int>? onLongPress;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = FitSenseTheme.orange;
    final idleColor = (isDark ? Colors.white : FitSenseTheme.ink).withValues(
      alpha: 0.45,
    );
    final inset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      // Half of the gesture inset keeps the icons optically centred in the
      // whole bottom strip instead of hugging its top edge.
      padding: EdgeInsets.fromLTRB(16, 0, 16, inset * 0.5),
      child: SizedBox(
        height: 42,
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
                  onLongPress: onLongPress == null
                      ? null
                      : () {
                          HapticFeedback.mediumImpact();
                          onLongPress!(index);
                        },
                ),
              ),
          ],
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
    this.onLongPress,
  });

  final AppBottomNavItem item;
  final bool selected;
  final Color activeColor;
  final Color idleColor;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final icon = selected
        ? item.selectedIconWidget ??
              Icon(
                item.selectedIcon ?? item.icon,
                size: 24,
                color: activeColor,
              )
        : item.iconWidget ?? Icon(item.icon, size: 24, color: idleColor);
    return Semantics(
      label: item.label,
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Center(
          child: AnimatedScale(
            scale: 1,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: icon,
          ),
        ),
      ),
    );
  }
}
