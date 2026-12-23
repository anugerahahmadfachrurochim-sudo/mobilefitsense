import 'package:mobile/features/personalization/screens/edit_profile/edit_profile_screen.dart';
import 'package:mobile/features/personalization/screens/settings/account_settings_screen.dart';
import 'package:mobile/features/personalization/screens/settings/health_data_settings_screen.dart';
import 'package:mobile/features/personalization/screens/settings/help/help_about_screen.dart';
import 'package:mobile/features/personalization/screens/settings/notification_settings_screen.dart';
import 'package:mobile/features/personalization/screens/settings/privacy_security_screen.dart';
import 'package:mobile/features/personalization/screens/settings/settings_screen.dart';
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/route_names.dart';

final List<RouteDefinition> settingsRoutes = [
  RouteDefinition(
    name: RouteNames.settings,
    builder: (context, arguments) => SettingsScreen(user: arguments.user),
  ),
  RouteDefinition(
    name: RouteNames.accountSettings,
    builder: (context, arguments) =>
        AccountSettingsScreen(user: arguments.user),
  ),
  RouteDefinition(
    name: RouteNames.notificationSettings,
    builder: (context, arguments) => const NotificationSettingsScreen(),
  ),
  RouteDefinition(
    name: RouteNames.healthDataSettings,
    builder: (context, arguments) => const HealthDataSettingsScreen(),
  ),
  RouteDefinition(
    name: RouteNames.privacySecurity,
    builder: (context, arguments) =>
        PrivacySecurityScreen(user: arguments.user),
  ),
  RouteDefinition(
    name: RouteNames.helpAbout,
    builder: (context, arguments) => const HelpAboutScreen(),
  ),
  RouteDefinition(
    name: RouteNames.editProfile,
    builder: (context, arguments) => EditProfileScreen(user: arguments.user),
  ),
];
