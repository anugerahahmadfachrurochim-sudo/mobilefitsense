import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/error_state.dart';
import '../../../common/widgets/loading_skeleton.dart';
import '../../../common/widgets/app_asset_image.dart';
import '../../../common/widgets/app_options_sheet.dart';
import '../../../common/widgets/app_sheets.dart';
import '../../../data/repositories/repository_support.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/locale/reload_on_locale.dart';
import '../controllers/nutrition_controller.dart';
import '../models/nutrition_models.dart';
import '../nutrition_detail.dart';
import '../widgets/nutrition_guide_card.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key, this.loader});

  final Future<NutritionDiary> Function()? loader;

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen>
    with ReloadOnLocaleChange<NutritionScreen> {
  late final NutritionController _controller;
  final TextEditingController _searchCtrl = TextEditingController();
  HydrationSummary _water = const HydrationSummary(date: '');
  NutritionAnalysis? _analysis;
  List<NutritionEntry> _recentFoods = const [];
  List<FoodCatalogItem> _datasetFoods = const [];
  bool _waterSaving = false;
  bool _foodsLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = NutritionController(loader: widget.loader);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWater();
      _loadAnalysis();
      _loadRecentFoods();
      _searchDataset('');
    });
  }

  Future<void> _loadRecentFoods() async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    try {
      final history = await bindings.nutritionRepository.getHistory(limit: 20);
      final seen = <String>{};
      final unique = <NutritionEntry>[];
      for (final item in history) {
        final key = item.name.trim().toLowerCase();
        if (key.isEmpty || !seen.add(key)) continue;
        unique.add(item);
        if (unique.length >= 8) break;
      }
      if (!mounted) return;
      setState(() => _recentFoods = unique);
    } catch (_) {
      // Optional when offline.
    }
  }

  Future<void> _searchDataset(String query) async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    setState(() => _foodsLoading = true);
    try {
      final foods = await bindings.nutritionRepository.searchFoods(
        query: query,
        limit: 12,
      );
      if (!mounted) return;
      setState(() => _datasetFoods = foods);
    } catch (_) {
      // Backend migration/API may be unreachable offline.
    } finally {
      if (mounted) setState(() => _foodsLoading = false);
    }
  }

  Future<void> _logFromRecent(NutritionEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final repo = AppBindingsScope.maybeOf(context)?.nutritionRepository;
    try {
      await _controller.addEntry(
        NutritionEntryInput(
          name: entry.name,
          calories: entry.calories,
          proteinG: entry.proteinG,
          carbsG: entry.carbsG,
          fatG: entry.fatG,
          servingSize: entry.servingSize,
          mealType: entry.mealType,
          consumedAt: DateTime.now(),
          source: entry.source,
        ),
        repository: repo,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.mealSaved)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }

  Future<void> _pickDatasetFood(FoodCatalogItem food) async {
    final l10n = AppLocalizations.of(context);
    final repo = AppBindingsScope.maybeOf(context)?.nutritionRepository;
    final input = await showAppSheet<NutritionEntryInput>(
      context: context,
      builder: (_) => _FoodPortionSheet(food: food),
    );
    if (input == null || !mounted) return;
    try {
      await _controller.addEntry(input, repository: repo);
      if (!mounted) return;
      await _loadRecentFoods();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.mealSaved)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }

  Future<void> _loadWater() async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    try {
      final summary = await bindings.nutritionRepository.getWater();
      if (!mounted) return;
      setState(() => _water = summary);
    } catch (_) {
      // Optional when offline.
    }
  }

  Future<void> _loadAnalysis() async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    try {
      final analysis = await bindings.nutritionRepository.getAnalysis();
      if (!mounted) return;
      setState(() => _analysis = analysis);
    } catch (_) {
      // Optional when offline.
    }
  }

  Future<void> _addWater(int ml) async {
    if (_waterSaving) return;
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    setState(() => _waterSaving = true);
    try {
      await bindings.nutritionRepository.addWater(amountMl: ml);
      if (!mounted) return;
      await _loadWater();
      await _loadAnalysis();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.wellnessWaterSaved)));
    } on QueuedWriteException {
      if (!mounted) return;
      setState(
        () => _water = HydrationSummary(
          date: _water.date,
          totalMl: _water.totalMl + ml,
          entries: _water.entries,
        ),
      );
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.wellnessWaterQueued)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    } finally {
      if (mounted) setState(() => _waterSaving = false);
    }
  }

  Future<void> _deleteEntry(String id) async {
    final l10n = AppLocalizations.of(context);
    final repo = AppBindingsScope.maybeOf(context)?.nutritionRepository;
    try {
      await _controller.deleteEntry(id, repository: repo);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.wellnessDeleted)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldReloadForLocale(context)) _controller.load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addEntry() async {
    final l10n = AppLocalizations.of(context);
    final repo = AppBindingsScope.maybeOf(context)?.nutritionRepository;
    final input = await showAppSheet<NutritionEntryInput>(
      context: context,
      builder: (_) => const _AddNutritionSheet(),
    );
    if (input == null || !mounted) return;
    try {
      await _controller.addEntry(input, repository: repo);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.mealSaved)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.nutrition))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEntry,
        icon: const Icon(Icons.add),
        label: Text(l10n.logMeal),
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final state = _controller.state;
          if (state.isLoading || state.isIdle) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  FitSenseLoadingSkeleton(height: 90),
                  SizedBox(height: 16),
                  FitSenseLoadingSkeleton(height: 72),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 72),
                ],
              ),
            );
          }
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _controller.load,
            );
          }
          final diary = state.data;
          if (diary == null || diary.entries.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              children: [
                SizedBox(
                  height: 160,
                  child: AppPhoto(
                    'assets/images/photos/nutrition_food.jpg',
                    radius: 24,
                    fallbackAsset: 'assets/images/food/meal_bowl.png',
                  ),
                ),
                const SizedBox(height: 16),
                const NutritionGuideCard(initiallyExpanded: true),
                const SizedBox(height: 12),
                _WaterCard(
                  totalMl: _water.totalMl,
                  analysis: _analysis,
                  saving: _waterSaving,
                  onAdd: _addWater,
                ),
                const SizedBox(height: 12),
                _DatasetFoodsCard(
                  searchController: _searchCtrl,
                  loading: _foodsLoading,
                  recentFoods: _recentFoods,
                  datasetFoods: _datasetFoods,
                  onSearch: _searchDataset,
                  onPickRecent: _logFromRecent,
                  onPickDataset: _pickDatasetFood,
                ),
                const SizedBox(height: 16),
                FitSenseEmptyState(
                  title: l10n.noMealsYet,
                  message: l10n.noMealsMessage,
                  icon: Icons.restaurant_outlined,
                ),
              ],
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            children: [
              SizedBox(
                height: 140,
                child: AppPhoto(
                  'assets/images/photos/nutrition_food.jpg',
                  radius: 24,
                  fallbackAsset: 'assets/images/food/meal_bowl.png',
                ),
              ),
              const SizedBox(height: 16),
              const NutritionGuideCard(initiallyExpanded: true),
              const SizedBox(height: 12),
              _TotalsCard(totals: diary.totals),
              const SizedBox(height: 12),
              _WaterCard(
                totalMl: _water.totalMl,
                analysis: _analysis,
                saving: _waterSaving,
                onAdd: _addWater,
              ),
              const SizedBox(height: 12),
              _DatasetFoodsCard(
                searchController: _searchCtrl,
                loading: _foodsLoading,
                recentFoods: _recentFoods,
                datasetFoods: _datasetFoods,
                onSearch: _searchDataset,
                onPickRecent: _logFromRecent,
                onPickDataset: _pickDatasetFood,
              ),
              const SizedBox(height: 16),
              for (final entry in diary.entries) ...[
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        entry.mealType.isEmpty
                            ? '?'
                            : entry.mealType[0].toUpperCase(),
                      ),
                    ),
                    title: Text(entry.name),
                    subtitle: Text(
                      '${_mealTypeLabel(entry.mealType, l10n)} · ${entry.proteinG.round()}g ${l10n.proteinGrams} · ${entry.carbsG.round()}g ${l10n.carbsGrams} · ${entry.fatG.round()}g ${l10n.fatGrams}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${entry.calories.round()} ${l10n.kcalUnit}'),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18),
                          tooltip: l10n.wellnessDeleteConfirm,
                          onPressed: () => _deleteEntry(entry.id),
                        ),
                      ],
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => nutritionEntryDetail(entry, l10n),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.totals});

  final NutritionTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.todayTotals,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _Total(
                  label: l10n.calories,
                  value: '${totals.calories.round()}',
                  unit: l10n.kcalUnit,
                ),
                _Total(
                  label: l10n.proteinGrams,
                  value: '${totals.proteinG.round()}',
                  unit: 'g',
                ),
                _Total(
                  label: l10n.carbsGrams,
                  value: '${totals.carbsG.round()}',
                  unit: 'g',
                ),
                _Total(
                  label: l10n.fatGrams,
                  value: '${totals.fatG.round()}',
                  unit: 'g',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, required this.unit});

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              text: value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              children: [
                TextSpan(text: ' $unit', style: theme.textTheme.labelSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddNutritionSheet extends StatefulWidget {
  const _AddNutritionSheet();

  @override
  State<_AddNutritionSheet> createState() => _AddNutritionSheetState();
}

class _AddNutritionSheetState extends State<_AddNutritionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _calories = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  String _mealType = 'snack';

  @override
  void dispose() {
    _name.dispose();
    _calories.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    super.dispose();
  }

  double? _number(TextEditingController controller) =>
      controller.text.trim().isEmpty
      ? null
      : double.tryParse(controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 4,
        bottom: 24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.logMeal,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Builder(
                  builder: (context) {
                    final colors = Theme.of(context).colorScheme;
                    return Theme(
                      // One shared surface: the fields themselves are borderless
                      // and transparent, separated by thin dividers.
                      data: Theme.of(context).copyWith(
                        inputDecorationTheme: const InputDecorationTheme(
                          filled: false,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest.withValues(
                            alpha: .45,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: colors.outline),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextFormField(
                              controller: _name,
                              decoration: InputDecoration(
                                labelText: l10n.mealName,
                              ),
                              validator: (value) =>
                                  (value == null || value.trim().isEmpty)
                                  ? l10n.nameRequired
                                  : null,
                            ),
                            const Divider(height: 1),
                            TextFormField(
                              controller: _calories,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.caloriesKcal,
                              ),
                              validator: (value) =>
                                  double.tryParse(value ?? '') == null
                                  ? l10n.invalidNumberInput
                                  : null,
                            ),
                            const Divider(height: 1),
                            AppSelectField<String>(
                              label: l10n.mealType,
                              value: _mealType,
                              searchHint: l10n.search,
                              noResultsLabel: l10n.noResults,
                              options: [
                                AppOption(
                                  value: 'breakfast',
                                  label: l10n.breakfast,
                                ),
                                AppOption(value: 'lunch', label: l10n.lunch),
                                AppOption(value: 'dinner', label: l10n.dinner),
                                AppOption(value: 'snack', label: l10n.snack),
                              ],
                              onChanged: (value) =>
                                  setState(() => _mealType = value),
                            ),
                            const Divider(height: 1),
                            TextFormField(
                              controller: _protein,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.proteinGrams,
                              ),
                            ),
                            const Divider(height: 1),
                            TextFormField(
                              controller: _carbs,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.carbsGrams,
                              ),
                            ),
                            const Divider(height: 1),
                            TextFormField(
                              controller: _fat,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.fatGrams,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    if (!(_formKey.currentState?.validate() ?? false)) {
                      return;
                    }
                    Navigator.pop(
                      context,
                      NutritionEntryInput(
                        name: _name.text.trim(),
                        calories: double.parse(_calories.text.trim()),
                        mealType: _mealType,
                        proteinG: _number(_protein),
                        carbsG: _number(_carbs),
                        fatG: _number(_fat),
                        consumedAt: DateTime.now(),
                      ),
                    );
                  },
                  child: Text(l10n.save),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _mealTypeLabel(String value, AppLocalizations l10n) => switch (value) {
  'breakfast' => l10n.breakfast,
  'lunch' => l10n.lunch,
  'dinner' => l10n.dinner,
  _ => l10n.snack,
};

class _WaterCard extends StatelessWidget {
  const _WaterCard({
    required this.totalMl,
    required this.analysis,
    required this.saving,
    required this.onAdd,
  });

  final int totalMl;
  final NutritionAnalysis? analysis;
  final bool saving;
  final ValueChanged<int> onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final servings = analysis?.recommendedServingSizesMl ?? const [];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop_outlined, color: Color(0xFF0EA5E9)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.wellnessWaterTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$totalMl ml',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          if (analysis != null && analysis!.summary.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '${analysis!.modelType.isNotEmpty ? '[${analysis!.modelType}] ' : ''}${analysis!.summary}',
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 10),
          if (servings.isEmpty)
            Text(
              l10n.wellnessAiHydrationOffline,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            )
          else
            Row(
              children: [
                for (var i = 0; i < servings.length && i < 2; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: saving ? null : () => onAdd(servings[i]),
                      icon: Icon(
                        i == 0 ? Icons.add : Icons.local_drink_outlined,
                        size: 16,
                      ),
                      label: Text(l10n.wellnessWaterAddMl(servings[i])),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _DatasetFoodsCard extends StatelessWidget {
  const _DatasetFoodsCard({
    required this.searchController,
    required this.loading,
    required this.recentFoods,
    required this.datasetFoods,
    required this.onSearch,
    required this.onPickRecent,
    required this.onPickDataset,
  });

  final TextEditingController searchController;
  final bool loading;
  final List<NutritionEntry> recentFoods;
  final List<FoodCatalogItem> datasetFoods;
  final ValueChanged<String> onSearch;
  final ValueChanged<NutritionEntry> onPickRecent;
  final ValueChanged<FoodCatalogItem> onPickDataset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.wellnessDatasetFoods,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: onSearch,
                  decoration: InputDecoration(
                    hintText: l10n.wellnessFoodSearchHint,
                    isDense: true,
                    prefixIcon: const Icon(Icons.search, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: loading
                    ? null
                    : () => onSearch(searchController.text),
                child: loading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.wellnessSearchAction),
              ),
            ],
          ),
          if (recentFoods.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              l10n.wellnessRecentFoods,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final entry in recentFoods)
                  ActionChip(
                    avatar: const Icon(Icons.history, size: 15),
                    label: Text('${entry.name} (${entry.calories.round()})'),
                    onPressed: () => onPickRecent(entry),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          if (datasetFoods.isEmpty && !loading)
            Text(
              l10n.wellnessFoodDatasetEmpty,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            )
          else
            for (final food in datasetFoods) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  food.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${food.sourceLabel}'
                  '${food.externalCode != null ? ' #${food.externalCode}' : ''} · '
                  '${food.caloriesPer100g.round()} ${l10n.caloriesUnit} · '
                  'P ${food.proteinPer100g.toStringAsFixed(1)}g · '
                  'C ${food.carbsPer100g.toStringAsFixed(1)}g · '
                  'F ${food.fatPer100g.toStringAsFixed(1)}g /100g',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.add_circle_outline, size: 20),
                onTap: () => onPickDataset(food),
              ),
              const Divider(height: 1),
            ],
        ],
      ),
    );
  }
}

class _FoodPortionSheet extends StatefulWidget {
  const _FoodPortionSheet({required this.food});

  final FoodCatalogItem food;

  @override
  State<_FoodPortionSheet> createState() => _FoodPortionSheetState();
}

class _FoodPortionSheetState extends State<_FoodPortionSheet> {
  late final TextEditingController _gramsCtrl = TextEditingController(
    text: widget.food.defaultServingG.round().toString(),
  );
  late String _mealType = widget.food.defaultMealType;

  @override
  void dispose() {
    _gramsCtrl.dispose();
    super.dispose();
  }

  double get _grams =>
      (double.tryParse(_gramsCtrl.text.trim()) ?? widget.food.defaultServingG)
          .clamp(1, 5000);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final food = widget.food;
    final grams = _grams;
    final kcal = food.caloriesFor(grams);
    final p = food.proteinFor(grams);
    final c = food.carbsFor(grams);
    final f = food.fatFor(grams);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            food.name,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            '${food.sourceLabel}'
            '${food.externalCode != null ? ' • #${food.externalCode}' : ''}',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _gramsCtrl,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l10n.wellnessServingGrams),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final preset in const [50, 100, 150, 200])
                ChoiceChip(
                  label: Text('${preset}g'),
                  selected: grams.round() == preset,
                  onSelected: (_) =>
                      setState(() => _gramsCtrl.text = '$preset'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          AppSelectField<String>(
            label: l10n.mealType,
            value: _mealType,
            searchHint: l10n.search,
            noResultsLabel: l10n.noResults,
            options: [
              AppOption(value: 'breakfast', label: l10n.breakfast),
              AppOption(value: 'lunch', label: l10n.lunch),
              AppOption(value: 'dinner', label: l10n.dinner),
              AppOption(value: 'snack', label: l10n.snack),
            ],
            onChanged: (value) => setState(() => _mealType = value),
          ),
          const SizedBox(height: 12),
          Text(
            '${kcal.round()} ${l10n.caloriesUnit} · P ${p.toStringAsFixed(1)}g · '
            'C ${c.toStringAsFixed(1)}g · F ${f.toStringAsFixed(1)}g',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop(
                NutritionEntryInput(
                  name: food.name,
                  calories: double.parse(kcal.toStringAsFixed(1)),
                  proteinG: double.parse(p.toStringAsFixed(1)),
                  carbsG: double.parse(c.toStringAsFixed(1)),
                  fatG: double.parse(f.toStringAsFixed(1)),
                  servingSize: '${grams.round()} g',
                  mealType: _mealType,
                  consumedAt: DateTime.now(),
                  source: food.datasetSource,
                ),
              );
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
