class NutritionEntry {
  const NutritionEntry({
    required this.id,
    required this.mealType,
    required this.name,
    required this.calories,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.servingSize,
    this.consumedAt,
    this.source = 'manual',
  });

  final String id;
  final String mealType;
  final String name;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final String? servingSize;
  final DateTime? consumedAt;
  final String source;

  factory NutritionEntry.fromJson(Map<String, dynamic> json) {
    return NutritionEntry(
      id: json['id'] as String? ?? '',
      mealType: json['mealType'] as String? ?? 'snack',
      name: json['name'] as String? ?? '',
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      proteinG: (json['proteinG'] as num?)?.toDouble() ?? 0,
      carbsG: (json['carbsG'] as num?)?.toDouble() ?? 0,
      fatG: (json['fatG'] as num?)?.toDouble() ?? 0,
      servingSize: json['servingSize'] as String?,
      consumedAt: DateTime.tryParse(json['consumedAt'] as String? ?? ''),
      source: json['source'] as String? ?? 'manual',
    );
  }
}

class NutritionTotals {
  const NutritionTotals({
    this.calories = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
  });

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;

  factory NutritionTotals.fromJson(Object? json) {
    final source = json is Map<String, dynamic>
        ? json
        : const <String, dynamic>{};
    return NutritionTotals(
      calories: (source['calories'] as num?)?.toDouble() ?? 0,
      proteinG: (source['proteinG'] as num?)?.toDouble() ?? 0,
      carbsG: (source['carbsG'] as num?)?.toDouble() ?? 0,
      fatG: (source['fatG'] as num?)?.toDouble() ?? 0,
    );
  }
}

class NutritionDiary {
  const NutritionDiary({
    required this.date,
    required this.totals,
    this.entries = const [],
  });

  final String date;
  final NutritionTotals totals;
  final List<NutritionEntry> entries;

  factory NutritionDiary.fromJson(Map<String, dynamic> json) {
    final entries = json['entries'];
    return NutritionDiary(
      date: json['date'] as String? ?? '',
      totals: NutritionTotals.fromJson(json['totals']),
      entries: entries is List
          ? entries
                .whereType<Map<String, dynamic>>()
                .map(NutritionEntry.fromJson)
                .toList(growable: false)
          : const [],
    );
  }
}

class NutritionEntryInput {
  const NutritionEntryInput({
    required this.name,
    required this.calories,
    this.mealType = 'snack',
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.servingSize,
    this.consumedAt,
    this.source = 'manual',
  });

  final String name;
  final double calories;
  final String mealType;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final String? servingSize;
  final DateTime? consumedAt;
  final String source;

  Map<String, dynamic> toJson() => {
    'mealType': mealType,
    'name': name,
    'calories': calories,
    if (proteinG != null) 'proteinG': proteinG,
    if (carbsG != null) 'carbsG': carbsG,
    if (fatG != null) 'fatG': fatG,
    if (servingSize != null) 'servingSize': servingSize,
    if (consumedAt != null) 'consumedAt': consumedAt!.toUtc().toIso8601String(),
    'source': source,
  };
}

/// Real nutrition dataset entry from PostgreSQL `food_catalog`
/// (USDA FoodData Central / Open Food Facts v2 API).
class FoodCatalogItem {
  const FoodCatalogItem({
    required this.id,
    required this.name,
    required this.caloriesPer100g,
    this.externalCode,
    this.datasetSource = 'food_catalog',
    this.defaultMealType = 'snack',
    this.proteinPer100g = 0,
    this.carbsPer100g = 0,
    this.fatPer100g = 0,
    this.defaultServingG = 100,
    this.servingLabel = '100 g',
  });

  final String id;
  final String? externalCode;
  final String name;
  final String datasetSource;
  final String defaultMealType;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double defaultServingG;
  final String servingLabel;

  double caloriesFor(double grams) => caloriesPer100g * (grams / 100.0);
  double proteinFor(double grams) => proteinPer100g * (grams / 100.0);
  double carbsFor(double grams) => carbsPer100g * (grams / 100.0);
  double fatFor(double grams) => fatPer100g * (grams / 100.0);

  String get sourceLabel => switch (datasetSource) {
    'usda_fdc' || 'usda_fdc_live' => 'USDA FDC',
    'open_food_facts' || 'open_food_facts_live' => 'Open Food Facts',
    'user_history' => 'History',
    _ => datasetSource,
  };

  factory FoodCatalogItem.fromJson(Map<String, dynamic> json) {
    return FoodCatalogItem(
      id: (json['id'] ?? '').toString(),
      externalCode: json['externalCode']?.toString(),
      name: (json['name'] ?? json['nameId'] ?? json['nameEn'] ?? '').toString(),
      datasetSource: (json['datasetSource'] ?? 'food_catalog').toString(),
      defaultMealType: (json['defaultMealType'] ?? 'snack').toString(),
      caloriesPer100g: (json['caloriesPer100g'] as num?)?.toDouble() ?? 0,
      proteinPer100g: (json['proteinPer100g'] as num?)?.toDouble() ?? 0,
      carbsPer100g: (json['carbsPer100g'] as num?)?.toDouble() ?? 0,
      fatPer100g: (json['fatPer100g'] as num?)?.toDouble() ?? 0,
      defaultServingG: (json['defaultServingG'] as num?)?.toDouble() ?? 100,
      servingLabel: (json['servingLabel'] ?? '100 g').toString(),
    );
  }
}

class HydrationEntry {
  const HydrationEntry({
    required this.id,
    required this.amountMl,
    this.consumedAt,
    this.source = 'manual',
  });

  final String id;
  final int amountMl;
  final DateTime? consumedAt;
  final String source;

  factory HydrationEntry.fromJson(Map<String, dynamic> json) {
    return HydrationEntry(
      id: (json['id'] ?? '').toString(),
      amountMl: (json['amountMl'] as num?)?.toInt() ?? 0,
      consumedAt: DateTime.tryParse(json['consumedAt']?.toString() ?? ''),
      source: (json['source'] ?? 'manual').toString(),
    );
  }
}

class HydrationSummary {
  const HydrationSummary({
    required this.date,
    this.totalMl = 0,
    this.entries = const [],
  });

  final String date;
  final int totalMl;
  final List<HydrationEntry> entries;

  factory HydrationSummary.fromJson(Map<String, dynamic> json) {
    final raw = json['entries'];
    return HydrationSummary(
      date: (json['date'] ?? '').toString(),
      totalMl: (json['totalMl'] as num?)?.toInt() ?? 0,
      entries: raw is List
          ? raw
                .whereType<Map<String, dynamic>>()
                .map(HydrationEntry.fromJson)
                .toList(growable: false)
          : const [],
    );
  }
}

class NutritionAnalysis {
  const NutritionAnalysis({
    this.status = 'ok',
    this.modelType = '',
    this.dailyWaterTargetMl = 0,
    this.remainingWaterMl = 0,
    this.recommendedServingSizesMl = const [],
    this.dailyCalorieTarget = 0,
    this.remainingCalories = 0,
    this.summary = '',
    this.disclaimer = '',
  });

  final String status;
  final String modelType;
  final int dailyWaterTargetMl;
  final int remainingWaterMl;
  final List<int> recommendedServingSizesMl;
  final int dailyCalorieTarget;
  final int remainingCalories;
  final String summary;
  final String disclaimer;

  factory NutritionAnalysis.fromJson(Map<String, dynamic> json) {
    final rawServings = json['recommendedServingSizesMl'];
    final servings = rawServings is List
        ? rawServings.whereType<num>().map((e) => e.round()).toList()
        : const <int>[];
    return NutritionAnalysis(
      status: json['status'] as String? ?? 'ok',
      modelType: json['modelType'] as String? ?? '',
      dailyWaterTargetMl: (json['dailyWaterTargetMl'] as num?)?.round() ?? 0,
      remainingWaterMl: (json['remainingWaterMl'] as num?)?.round() ?? 0,
      recommendedServingSizesMl: servings,
      dailyCalorieTarget: (json['dailyCalorieTarget'] as num?)?.round() ?? 0,
      remainingCalories: (json['remainingCalories'] as num?)?.round() ?? 0,
      summary: json['summary'] as String? ?? '',
      disclaimer: json['disclaimer'] as String? ?? '',
    );
  }
}
