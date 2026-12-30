/// Stable names for every navigable screen.
abstract final class RouteNames {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String completeProfile = '/complete-profile';
  static const String home = '/home';
  static const String notifications = '/notifications';

  static const String healthSummary = '/health';
  static const String healthAssessment = '/health/assessment';
  static const String symptomChecker = '/health/symptoms';

  static const String activity = '/activity';
  static const String workout = '/goals/workout';
  static const String gym = '/goals/gym';
  static const String fitness = '/goals/recommended';
  static const String progress = '/progress';
  static const String nutrition = '/nutrition';
  static const String sleep = '/sleep';
  static const String calm = '/calm';
  static const String bodyMetrics = '/body-metrics';
  static const String goals = '/goals';
  static const String bodyAssessment = '/goals/assessment';
  static const String recommendedGoal = '/goals/recommended';
  static const String gainWeight = '/goals/gain-weight';
  static const String gainMuscle = '/goals/gain-muscle';
  static const String loseWeight = '/goals/lose-weight';
  static const String insights = '/insights';

  static String goalStep(String goal, String step) => '/goals/$goal/$step';

  static const String settings = '/settings';
  static const String accountSettings = '/settings/account';
  static const String notificationSettings = '/settings/notifications';
  static const String healthDataSettings = '/settings/health';
  static const String privacySecurity = '/settings/privacy';
  static const String helpAbout = '/settings/help';
  static const String editProfile = '/settings/edit-profile';
}
