import 'package:material_ui/material_ui.dart';

import 'app_asset_image.dart';

/// PNG fallback for every GIF name, so a missing animation never breaks UI.
const _fallbacks = <String, String>{
  'heart': 'assets/icons/images/health/heart.png',
  'blood_pressure': 'assets/icons/images/health/blood_pressure.png',
  'glucose': 'assets/icons/images/health/glucose.png',
  'oxygen': 'assets/icons/images/health/oxygen.png',
  'temperature': 'assets/icons/images/health/temperature.png',
  'bmi': 'assets/icons/images/health/bmi.png',
  'symptoms': 'assets/icons/images/health/symptoms.png',
  'organ': 'assets/icons/images/health/organ.png',
  'lab': 'assets/icons/images/health/lab.png',
  'wearable': 'assets/icons/images/health/wearable.png',
  'dumbbell': 'assets/icons/images/equipment/dumbbell.png',
  'bicycle': 'assets/icons/images/equipment/bicycle.png',
  'treadmill': 'assets/icons/images/equipment/treadmill.png',
  'yoga_mat': 'assets/icons/images/equipment/yoga_mat.png',
  'gym_machine': 'assets/icons/images/equipment/gym_machine.png',
  'shoes': 'assets/icons/images/equipment/shoes.png',
  'home': 'assets/icons/images/nav/home.png',
  'workout': 'assets/icons/images/nav/workout.png',
  'activity': 'assets/icons/images/nav/activity.png',
  'progress': 'assets/icons/images/nav/progress.png',
  'profile': 'assets/icons/images/nav/profile.png',
  'nutrition': 'assets/images/food/meal_bowl.png',
  'people': 'assets/images/people/onboarding_hero.png',
};

/// Animated GIF icon from `assets/icons/gif/`.
///
/// Bottom navigation deliberately keeps the flat PNGs; every other feature
/// surface uses these animations. If a GIF is absent the matching Flaticon PNG
/// is shown instead.
class AppGifIcon extends StatelessWidget {
  const AppGifIcon(this.name, {super.key, this.size = 24});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icons/gif/$name.gif',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) => AppAssetImage(
        _fallbacks[name] ?? 'assets/icons/images/health/organ.png',
        size: size,
      ),
    );
  }
}
