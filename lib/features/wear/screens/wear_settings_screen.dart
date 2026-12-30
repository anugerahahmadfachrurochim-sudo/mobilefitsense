import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/services/wear_device_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../localization/locale_controller.dart';
import '../../../utils/theme/app_theme.dart';
import '../services/wear_local_store.dart';
import '../wear_mode_scope.dart';
import '../wear_scaffold.dart';
import 'wear_link_code_screen.dart';
import 'wear_settings_pages.dart';

/// Compact Wear OS settings for account linking (6-digit pairing code or
/// Data Layer auto-sync), language switching, local-queue sync, and watch
/// sensor diagnostics.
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
  String? _statusMessage;
  bool _statusIsError = false;
  LinkedWearAccount? _linkedAccount;
  WearDeviceInfo _device = const WearDeviceInfo();
  Map<String, dynamic>? _companionSession;
  List<String> _connectedNodes = const [];
  StreamSubscription<String>? _wearChangesSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
      _listenCompanionSession();
    });
  }

  void _listenCompanionSession() {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    _wearChangesSub?.cancel();
    _wearChangesSub = bindings.wearSyncRepository.bridge.changes().listen(
      (path) {
        if (path == '/fitsense/state/session') {
          _load();
        }
      },
      onError: (_) {
        // Optional live Data Layer listener.
      },
    );
  }

  @override
  void dispose() {
    _wearChangesSub?.cancel();
    super.dispose();
  }

  User? _currentUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  void _setStatus(String message, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
      _statusIsError = isError;
    });
  }

  Future<void> _load() async {
    final service =
        WearModeScope.maybeOf(context)?.deviceService ??
        const WearDeviceService();
    final bindings = AppBindingsScope.maybeOf(context);
    final pending = await _localStore.pendingCount();
    final linked = await _localStore.loadLinkedAccount();
    final info = await service.getDeviceInfo();
    Map<String, dynamic>? companionSession;
    List<String> connectedNodes = const [];
    if (bindings != null) {
      try {
        companionSession = await bindings.wearSyncRepository.readSession();
      } catch (_) {
        // Optional Data Layer session read.
      }
      try {
        connectedNodes = await bindings.wearSyncRepository
            .connectedDeviceNames();
      } catch (_) {
        // Optional Wearable NodeClient query.
      }
    }
    if (!mounted) return;
    setState(() {
      _pending = pending;
      _linkedAccount = linked;
      _device = info;
      _companionSession = companionSession;
      _connectedNodes = connectedNodes;
    });
  }

  Future<void> _openLinkCode() async {
    final l10n = AppLocalizations.of(context);
    final linked = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => WearLinkCodeScreen(localStore: _localStore),
      ),
    );
    if (!mounted) return;
    await _load();
    if (linked == true) {
      _setStatus(l10n.wearLinkSuccess);
    }
  }

  Future<void> _syncNow() async {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    final user = _currentUser();
    final linked = _linkedAccount ?? await _localStore.loadLinkedAccount();
    if (bindings == null) return;

    if (user == null && (linked == null || !linked.isValid)) {
      // Ask paired phone to push its session over Data Layer, and show compact
      // inline status instead of a huge snackbar covering the round screen.
      try {
        await bindings.wearSyncRepository.requestSession();
      } catch (_) {
        // Optional Data Layer request.
      }
      await _load();
      _setStatus(l10n.wearWaitingPhoneSync);
      return;
    }

    setState(() {
      _syncing = true;
      _statusMessage = null;
    });
    var total = 0;
    try {
      total += await _localStore.flushToBackend(
        activityRepository: bindings.activityRepository,
        healthApi: bindings.healthApi,
      );
      final flushed = await bindings.flushPendingWrites();
      total += flushed.completed;
      if (user != null) {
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
            if (home.activeMinuteTarget > 0)
              'activeMinuteTarget': home.activeMinuteTarget,
            'caloriesBurned': home.caloriesBurned,
            'averageHeartRate': home.averageHeartRate,
            'streakDays': home.streakDays,
            'updatedAt': DateTime.now().toUtc().toIso8601String(),
          });
        } catch (_) {
          // Optional Wear Data Layer companion bridge.
        }
      } else {
        // Refresh cached home using the linked phone Firebase account token.
        try {
          await bindings.homeRepository.getHomeCached();
        } catch (_) {
          // Offline or backend temporarily unreachable.
        }
      }
      await _load();
      _setStatus(
        total == 0 && _pending == 0
            ? l10n.wearSyncDone
            : l10n.wearSyncResult(total),
      );
    } catch (_) {
      _setStatus(l10n.wearWorkoutSaveFailed, isError: true);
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
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    final user = _currentUser();
    if (user != null) {
      await bindings.clearLocalData();
      await bindings.authService.signOut();
    } else if (_linkedAccount != null) {
      try {
        await bindings.wearLinkRepository.unlinkSelf();
      } catch (_) {
        // Still clear local token even when offline.
      }
      await bindings.clearLocalData(uid: _linkedAccount!.uid);
      await _localStore.clearLinkedAccount();
    }
    if (!mounted) return;
    setState(() => _linkedAccount = null);
    _setStatus(l10n.wearUnlinked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = _currentUser();
    final linked = _linkedAccount;

    final companionEmail = _companionSession?['email']?.toString() ?? '';
    final companionName = _companionSession?['displayName']?.toString() ?? '';
    final companionUid = _companionSession?['ownerUid']?.toString() ?? '';
    final hasCompanionSession =
        companionUid.isNotEmpty ||
        companionEmail.isNotEmpty ||
        companionName.isNotEmpty;
    final isAuthenticated = user != null || (linked != null && linked.isValid);
    final accountLabel = user?.email ??
        (linked != null && linked.isValid
            ? linked.label
            : (companionEmail.isNotEmpty
                  ? companionEmail
                  : (companionName.isNotEmpty
                        ? companionName
                        : l10n.wearSignedOutHint)));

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
              if (_statusMessage != null) ...[
                const SizedBox(height: 6),
                Text(
                  _statusMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _statusIsError
                        ? const Color(0xFFFF453A)
                        : FitSenseTheme.lime,
                    fontSize: 10,
                    height: 1.3,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearSettingsNotifications,
          icon: Icons.notifications_none_outlined,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const WearNotificationSettingsScreen(),
            ),
          ),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearSettingsAccountProfile,
          icon: Icons.person_outline,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white,
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    WearAccountSettingsScreen(localStore: _localStore),
              ),
            );
            if (mounted) _load();
          },
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearSettingsHealthData,
          icon: Icons.health_and_safety_outlined,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  WearHealthDataSettingsScreen(localStore: _localStore),
            ),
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.wearSettingsAppearance,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.wearSettingsAppearanceDesc,
                style: const TextStyle(
                  color: FitSenseTheme.muted,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearSettingsPrivacySecurity,
          icon: Icons.shield_outlined,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const WearPrivacySecurityScreen(),
            ),
          ),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearSettingsHelpAbout,
          icon: Icons.help_outline,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => WearHelpAboutScreen(device: _device),
            ),
          ),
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
                accountLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
              if (linked != null && linked.isValid) ...[
                const SizedBox(height: 2),
                Text(
                  l10n.wearLinkedViaCode,
                  style: const TextStyle(
                    color: FitSenseTheme.lime,
                    fontSize: 9,
                  ),
                ),
              ] else if (user == null && hasCompanionSession) ...[
                const SizedBox(height: 2),
                Text(
                  l10n.wearSyncedFromPhone,
                  style: const TextStyle(
                    color: FitSenseTheme.lime,
                    fontSize: 9,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              if (isAuthenticated)
                WearActionButton(
                  label: user != null ? l10n.wearSignOut : l10n.wearUnlink,
                  icon: Icons.logout,
                  backgroundColor: FitSenseTheme.darkCard,
                  foregroundColor: const Color(0xFFFF453A),
                  onPressed: _signOut,
                )
              else
                WearActionButton(
                  label: l10n.wearLinkWithCode,
                  icon: Icons.pin_outlined,
                  backgroundColor: FitSenseTheme.lime,
                  foregroundColor: FitSenseTheme.ink,
                  onPressed: _openLinkCode,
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.wearConnectedDevice,
                      style: const TextStyle(
                        color: FitSenseTheme.muted,
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      _connectedNodes.isNotEmpty
                          ? '${l10n.wearConnected} (${_connectedNodes.first})'
                          : (linked != null && linked.isValid
                                ? l10n.wearConnected
                                : l10n.wearNotConnected),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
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
