import 'package:material_ui/material_ui.dart';

import '../../data/services/wear_device_service.dart';

/// Exposes the detected Wear OS device capabilities to the widget tree.
class WearModeScope extends InheritedWidget {
  const WearModeScope({
    super.key,
    required this.info,
    required this.deviceService,
    required super.child,
  });

  final WearDeviceInfo info;
  final WearDeviceService deviceService;

  static WearModeScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<WearModeScope>();
  }

  static bool isWatch(BuildContext context) {
    final scoped = maybeOf(context);
    if (scoped != null && scoped.info.isWatch) return true;
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    return shortest > 0 && shortest < 300;
  }

  static bool isRound(BuildContext context) {
    return maybeOf(context)?.info.isRound ?? false;
  }

  @override
  bool updateShouldNotify(WearModeScope oldWidget) =>
      info.isWatch != oldWidget.info.isWatch ||
      info.isRound != oldWidget.info.isRound ||
      info.hasHeartRateSensor != oldWidget.info.hasHeartRateSensor ||
      info.hasStepCounter != oldWidget.info.hasStepCounter;
}
