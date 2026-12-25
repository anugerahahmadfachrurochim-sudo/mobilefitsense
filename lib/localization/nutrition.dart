part of 'app_localizations.dart';

// Nutrition text.

const Map<String, String> nutritionId = {
  'nutrition.title': 'Nutrisi & kalori',
  'nutrition.log_meal': 'Catat makanan',
  'nutrition.meal_name': 'Nama makanan',
  'nutrition.calories_kcal': 'Kalori',
  'nutrition.meal_type': 'Waktu makan',
  'nutrition.breakfast': 'Sarapan',
  'nutrition.lunch': 'Makan siang',
  'nutrition.dinner': 'Makan malam',
  'nutrition.snack': 'Camilan',
  'nutrition.protein_grams': 'Protein (g)',
  'nutrition.carbs_grams': 'Karbo (g)',
  'nutrition.fat_grams': 'Lemak (g)',
  'nutrition.today_totals': 'Total hari ini',
  'nutrition.no_meals_yet': 'Belum ada makanan',
  'nutrition.no_meals_message':
      'Catat makanan pertama untuk melihat total kalori dan makro hari ini.',
  'nutrition.meal_saved': 'Makanan dicatat.',
  'nutrition.name_required': 'Nama wajib diisi',
  'nutrition.activity_calories_unit': 'Kalori',
  'nutrition.kcal_unit': 'kalori',
};

const Map<String, String> nutritionEn = {
  'nutrition.title': 'Nutrition & calories',
  'nutrition.log_meal': 'Log meal',
  'nutrition.meal_name': 'Food name',
  'nutrition.calories_kcal': 'Calories',
  'nutrition.meal_type': 'Meal type',
  'nutrition.breakfast': 'Breakfast',
  'nutrition.lunch': 'Lunch',
  'nutrition.dinner': 'Dinner',
  'nutrition.snack': 'Snack',
  'nutrition.protein_grams': 'Protein (g)',
  'nutrition.carbs_grams': 'Carbs (g)',
  'nutrition.fat_grams': 'Fat (g)',
  'nutrition.today_totals': 'Today’s totals',
  'nutrition.no_meals_yet': 'No meals yet',
  'nutrition.no_meals_message':
      'Log your first meal to see today’s calories and macros.',
  'nutrition.meal_saved': 'Meal logged.',
  'nutrition.name_required': 'Name is required',
  'nutrition.activity_calories_unit': 'Calories',
  'nutrition.kcal_unit': 'calories',
};

extension NutritionText on AppLocalizations {
  String get nutrition => _text('nutrition.title', nutritionId, nutritionEn);
  String get logMeal => _text('nutrition.log_meal', nutritionId, nutritionEn);
  String get mealName => _text('nutrition.meal_name', nutritionId, nutritionEn);
  String get caloriesKcal =>
      _text('nutrition.calories_kcal', nutritionId, nutritionEn);
  String get mealType => _text('nutrition.meal_type', nutritionId, nutritionEn);
  String get breakfast =>
      _text('nutrition.breakfast', nutritionId, nutritionEn);
  String get lunch => _text('nutrition.lunch', nutritionId, nutritionEn);
  String get dinner => _text('nutrition.dinner', nutritionId, nutritionEn);
  String get snack => _text('nutrition.snack', nutritionId, nutritionEn);
  String get proteinGrams =>
      _text('nutrition.protein_grams', nutritionId, nutritionEn);
  String get carbsGrams =>
      _text('nutrition.carbs_grams', nutritionId, nutritionEn);
  String get fatGrams => _text('nutrition.fat_grams', nutritionId, nutritionEn);
  String get todayTotals =>
      _text('nutrition.today_totals', nutritionId, nutritionEn);
  String get noMealsYet =>
      _text('nutrition.no_meals_yet', nutritionId, nutritionEn);
  String get noMealsMessage =>
      _text('nutrition.no_meals_message', nutritionId, nutritionEn);
  String get mealSaved =>
      _text('nutrition.meal_saved', nutritionId, nutritionEn);
  String get nameRequired =>
      _text('nutrition.name_required', nutritionId, nutritionEn);
  String get activityCaloriesUnit =>
      _text('nutrition.activity_calories_unit', nutritionId, nutritionEn);
  String get kcalUnit => _text('nutrition.kcal_unit', nutritionId, nutritionEn);
}
