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
  });

  final String name;
  final double calories;
  final String mealType;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final String? servingSize;
  final DateTime? consumedAt;

  Map<String, dynamic> toJson() => {
    'mealType': mealType,
    'name': name,
    'calories': calories,
    if (proteinG != null) 'proteinG': proteinG,
    if (carbsG != null) 'carbsG': carbsG,
    if (fatG != null) 'fatG': fatG,
    if (servingSize != null) 'servingSize': servingSize,
    if (consumedAt != null) 'consumedAt': consumedAt!.toUtc().toIso8601String(),
  };
}
