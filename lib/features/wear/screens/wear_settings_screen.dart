import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/services/wear_device_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../localization/locale_controller.dart';
import '../../../utils/theme/app_theme.dart';
import '../../authentication/screens/onboarding_screen.dart';
import '../services/wear_local_store.dart';
import '../wear_mode_scope.dart';
import '../wear_scaffold.dart';

/// Compact Wear OS settings for language switching, local-queue sync,
/// account sign-in/out, and watch sensor diagnostics.
class WearSettingsScreen extends StatefulWidget {
  const WearSettingsScreen({super.key, this.localStore});

  final WearLocalStore? localStore;

  @override
  State<WearSettingsScreen> createState() => _WearSettingsScreenState();
}

class _WearSettingsScreenState extends State<WearSettingsScreen> {
  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();
  int _pending = 0;
  bool _syncing = false;
  WearDeviceInfo _device = const WearDeviceInfo();
  Map<String, dynamic>? _companionSession;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  User? _currentUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    final service = WearModeScope.maybeOf(context)?.deviceService ??
        const WearDeviceService();
    final bindings = AppBindingsScope.maybeOf(context);
    final pending = await _localStore.pendingCount();
    final info = await service.getDeviceInfo();
    Map<String, dynamic>? companionSession;
    if (bindings != null) {
      try {
        companionSession = await bindings.wearSyncRepository.readSession();
      } catch (_) {
        // Optional Data Layer session read.
      }
    }
    if (!mounted) return;
    setState(() {
      _pending = pending;
      _device = info;
      _companionSession = companionSession;
    });
  }

  Future<void> _syncNow() async {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    final user = _currentUser();
    if (bindings == null || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wearSyncNeedLogin)),
      );
      return;
    }
    setState(() => _syncing = true);
    var total = 0;
    try {
      total += await _localStore.flushToBackend(
        activityRepository: bindings.activityRepository,
        healthApi: bindings.healthApi,
      );
      final flushed = await bindings.flushPendingWrites();
      total += flushed.completed;
      try {
        total += await bindings.wearSyncRepository.syncPending(
          ownerUid: user.uid,
        );
        await bindings.wearSyncRepository.publishSession(
          ownerUid: user.uid,
          language: l10n.locale.languageCode,
          email: user.email,
          displayName: user.displayName,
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
      } catch (_) {
        // Optional Wear Data Layer companion bridge.
      }
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            total == 0 && _pending == 0
                ? l10n.wearSyncDone
                : l10n.wearSyncResult(total),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wearWorkoutSaveFailed)),
      );
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  void _toggleLocale() {
    final scope = FitSenseLocaleScope.maybeOf(context);
    if (scope == null) return;
    final next = scope.locale.languageCode == 'id'
        ? const Locale('en')
        : const Locale('id');
    scope.setLocale(next);
  }

  Future<void> _signOut() async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    await bindings.clearLocalData();
    await bindings.authService.signOut();
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = _currentUser();

    return WearScaffold(
      title: l10n.wearSettings,
      showBackButton: true,
      children: [
        WearCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.wearSyncPending(_pending),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              const SizedBox(height: 6),
              WearActionButton(
                label: l10n.wearSyncNow,
                icon: Icons.sync,
                onPressed: _syncing ? null : _syncNow,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label:
              '${l10n.wearLanguage}: ${l10n.isIndonesian ? 'ID' : 'EN'}',
          icon: Icons.translate,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white,
          onPressed: _toggleLocale,
        ),
        const SizedBox(height: 6),
        WearCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.wearAccount,
                style: const TextStyle(
                  color: FitSenseTheme.muted,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                user?.email ??
                    (_companionSession?['email']?.toString().isNotEmpty == true
                        ? _companionSession!['email'].toString()
                        : (_companionSession?['displayName']
                                      ?.toString()
                                      .isNotEmpty ==
                                  true
                              ? _companionSession!['displayName'].toString()
                              : l10n.wearSignedOutHint)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
              const SizedBox(height: 6),
              if (user == null)
                WearActionButton(
                  label: l10n.wearSignIn,
                  icon: Icons.login,
                  backgroundColor: FitSenseTheme.lime,
                  foregroundColor: FitSenseTheme.ink,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const OnboardingScreen(),
                    ),
                  ),
                )
              else
                WearActionButton(
                  label: l10n.wearSignOut,
                  icon: Icons.logout,
                  backgroundColor: FitSenseTheme.darkCard,
                  foregroundColor: const Color(0xFFFF453A),
                  onPressed: _signOut,
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        WearCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.wearDevice,
                style: const TextStyle(
                  color: FitSenseTheme.muted,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 4),
              _InfoRow(
                l10n.wearWatchMode,
                _device.isWatch ? l10n.wearYes : l10n.wearNo,
              ),
              _InfoRow(
                l10n.wearRoundScreen,
                _device.isRound ? l10n.wearYes : l10n.wearNo,
              ),
              _InfoRow(
                l10n.wearHrSensor,
                _device.hasHeartRateSensor
                    ? l10n.wearAvailable
                    : l10n.wearUnavailable,
              ),
              _InfoRow(
                l10n.wearStepSensor,
                _device.hasStepCounter
                    ? l10n.wearAvailable
                    : l10n.wearUnavailable,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
