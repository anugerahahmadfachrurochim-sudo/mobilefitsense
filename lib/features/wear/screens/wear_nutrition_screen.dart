import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../nutrition/models/nutrition_models.dart';
import '../../nutrition/widgets/nutrition_guide_card.dart';
import '../wear_scaffold.dart';

/// Compact round-screen Nutrition & Hydration logger (MyFitnessPal style) on
/// Wear OS. Hydration serving sizes & targets come from the AI/ML+DL engine
/// (`/api/nutrition/analysis`) and foods come from `food_catalog`.
class WearNutritionScreen extends StatefulWidget {
  const WearNutritionScreen({super.key});

  @override
  State<WearNutritionScreen> createState() => _WearNutritionScreenState();
}

class _WearNutritionScreenState extends State<WearNutritionScreen> {
  double _calories = 0;
  int _waterMl = 0;
  NutritionAnalysis? _analysis;
  List<FoodCatalogItem> _foods = const [];
  bool _loading = false;
  bool _saving = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    setState(() => _loading = true);
    try {
      final diary = await bindings.nutritionRepository.getDiary();
      final water = await bindings.nutritionRepository.getWater();
      NutritionAnalysis? analysis;
      try {
        analysis = await bindings.nutritionRepository.getAnalysis();
      } catch (_) {
        // Optional when offline or unlinked.
      }
      List<FoodCatalogItem> foods = const [];
      try {
        foods = await bindings.nutritionRepository.searchFoods(limit: 6);
      } catch (_) {
        // Optional when offline or catalog not yet seeded.
      }
      if (!mounted) return;
      setState(() {
        _calories = diary.totals.calories;
        _waterMl = water.totalMl;
        _analysis = analysis;
        _foods = foods;
      });
    } catch (_) {
      // Offline or unlinked.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addWater(int ml) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    setState(() => _saving = true);
    try {
      await bindings.nutritionRepository.addWater(
        amountMl: ml,
        source: 'wearable',
      );
      NutritionAnalysis? refreshed;
      try {
        refreshed = await bindings.nutritionRepository.getAnalysis();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _waterMl += ml;
        if (refreshed != null) _analysis = refreshed;
        _status = l10n.wellnessWaterSaved;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _status = l10n.wellnessWaterQueued);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logFood(FoodCatalogItem food) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    final grams = food.defaultServingG > 0 ? food.defaultServingG : 100.0;
    final kcal = double.parse(food.caloriesFor(grams).toStringAsFixed(1));
    setState(() => _saving = true);
    try {
      await bindings.nutritionRepository.addEntry(
        NutritionEntryInput(
          name: food.name,
          calories: kcal,
          proteinG: double.parse(food.proteinFor(grams).toStringAsFixed(1)),
          carbsG: double.parse(food.carbsFor(grams).toStringAsFixed(1)),
          fatG: double.parse(food.fatFor(grams).toStringAsFixed(1)),
          servingSize: '${grams.round()} g',
          mealType: food.defaultMealType,
          consumedAt: DateTime.now().toUtc(),
          source: food.datasetSource,
        ),
      );
      if (!mounted) return;
      setState(() {
        _calories += kcal;
        _status = l10n.wellnessWearMealSaved;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _status = l10n.wearWorkoutQueued);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final servings = _analysis?.recommendedServingSizesMl ?? const [];
    return WearScaffold(
      title: l10n.wellnessWearNutrition,
      showBackButton: true,
      children: [
        Row(
          children: [
            Expanded(
              child: WearCard(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Column(
                  children: [
                    const Icon(
                      Icons.restaurant,
                      color: FitSenseTheme.orange,
                      size: 16,
                    ),
                    Text(
                      '${_calories.round()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      l10n.caloriesUnit,
                      style: const TextStyle(
                        color: FitSenseTheme.muted,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: WearCard(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Column(
                  children: [
                    const Icon(
                      Icons.water_drop,
                      color: Colors.lightBlueAccent,
                      size: 16,
                    ),
                    Text(
                      '$_waterMl',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'ml',
                      style: TextStyle(color: FitSenseTheme.muted, fontSize: 9),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const NutritionGuideCard(watchGuide: true),
        if (_analysis != null && _analysis!.summary.isNotEmpty) ...[
          const SizedBox(height: 6),
          WearCard(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_analysis!.modelType.isNotEmpty)
                  Text(
                    'AI/ML · ${_analysis!.modelType}',
                    style: const TextStyle(
                      color: FitSenseTheme.lime,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Text(
                  _analysis!.summary,
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
        if (_status != null) ...[
          const SizedBox(height: 6),
          Text(
            _status!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.lime, fontSize: 10),
          ),
        ],
        const SizedBox(height: 8),
        if (_loading && servings.isEmpty)
          Text(
            l10n.wellnessAiHydrationLoading,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
          )
        else if (servings.isEmpty)
          Text(
            l10n.wellnessAiHydrationOffline,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
          )
        else
          Row(
            children: [
              for (var i = 0; i < servings.length && i < 2; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: WearActionButton(
                    label: l10n.wellnessWaterAddMl(servings[i]),
                    icon: i == 0
                        ? Icons.water_drop_outlined
                        : Icons.local_drink_outlined,
                    backgroundColor: i == 0
                        ? Colors.lightBlueAccent
                        : FitSenseTheme.darkCard,
                    foregroundColor: i == 0
                        ? FitSenseTheme.ink
                        : Colors.lightBlueAccent,
                    onPressed: _saving ? null : () => _addWater(servings[i]),
                  ),
                ),
              ],
            ],
          ),
        const SizedBox(height: 8),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(8),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: FitSenseTheme.lime,
                ),
              ),
            ),
          )
        else if (_foods.isEmpty)
          Text(
            l10n.wellnessWearNoDatasetFoods,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
          )
        else ...[
          Text(
            l10n.wellnessWearTapFoodHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
          ),
          const SizedBox(height: 4),
          for (final food in _foods) ...[
            WearCard(
              onTap: _saving ? null : () => _logFood(food),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          food.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${food.sourceLabel} · ${food.caloriesFor(food.defaultServingG).round()} ${l10n.caloriesUnit} / ${food.defaultServingG.round()}g',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: FitSenseTheme.muted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.add_circle_outline,
                    color: FitSenseTheme.orange,
                    size: 16,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
          ],
        ],
      ],
    );
  }
}
