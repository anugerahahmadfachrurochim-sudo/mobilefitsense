import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/utils/constants/app_sizes.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/app_card.dart';
import 'package:mobile/common/widgets/profile_avatar.dart';
import 'package:mobile/data/models/account_identity.dart';
import 'package:mobile/data/models/settings_content.dart';
import 'package:mobile/features/personalization/controllers/personalization_controller.dart';
import 'package:mobile/features/personalization/models/profile_completion.dart';
import 'package:mobile/features/personalization/models/profile_models.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/localization/language_picker.dart';
import 'package:mobile/utils/theme/theme_picker.dart';

import '../../authentication/actions/sign_out_action.dart';
import '../../body_metrics/screens/body_metrics_screen.dart';
import '../../goals/screens/goals_screen.dart';
import '../../health_intelligence/screens/health_assessment_screen.dart';
import '../../history/screens/history_screen.dart';
import '../../health_intelligence/screens/symptom_checker_screen.dart';
import '../../nutrition/screens/nutrition_screen.dart';
import 'edit_profile/edit_profile_screen.dart';
import 'field_profile/profile_field_screen.dart';
import 'settings/settings_screen.dart';
import 'settings/help/help_about_screen.dart';
import 'settings/notification_settings_screen.dart';
import 'settings/privacy_security_screen.dart';
import 'settings/settings_content_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.user,
    this.profileLoader,
    this.contentLoader,
    this.onAvatarChanged,
  });

  final User? user;
  final ProfileLoader? profileLoader;
  final SettingsContentRepositoryBuilder? contentLoader;
  final ValueChanged<String?>? onAvatarChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileDraft? _profile;
  PersonalizationController? _controller;
  bool _profileLoadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_profileLoadStarted) return;
    _profileLoadStarted = true;

    final bindings = AppBindingsScope.maybeOf(context);
    final loader = widget.profileLoader;
    if (loader != null) {
      _controller = PersonalizationController(loader: loader);
      unawaited(_loadProfile());
      return;
    }
    final user = widget.user ?? _currentUserOrNull();
    if (user != null && bindings != null) {
      _controller = PersonalizationController(
        cachedLoader: () => bindings.profileService.getProfileCached(),
        repository: bindings.personalizationRepository,
      );
      unawaited(_loadProfile());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final controller = _controller;
    if (controller == null) return;
    await controller.loadCached();
    if (!mounted) return;
    if (controller.state.isSuccess && controller.state.data != null) {
      setState(() => _profile = controller.state.data);
    }
  }

  Future<void> _openEditProfile(BuildContext context, User? account) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => EditProfileScreen(user: account)),
    );
    await _loadProfile();
    widget.onAvatarChanged?.call(_profile?.avatarUrl);
  }

  Future<void> _openProfileField(
    BuildContext context,
    String fieldKey,
    ProfileDraft profile,
  ) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            ProfileFieldScreen(fieldKey: fieldKey, profile: profile),
      ),
    );
    if (updated == true) await _loadProfile();
  }

  User? _currentUserOrNull() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsContentPageView(
      page: 'profile',
      repository: widget.contentLoader,
      builder: _build,
    );
  }

  Widget _build(BuildContext context, SettingsContentPage content) {
    final l10n = AppLocalizations.of(context);
    final account = widget.user ?? _currentUserOrNull();
    final fallback = SettingsContentFallback.forPage(
      'profile',
      english: !l10n.isIndonesian,
    );
    final completion =
        content.item('profile.completion') ??
        fallback.item('profile.completion')!;
    final settings =
        content.item('profile.settings') ?? fallback.item('profile.settings')!;
    final notifications =
        content.item('profile.notifications') ??
        fallback.item('profile.notifications')!;
    final privacy =
        content.item('profile.privacy') ?? fallback.item('profile.privacy')!;
    final help = content.item('profile.help') ?? fallback.item('profile.help')!;
    final profile = _profile ?? _profileFromAccount(account);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: AppSizes.pagePadding.copyWith(bottom: 120),
        children: [
          Text(l10n.profile, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSizes.medium),
          _ProfileHero(
            user: account,
            avatarUrl: _profile?.avatarUrl,
            email: _profile?.email,
          ),
          const SizedBox(height: AppSizes.small),
          OutlinedButton.icon(
            onPressed: () => _openEditProfile(context, account),
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.editProfile),
          ),
          const SizedBox(height: AppSizes.large),
          _CompletionCard(
            profile: profile,
            title: completion.title,
            description: completion.body ?? l10n.noProfileData,
          ),
          const SizedBox(height: AppSizes.large),
          Text(
            l10n.accountInformation,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSizes.small),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: _InfoRow(
                    icon: Icons.email_outlined,
                    label: l10n.email,
                    value: account?.email ?? _profile?.email ?? '—',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.alternate_email),
                  title: Text(l10n.username),
                  subtitle: Text(
                    profile.username.isEmpty ? '—' : profile.username,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openProfileField(context, 'username', profile),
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
          _SettingsGroup(
            children: [
              _SettingsTile(
                icon: Icons.history,
                title: l10n.history,
                subtitle: l10n.historySubtitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const HistoryScreen(),
                  ),
                ),
              ),
              _SettingsTile(
                icon: Icons.monitor_heart_outlined,
                title: l10n.healthAssessment,
                subtitle: l10n.healthAssessmentSubtitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const HealthAssessmentScreen(),
                  ),
                ),
              ),
              _SettingsTile(
                icon: Icons.medical_information_outlined,
                title: l10n.symptomChecker,
                subtitle: l10n.symptomCheckerSubtitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SymptomCheckerScreen(),
                  ),
                ),
              ),
              _SettingsTile(
                icon: Icons.restaurant_outlined,
                title: l10n.nutrition,
                subtitle: l10n.logMeal,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NutritionScreen(),
                  ),
                ),
              ),
              _SettingsTile(
                icon: Icons.monitor_weight_outlined,
                title: l10n.bodyMetrics,
                subtitle: l10n.bodyMetricsSubtitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BodyMetricsScreen(),
                  ),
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
            ],
          ),
          const SizedBox(height: AppSizes.large),
          Text(
            l10n.settings,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSizes.small),
          _SettingsGroup(
            children: [
              _SettingsTile(
                icon: Icons.settings_outlined,
                title: settings.title,
                subtitle: settings.subtitle ?? l10n.settingsSubtitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        SettingsScreen(user: account, email: _profile?.email),
                  ),
                ),
              ),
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
                title: notifications.title,
                subtitle: notifications.subtitle ?? l10n.profilePreferences,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NotificationSettingsScreen(),
                  ),
                ),
              ),
              _SettingsTile(
                icon: Icons.lock_outline,
                title: privacy.title,
                subtitle: privacy.subtitle ?? l10n.privacy,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PrivacySecurityScreen(user: account),
                  ),
                ),
              ),
              _SettingsTile(
                icon: Icons.help_outline,
                title: help.title,
                subtitle: help.subtitle ?? l10n.helpCenter,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const HelpAboutScreen(),
                  ),
                ),
              ),
              _SettingsTile(
                icon: Icons.logout,
                title: l10n.signOut,
                subtitle: l10n.confirmSignOut,
                destructive: true,
                onTap: () => confirmSignOut(context, l10n),
              ),
            ],
          ),
        ],
      ),
    );
  }

  ProfileDraft _profileFromAccount(User? account) {
    final names = account?.displayName?.trim().split(RegExp(r'\s+')) ?? [];
    return ProfileDraft(
      firstName: names.isEmpty ? '' : names.first,
      lastName: names.length > 1 ? names.last : '',
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.user, this.avatarUrl, this.email});

  final User? user;
  final String? avatarUrl;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resolvedAvatar = (avatarUrl ?? '').trim().isNotEmpty
        ? avatarUrl
        : AccountIdentity.photoUrl(user);
    final resolvedEmail = (email ?? '').trim().isNotEmpty
        ? email!
        : AccountIdentity.email(user);
    return Column(
      children: [
        ProfileAvatar(
          avatarUrl: resolvedAvatar,
          radius: 48,
          fallbackIcon: Icons.person_outline,
        ),
        const SizedBox(height: 14),
        Text(
          AccountIdentity.displayName(user).isEmpty
              ? l10n.appName
              : AccountIdentity.displayName(user),
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          resolvedEmail.isEmpty ? l10n.noProfileData : resolvedEmail,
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
  const _CompletionCard({
    required this.profile,
    required this.title,
    required this.description,
  });

  final ProfileDraft profile;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '${ProfileCompletion.percent(profile)}%',
                style: TextStyle(color: colors.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: ProfileCompletion.percent(profile) / 100,
            minHeight: 8,
          ),
          const SizedBox(height: 10),
          Text(description),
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
    return ListTile(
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
    );
  }
}

/// Groups settings rows into one glass card with thin dividers.
class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) const Divider(height: 1),
            children[index],
          ],
        ],
      ),
    );
  }
}
