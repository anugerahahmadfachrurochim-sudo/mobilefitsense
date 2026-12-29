import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../common/widgets/app_sheets.dart';
import '../../../../config/app_config.dart';
import '../../../../data/models/account_identity.dart';
import '../../../../data/models/settings_content.dart';
import '../../../../data/services/device_settings_service.dart';
import '../../../../bindings/app_bindings.dart';
import '../../../../data/services/preferences_service.dart';
import '../../../../data/services/saved_accounts_service.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../localization/language_picker.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/theme/theme_picker.dart';
import '../edit_profile/edit_profile_screen.dart';
import '../../../security/screens/private_device_screen.dart';
import '../../../security/screens/secure_session_screen.dart';
import 'privacy_security_screen.dart';
import 'settings_content_widgets.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({
    super.key,
    this.user,
    this.email,
    this.contentLoader,
  });

  final User? user;

  /// Email from the backend profile, used when Firebase has not restored the
  /// session yet.
  final String? email;

  final SettingsContentRepositoryBuilder? contentLoader;

  /// The signed-in Google/Firebase account, even when the caller did not pass
  /// it down to this screen.
  User? get _account {
    if (user != null) return user;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Each numbered point on the account hero opens the page it describes.
  Future<void> _openHeroPoint(BuildContext context, int index) async {
    final l10n = AppLocalizations.of(context);
    if (index == 0) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EditProfileScreen(user: _account),
        ),
      );
      return;
    }
    if (index == 1) {
      await showAppSheet<void>(
        context: context,
        builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.translate_outlined),
              title: Text(l10n.language),
              onTap: () {
                Navigator.pop(sheetContext);
                showFitSenseLanguagePicker(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.brightness_6_outlined),
              title: Text(l10n.appearance),
              onTap: () {
                Navigator.pop(sheetContext);
                showFitSenseThemePicker(context);
              },
            ),
          ],
        ),
      );
      return;
    }
    if (index == 2) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PrivacySecurityScreen(user: _account),
        ),
      );
    }
  }

  /// Lets a phone on the same network point at the PC's backend without a
  /// rebuild. The value is read again on the next launch.
  Future<void> _editServerAddress(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final value = await showAppTextInputSheet(
      context: context,
      title: l10n.serverAddress,
      initialValue: AppConfig.apiBaseUrl,
      saveLabel: l10n.save,
      cancelLabel: l10n.cancel,
      keyboardType: TextInputType.url,
      autocorrect: false,
    );
    if (value == null || !context.mounted) return;
    await PreferencesService().saveApiBaseUrl(value);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.serverAddressSaved)));
  }

  /// Opens Android's add-account screen filtered to Google. The app cannot
  /// register a Google account itself; the system owns that flow.
  Future<void> _openAccountSettings(BuildContext context) async {
    final opened = await const DeviceSettingsService().addGoogleAccount();
    if (!context.mounted || opened) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.addGoogleAccountFailed)));
  }

  @override
  Widget build(BuildContext context) {
    return SettingsContentPageView(
      page: 'account',
      repository: contentLoader,
      builder: (context, content) {
        final fallback = SettingsContentFallback.forPage(
          'account',
          english: !AppLocalizations.of(context).isIndonesian,
        );
        final hero = content.hero ?? fallback.hero!;
        final profile =
            content.item('account.profile') ??
            fallback.item('account.profile')!;
        final emailItem =
            content.item('account.email') ?? fallback.item('account.email')!;
        final language =
            content.item('account.language') ??
            fallback.item('account.language')!;
        final appearance =
            content.item('account.appearance') ??
            fallback.item('account.appearance')!;
        final security =
            content.item('account.security') ??
            fallback.item('account.security')!;

        return Scaffold(
          appBar: AppBar(title: Text(titleCase(AppLocalizations.of(context).accountMenu))),
          body: SingleChildScrollView(
            padding: AppSizes.pagePadding,
            child: Column(
              children: [
                SettingsContentHero(
                  item: hero,
                  onPointTap: (index) => _openHeroPoint(context, index),
                ),
                const SizedBox(height: AppSizes.medium),
                _AccountActionCard(
                  item: profile,
                  icon: Icons.edit_outlined,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EditProfileScreen(user: _account),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.small),
                AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.email_outlined),
                      const SizedBox(width: AppSizes.small),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              emailItem.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            _AccountEmail(user: user, email: email),
                            if (emailItem.body != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                emailItem.body!,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.small),
                _SavedAccountsCard(
                  activeUid: _account?.uid,
                  onAddAccount: () => _openAccountSettings(context),
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: AppSizes.small),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Icons.dns_outlined),
                      title: Text(AppLocalizations.of(context).serverAddress),
                      subtitle: Text(AppConfig.apiBaseUrl),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _editServerAddress(context),
                    ),
                  ),
                ],
                const SizedBox(height: AppSizes.small),
                _AccountActionCard(
                  item: language,
                  icon: Icons.translate_outlined,
                  onTap: () => showFitSenseLanguagePicker(context),
                ),
                const SizedBox(height: AppSizes.small),
                _AccountActionCard(
                  item: appearance,
                  icon: Icons.brightness_6_outlined,
                  onTap: () => showFitSenseThemePicker(context),
                ),
                const SizedBox(height: AppSizes.medium),
                SettingsContentCard(
                  item: security,
                  icon: Icons.lock_outline,
                  onPointTap: (index) {
                    if (index == 0) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PrivateDeviceScreen(),
                        ),
                      );
                    } else if (index == 1) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SecureSessionScreen(),
                        ),
                      );
                    }
                  },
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

/// The signed-in Google email.
///
/// Firebase restores the session asynchronously after launch, so this listens
/// to the auth stream instead of reading `currentUser` once and showing "—".
class _AccountEmail extends StatelessWidget {
  const _AccountEmail({this.user, this.email});

  final User? user;
  final String? email;

  @override
  Widget build(BuildContext context) {
    // AccountIdentity also reads the email from the Google provider entry.
    final firebaseEmail = AccountIdentity.email(user);
    if (firebaseEmail.isNotEmpty) {
      return Text(firebaseEmail);
    }
    final profileEmail = email;
    if (profileEmail != null && profileEmail.isNotEmpty) {
      return Text(profileEmail);
    }
    Stream<User?>? stream;
    try {
      // authStateChanges emits the restored user immediately and again when
      // the session finishes restoring, so the email is never lost.
      stream = FirebaseAuth.instance.authStateChanges();
    } catch (_) {
      stream = null;
    }
    if (stream == null) return const Text('—');
    return StreamBuilder<User?>(
      stream: stream,
      builder: (context, snapshot) {
        final value = AccountIdentity.email(snapshot.data);
        return Text(value.isEmpty ? '—' : value);
      },
    );
  }
}

class _SavedAccountsCard extends StatefulWidget {
  const _SavedAccountsCard({
    required this.activeUid,
    required this.onAddAccount,
  });

  final String? activeUid;
  final VoidCallback onAddAccount;

  @override
  State<_SavedAccountsCard> createState() => _SavedAccountsCardState();
}

class _SavedAccountsCardState extends State<_SavedAccountsCard> {
  List<SavedAccount> _accounts = const [];
  bool _loaded = false;

  SavedAccountsService get _service =>
      AppBindingsScope.maybeOf(context)?.savedAccountsService ??
      SavedAccountsService();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _load();
  }

  Future<void> _load() async {
    try {
      final accounts = await _service.load();
      if (!mounted) return;
      setState(() => _accounts = accounts);
    } catch (_) {
      // Storage may be unavailable in isolated widget tests.
    }
  }

  Future<void> _remove(String uid) async {
    try {
      final next = await _service.remove(uid);
      if (!mounted) return;
      setState(() => _accounts = next);
    } catch (_) {
      // Ignore storage errors silently.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final account in _accounts) ...[
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(
                account.displayName.isNotEmpty
                    ? account.displayName
                    : (account.email.isNotEmpty ? account.email : account.uid),
              ),
              subtitle: account.email.isEmpty ? null : Text(account.email),
              trailing: account.uid == widget.activeUid
                  ? Icon(
                      Icons.check_circle,
                      color: Theme.of(context).colorScheme.primary,
                      size: 18,
                    )
                  : IconButton(
                      tooltip: l10n.deleteLabel,
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => _remove(account.uid),
                    ),
            ),
            const Divider(height: 1),
          ],
          ListTile(
            leading: const Icon(Icons.person_add_alt_1_outlined),
            title: Text(l10n.addGoogleAccount),
            trailing: const Icon(Icons.chevron_right),
            onTap: widget.onAddAccount,
          ),
        ],
      ),
    );
  }
}

class _AccountActionCard extends StatelessWidget {
  const _AccountActionCard({
    required this.item,
    required this.icon,
    required this.onTap,
  });

  final SettingsContentItem item;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(icon),
        title: Text(item.title),
        subtitle: item.subtitle == null ? null : Text(item.subtitle!),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
