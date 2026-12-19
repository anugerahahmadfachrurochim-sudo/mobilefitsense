import 'package:material_ui/material_ui.dart';

abstract final class AppStyles {
  static const pagePadding = EdgeInsets.fromLTRB(24, 20, 24, 32);
  static const compactPadding = EdgeInsets.all(12);
  static const cardPadding = EdgeInsets.all(18);
  static const cardRadius = BorderRadius.all(Radius.circular(20));
  static const largeCardRadius = BorderRadius.all(Radius.circular(28));
  static const sectionGap = SizedBox(height: 24);
  static const itemGap = SizedBox(height: 12);

  static TextStyle sectionTitle(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge!
          .copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.2);
}
