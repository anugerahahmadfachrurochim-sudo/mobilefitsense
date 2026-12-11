import 'package:material_ui/material_ui.dart';

abstract final class AppSizes {
  static const double page = 24;
  static const double section = 20;
  static const double cardRadius = 24;
  static const double inputRadius = 16;
  static const double buttonRadius = 16;
  static const double compact = 8;
  static const double small = 12;
  static const double medium = 16;
  static const double large = 24;
  static const double extraLarge = 32;
  static const EdgeInsets pagePadding = EdgeInsets.fromLTRB(
    page,
    medium,
    page,
    extraLarge,
  );
}
