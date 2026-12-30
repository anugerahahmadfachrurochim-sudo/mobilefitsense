import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/app_card.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/data/repositories/wear_link_repository.dart';
import 'package:mobile/data/services/platform_health_service.dart';
import 'package:mobile/features/activity/screens/activity_screen.dart';
import 'package:mobile/features/mindfulness/screens/calm_screen.dart';
import 'package:mobile/features/nutrition/screens/nutrition_screen.dart';
import 'package:mobile/features/sleep/screens/sleep_screen.dart';
import 'package:mobile/features/wear/services/wear_local_store.dart';
import 'package:mobile/localization/app_localizations.dart';

/// Google Fit / Health Connect / Wear OS hub on mobile:
/// - Shows real paired Wear OS watch status and live Data Layer sync.
/// - Links a Wear OS watch directly to the phone's verified Google/Firebase
///   account via a short-lived 6-digit pairing code (works even when the watch
///   is not Bluetooth/Data-Layer paired yet).
/// - Lists linked watches and allows revoking them at any time.
/// - Reads wearable & phone health data from Health Connect / Apple Health.
class HealthSyncScreen extends StatefulWidget {
  const HealthSyncScreen({super.key, this.service});

  /// Injectable for tests; production uses the platform plugin.
  final PlatformHealthService? service;

  @override
  State<HealthSyncScreen> createState() => _HealthSyncScreenState();
}

class _HealthSyncScreenState extends State<HealthSyncScreen> {
  late final PlatformHealthService _service =
      widget.service ?? PlatformHealthService();

  bool _loading = false;
  bool _available = true;
  bool _connected = false;
  bool _sending = false;
  bool _syncingWatch = false;
  bool _creatingCode = false;
  List<String> _watchNodes = const [];
  List<WearLinkedDevice> _linkedDevices = const [];
  WearPairingCode? _pairingCode;
  PlatformHealthSnapshot? _snapshot;
  String? _error;
  StreamSubscription<String>? _wearChangesSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWatchNodes();
      _loadLinkedDevices();
      _loadCachedSnapshot();
      _listenWatchChanges();
    });
  }

  @override
  void dispose() {
    _wearChangesSub?.cancel();
    super.dispose();
  }

  void _listenWatchChanges() {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    _wearChangesSub?.cancel();
    _wearChangesSub = bindings.wearSyncRepository.bridge.changes().listen(
      (_) {
        if (!mounted) return;
        _loadWatchNodes();
        _loadLinkedDevices();
      },
      onError: (_) {
        // Optional live Data Layer listener.
      },
    );
  }

  User? _currentUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadWatchNodes() async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    try {
      final nodes = await bindings.wearSyncRepository.connectedDeviceNames();
      if (!mounted) return;
      setState(() => _watchNodes = nodes);
    } catch (_) {
      // Optional on devices/tests without Wearable Play Services.
    }
  }

  Future<void> _loadLinkedDevices() async {
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null || _currentUser() == null) return;
    try {
      final devices = await bindings.wearLinkRepository.listDevices();
      if (!mounted) return;
      setState(() => _linkedDevices = devices);
    } catch (_) {
      // Backend may be offline or migration pending.
    }
  }

  Future<void> _createPairingCode() async {
    if (_creatingCode) return;
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    final user = _currentUser();
    if (bindings == null || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wearSignInPhoneFirst)),
      );
      return;
    }
    setState(() => _creatingCode = true);
    try {
      final code = await bindings.wearLinkRepository.createPairingCode(
        displayName: user.displayName ?? user.email ?? '',
      );
      if (!mounted) return;
      setState(() => _pairingCode = code);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wearPairingCodeFailed)),
      );
    } finally {
      if (mounted) setState(() => _creatingCode = false);
    }
  }

  Future<void> _revokeDevice(String id) async {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    try {
      await bindings.wearLinkRepository.revokeDevice(id);
      if (!mounted) return;
      setState(() {
        _linkedDevices = _linkedDevices
            .where((device) => device.id != id)
            .toList(growable: false);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wearUnlinked)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsWatchSyncFailed)),
      );
    }
  }

  /// Shows the cached watch summary immediately so the screen is useful
  /// before the user taps "Connect" again.
  Future<void> _loadCachedSnapshot() async {
    if (_snapshot != null) return;
    try {
      final local = await WearLocalStore().loadSummary();
      if (!mounted || _snapshot != null || !local.hasPlatformSnapshot) return;
      setState(() {
        _snapshot = PlatformHealthSnapshot(
          steps: local.steps,
          calories: local.platformCalories,
          distanceMeters: local.distanceMeters,
          heartRate: local.platformHeartRate,
          sleepMinutes: local.sleepMinutes,
          oxygenSaturation: local.oxygenSaturation,
          weightKg: local.weightKg,
        );
      });
    } catch (_) {
      // Local snapshot cache is optional.
    }
  }

  Future<void> _persistSnapshot(PlatformHealthSnapshot snapshot) async {
    try {
      await WearLocalStore().savePlatformSnapshot(
        steps: snapshot.steps > 0 ? snapshot.steps : null,
        sleepMinutes: snapshot.sleepMinutes > 0 ? snapshot.sleepMinutes : null,
        distanceMeters: snapshot.distanceMeters > 0
            ? snapshot.distanceMeters
            : null,
        oxygenSaturation: snapshot.oxygenSaturation,
        calories: snapshot.calories > 0 ? snapshot.calories : null,
        heartRate: snapshot.heartRate,
        weightKg: snapshot.weightKg,
      );
    } catch (_) {
      // Persisting the snapshot is best-effort.
    }
  }

  Future<void> _refreshSnapshotFromPlatform() async {
    try {
      if (!await _service.isAvailable()) return;
      if (!await _service.hasReadAccess()) return;
      final snapshot = await _service.readToday();
      if (!mounted || snapshot.isEmpty) return;
      setState(() {
        _snapshot = snapshot;
        _connected = true;
      });
      await _persistSnapshot(snapshot);
    } catch (_) {
      // Platform health store is optional during sync.
    }
  }

  Future<void> _syncWatch() async {
    if (_syncingWatch) return;
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) return;
    final user = _currentUser();
    setState(() => _syncingWatch = true);
    var synced = 0;
    final store = WearLocalStore();
    try {
      synced += await store.flushToBackend(
        activityRepository: bindings.activityRepository,
        healthApi: bindings.healthApi,
      );
      final flushed = await bindings.flushPendingWrites();
      synced += flushed.completed;
      await _refreshSnapshotFromPlatform();
      final local = await store.loadSummary();
      final snapshot = _snapshot;
      final steps = snapshot?.steps ?? local.steps;
      final sleepMinutes = snapshot?.sleepMinutes ?? local.sleepMinutes;
      final distanceMeters =
          snapshot?.distanceMeters ?? local.distanceMeters;
      final oxygenSaturation =
          snapshot?.oxygenSaturation ?? local.oxygenSaturation;
      final heartRate =
          snapshot?.heartRate ??
          local.platformHeartRate ??
          local.lastHeartRate;
      if (user != null) {
        try {
          synced += await bindings.wearSyncRepository.syncPending(
            ownerUid: user.uid,
          );
          await bindings.wearSyncRepository.pushAccountOverWearLayer(
            ownerUid: user.uid,
            language: l10n.locale.languageCode,
            email: user.email,
            displayName: user.displayName,
          );
          final cachedHome = await bindings.homeRepository.getHomeCached();
          final home = cachedHome.data;
          await bindings.wearSyncRepository.publishSummary({
            'date': home.date.toIso8601String().split('T').first,
            'activeMinutes': home.activeMinutes,
            if (home.activeMinuteTarget > 0)
              'activeMinuteTarget': home.activeMinuteTarget,
            'caloriesBurned': home.caloriesBurned,
            if (snapshot != null && snapshot.calories > 0)
              'platformCalories': snapshot.calories,
            'averageHeartRate': (heartRate != null && heartRate > 0)
                ? heartRate
                : home.averageHeartRate,
            'streakDays': home.streakDays,
            if (home.weeklyWorkoutTarget > 0)
              'weeklyWorkoutTarget': home.weeklyWorkoutTarget,
            'weeklyWorkouts': home.completedWorkouts,
            if (steps > 0) 'steps': steps,
            if (sleepMinutes > 0) 'sleepMinutes': sleepMinutes,
            if (distanceMeters > 0) 'distanceMeters': distanceMeters,
            'oxygenSaturation': ?oxygenSaturation,
            if ((snapshot?.weightKg ?? home.weightKg) != null)
              'weightKg': snapshot?.weightKg ?? home.weightKg,
            if (home.heightCm != null && home.heightCm! > 0)
              'heightCm': home.heightCm,
            'updatedAt': DateTime.now().toUtc().toIso8601String(),
          });
        } catch (_) {
          // Data Layer companion bridge is optional.
        }
      }
      await _loadWatchNodes();
      await _loadLinkedDevices();
      if (!mounted) return;
      final hasWatch = _watchNodes.isNotEmpty || _linkedDevices.isNotEmpty;
      final message = (!hasWatch && synced == 0)
          ? l10n.wearNoWatchConnected
          : l10n.wearWatchSynced(synced);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsWatchSyncFailed)),
      );
    } finally {
      if (mounted) setState(() => _syncingWatch = false);
    }
  }

  Future<void> _connect() async {
    if (_loading) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final available = await _service.isAvailable();
      if (!available) {
        if (!mounted) return;
        setState(() {
          _available = false;
          _loading = false;
        });
        return;
      }
      final granted = await _service.requestAccess();
      final snapshot = granted ? await _service.readToday() : null;
      if (snapshot != null && !snapshot.isEmpty) {
        await _persistSnapshot(snapshot);
      }
      if (!mounted) return;
      setState(() {
        _connected = granted;
        _snapshot = snapshot;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = l10n.healthSyncFailed;
        _loading = false;
      });
    }
  }

  Future<void> _sendToFitSense() async {
    final snapshot = _snapshot;
    final bindings = AppBindingsScope.maybeOf(context);
    if (snapshot == null || bindings == null || _sending) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _sending = true);
    try {
      await _persistSnapshot(snapshot);
      await bindings.healthApi.submitMeasurement(
        measuredAt: DateTime.now(),
        heartRate: snapshot.heartRate,
        weightKg: snapshot.weightKg,
        sleepMinutes: snapshot.sleepMinutes > 0 ? snapshot.sleepMinutes : null,
        oxygenSaturation: snapshot.oxygenSaturation,
        steps: snapshot.steps > 0 ? snapshot.steps : null,
        calories: snapshot.calories > 0 ? snapshot.calories : null,
        distanceMeters:
            snapshot.distanceMeters > 0 ? snapshot.distanceMeters : null,
        source: 'health_connect',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.healthSyncSent)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.healthSyncSendFailed)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _formatCode(String code) {
    if (code.length != 6) return code;
    return '${code.substring(0, 3)} ${code.substring(3, 6)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final user = _currentUser();
    final snapshot = _snapshot;
    final healthSyncEnabled =
        AppBindingsScope.maybeOf(context)
            ?.remoteConfigService
            .healthSyncEnabled ??
        true;
    final isWatchConnected =
        _watchNodes.isNotEmpty || _linkedDevices.isNotEmpty;
    final canSend =
        snapshot != null &&
        (snapshot.heartRate != null ||
            snapshot.weightKg != null ||
            snapshot.sleepMinutes > 0 ||
            snapshot.oxygenSaturation != null ||
            snapshot.steps > 0 ||
            snapshot.calories > 0 ||
            snapshot.distanceMeters > 0);
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final pairingCode = _pairingCode;
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.healthSync))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
        children: [
          if (!healthSyncEnabled) ...[
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: scheme.error),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(l10n.healthSyncDisabled),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // --- Wear OS / companion device ---
          if (isAndroid) ...[
            Text(
              'Wear OS',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor:
                            (isWatchConnected
                                    ? Colors.green
                                    : scheme.onSurfaceVariant)
                                .withValues(alpha: 0.14),
                        child: Icon(
                          Icons.watch,
                          color: isWatchConnected
                              ? Colors.green
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.wearConnectedDevice,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _watchNodes.isNotEmpty
                                  ? '${l10n.wearConnected} • ${_watchNodes.join(', ')}'
                                  : (_linkedDevices.isNotEmpty
                                        ? '${l10n.wearConnected} • ${_linkedDevices.length} ${l10n.wearLinkedDevices}'
                                        : l10n.wearNotConnected),
                              style: TextStyle(
                                fontSize: 12,
                                color: isWatchConnected
                                    ? Colors.green
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isWatchConnected ? Icons.check_circle : Icons.link_off,
                        size: 18,
                        color: isWatchConnected
                            ? Colors.green
                            : scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest
                            .withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 16,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${l10n.wearFirebaseAccount}: ${user.email ?? user.displayName ?? user.uid}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    isWatchConnected
                        ? l10n.wearPhoneAccountHint
                        : l10n.wearNoWatchConnected,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (pairingCode != null && pairingCode.code.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            l10n.wearPairingCodeTitle,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SelectableText(
                                _formatCode(pairingCode.code),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 4,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.copyEmail,
                                icon: const Icon(Icons.copy, size: 18),
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: pairingCode.code),
                                  );
                                },
                              ),
                            ],
                          ),
                          Text(
                            l10n.wearPairingCodeHint,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.wearPairingCodeExpires,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: (!healthSyncEnabled || _creatingCode)
                          ? null
                          : _createPairingCode,
                      icon: _creatingCode
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.qr_code_2),
                      label: Text(l10n.wearGenerateCode),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: (!healthSyncEnabled || _syncingWatch)
                          ? null
                          : _syncWatch,
                      icon: _syncingWatch
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sync),
                      label: Text(l10n.wearSyncWatchNow),
                    ),
                  ),
                  if (_linkedDevices.isNotEmpty) ...[
                    const Divider(height: 24),
                    Text(
                      l10n.wearLinkedDevices,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final device in _linkedDevices)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.watch_outlined),
                        title: Text(
                          device.deviceName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          device.email.isNotEmpty
                              ? device.email
                              : l10n.wearLinkedViaCode,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: TextButton(
                          onPressed: () => _revokeDevice(device.id),
                          child: Text(
                            l10n.wearUnlink,
                            style: TextStyle(color: scheme.error),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // --- Health Connect / Apple Health ---
          Text(
            isAndroid ? 'Health Connect' : 'Apple Health',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.healthSyncSubtitle,
                  style: const TextStyle(height: 1.45),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.healthSyncSourceNote,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: (!healthSyncEnabled || _loading || !_available)
                ? null
                : _connect,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(_connected ? Icons.refresh : Icons.health_and_safety),
            label: Text(
              !_available
                  ? l10n.healthSyncUnavailable
                  : _connected
                  ? l10n.healthSyncRefresh
                  : l10n.healthSyncConnect,
            ),
          ),
          if (_connected) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.check_circle, size: 16, color: scheme.primary),
                const SizedBox(width: 6),
                Text(
                  l10n.healthSyncConnected,
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: scheme.error)),
          ],
          if (snapshot != null) ...[
            const SizedBox(height: 20),
            if (snapshot.isEmpty)
              Text(
                l10n.healthSyncEmpty,
                style: TextStyle(color: scheme.onSurfaceVariant),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.directions_walk,
                      value: '${snapshot.steps}',
                      label: l10n.healthSyncSteps,
                      tint: const Color(0xFFE2F4FF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.favorite_border,
                      value: snapshot.heartRate == null
                          ? '--'
                          : '${snapshot.heartRate}',
                      label: l10n.bpmAverage,
                      tint: const Color(0xFFFFE0E7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.bedtime_outlined,
                      value: '${snapshot.sleepMinutes}',
                      label: l10n.sleepMinutesLabel,
                      tint: const Color(0xFFEFE4FF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.local_fire_department_outlined,
                      value: snapshot.calories.toStringAsFixed(0),
                      label: l10n.kcalBurned,
                      tint: const Color(0xFFFFE8D2),
                    ),
                  ),
                ],
              ),
              if (snapshot.distanceMeters > 0 ||
                  snapshot.oxygenSaturation != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (snapshot.distanceMeters > 0)
                      Expanded(
                        child: MetricStatCard(
                          icon: Icons.straighten,
                          value: (snapshot.distanceMeters / 1000)
                              .toStringAsFixed(2),
                          label: l10n.wearDistance,
                          tint: const Color(0xFFE7F9BE),
                        ),
                      ),
                    if (snapshot.distanceMeters > 0 &&
                        snapshot.oxygenSaturation != null)
                      const SizedBox(width: 12),
                    if (snapshot.oxygenSaturation != null)
                      Expanded(
                        child: MetricStatCard(
                          icon: Icons.air,
                          value: '${snapshot.oxygenSaturation!.round()}%',
                          label: l10n.wearSpo2,
                          tint: const Color(0xFFE0F7FA),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: (healthSyncEnabled && canSend && !_sending)
                    ? _sendToFitSense
                    : null,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_upload_outlined),
                label: Text(l10n.healthSyncSend),
              ),
            ],
          ],
          const SizedBox(height: 20),
          Text(
            l10n.wellnessEcosystemTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.wellnessEcosystemBody,
                  style: const TextStyle(height: 1.45),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.restaurant_outlined, size: 16),
                      label: const Text('MyFitnessPal'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const NutritionScreen(),
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(
                        Icons.self_improvement_outlined,
                        size: 16,
                      ),
                      label: const Text('Calm'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CalmScreen(),
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.route_outlined, size: 16),
                      label: const Text('Strava GPX'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ActivityScreen(),
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.bedtime_outlined, size: 16),
                      label: const Text('Sleep Cycle'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SleepScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
