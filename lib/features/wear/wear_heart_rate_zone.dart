import 'package:material_ui/material_ui.dart';

import '../../localization/app_localizations.dart';
import '../../utils/theme/app_theme.dart';

/// Shared BPM alert thresholds aligned with the FitSense backend
/// (`HeartRateAlertService`).
enum WearHeartRateZone { low, normal, high, emergency }

WearHeartRateZone wearHeartRateZone(int bpm) {
  if (bpm < 40) return WearHeartRateZone.low;
  if (bpm < 120) return WearHeartRateZone.normal;
  if (bpm < 180) return WearHeartRateZone.high;
  return WearHeartRateZone.emergency;
}

String wearHeartRateZoneLabel(WearHeartRateZone zone, AppLocalizations l10n) =>
    switch (zone) {
      WearHeartRateZone.low => l10n.wearHrZoneLow,
      WearHeartRateZone.normal => l10n.wearHrZoneNormal,
      WearHeartRateZone.high => l10n.wearHrZoneHigh,
      WearHeartRateZone.emergency => l10n.wearHrZoneEmergency,
    };

Color wearHeartRateZoneColor(WearHeartRateZone zone) => switch (zone) {
  WearHeartRateZone.low => FitSenseTheme.orange,
  WearHeartRateZone.normal => FitSenseTheme.lime,
  WearHeartRateZone.high => FitSenseTheme.orange,
  WearHeartRateZone.emergency => const Color(0xFFFF453A),
};

bool isValidWearBpm(int? bpm) => bpm != null && bpm >= 1 && bpm <= 300;
