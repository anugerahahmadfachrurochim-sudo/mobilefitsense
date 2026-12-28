import 'package:material_ui/material_ui.dart';

import '../../utils/theme/app_theme.dart';
import 'wear_mode_scope.dart';

/// OLED-black smartwatch shell with safe insets for round and square Wear OS
/// displays, minimum 48dp touch targets, and consistent FitSense dark styling.
class WearScaffold extends StatelessWidget {
  const WearScaffold({
    super.key,
    required this.children,
    this.title,
    this.showBackButton = false,
    this.controller,
  });

  final List<Widget> children;
  final String? title;
  final bool showBackButton;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isRound = WearModeScope.isRound(context);
    final horizontalInset = isRound
        ? (size.width * 0.14).clamp(16.0, 34.0)
        : 12.0;
    final topInset = isRound ? (size.height * 0.10).clamp(12.0, 26.0) : 10.0;
    final bottomInset = isRound ? (size.height * 0.18).clamp(24.0, 44.0) : 20.0;

    return Theme(
      data: FitSenseTheme.darkData,
      child: Scaffold(
        backgroundColor: FitSenseTheme.darkSurface,
        body: SafeArea(
          child: ListView(
            controller: controller,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              horizontalInset,
              topInset,
              horizontalInset,
              bottomInset,
            ),
            children: [
              if (title != null || showBackButton) ...[
                _WearHeader(title: title, showBackButton: showBackButton),
                const SizedBox(height: 8),
              ],
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _WearHeader extends StatelessWidget {
  const _WearHeader({this.title, required this.showBackButton});

  final String? title;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (showBackButton && Navigator.of(context).canPop())
          SizedBox(
            width: 34,
            height: 34,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.chevron_left, color: Colors.white),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        if (title != null)
          Flexible(
            child: Text(
              title!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

/// Compact rounded dark card optimized for glanceable Wear OS metrics.
class WearCard extends StatelessWidget {
  const WearCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.borderColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: FitSenseTheme.darkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: child,
    );
    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, child: content);
  }
}

/// Full-width pill action button with a ≥48dp tap target for Wear OS.
class WearActionButton extends StatelessWidget {
  const WearActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor = FitSenseTheme.orange,
    this.foregroundColor = FitSenseTheme.ink,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontFamily: 'Instrument Sans',
          ),
        ),
      ),
    );
  }
}
