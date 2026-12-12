import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../data/services/preferences_service.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../localization/language_picker.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/theme/theme_picker.dart';
import '../../../authentication/actions/sign_out_action.dart';
import '../../../authentication/screens/auth_gateway_screen.dart';
import '../../../body_metrics/screens/body_metrics_screen.dart';
import '../../../goals/screens/goals_screen.dart';
import '../../../health_intelligence/screens/health_assessment_screen.dart';
import '../../../health_intelligence/screens/symptom_checker_screen.dart';
import '../../../nutrition/screens/nutrition_screen.dart';
import '../edit_profile/edit_profile_screen.dart';

/// Full settings hub: account, notifications, health data, privacy, support,
/// and session actions.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.user, this.preferences});

  final User? user;
  final PreferencesService? preferences;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _appVersion = '1.0.0';

  late final PreferencesService _preferences =
      widget.preferences ?? PreferencesService();
  bool _notifyWorkout = true;
  bool _notifyHealth = true;
  bool _notifyInsights = true;
  bool _notifyMarketing = false;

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
      final insights = await _preferences.loadFlag(
        PreferencesService.notificationInsightsKey,
      );
      final marketing = await _preferences.loadFlag(
        PreferencesService.notificationMarketingKey,
        fallback: false,
      );
      if (!mounted) return;
      setState(() {
        _notifyWorkout = workout;
        _notifyHealth = health;
        _notifyInsights = insights;
        _notifyMarketing = marketing;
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

  Future<void> _showInfo(String title, String body) {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.settingsDeleteAccount),
        content: Text(l10n.settingsDeleteAccountConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.settingsDeleteAccount),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await FirebaseAuth.instance.currentUser?.delete();
    } on FirebaseAuthException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.settingsDeleteAccountFailed)),
        );
      }
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const AuthGatewayScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = widget.user;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: AppSizes.pagePadding,
        children: [
          _section(l10n.accountInformation, [
            _tile(
              icon: Icons.edit_outlined,
              title: l10n.editProfile,
              subtitle: l10n.settingsEditProfileSubtitle,
              onTap: () => _open(context, EditProfileScreen(user: user)),
            ),
            _tile(
              icon: Icons.email_outlined,
              title: l10n.email,
              subtitle: user?.email ?? '—',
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
          ]),
          _section(l10n.notifications, [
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
            _switch(
              icon: Icons.insights_outlined,
              title: l10n.settingsNotifyInsights,
              subtitle: l10n.settingsNotifyInsightsSubtitle,
              value: _notifyInsights,
              onChanged: (value) {
                setState(() => _notifyInsights = value);
                _saveFlag(PreferencesService.notificationInsightsKey, value);
              },
            ),
            _switch(
              icon: Icons.campaign_outlined,
              title: l10n.settingsNotifyMarketing,
              subtitle: l10n.settingsNotifyMarketingSubtitle,
              value: _notifyMarketing,
              onChanged: (value) {
                setState(() => _notifyMarketing = value);
                _saveFlag(PreferencesService.notificationMarketingKey, value);
              },
            ),
          ]),
          _section(l10n.trainingAndHealth, [
            _tile(
              icon: Icons.accessibility_new,
              title: l10n.bodyMetrics,
              subtitle: l10n.bodyMetricsSubtitle,
              onTap: () => _open(context, const BodyMetricsScreen()),
            ),
            _tile(
              icon: Icons.flag_outlined,
              title: l10n.goalsAndTargets,
              subtitle: l10n.goalsSubtitle,
              onTap: () => _open(context, const GoalsScreen()),
            ),
            _tile(
              icon: Icons.monitor_heart_outlined,
              title: l10n.healthAssessment,
              subtitle: l10n.healthAssessmentSubtitle,
              onTap: () => _open(context, const HealthAssessmentScreen()),
            ),
            _tile(
              icon: Icons.medical_information_outlined,
              title: l10n.symptomChecker,
              subtitle: l10n.symptomCheckerSubtitle,
              onTap: () => _open(context, const SymptomCheckerScreen()),
            ),
            _tile(
              icon: Icons.restaurant_outlined,
              title: l10n.nutrition,
              subtitle: l10n.logMeal,
              onTap: () => _open(context, const NutritionScreen()),
            ),
          ]),
          _section(l10n.privacy, [
            _tile(
              icon: Icons.location_on_outlined,
              title: l10n.settingsLocation,
              subtitle: l10n.settingsLocationSubtitle,
              onTap: () => Geolocator.openAppSettings(),
            ),
            _tile(
              icon: Icons.policy_outlined,
              title: l10n.settingsPrivacyPolicy,
              onTap: () => _showInfo(
                l10n.settingsPrivacyPolicy,
                l10n.settingsPrivacyBody,
              ),
            ),
            _tile(
              icon: Icons.description_outlined,
              title: l10n.settingsTerms,
              onTap: () =>
                  _showInfo(l10n.settingsTerms, l10n.settingsTermsBody),
            ),
            _tile(
              icon: Icons.download_outlined,
              title: l10n.settingsExportData,
              subtitle: l10n.settingsExportDataSubtitle,
              onTap: () => _showInfo(
                l10n.settingsExportData,
                l10n.settingsExportDataBody,
              ),
            ),
            _tile(
              icon: Icons.delete_forever_outlined,
              title: l10n.settingsDeleteAccount,
              subtitle: l10n.settingsDeleteAccountSubtitle,
              destructive: true,
              onTap: _deleteAccount,
            ),
          ]),
          _section(l10n.settingsSupportAndAbout, [
            _tile(
              icon: Icons.help_outline,
              title: l10n.helpCenter,
              onTap: () =>
                  _showInfo(l10n.helpCenter, l10n.settingsHelpCenterBody),
            ),
            _tile(
              icon: Icons.workspace_premium_outlined,
              title: l10n.settingsLicenses,
              onTap: () => showLicensePage(
                context: context,
                applicationName: l10n.appName,
                applicationVersion: _appVersion,
              ),
            ),
            _tile(
              icon: Icons.info_outline,
              title: l10n.settingsVersion,
              subtitle: _appVersion,
              onTap: () => showAboutDialog(
                context: context,
                applicationName: l10n.appName,
                applicationVersion: _appVersion,
                applicationLegalese: '© FitSense',
                children: [Text(l10n.settingsAboutBody)],
              ),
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
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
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
