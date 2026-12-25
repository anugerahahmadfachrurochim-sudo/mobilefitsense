import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/error_state.dart';
import '../../../common/widgets/loading_skeleton.dart';
import '../../../common/widgets/app_asset_image.dart';
import '../../../common/widgets/app_options_sheet.dart';
import '../../../common/widgets/app_sheets.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/locale/reload_on_locale.dart';
import '../controllers/nutrition_controller.dart';
import '../models/nutrition_models.dart';
import '../nutrition_detail.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key, this.loader});

  final Future<NutritionDiary> Function()? loader;

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen>
    with ReloadOnLocaleChange<NutritionScreen> {
  late final NutritionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = NutritionController(loader: widget.loader);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldReloadForLocale(context)) _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addEntry() async {
    final l10n = AppLocalizations.of(context);
    final input = await showAppSheet<NutritionEntryInput>(
      context: context,
      builder: (_) => const _AddNutritionSheet(),
    );
    if (input == null || !mounted) return;
    try {
      await _controller.addEntry(input);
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
              _TotalsCard(totals: diary.totals),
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
                    trailing: Text(
                      '${entry.calories.round()} ${l10n.kcalUnit}',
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
