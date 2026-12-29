import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/services/wear_device_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../services/wear_local_store.dart';
import '../wear_heart_rate_zone.dart';
import '../wear_mode_scope.dart';
import '../wear_scaffold.dart';

enum _HrState { checking, permissionNeeded, searching, measuring, unsupported }

/// Live heart-rate monitor reading directly from the watch's body sensor.
class WearHeartRateScreen extends StatefulWidget {
  const WearHeartRateScreen({
    super.key,
    this.deviceService,
    this.localStore,
  });

  final WearDeviceService? deviceService;
  final WearLocalStore? localStore;

  @override
  State<WearHeartRateScreen> createState() => _WearHeartRateScreenState();
}

class _WearHeartRateScreenState extends State<WearHeartRateScreen> {
  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();
  StreamSubscription<WearHeartRateReading>? _sub;
  _HrState _state = _HrState.checking;
  int? _bpm;
  bool _saving = false;

  WearDeviceService get _service =>
      widget.deviceService ??
      WearModeScope.maybeOf(context)?.deviceService ??
      const WearDeviceService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initSensor());
  }

  Future<void> _initSensor() async {
    final service = _service;
    final info = await service.getDeviceInfo();
    if (!mounted) return;
    if (!info.hasHeartRateSensor) {
      setState(() => _state = _HrState.unsupported);
      return;
    }
    final granted = await service.checkHeartRatePermission();
    if (!mounted) return;
    if (!granted) {
      setState(() => _state = _HrState.permissionNeeded);
      return;
    }
    _startListening();
  }

  Future<void> _requestPermission() async {
    final granted = await _service.requestHeartRatePermission();
    if (!mounted) return;
    if (granted) {
      _startListening();
    } else {
      setState(() => _state = _HrState.permissionNeeded);
    }
  }

  void _startListening() {
    _sub?.cancel();
    setState(() => _state = _HrState.searching);
    _sub = _service.heartRateStream().listen(
      (reading) {
        if (!mounted || !isValidWearBpm(reading.bpm)) return;
        setState(() {
          _bpm = reading.bpm;
          _state = _HrState.measuring;
        });
      },
      onError: (_) {
        if (!mounted) return;
        setState(() => _state = _HrState.unsupported);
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

  Future<void> _save() async {
    final bpm = _bpm;
    final l10n = AppLocalizations.of(context);
    if (!isValidWearBpm(bpm)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wearHrInvalid)),
      );
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);

    final now = DateTime.now().toUtc();
    final key = 'wear_hr_${now.microsecondsSinceEpoch}';
    final bindings = AppBindingsScope.maybeOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final user = _currentUser();
    final linked = await _localStore.loadLinkedAccount();
    final isAuthenticated = user != null || (linked != null && linked.isValid);
    final ownerUid = user?.uid ?? linked?.uid ?? '';

    try {
      if (bindings != null && isAuthenticated) {
        final result = await bindings.healthApi.submitMeasurement(
          measuredAt: now,
          heartRate: bpm,
          source: 'wearable',
          idempotencyKey: key,
        );
        await _localStore.recordLocalBpm(bpm!);
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              result.queued ? l10n.wearWorkoutQueued : l10n.wearHrSaved,
            ),
          ),
        );
      } else {
        await _localStore.saveHeartRate(
          bpm: bpm!,
          measuredAt: now,
          idempotencyKey: key,
          ownerUid: ownerUid,
        );
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.wearWorkoutQueued)),
        );
      }
      Navigator.of(context).maybePop();
    } catch (_) {
      await _localStore.saveHeartRate(
        bpm: bpm!,
        measuredAt: now,
        idempotencyKey: key,
        ownerUid: ownerUid,
      );
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.wearWorkoutQueued)),
      );
      setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bpm = _bpm;
    final zone = bpm == null ? null : wearHeartRateZone(bpm);
    final zoneColor =
        zone == null ? FitSenseTheme.muted : wearHeartRateZoneColor(zone);

    return WearScaffold(
      title: l10n.wearHeartRate,
      showBackButton: true,
      children: [
        const SizedBox(height: 4),
        Icon(
          Icons.favorite,
          color: _state == _HrState.measuring
              ? zoneColor
              : const Color(0xFFFF453A),
          size: 28,
        ),
        const SizedBox(height: 4),
        Text(
          bpm == null ? '--' : '$bpm',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          zone == null ? 'bpm' : 'bpm · ${wearHeartRateZoneLabel(zone, l10n)}',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: zone == null ? FitSenseTheme.muted : zoneColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (_state == _HrState.checking || _state == _HrState.searching)
          Text(
            '${l10n.wearHrSearching}\n${l10n.wearHrHoldStill}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.muted, fontSize: 11),
          )
        else if (_state == _HrState.measuring)
          Text(
            l10n.wearHrMeasuring,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.lime, fontSize: 11),
          )
        else if (_state == _HrState.permissionNeeded) ...[
          Text(
            l10n.wearHrPermissionNeeded,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.orange, fontSize: 11),
          ),
          const SizedBox(height: 8),
          WearActionButton(
            label: l10n.wearHrAllow,
            icon: Icons.security,
            onPressed: _requestPermission,
          ),
        ] else
          Text(
            l10n.wearHrUnsupported,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitSenseTheme.muted, fontSize: 11),
          ),
        if (bpm != null) ...[
          const SizedBox(height: 10),
          WearActionButton(
            label: l10n.wearSave,
            icon: Icons.check,
            backgroundColor: FitSenseTheme.lime,
            foregroundColor: FitSenseTheme.ink,
            onPressed: _saving ? null : _save,
          ),
        ],
        const SizedBox(height: 10),
        Text(
          l10n.wearMedicalDisclaimer,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: FitSenseTheme.muted,
            fontSize: 9,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
