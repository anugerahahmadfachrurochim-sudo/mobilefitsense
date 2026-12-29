import 'package:material_ui/material_ui.dart';

import '../../utils/constants/app_sizes.dart';
import '../../utils/constants/app_text_styles.dart';

abstract final class AppStyles {
  static const pagePadding = AppSizes.pagePadding;
  static const compactPadding = EdgeInsets.all(AppSizes.small);
  static const cardPadding = EdgeInsets.all(18);
  static const cardRadius = BorderRadius.all(Radius.circular(20));
  static const largeCardRadius = BorderRadius.all(
    Radius.circular(AppSizes.cardRadius + 4),
  );
  static const sectionGap = SizedBox(height: AppSizes.large);
  static const itemGap = SizedBox(height: AppSizes.small);

  static TextStyle pageTitle(BuildContext context) =>
      AppTextStyles.pageTitle.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      );

  static TextStyle sectionTitle(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ) ??
      AppTextStyles.sectionTitle;
}
