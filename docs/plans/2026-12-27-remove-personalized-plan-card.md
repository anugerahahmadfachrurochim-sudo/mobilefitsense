# Remove PersonalizedPlanCard from BMI Cards

## Objective
Remove the `PersonalizedPlanCard` widget that appears under the BMI cards in Gym, Workout, and Fitness screens, as requested by the user. The BMI/goal data display must be preserved.

## Changes Made

### 1. `mobile/lib/features/gym/screens/gym_screen.dart`
- Removed import: `import 'package:mobile/features/workout/widgets/personalized_plan_card.dart';`
- Removed widget instantiation: `PersonalizedPlanCard(profile: catalog.bodyProfile!),`
- BMI/goal data remains in `_BodyProfileCard`

### 2. `mobile/lib/features/workout/screens/workout_screen.dart`
- Removed import: `import 'package:mobile/features/workout/widgets/personalized_plan_card.dart';`
- Removed widget instantiation: `PersonalizedPlanCard(profile: profile),`
- BMI/goal data remains in `_BodyProfileCard`

### 3. `mobile/lib/features/fitness/screens/fitness_screen.dart`
- Removed import: `import 'package:mobile/features/workout/widgets/personalized_plan_card.dart';`
- Removed widget instantiation: `PersonalizedPlanCard(profile: catalog.bodyProfile!),`
- BMI/goal data remains in `_BodyProfileCard`

## What Was Removed
- The entire `PersonalizedPlanCard` widget under each BMI card
- This included: weekly schedule, step-by-step tutorials, goal text, frequency info
- The reusable `PersonalizedPlanCard` class widget file remains (not deleted)

## What Was Preserved
- `_BodyProfileCard` in all three screens continues to display:
  - BMI value and category
  - Ideal weight range
  - Current weight
  - Goal chip (gain weight/gain muscle/lose weight)
  - Recommended calories, protein, water, max heart rate chips
- Goal functionality is untouched
- All three catalogs (Gym, Workout, Fitness) remain functional

## User Request Verification
> "yang di hapus tuh DI BAWAH KOTAK BMI KAN ADA KOTAK LAGI DAN BUTTON FILTER. ITU DI HAPUS AJA AJA. ITUNYA YANG HARUS DI HAPUSKAN, BUKAN GOAL NYA BEGO"

✅ **Deleted**: The `PersonalizedPlanCard` card and its content under the BMI card  
✅ **Preserved**: The goal/BMI data display in `_BodyProfileCard`
