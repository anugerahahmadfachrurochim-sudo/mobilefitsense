import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../bindings/app_bindings.dart';
import '../../../../common/widgets/app_card.dart';
import '../../../../common/widgets/app_sheets.dart';
import '../../../../data/models/settings_content.dart';
import '../../../../data/services/auth_service.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../security/screens/secure_session_screen.dart';
import '../../services/data_export_service.dart';
import 'health_data_settings_screen.dart';
import 'help/support/support_screen.dart';
import 'privacy/privacy_detail_screen.dart';
import 'settings_content_widgets.dart';

typedef DeleteAccountAction = Future<void> Function();

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({
    super.key,
    this.user,
    this.deleteAccount,
    this.contentLoader,
  });

  final User? user;
  final DeleteAccountAction? deleteAccount;
  final SettingsContentRepositoryBuilder? contentLoader;

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _deleting = false;
  bool _exporting = false;

  /// Builds the full data bundle and hands it to the system share sheet as a
  /// JSON file. Falls back to a copyable dialog when sharing is unavailable.
  Future<void> _exportData() async {
    if (_exporting) return;
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.settingsExportFailed)));
      return;
    }

    setState(() => _exporting = true);
    showAppLoadingSheet(context, message: l10n.settingsExportPreparing);

    String? json;
    try {
      final service = DataExportService(
        bindings: bindings,
        user: widget.user ?? FirebaseAuth.instance.currentUser,
      );
      final bundle = await service.collect();
      json = const JsonEncoder.withIndent('  ').convert(bundle);
    } catch (_) {
      json = null;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    setState(() => _exporting = false);
    if (json == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.settingsExportFailed)));
      return;
    }

    final now = DateTime.now();
    final name =
        'fitsense-export-${now.year}${_two(now.month)}${_two(now.day)}'
        '-${_two(now.hour)}${_two(now.minute)}.json';
    final box = context.findRenderObject() as RenderBox?;
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(json),
              mimeType: 'application/json',
              name: name,
            ),
          ],
          fileNameOverrides: [name],
          subject: l10n.settingsExportSubject,
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      await _showExportFallback(json);
    }
  }

  Future<void> _showExportFallback(String json) {
    final l10n = AppLocalizations.of(context);
    return showAppDocumentSheet(
      context: context,
      title: l10n.settingsExportData,
      content: SelectableText(json, style: const TextStyle(fontSize: 11)),
      closeLabel: l10n.close,
      actionsBuilder: (sheetContext) => [
        TextButton(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await Clipboard.setData(ClipboardData(text: json));
            if (!sheetContext.mounted) return;
            Navigator.pop(sheetContext);
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.settingsExportCopied)),
            );
          },
          child: Text(l10n.settingsExportCopy),
        ),
      ],
    );
  }

  static String _two(int value) => value.toString().padLeft(2, '0');

  /// Each hero point opens the control it describes.
  Future<void> _openHeroPoint(
    BuildContext context,
    int index,
    SettingsContentItem policy,
  ) async {
    if (index == 0) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const HealthDataSettingsScreen(),
        ),
      );
      return;
    }
    if (index == 1) {
      await _showDocument(context, policy);
      return;
    }
    if (index == 2) await _exportData();
  }

  /// Each security point opens the related security surface.
  void _openSecurityPoint(BuildContext context, int index) {
    if (index == 0) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SecureSessionScreen()),
      );
      return;
    }
    if (index == 1) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const HelpSupportScreen()),
      );
    }
  }

  /// Each deletion point opens its own page with the matching control.
  void _openDeletePoint(
    BuildContext context,
    SettingsContentItem item,
    int index,
  ) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final point = index >= 0 && index < item.points.length
        ? item.points[index]
        : null;
    final action = switch (index) {
      0 => FilledButton.icon(
        onPressed: _exportData,
        icon: const Icon(Icons.download_outlined),
        label: Text(l10n.settingsExportData),
      ),
      1 => FilledButton.icon(
        onPressed: () => _refreshLogin(context),
        icon: const Icon(Icons.login),
        label: Text(l10n.continueWithGoogle),
      ),
      2 => FilledButton.icon(
        onPressed: _deleteAccount,
        style: FilledButton.styleFrom(
          backgroundColor: colors.error,
          foregroundColor: colors.onError,
        ),
        icon: const Icon(Icons.delete_forever_outlined),
        label: Text(l10n.settingsDeleteAccount),
      ),
      _ => null,
    };
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PrivacyDetailScreen(
          itemId: item.key,
          pointIndex: index,
          fallbackTitle: point?.title ?? item.title,
          fallbackBody: point?.body ?? item.body ?? item.subtitle ?? '',
          contentLoader: widget.contentLoader,
          action: action,
        ),
      ),
    );
  }

  /// Re-runs the Google sign-in so Firebase accepts a recent-login action.
  Future<void> _refreshLogin(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final auth = AppBindingsScope.maybeOf(context)?.authService;
      await (auth ?? AuthService()).reauthenticate();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.settingsReauthSuccess)),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.settingsDeleteAccountReauthRequired)),
      );
    }
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmSheet(
      context: context,
      title: l10n.settingsDeleteAccount,
      message: l10n.settingsDeleteAccountConfirm,
      confirmLabel: l10n.settingsDeleteAccount,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    final user =
        widget.user ??
        (widget.deleteAccount == null
            ? FirebaseAuth.instance.currentUser
            : null);
    final uid = user?.uid;
    try {
      if (widget.deleteAccount != null) {
        await widget.deleteAccount!();
      } else {
        if (user == null) {
          throw FirebaseAuthException(code: 'no-current-user');
        }
        await user.delete();
      }
      if (!mounted) return;
      await AppBindingsScope.maybeOf(context)?.clearLocalData(uid: uid);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const _AccountDeletedScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'requires-recent-login' ||
        'user-token-expired' => l10n.settingsDeleteAccountReauthRequired,
        _ => l10n.settingsDeleteAccountFailed,
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.settingsDeleteAccountFailed)));
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsContentPageView(
      page: 'privacy',
      repository: widget.contentLoader,
      builder: (context, content) {
        final fallback = SettingsContentFallback.forPage(
          'privacy',
          english: !AppLocalizations.of(context).isIndonesian,
        );
        final hero = content.hero ?? fallback.hero!;
        final location =
            content.item('privacy.location') ??
            fallback.item('privacy.location')!;
        final policy =
            content.item('privacy.policy') ?? fallback.item('privacy.policy')!;
        final terms =
            content.item('privacy.terms') ?? fallback.item('privacy.terms')!;
        final export =
            content.item('privacy.export') ?? fallback.item('privacy.export')!;
        final delete =
            content.item('privacy.delete') ?? fallback.item('privacy.delete')!;
        final security =
            content.item('privacy.security') ??
            fallback.item('privacy.security')!;

        return Scaffold(
          appBar: AppBar(title: Text(titleCase(AppLocalizations.of(context).privacy))),
          body: SingleChildScrollView(
            padding: AppSizes.pagePadding,
            child: Column(
              children: [
                SettingsContentHero(
                  item: hero,
                  onPointTap: (index) => _openHeroPoint(context, index, policy),
                ),
                const SizedBox(height: AppSizes.medium),
                _PrivacyActionCard(
                  item: location,
                  icon: Icons.location_on_outlined,
                  onTap: () => Geolocator.openAppSettings(),
                ),
                const SizedBox(height: AppSizes.small),
                _PrivacyActionCard(
                  item: policy,
                  icon: Icons.policy_outlined,
                  onTap: () => _showDocument(context, policy),
                ),
                const SizedBox(height: AppSizes.small),
                _PrivacyActionCard(
                  item: terms,
                  icon: Icons.description_outlined,
                  onTap: () => _showDocument(context, terms),
                ),
                const SizedBox(height: AppSizes.small),
                _PrivacyActionCard(
                  item: export,
                  icon: Icons.download_outlined,
                  onTap: _exporting ? null : _exportData,
                ),
                const SizedBox(height: AppSizes.small),
                SettingsContentCard(
                  item: delete,
                  icon: Icons.delete_forever_outlined,
                  destructive: true,
                  onHeaderTap: _deleting ? null : _deleteAccount,
                  trailing: _deleting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onPointTap: (index) =>
                      _openDeletePoint(context, delete, index),
                ),
                const SizedBox(height: AppSizes.medium),
                SettingsContentCard(
                  item: security,
                  icon: Icons.shield_outlined,
                  onPointTap: (index) => _openSecurityPoint(context, index),
                ),
                const SizedBox(height: AppSizes.large),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showDocument(BuildContext context, SettingsContentItem item) {
    return showAppDocumentSheet(
      context: context,
      title: item.title,
      content: Text(
        [
          if (item.subtitle != null) item.subtitle!,
          if (item.body != null) item.body!,
          for (final point in item.points) '${point.title}: ${point.body}',
        ].join('\n\n'),
        style: const TextStyle(height: 1.5),
      ),
      closeLabel: AppLocalizations.of(context).close,
    );
  }
}

class _PrivacyActionCard extends StatelessWidget {
  const _PrivacyActionCard({
    required this.item,
    required this.icon,
    required this.onTap,
  });

  final SettingsContentItem item;
  final IconData icon;
  final VoidCallback? onTap;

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

class _AccountDeletedScreen extends StatelessWidget {
  const _AccountDeletedScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(titleCase(l10n.settingsDeleteAccount)),
        titleSpacing: 16,
      ),
      body: Center(
        child: Padding(
          padding: AppSizes.pagePadding,
          child: Text(
            l10n.settingsDeleteAccountSuccess,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
