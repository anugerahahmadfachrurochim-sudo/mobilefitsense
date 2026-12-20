import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/entity_detail_screen.dart';
import 'package:mobile/features/activity/activity_labels.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';

import 'models/nutrition_models.dart';

String mealTypeLabel(String mealType, AppLocalizations l10n) =>
    switch (mealType) {
      'breakfast' => l10n.breakfast,
      'lunch' => l10n.lunch,
      'dinner' => l10n.dinner,
      _ => l10n.snack,
    };

/// Full details of one logged meal, shared by the diary and the history hub.
EntityDetailScreen nutritionEntryDetail(
  NutritionEntry entry,
  AppLocalizations l10n,
) {
  return EntityDetailScreen(
    title: entry.name,
    sections: [
      DetailSection(
        title: l10n.nutrition,
        items: [
          DetailItem(
            label: l10n.mealName,
            value: entry.name,
            icon: Icons.restaurant_outlined,
          ),
          DetailItem(
            label: l10n.mealType,
            value: mealTypeLabel(entry.mealType, l10n),
            icon: Icons.schedule,
          ),
          DetailItem(
            label: l10n.calories,
            value: '${entry.calories.round()} ${l10n.kcalUnit}',
            icon: Icons.local_fire_department_outlined,
            emphasized: true,
          ),
          DetailItem(
            label: l10n.proteinGrams,
            value: '${entry.proteinG.round()} g',
          ),
          DetailItem(
            label: l10n.carbsGrams,
            value: '${entry.carbsG.round()} g',
          ),
          DetailItem(label: l10n.fatGrams, value: '${entry.fatG.round()} g'),
          DetailItem(
            label: l10n.date,
            value: AppFormatters.dateTime(entry.consumedAt),
            icon: Icons.event_outlined,
          ),
          DetailItem(
            label: l10n.dataSource,
            value: activitySourceLabel(entry.source, l10n),
            icon: Icons.cloud_outlined,
          ),
          DetailItem(
            label: l10n.activityRecordId,
            value: entry.id,
            icon: Icons.fingerprint,
          ),
        ],
      ),
    ],
  );
}
