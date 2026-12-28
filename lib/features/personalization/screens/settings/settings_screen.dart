import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../data/models/settings_content.dart';
import '../../../../data/services/preferences_service.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../bindings/app_bindings.dart';
import '../../../../localization/language_picker.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/theme/theme_picker.dart';
import '../../../authentication/actions/sign_out_action.dart';
import '../edit_profile/edit_profile_screen.dart';
import '../../../wear/services/wear_local_store.dart';
import 'account_settings_screen.dart';
import 'help/help_about_screen.dart';
import 'health_data_settings_screen.dart';
import 'licenses_screen.dart';
import 'notification_settings_screen.dart';
import 'privacy_security_screen.dart';
import 'settings_content_widgets.dart';

/// Concise settings navigation hub.
///
/// The detailed pages own their data and actions. A small set of local quick
/// preferences remains here for backwards compatibility and fast access.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.user,
    this.email,
    this.preferences,
    this.contentLoader,
  });

  final User? user;
  final String? email;
  final PreferencesService? preferences;
  final SettingsContentRepositoryBuilder? contentLoader;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final PreferencesService _preferences =
      widget.preferences ?? PreferencesService();
  bool _notifyWorkout = true;
  bool _notifyHealth = true;

  @override
  void initState() {
    super.initState();
    _loadFlags();
  }

  Future<void> _loadFlags() async {
    try {
      final workout = await _preferences.loadFlag(
        PreferencesService.notificationWorkoutKey,
      );
      final health = await _preferences.loadFlag(
        PreferencesService.notificationHealthKey,
      );
      if (!mounted) return;
      setState(() {
        _notifyWorkout = workout;
        _notifyHealth = health;
      });
    } catch (_) {
      // Defaults stay when storage is unavailable (e.g. widget tests).
    }
  }

  Future<void> _saveFlag(String key, bool value) async {
    try {
      await _preferences.saveFlag(key, value);
    } catch (_) {
      // Keep the UI responsive even if persistence fails.
    }
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _syncWatch(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final bindings = AppBindingsScope.maybeOf(context) ?? AppBindings.production();
    final ownerUid = widget.user?.uid ?? '';
    var synced = 0;
    try {
      synced += await WearLocalStore().flushToBackend(
        activityRepository: bindings.activityRepository,
        healthApi: bindings.healthApi,
      );
      final flushed = await bindings.flushPendingWrites();
      synced += flushed.completed;
      try {
        synced += await bindings.wearSyncRepository.syncPending(ownerUid: ownerUid);
        if (ownerUid.isNotEmpty) {
          await bindings.wearSyncRepository.publishSession(
            ownerUid: ownerUid,
            language: l10n.locale.languageCode,
            email: widget.user?.email ?? widget.email,
            displayName: widget.user?.displayName,
          );
          final cachedHome = await bindings.homeRepository.getHomeCached();
          final home = cachedHome.data;
          await bindings.wearSyncRepository.publishSummary({
            'activeMinutes': home.activeMinutes,
            'activeMinuteTarget': home.activeMinuteTarget,
            'caloriesBurned': home.caloriesBurned,
            'averageHeartRate': home.averageHeartRate,
            'streakDays': home.streakDays,
            'updatedAt': DateTime.now().toUtc().toIso8601String(),
          });
        }
      } catch (_) {
        // Companion watch bridge is optional on phones without a paired watch.
      }
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.settingsWatchSyncDone(synced))),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.settingsWatchSyncFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsContentPageView(
      page: 'settings',
      repository: widget.contentLoader,
      builder: (context, content) => _buildScreen(context, content),
    );
  }

  Widget _buildScreen(BuildContext context, SettingsContentPage content) {
    final l10n = AppLocalizations.of(context);
    final user = widget.user;
    final english = !l10n.isIndonesian;
    final fallback = SettingsContentFallback.forPage(
      'settings',
      english: english,
    );
    SettingsContentItem? item(String key) =>
        content.item(key) ?? fallback.item(key);
    final heroTitle =
        content.hero?.title ?? fallback.hero?.title ?? l10n.settings;
    final account = item('settings.account');
    final notifications = item('settings.notifications');
    final health = item('settings.health');
    final privacy = item('settings.privacy');
    final help = item('settings.help');

    return Scaffold(
      appBar: AppBar(title: Text(titleCase(heroTitle))),
      body: SingleChildScrollView(
        padding: AppSizes.pagePadding,
        child: Column(
          children: [
            _section(l10n.profilePreferences, [
              _switch(
                icon: Icons.fitness_center,
                title: l10n.settingsNotifyWorkout,
                subtitle: l10n.settingsNotifyWorkoutSubtitle,
                value: _notifyWorkout,
                onChanged: (value) {
                  setState(() => _notifyWorkout = value);
                  _saveFlag(PreferencesService.notificationWorkoutKey, value);
                },
              ),
              _switch(
                icon: Icons.monitor_heart_outlined,
                title: l10n.settingsNotifyHealth,
                subtitle: l10n.settingsNotifyHealthSubtitle,
                value: _notifyHealth,
                onChanged: (value) {
                  setState(() => _notifyHealth = value);
                  _saveFlag(PreferencesService.notificationHealthKey, value);
                },
              ),
            ]),
            _section(l10n.settingsMenu, [
              _tile(
                icon: Icons.person_outline,
                title: account?.title ?? l10n.accountMenu,
                subtitle: account?.subtitle ?? l10n.settingsSubtitle,
                onTap: () => _open(
                  context,
                  AccountSettingsScreen(user: user, email: widget.email),
                ),
              ),
              _tile(
                icon: Icons.notifications_none_outlined,
                title: notifications?.title ?? l10n.notifications,
                subtitle:
                    notifications?.subtitle ??
                    l10n.settingsNotifyWorkoutSubtitle,
                onTap: () => _open(
                  context,
                  NotificationSettingsScreen(preferences: _preferences),
                ),
              ),
              _tile(
                icon: Icons.health_and_safety_outlined,
                title: health?.title ?? l10n.trainingAndHealth,
                subtitle: health?.subtitle ?? l10n.trainingAndHealth,
                onTap: () => _open(context, const HealthDataSettingsScreen()),
              ),
              _tile(
                icon: Icons.shield_outlined,
                title: privacy?.title ?? l10n.privacy,
                subtitle: privacy?.subtitle ?? l10n.settingsLocationSubtitle,
                onTap: () => _open(context, PrivacySecurityScreen(user: user)),
              ),
              _tile(
                icon: Icons.help_outline,
                title: help?.title ?? l10n.helpCenter,
                subtitle: help?.subtitle ?? l10n.helpCenter,
                onTap: () => _open(context, const HelpAboutScreen()),
              ),
            ]),
            _section(l10n.accountInformation, [
              _tile(
                icon: Icons.edit_outlined,
                title: l10n.editProfile,
                subtitle: l10n.settingsEditProfileSubtitle,
                onTap: () => _open(context, EditProfileScreen(user: user)),
              ),
              _tile(
                icon: Icons.translate_outlined,
                title: l10n.language,
                subtitle: l10n.isIndonesian ? l10n.indonesian : l10n.english,
                onTap: () => showFitSenseLanguagePicker(context),
              ),
              _tile(
                icon: Icons.brightness_6_outlined,
                title: l10n.appearance,
                subtitle: l10n.appearanceDescription,
                onTap: () => showFitSenseThemePicker(context),
              ),
              _tile(
                icon: Icons.watch_outlined,
                title: l10n.settingsWatch,
                subtitle: l10n.settingsWatchSubtitle,
                onTap: () => _syncWatch(context),
              ),
            ]),
            _section(l10n.privacy, [
              _tile(
                icon: Icons.policy_outlined,
                title: l10n.settingsPrivacyPolicy,
                subtitle: l10n.settingsPrivacyBody,
                onTap: () => _open(context, PrivacySecurityScreen(user: user)),
              ),
              _tile(
                icon: Icons.workspace_premium_outlined,
                title: l10n.settingsLicenses,
                subtitle: l10n.settingsVersion,
                onTap: () => _open(context, const LicensesScreen()),
              ),
            ]),
            const SizedBox(height: AppSizes.medium),
            AppCard(
              padding: EdgeInsets.zero,
              child: _tile(
                icon: Icons.logout,
                title: l10n.signOut,
                subtitle: l10n.confirmSignOut,
                destructive: true,
                onTap: () => confirmSignOut(context, l10n),
              ),
            ),
            const SizedBox(height: AppSizes.small),
            Center(
              child: Text(
                l10n.settingsNotificationPreference,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var index = 0; index < children.length; index++) ...[
                if (index > 0) const Divider(height: 1),
                children[index],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    bool destructive = false,
  }) {
    final color = destructive
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: destructive ? TextStyle(color: color) : null),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _switch({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}
