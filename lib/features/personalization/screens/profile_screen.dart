import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/utils/constants/app_sizes.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/app_card.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/localization/language_picker.dart';
import 'package:mobile/utils/theme/theme_picker.dart';

import '../../authentication/screens/auth_gateway_screen.dart';
import '../../body_metrics/screens/body_metrics_screen.dart';
import '../../goals/screens/goals_screen.dart';
import '../../health_intelligence/screens/health_assessment_screen.dart';
import '../../health_intelligence/screens/symptom_checker_screen.dart';
import '../../nutrition/screens/nutrition_screen.dart';
import 'edit_profile/edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final account = user;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile),
        actions: [
          IconButton(
            tooltip: l10n.editProfile,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const EditProfileScreen(),
              ),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: AppSizes.pagePadding,
        children: [
          _ProfileHero(user: account),
          const SizedBox(height: AppSizes.large),
          const _CompletionCard(),
          const SizedBox(height: AppSizes.large),
          Text(
            l10n.accountInformation,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSizes.small),
          AppCard(
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.email_outlined,
                  label: l10n.email,
                  value: account?.email ?? '—',
                ),
                const Divider(height: 24),
                _InfoRow(
                  icon: Icons.badge_outlined,
                  label: l10n.googleAccount,
                  value: account?.displayName ?? l10n.appName,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.large),
          Text(
            l10n.trainingAndHealth,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSizes.small),
          _SettingsTile(
            icon: Icons.monitor_heart_outlined,
            title: l10n.healthAssessment,
            subtitle: l10n.healthAssessmentSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const HealthAssessmentScreen()),
            ),
          ),
          _SettingsTile(
            icon: Icons.medical_information_outlined,
            title: l10n.symptomChecker,
            subtitle: l10n.symptomCheckerSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SymptomCheckerScreen()),
            ),
          ),
          _SettingsTile(
            icon: Icons.restaurant_outlined,
            title: l10n.nutrition,
            subtitle: l10n.logMeal,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const NutritionScreen()),
            ),
          ),
          _SettingsTile(
            icon: Icons.monitor_weight_outlined,
            title: l10n.bodyMetrics,
            subtitle: l10n.bodyMetricsSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const BodyMetricsScreen()),
            ),
          ),
          _SettingsTile(
            icon: Icons.flag_outlined,
            title: l10n.goalsAndTargets,
            subtitle: l10n.goalsSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const GoalsScreen()),
            ),
          ),
          const SizedBox(height: AppSizes.large),
          Text(
            l10n.settings,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSizes.small),
          _SettingsTile(
            icon: Icons.tune_outlined,
            title: l10n.appearance,
            subtitle: l10n.appearanceDescription,
            onTap: () => showFitSenseThemePicker(context),
          ),
          _SettingsTile(
            icon: Icons.translate_outlined,
            title: l10n.language,
            subtitle: l10n.isIndonesian ? l10n.indonesian : l10n.english,
            onTap: () => showFitSenseLanguagePicker(context),
          ),
          _SettingsTile(
            icon: Icons.notifications_none_outlined,
            title: l10n.notifications,
            subtitle: l10n.profilePreferences,
          ),
          _SettingsTile(
            icon: Icons.lock_outline,
            title: l10n.privacy,
            subtitle: l10n.privacy,
          ),
          _SettingsTile(
            icon: Icons.help_outline,
            title: l10n.helpCenter,
            subtitle: l10n.helpCenter,
          ),
          const SizedBox(height: AppSizes.medium),
          _SettingsTile(
            icon: Icons.logout,
            title: l10n.signOut,
            subtitle: l10n.confirmSignOut,
            destructive: true,
            onTap: () => _confirmSignOut(context, l10n),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.signOut),
        content: Text(l10n.confirmSignOut),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final bindings = AppBindingsScope.maybeOf(context);
    final navigator = Navigator.of(context);
    if (bindings != null) {
      // Clear this user's cache and queued writes before Firebase forgets the
      // UID, otherwise another account could read stale local data.
      try {
        await bindings.clearLocalData();
      } catch (_) {
        // Local cleanup must not block signing out.
      }
      try {
        await bindings.authService.signOut();
      } catch (_) {
        // Navigation below still returns the user to the auth screen.
      }
    }
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const AuthGatewayScreen()),
      (route) => false,
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundImage: user?.photoURL == null
              ? null
              : NetworkImage(user!.photoURL!),
          child: user?.photoURL == null
              ? const Icon(Icons.person_outline, size: 46)
              : null,
        ),
        const SizedBox(height: 14),
        Text(
          user?.displayName ?? l10n.appName,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          user?.email ?? l10n.noProfileData,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CompletionCard extends StatelessWidget {
  const _CompletionCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.profileDetails,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text('40%', style: TextStyle(color: colors.primary)),
            ],
          ),
          const SizedBox(height: 12),
          const LinearProgressIndicator(value: .4, minHeight: 8),
          const SizedBox(height: 10),
          Text(l10n.noProfileData),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 21),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: destructive ? colors.error : null),
        title: Text(
          title,
          style: TextStyle(
            color: destructive ? colors.error : null,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      ),
    );
  }
}

