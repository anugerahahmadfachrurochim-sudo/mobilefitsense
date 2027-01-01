import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/services/preferences_service.dart';
import '../../../data/services/wear_device_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../personalization/models/profile_models.dart';
import '../../security/models/security_models.dart';
import '../services/wear_local_store.dart';
import '../wear_scaffold.dart';
import 'wear_health_screen.dart';
import 'wear_link_code_screen.dart';

/// Wear OS notification preferences matching mobile `NotificationSettingsScreen`.
class WearNotificationSettingsScreen extends StatefulWidget {
  const WearNotificationSettingsScreen({super.key, this.preferences});

  final PreferencesService? preferences;

  @override
  State<WearNotificationSettingsScreen> createState() =>
      _WearNotificationSettingsScreenState();
}

class _WearNotificationSettingsScreenState
    extends State<WearNotificationSettingsScreen> {
  late final PreferencesService _prefs =
      widget.preferences ?? PreferencesService();
  bool _workout = true;
  bool _health = true;
  bool _insights = true;
  bool _quietHours = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final w = await _prefs.loadFlag(
        PreferencesService.notificationWorkoutKey,
      );
      final h = await _prefs.loadFlag(
        PreferencesService.notificationHealthKey,
      );
      final i = await _prefs.loadFlag(
        PreferencesService.notificationInsightsKey,
      );
      final q = await _prefs.loadQuietHoursEnabled();
      if (!mounted) return;
      setState(() {
        _workout = w;
        _health = h;
        _insights = i;
        _quietHours = q;
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WearScaffold(
      title: l10n.wearSettingsNotifications,
      showBackButton: true,
      children: [
        _WearToggleCard(
          label: l10n.wearSettingsNotifyWorkout,
          value: _workout,
          onChanged: (v) {
            setState(() => _workout = v);
            _prefs.saveFlag(PreferencesService.notificationWorkoutKey, v);
          },
        ),
        const SizedBox(height: 6),
        _WearToggleCard(
          label: l10n.wearSettingsNotifyHealth,
          value: _health,
          onChanged: (v) {
            setState(() => _health = v);
            _prefs.saveFlag(PreferencesService.notificationHealthKey, v);
          },
        ),
        const SizedBox(height: 6),
        _WearToggleCard(
          label: l10n.wearSettingsNotifyInsights,
          value: _insights,
          onChanged: (v) {
            setState(() => _insights = v);
            _prefs.saveFlag(PreferencesService.notificationInsightsKey, v);
          },
        ),
        const SizedBox(height: 6),
        _WearToggleCard(
          label: l10n.wearSettingsQuietHours,
          value: _quietHours,
          onChanged: (v) {
            setState(() => _quietHours = v);
            _prefs.saveQuietHoursEnabled(v);
          },
        ),
      ],
    );
  }
}

/// Wear OS Account & Body Profile summary matching mobile `AccountSettingsScreen`.
class WearAccountSettingsScreen extends StatefulWidget {
  const WearAccountSettingsScreen({super.key, this.localStore});

  final WearLocalStore? localStore;

  @override
  State<WearAccountSettingsScreen> createState() =>
      _WearAccountSettingsScreenState();
}

class _WearAccountSettingsScreenState extends State<WearAccountSettingsScreen> {
  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();
  LinkedWearAccount? _linked;
  ProfileDraft? _profile;
  String? _status;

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
    final bindings = AppBindingsScope.maybeOf(context);
    final linked = await _localStore.loadLinkedAccount();
    ProfileDraft? profile;
    if (bindings != null) {
      try {
        profile = (await bindings.personalizationRepository.getProfileCached())
            .data;
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _linked = linked;
      _profile = profile;
    });
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    final user = _currentUser();
    if (user != null) {
      await bindings.clearLocalData();
      await bindings.authService.signOut();
    } else if (_linked != null) {
      try {
        await bindings.wearLinkRepository.unlinkSelf();
      } catch (_) {}
      await bindings.clearLocalData(uid: _linked!.uid);
      await _localStore.clearLinkedAccount();
    }
    if (!mounted) return;
    setState(() {
      _linked = null;
      _status = l10n.wearUnlinked;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = _currentUser();
    final linked = _linked;
    final profile = _profile;
    final isAuth = user != null || (linked != null && linked.isValid);
    final accountLabel = user?.email ??
        (linked != null && linked.isValid
            ? linked.label
            : l10n.wearSignedOutHint);

    return WearScaffold(
      title: l10n.wearSettingsAccountProfile,
      showBackButton: true,
      children: [
        WearCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.wearFirebaseAccount,
                style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
              ),
              const SizedBox(height: 2),
              Text(
                accountLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (linked != null && linked.isValid) ...[
                const SizedBox(height: 2),
                Text(
                  l10n.wearLinkedViaCode,
                  style: const TextStyle(color: FitSenseTheme.lime, fontSize: 9),
                ),
              ],
            ],
          ),
        ),
        if (profile != null) ...[
          const SizedBox(height: 6),
          WearCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.wearSettingsProfileSummary,
                  style: const TextStyle(
                    color: FitSenseTheme.muted,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                if (profile.heightCm != null)
                  _WearKvRow(
                    l10n.wearSettingsHeight,
                    '${profile.heightCm!.round()} cm',
                  ),
                if (profile.weightKg != null)
                  _WearKvRow(
                    l10n.wearWeight,
                    '${profile.weightKg!.toStringAsFixed(1)} kg',
                  ),
                if (profile.goal.isNotEmpty)
                  _WearKvRow(l10n.wearSettingsGoal, profile.goal),
                if (profile.activityLevel.isNotEmpty)
                  _WearKvRow(
                    l10n.wearSettingsActivityLevel,
                    profile.activityLevel,
                  ),
              ],
            ),
          ),
        ],
        if (_status != null) ...[
          const SizedBox(height: 6),
          Text(
            _status!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.lime, fontSize: 10),
          ),
        ],
        const SizedBox(height: 8),
        if (isAuth)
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
            onPressed: () async {
              final ok = await Navigator.of(context).push<bool>(
                MaterialPageRoute<bool>(
                  builder: (_) => WearLinkCodeScreen(localStore: _localStore),
                ),
              );
              if (ok == true && mounted) {
                await _load();
                setState(() => _status = l10n.wearLinkSuccess);
              }
            },
          ),
      ],
    );
  }
}

/// Wear OS Health & Data settings matching mobile `HealthDataSettingsScreen`.
class WearHealthDataSettingsScreen extends StatefulWidget {
  const WearHealthDataSettingsScreen({super.key, this.localStore});

  final WearLocalStore? localStore;

  @override
  State<WearHealthDataSettingsScreen> createState() =>
      _WearHealthDataSettingsScreenState();
}

class _WearHealthDataSettingsScreenState
    extends State<WearHealthDataSettingsScreen> {
  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();
  int _pending = 0;
  String? _status;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final count = await _localStore.pendingCount();
    if (mounted) setState(() => _pending = count);
  }

  Future<void> _clearCache() async {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    await bindings?.clearLocalData();
    if (!mounted) return;
    setState(() => _status = l10n.wearSettingsCacheCleared);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WearScaffold(
      title: l10n.wearSettingsHealthData,
      showBackButton: true,
      children: [
        WearCard(
          child: Text(
            l10n.wearSyncPending(_pending),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearBodyHealth,
          icon: Icons.monitor_heart_outlined,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: FitSenseTheme.lime,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WearHealthScreen()),
          ),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearSettingsClearCache,
          icon: Icons.cleaning_services_outlined,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white,
          onPressed: _clearCache,
        ),
        if (_status != null) ...[
          const SizedBox(height: 6),
          Text(
            _status!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.lime, fontSize: 10),
          ),
        ],
      ],
    );
  }
}

/// Wear OS Privacy & Security settings matching mobile `PrivacySecurityScreen`.
class WearPrivacySecurityScreen extends StatefulWidget {
  const WearPrivacySecurityScreen({super.key});

  @override
  State<WearPrivacySecurityScreen> createState() =>
      _WearPrivacySecurityScreenState();
}

class _WearPrivacySecurityScreenState extends State<WearPrivacySecurityScreen> {
  List<UserSessionModel> _sessions = const [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    setState(() => _loading = true);
    try {
      final list = await bindings.sessionRepository.list();
      if (!mounted) return;
      setState(() => _sessions = list.take(5).toList(growable: false));
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WearScaffold(
      title: l10n.wearSettingsPrivacySecurity,
      showBackButton: true,
      children: [
        WearCard(
          child: Text(
            l10n.wearSettingsPrivacySummary,
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.wearSettingsActiveSessions,
          style: const TextStyle(
            color: FitSenseTheme.muted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(8),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: FitSenseTheme.lime,
                ),
              ),
            ),
          )
        else if (_sessions.isEmpty)
          WearCard(
            child: Text(
              l10n.wearSettingsNoSessions,
              textAlign: TextAlign.center,
              style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
            ),
          )
        else
          for (final s in _sessions) ...[
            WearCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.deviceName.isNotEmpty ? s.deviceName : s.id,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (s.platform.isNotEmpty)
                    Text(
                      s.platform,
                      style: const TextStyle(
                        color: FitSenseTheme.muted,
                        fontSize: 9,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
          ],
      ],
    );
  }
}

/// Wear OS Help, Diagnostics, and Licenses matching mobile `HelpAboutScreen`
/// and `LicensesScreen`.
class WearHelpAboutScreen extends StatefulWidget {
  const WearHelpAboutScreen({super.key, required this.device});

  final WearDeviceInfo device;

  @override
  State<WearHelpAboutScreen> createState() => _WearHelpAboutScreenState();
}

class _WearHelpAboutScreenState extends State<WearHelpAboutScreen> {
  int? _licenseCount;

  @override
  void initState() {
    super.initState();
    LicenseRegistry.licenses.length.then((count) {
      if (mounted) setState(() => _licenseCount = count);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WearScaffold(
      title: l10n.wearSettingsHelpAbout,
      showBackButton: true,
      children: [
        WearCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WearKvRow(l10n.wearSettingsAppVersion, '1.1.0'),
              _WearKvRow(
                l10n.wearSettingsLicenses,
                _licenseCount == null
                    ? '--'
                    : l10n.wearSettingsLicensesCount(_licenseCount!),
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
                l10n.wearSettingsDiagnostics,
                style: const TextStyle(
                  color: FitSenseTheme.muted,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 4),
              _WearKvRow(
                l10n.wearWatchMode,
                widget.device.isWatch ? l10n.wearYes : l10n.wearNo,
              ),
              _WearKvRow(
                l10n.wearRoundScreen,
                widget.device.isRound ? l10n.wearYes : l10n.wearNo,
              ),
              _WearKvRow(
                l10n.wearHrSensor,
                widget.device.hasHeartRateSensor
                    ? l10n.wearAvailable
                    : l10n.wearUnavailable,
              ),
              _WearKvRow(
                l10n.wearStepSensor,
                widget.device.hasStepCounter
                    ? l10n.wearAvailable
                    : l10n.wearUnavailable,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        WearCard(
          child: Text(
            l10n.wearSettingsFaqTip,
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
        ),
      ],
    );
  }
}

class _WearToggleCard extends StatelessWidget {
  const _WearToggleCard({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return WearCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: FitSenseTheme.lime,
          ),
        ],
      ),
    );
  }
}

class _WearKvRow extends StatelessWidget {
  const _WearKvRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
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
          const SizedBox(width: 6),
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
