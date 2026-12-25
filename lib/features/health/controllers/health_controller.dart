import 'package:material_ui/material_ui.dart';

import '../../../data/models/api_failure.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/models/async_state.dart';
import '../../../data/services/health_api.dart';
import '../models/health_model.dart';

typedef HealthMeasurementPoster = Future<List<HealthAlertModel>> Function({
  required DateTime measuredAt,
  int? heartRate,
  int? restingHeartRate,
  double? weightKg,
  int? sleepMinutes,
});

typedef HealthMeasurementSubmitter = Future<HealthSubmissionResult> Function({
  required DateTime measuredAt,
  int? heartRate,
  int? restingHeartRate,
  double? weightKg,
  int? sleepMinutes,
});

class HealthController extends ChangeNotifier {
  factory HealthController({
    HealthApi? api,
    Future<HealthSummaryModel> Function()? summaryLoader,
    CachedAsyncLoader<HealthSummaryModel>? summaryCachedLoader,
    HealthMeasurementPoster? measurementPoster,
    HealthMeasurementSubmitter? measurementSubmitter,
  }) {
    final resolvedApi = api ?? HealthApi();
    return HealthController._(
      resolvedApi,
      summaryLoader ?? resolvedApi.getSummary,
      summaryCachedLoader ??
          (summaryLoader == null ? resolvedApi.getSummaryCached : null),
      measurementPoster,
      measurementSubmitter ??
          (measurementPoster == null ? resolvedApi.submitMeasurement : null),
    );
  }

  HealthController._(
    this._api,
    this._summaryLoader,
    this._summaryCachedLoader,
    this._measurementPoster,
    this._measurementSubmitter,
  );

  final HealthApi _api;
  final Future<HealthSummaryModel> Function() _summaryLoader;
  final CachedAsyncLoader<HealthSummaryModel>? _summaryCachedLoader;
  final HealthMeasurementPoster? _measurementPoster;
  final HealthMeasurementSubmitter? _measurementSubmitter;

  AsyncState<HealthSummaryModel> _summaryState =
      const AsyncState<HealthSummaryModel>.idle();
  AsyncState<List<HealthAlertModel>> _alertsState =
      const AsyncState<List<HealthAlertModel>>.idle();
  bool _lastSubmissionQueued = false;

  AsyncState<HealthSummaryModel> get summaryState => _summaryState;
  AsyncState<List<HealthAlertModel>> get alertsState => _alertsState;

  /// True when the last measurement was accepted into the offline queue.
  bool get lastSubmissionQueued => _lastSubmissionQueued;

  Future<void> loadSummary() async {
    _summaryState = const AsyncState.loading();
    notifyListeners();
    try {
      final cachedLoader = _summaryCachedLoader;
      _summaryState = cachedLoader == null
          ? AsyncState.success(await _summaryLoader())
          : AsyncState.fromCachedResult(await cachedLoader());
    } catch (error) {
      _summaryState = AsyncState.failure(_toFailure(error));
    }
    notifyListeners();
  }

  Future<void> loadAlerts() async {
    _alertsState = const AsyncState.loading();
    notifyListeners();
    try {
      _alertsState = AsyncState.success(
        await _api.getAlerts(),
        pendingWrites: await _api.pendingWrites(),
      );
    } catch (error) {
      _alertsState = AsyncState.failure(_toFailure(error));
    }
    notifyListeners();
  }

  Future<void> submitMeasurement({
    required DateTime measuredAt,
    int? heartRate,
    int? restingHeartRate,
    double? weightKg,
    int? sleepMinutes,
  }) async {
    _alertsState = const AsyncState.loading();
    _lastSubmissionQueued = false;
    notifyListeners();
    try {
      final result = await _submit(
        measuredAt: measuredAt,
        heartRate: heartRate,
        restingHeartRate: restingHeartRate,
        weightKg: weightKg,
        sleepMinutes: sleepMinutes,
      );
      _lastSubmissionQueued = result.queued;
      _alertsState = AsyncState.success(
        result.alerts,
        pendingWrites: result.queued ? 1 : 0,
      );
    } catch (error) {
      _alertsState = AsyncState.failure(_toFailure(error));
      notifyListeners();
      return;
    }
    notifyListeners();
    await loadSummary();
  }

  Future<HealthSubmissionResult> _submit({
    required DateTime measuredAt,
    int? heartRate,
    int? restingHeartRate,
    double? weightKg,
    int? sleepMinutes,
  }) async {
    final submitter = _measurementSubmitter;
    if (submitter != null) {
      return submitter(
        measuredAt: measuredAt,
        heartRate: heartRate,
        restingHeartRate: restingHeartRate,
        weightKg: weightKg,
        sleepMinutes: sleepMinutes,
      );
    }
    final alerts = await _measurementPoster!(
      measuredAt: measuredAt,
      heartRate: heartRate,
      restingHeartRate: restingHeartRate,
      weightKg: weightKg,
      sleepMinutes: sleepMinutes,
    );
    return HealthSubmissionResult(alerts: alerts);
  }

  ApiFailure _toFailure(Object error) {
    if (error is ApiFailure) return error;
    return ApiFailure(
      code: 'health_request_failed',
      message: error.toString(),
      cause: error,
    );
  }
}
