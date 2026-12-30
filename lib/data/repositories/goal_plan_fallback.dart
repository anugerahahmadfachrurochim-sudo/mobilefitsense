import 'package:material_ui/material_ui.dart';

import '../../features/goals/models/goal_plan_models.dart';
import '../../localization/app_localizations.dart';

/// Deterministic, bilingual goal plans used when the remote ML service is
/// unavailable. All copy is resolved through [AppLocalizations] in
/// `lib/localization/goal_plan_fallback_text.dart`.
class GoalPlanFallback {
  const GoalPlanFallback._();

  static GoalPlanModel forGoal(
    String goal, {
    String locale = 'id',
    bool profileComplete = false,
  }) {
    final normalizedLocale = locale.toLowerCase().startsWith('en') ? 'en' : 'id';
    final l10n = AppLocalizations(Locale(normalizedLocale));
    final resolvedGoal = _meta.containsKey(goal) ? goal : 'gain_muscle';
    final meta = _meta[resolvedGoal]!;
    final prefix = 'goal_fallback.$resolvedGoal';

    final steps = meta.stepKeys
        .asMap()
        .entries
        .map(
          (entry) => GoalStepModel(
            id: '$resolvedGoal-${entry.value}',
            order: entry.key + 1,
            title: l10n.goalFallback('$prefix.${entry.value}.title'),
            description: l10n.goalFallback('$prefix.${entry.value}.desc'),
            instructions: [
              l10n.goalFallback('$prefix.${entry.value}.i1'),
              l10n.goalFallback('$prefix.${entry.value}.i2'),
              l10n.goalFallback('$prefix.${entry.value}.i3'),
            ],
            estimatedMinutes: 10,
            route: '/goals/$resolvedGoal/${entry.value}',
            completed: _completed[resolvedGoal]?.contains(entry.value) ?? false,
          ),
        )
        .toList(growable: false);

    final completed = steps.where((step) => step.completed).length;

    return GoalPlanModel(
      goal: resolvedGoal,
      goalLabel: l10n.goalFallback('$prefix.label'),
      profileComplete: profileComplete,
      title: l10n.goalFallback('$prefix.title'),
      summary: l10n.goalFallback('$prefix.summary'),
      safetyNotices: [
        l10n.goalFallback('goal_fallback.safety_1'),
        l10n.goalFallback('goal_fallback.safety_2'),
      ],
      steps: steps,
      nutrition: GoalNutritionModel(
        calorieAdjustment: 250,
        guidance: [l10n.goalFallback('goal_fallback.nutrition_guidance')],
      ),
      training: GoalTrainingModel(
        category: meta.category,
        planIds: meta.plans,
        guidance: [l10n.goalFallback('goal_fallback.training_guidance')],
      ),
      progress: GoalProgressModel(
        completedSteps: completed,
        completionPercent: steps.isEmpty ? 0 : completed * 100 / steps.length,
      ),
      confidence: 0.2,
      modelVersion: 'local-fallback',
      ruleVersion: 'local-fallback-v1',
      limitations: [l10n.goalFallback('goal_fallback.limitation')],
    );
  }

  static GoalPlanModel markCompleted(
    GoalPlanModel plan,
    String stepId,
    bool completed, {
    String locale = 'id',
  }) {
    final key = stepId.startsWith('${plan.goal}-')
        ? stepId.substring(plan.goal.length + 1)
        : stepId;
    final set = _completed.putIfAbsent(plan.goal, () => <String>{});
    if (completed) {
      set.add(key);
    } else {
      set.remove(key);
    }
    return forGoal(
      plan.goal,
      profileComplete: plan.profileComplete,
      locale: locale,
    );
  }

  static final Map<String, Set<String>> _completed = {};

  static const Map<
    String,
    ({String category, List<String> plans, List<String> stepKeys})
  >
  _meta = {
    'gain_weight': (
      category: 'gym',
      plans: ['strength-beginner', 'strength-full-body'],
      stepKeys: ['baseline', 'nutrition', 'strength', 'recovery', 'review'],
    ),
    'gain_muscle': (
      category: 'gym',
      plans: ['hypertrophy-beginner', 'strength-full-body'],
      stepKeys: ['baseline', 'technique', 'progression', 'protein', 'recovery'],
    ),
    'lose_weight': (
      category: 'fitness',
      plans: ['low-impact-cardio', 'hiit-beginner'],
      stepKeys: ['baseline', 'nutrition', 'cardio', 'strength', 'review'],
    ),
  };
}
