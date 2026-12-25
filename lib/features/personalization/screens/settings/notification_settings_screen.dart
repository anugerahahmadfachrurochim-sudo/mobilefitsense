import 'package:material_ui/material_ui.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../data/models/settings_content.dart';
import '../../../../data/services/preferences_service.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../notifications/screens/battery_optimization_screen.dart';
import '../../../notifications/screens/connection_status_screen.dart';
import '../../../notifications/screens/emergency_guidance_screen.dart';
import '../../../notifications/screens/health_notification_screen.dart';
import '../../../notifications/screens/notification_controls_screen.dart';
import '../../../notifications/screens/notification_permission_screen.dart';
import '../../../notifications/screens/quiet_hours_screen.dart';
import '../../../security/screens/secure_session_screen.dart';
import 'settings_content_widgets.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({
    super.key,
    this.preferences,
    this.contentLoader,
  });

  final PreferencesService? preferences;
  final SettingsContentRepositoryBuilder? contentLoader;

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  late final PreferencesService _preferences =
      widget.preferences ?? PreferencesService();

  bool _enabled = true;
  bool _workout = true;
  bool _health = true;
  bool _insights = true;
  bool _marketing = false;

  @override
  void initState() {
    super.initState();
    _loadFlags();
  }

  Future<void> _loadFlags() async {
    try {
      final enabled = await _preferences.loadFlag(
        PreferencesService.notificationCenterKey,
      );
      final workout = await _preferences.loadFlag(
        PreferencesService.notificationWorkoutKey,
      );
      final health = await _preferences.loadFlag(
        PreferencesService.notificationHealthKey,
      );
      final insights = await _preferences.loadFlag(
        PreferencesService.notificationInsightsKey,
      );
      final marketing = await _preferences.loadFlag(
        PreferencesService.notificationMarketingKey,
        fallback: false,
      );
      if (!mounted) return;
      setState(() {
        _enabled = enabled;
        _workout = workout;
        _health = health;
        _insights = insights;
        _marketing = marketing;
      });
    } catch (_) {
      // Keep usable defaults if local storage is not available.
    }
  }

  Future<void> _saveFlag(String key, bool value) async {
    try {
      await _preferences.saveFlag(key, value);
    } catch (_) {
      // The preference is local convenience data; do not block the screen.
    }
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return SettingsContentPageView(
      page: 'notifications',
      repository: widget.contentLoader,
      builder: (context, content) {
        final fallback = SettingsContentFallback.forPage(
          'notifications',
          english: !AppLocalizations.of(context).isIndonesian,
        );
        final hero = content.hero ?? fallback.hero!;
        final master =
            content.item('notifications.master') ??
            fallback.item('notifications.master')!;
        final workout =
            content.item('notifications.workout') ??
            fallback.item('notifications.workout')!;
        final health =
            content.item('notifications.health') ??
            fallback.item('notifications.health')!;
        final insights =
            content.item('notifications.insights') ??
            fallback.item('notifications.insights')!;
        final marketing =
            content.item('notifications.marketing') ??
            fallback.item('notifications.marketing')!;
        final delivery =
            content.item('notifications.delivery') ??
            fallback.item('notifications.delivery')!;
        final quietHours =
            content.item('notifications.quiet_hours') ??
            fallback.item('notifications.quiet_hours')!;
        final storage =
            content.item('notifications.storage') ??
            fallback.item('notifications.storage')!;

        return Scaffold(
          appBar: AppBar(
            title: Text(titleCase(AppLocalizations.of(context).notifications)),
          ),
          body: SingleChildScrollView(
            padding: AppSizes.pagePadding,
            child: Column(
              children: [
                SettingsContentHero(
                  item: hero,
                  onPointTap: (index) {
                    if (index == 0) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const NotificationControlsScreen(),
                        ),
                      );
                    } else if (index == 1) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const HealthNotificationScreen(),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: AppSizes.medium),
                SettingsContentSwitch(
                  item: master,
                  value: _enabled,
                  onChanged: (value) {
                    setState(() => _enabled = value);
                    _saveFlag(PreferencesService.notificationCenterKey, value);
                  },
                ),
                const SizedBox(height: AppSizes.small),
                SettingsContentSwitch(
                  item: workout,
                  value: _workout,
                  onChanged: _enabled
                      ? (value) {
                          setState(() => _workout = value);
                          _saveFlag(
                            PreferencesService.notificationWorkoutKey,
                            value,
                          );
                        }
                      : null,
                ),
                const SizedBox(height: AppSizes.small),
                SettingsContentSwitch(
                  item: health,
                  value: _health,
                  onChanged: _enabled
                      ? (value) {
                          setState(() => _health = value);
                          _saveFlag(
                            PreferencesService.notificationHealthKey,
                            value,
                          );
                        }
                      : null,
                ),
                const SizedBox(height: AppSizes.small),
                SettingsContentSwitch(
                  item: insights,
                  value: _insights,
                  onChanged: _enabled
                      ? (value) {
                          setState(() => _insights = value);
                          _saveFlag(
                            PreferencesService.notificationInsightsKey,
                            value,
                          );
                        }
                      : null,
                ),
                const SizedBox(height: AppSizes.small),
                SettingsContentSwitch(
                  item: marketing,
                  value: _marketing,
                  onChanged: _enabled
                      ? (value) {
                          setState(() => _marketing = value);
                          _saveFlag(
                            PreferencesService.notificationMarketingKey,
                            value,
                          );
                        }
                      : null,
                ),
                const SizedBox(height: AppSizes.medium),
                SettingsContentCard(
                  item: delivery,
                  icon: Icons.settings_suggest_outlined,
                  onPointTap: (index) => _open(
                    context,
                    switch (index) {
                      0 => const NotificationPermissionScreen(),
                      1 => const BatteryOptimizationScreen(),
                      _ => const ConnectionStatusScreen(),
                    },
                  ),
                ),
                const SizedBox(height: AppSizes.small),
                SettingsContentCard(
                  item: quietHours,
                  icon: Icons.bedtime_outlined,
                  onPointTap: (index) => _open(
                    context,
                    index == 0
                        ? const QuietHoursScreen()
                        : const EmergencyGuidanceScreen(),
                  ),
                ),
                const SizedBox(height: AppSizes.small),
                SettingsContentCard(
                  item: storage,
                  icon: Icons.phone_android_outlined,
                  onPointTap: (_) =>
                      _open(context, const SecureSessionScreen()),
                ),
                const SizedBox(height: AppSizes.small),
                AppCard(
                  child: Text(
                    AppLocalizations.of(context).settingsNotificationPreference,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.large),
              ],
            ),
          ),
        );
      },
    );
  }
}
