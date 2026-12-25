part of 'app_localizations.dart';

// Activity text.

const Map<String, String> activityId = {
  'activity.title': 'Aktivitas',
  'activity.choose_sport': 'Pilih olahraga',
  'activity.jogging': 'Joging',
  'activity.kcal_unit': 'kalori',
  'activity.bpm_unit': 'denyut per menit',
  'activity.delete': 'Hapus',
  'activity.delete_confirm':
      'Hapus aktivitas ini? Tindakan ini tidak bisa dibatalkan.',
  'activity.deleted': 'Aktivitas dihapus.',
  'activity.delete_failed': 'Gagal menghapus aktivitas.',
  'activity.outdoor_walking': 'Jalan luar ruang',
  'activity.outdoor_running': 'Lari luar ruang',
  'activity.fitness': 'Fitness',
  'activity.gym': 'Gym',
  'activity.home_workout': 'Latihan Fisik',
  'activity.duration_invalid': 'Durasi harus 1–1440 menit.',
  'activity.calories_invalid': 'Masukkan jumlah kalori yang valid.',
  'activity.start_sport': 'Mulai olahraga',
  'activity.start_activity': 'Mulai aktivitas',
  'activity.live_gps_feature': 'GPS live dan pelacakan rute',
  'activity.open_street_map_feature': 'Peta OpenStreetMap gratis',
  'activity.route_line_feature': 'Garis rute yang sudah dilewati',
  'activity.distance_meters': 'meter',
  'activity.distance_kilometers': 'kilometer',
  'activity.average_speed': 'Kecepatan rata-rata',
  'activity.max_speed': 'Kecepatan maks',
  'activity.ml_intensity': 'Intensitas ML',
  'activity.ml_score': 'Skor',
  'activity.ml_confidence': 'Keyakinan',
  'activity.intensity_high': 'Tinggi',
  'activity.intensity_moderate': 'Sedang',
  'activity.intensity_light': 'Ringan',
  'activity.recommendation_hydrate_recover':
      'Pertahankan hidrasi dan lakukan pemulihan setelah aktivitas.',
  'activity.recommendation_increase_gradually':
      'Tingkatkan durasi secara bertahap sesuai kemampuan.',
  'activity.gps_searching': 'Mencari sinyal GPS...',
  'activity.gps_ready': 'GPS aktif',
  'activity.gps_permission_denied': 'Izin lokasi ditolak.',
  'activity.gps_service_disabled': 'Layanan lokasi tidak aktif.',
  'activity.gps_unavailable': 'GPS tidak tersedia.',
  'activity.saved': 'Aktivitas tersimpan.',
  'activity.save_failed': 'Gagal menyimpan aktivitas.',
  'activity.tracked_activity': 'Aktivitas terlacak',
  'activity.distance': 'Jarak',
  'activity.pace': 'Pace',
  'activity.speed': 'Kecepatan',
  'activity.elevation': 'Elevasi',
  'activity.pause': 'Jeda',
  'activity.resume': 'Lanjutkan',
  'activity.finish': 'Selesai',
  'activity.add_activity': 'Tambah aktivitas',
  'activity.recent_activity': 'Aktivitas terbaru',
  'activity.today': 'Hari ini • {minutes} menit',
  'activity.average': 'Rata-rata • {bpm} bpm',
  'activity.walking': 'Jalan kaki',
  'activity.running': 'Lari',
  'activity.cycling': 'Bersepeda',
  'activity.duration': 'Durasi',
  'activity.heart_rate': 'Denyut jantung',
  'activity.no_activity': 'Belum ada aktivitas yang dicatat.',
  'activity.log_activity_title': 'Catat aktivitas',
  'activity.type': 'Jenis aktivitas',
  'activity.save_activity': 'Simpan aktivitas',
  'activity.select_activity': 'Pilih aktivitas',
  'activity.date': 'Tanggal',
  'activity.duration_minutes': 'Durasi (menit)',
  'activity.calories_burned': 'Kalori terbakar',
  'activity.optional_notes': 'Catatan (opsional)',
  'activity.details': 'Detail aktivitas',
  'activity.source': 'Sumber data',
  'activity.record_id': 'ID aktivitas',
  'activity.recorded_title': 'Judul tercatat',
  'activity.nordic_walking': 'Jalan Nordik',
  'activity.hiking': 'Mendaki',
  'activity.road_cycling': 'Bersepeda Jalanan',
  'activity.mountain_biking': 'Bersepeda Gunung',
  'activity.indoor_walking': 'Jalan Dalam Ruangan',
  'activity.indoor_running': 'Lari Dalam Ruangan',
  'activity.elliptical': 'Lonjong',
  'activity.stair_stepper': 'Stair Stepper',
  'activity.group_outdoor': 'Luar Ruangan',
  'activity.group_indoor': 'Dalam Ruangan',
  'activity.group_walk_run': 'Jalan dan Lari',
  'activity.group_cycling': 'Bersepeda',
};

const Map<String, String> activityEn = {
  'activity.title': 'Activity',
  'activity.choose_sport': 'Choose a sport',
  'activity.jogging': 'Jogging',
  'activity.kcal_unit': 'calories',
  'activity.bpm_unit': 'beats per minute',
  'activity.delete': 'Delete',
  'activity.delete_confirm': 'Delete this activity? This cannot be undone.',
  'activity.deleted': 'Activity deleted.',
  'activity.delete_failed': 'Failed to delete activity.',
  'activity.outdoor_walking': 'Outdoor walk',
  'activity.outdoor_running': 'Outdoor run',
  'activity.fitness': 'Fitness',
  'activity.gym': 'Gym',
  'activity.home_workout': 'Workout',
  'activity.duration_invalid': 'Duration must be 1–1440 minutes.',
  'activity.calories_invalid': 'Enter a valid calorie amount.',
  'activity.start_sport': 'Start sport',
  'activity.start_activity': 'Start activity',
  'activity.live_gps_feature': 'Live GPS and route tracking',
  'activity.open_street_map_feature': 'Free OpenStreetMap map',
  'activity.route_line_feature': 'Line for the route already covered',
  'activity.distance_meters': 'meters',
  'activity.distance_kilometers': 'kilometers',
  'activity.average_speed': 'Average speed',
  'activity.max_speed': 'Max speed',
  'activity.ml_intensity': 'ML intensity',
  'activity.ml_score': 'Score',
  'activity.ml_confidence': 'Confidence',
  'activity.intensity_high': 'High',
  'activity.intensity_moderate': 'Moderate',
  'activity.intensity_light': 'Light',
  'activity.recommendation_hydrate_recover':
      'Stay hydrated and recover after the activity.',
  'activity.recommendation_increase_gradually':
      'Increase duration gradually according to your ability.',
  'activity.gps_searching': 'Searching for GPS signal...',
  'activity.gps_ready': 'GPS active',
  'activity.gps_permission_denied': 'Location permission denied.',
  'activity.gps_service_disabled': 'Location service is disabled.',
  'activity.gps_unavailable': 'GPS unavailable.',
  'activity.saved': 'Activity saved.',
  'activity.save_failed': 'Failed to save activity.',
  'activity.tracked_activity': 'Tracked activity',
  'activity.distance': 'Distance',
  'activity.pace': 'Pace',
  'activity.speed': 'Speed',
  'activity.elevation': 'Elevation',
  'activity.pause': 'Pause',
  'activity.resume': 'Resume',
  'activity.finish': 'Finish',
  'activity.add_activity': 'Add activity',
  'activity.recent_activity': 'Recent activity',
  'activity.today': 'Today • {minutes} min',
  'activity.average': 'Average • {bpm} bpm',
  'activity.walking': 'Walking',
  'activity.running': 'Running',
  'activity.cycling': 'Cycling',
  'activity.duration': 'Duration',
  'activity.heart_rate': 'Heart rate',
  'activity.no_activity': 'No activity has been logged yet.',
  'activity.log_activity_title': 'Log activity',
  'activity.type': 'Activity type',
  'activity.save_activity': 'Save activity',
  'activity.select_activity': 'Select activity',
  'activity.date': 'Date',
  'activity.duration_minutes': 'Duration (minutes)',
  'activity.calories_burned': 'Calories burned',
  'activity.optional_notes': 'Notes (optional)',
  'activity.details': 'Activity details',
  'activity.source': 'Data source',
  'activity.record_id': 'Activity ID',
  'activity.recorded_title': 'Recorded title',
  'activity.nordic_walking': 'Nordic walking',
  'activity.hiking': 'Hiking',
  'activity.road_cycling': 'Road cycling',
  'activity.mountain_biking': 'Mountain biking',
  'activity.indoor_walking': 'Indoor walking',
  'activity.indoor_running': 'Indoor running',
  'activity.elliptical': 'Elliptical',
  'activity.stair_stepper': 'Stair stepper',
  'activity.group_outdoor': 'Outdoor',
  'activity.group_indoor': 'Indoor',
  'activity.group_walk_run': 'Walking and running',
  'activity.group_cycling': 'Cycling',
};

extension ActivityText on AppLocalizations {
  String get activity => _text('activity.title', activityId, activityEn);
  String get chooseSport =>
      _text('activity.choose_sport', activityId, activityEn);
  String get jogging => _text('activity.jogging', activityId, activityEn);
  String get caloriesUnit =>
      _text('activity.kcal_unit', activityId, activityEn);
  String get bpmUnit => _text('activity.bpm_unit', activityId, activityEn);
  String get deleteLabel => _text('activity.delete', activityId, activityEn);
  String get deleteConfirm =>
      _text('activity.delete_confirm', activityId, activityEn);
  String get activityDeleted =>
      _text('activity.deleted', activityId, activityEn);
  String get deleteFailed =>
      _text('activity.delete_failed', activityId, activityEn);
  String get outdoorWalking =>
      _text('activity.outdoor_walking', activityId, activityEn);
  String get outdoorRunning =>
      _text('activity.outdoor_running', activityId, activityEn);
  String get fitness => _text('activity.fitness', activityId, activityEn);
  String get gym => _text('activity.gym', activityId, activityEn);
  String get homeWorkout =>
      _text('activity.home_workout', activityId, activityEn);
  String get durationInvalid =>
      _text('activity.duration_invalid', activityId, activityEn);
  String get caloriesInvalid =>
      _text('activity.calories_invalid', activityId, activityEn);
  String get startSport =>
      _text('activity.start_sport', activityId, activityEn);
  String get startActivity =>
      _text('activity.start_activity', activityId, activityEn);
  String get liveGpsFeature =>
      _text('activity.live_gps_feature', activityId, activityEn);
  String get openStreetMapFeature =>
      _text('activity.open_street_map_feature', activityId, activityEn);
  String get routeLineFeature =>
      _text('activity.route_line_feature', activityId, activityEn);
  String get distanceMeters =>
      _text('activity.distance_meters', activityId, activityEn);
  String get distanceKilometers =>
      _text('activity.distance_kilometers', activityId, activityEn);
  String get averageSpeed =>
      _text('activity.average_speed', activityId, activityEn);
  String get maxSpeed => _text('activity.max_speed', activityId, activityEn);
  String get mlIntensity =>
      _text('activity.ml_intensity', activityId, activityEn);
  String get mlScore => _text('activity.ml_score', activityId, activityEn);
  String get mlConfidence =>
      _text('activity.ml_confidence', activityId, activityEn);
  String get intensityHigh =>
      _text('activity.intensity_high', activityId, activityEn);
  String get intensityModerate =>
      _text('activity.intensity_moderate', activityId, activityEn);
  String get intensityLight =>
      _text('activity.intensity_light', activityId, activityEn);
  String get recommendationHydrateRecover =>
      _text('activity.recommendation_hydrate_recover', activityId, activityEn);
  String get recommendationIncreaseGradually => _text(
    'activity.recommendation_increase_gradually',
    activityId,
    activityEn,
  );
  String get gpsSearching =>
      _text('activity.gps_searching', activityId, activityEn);
  String get gpsReady => _text('activity.gps_ready', activityId, activityEn);
  String get gpsPermissionDenied =>
      _text('activity.gps_permission_denied', activityId, activityEn);
  String get gpsServiceDisabled =>
      _text('activity.gps_service_disabled', activityId, activityEn);
  String get gpsUnavailable =>
      _text('activity.gps_unavailable', activityId, activityEn);
  String get activitySaved => _text('activity.saved', activityId, activityEn);
  String get activitySaveFailed =>
      _text('activity.save_failed', activityId, activityEn);
  String get trackedActivity =>
      _text('activity.tracked_activity', activityId, activityEn);
  String get distance => _text('activity.distance', activityId, activityEn);
  String get pace => _text('activity.pace', activityId, activityEn);
  String get speed => _text('activity.speed', activityId, activityEn);
  String get elevation => _text('activity.elevation', activityId, activityEn);
  String get pause => _text('activity.pause', activityId, activityEn);
  String get resume => _text('activity.resume', activityId, activityEn);
  String get finish => _text('activity.finish', activityId, activityEn);
  String get addActivity =>
      _text('activity.add_activity', activityId, activityEn);
  String get recentActivity =>
      _text('activity.recent_activity', activityId, activityEn);
  String activityToday(int minutes) => _format(
    _text('activity.today', activityId, activityEn),
    {'minutes': '$minutes'},
  );
  String activityAverage(int bpm) => _format(
    _text('activity.average', activityId, activityEn),
    {'bpm': '$bpm'},
  );
  String get walking => _text('activity.walking', activityId, activityEn);
  String get running => _text('activity.running', activityId, activityEn);
  String get cycling => _text('activity.cycling', activityId, activityEn);
  String get duration => _text('activity.duration', activityId, activityEn);
  String get heartRate => _text('activity.heart_rate', activityId, activityEn);
  String get noActivity =>
      _text('activity.no_activity', activityId, activityEn);
  String get logActivityTitle =>
      _text('activity.log_activity_title', activityId, activityEn);
  String get activityType => _text('activity.type', activityId, activityEn);
  String get saveActivity =>
      _text('activity.save_activity', activityId, activityEn);
  String get selectActivity =>
      _text('activity.select_activity', activityId, activityEn);
  String get date => _text('activity.date', activityId, activityEn);
  String get durationMinutes =>
      _text('activity.duration_minutes', activityId, activityEn);
  String get caloriesBurned =>
      _text('activity.calories_burned', activityId, activityEn);
  String get optionalNotes =>
      _text('activity.optional_notes', activityId, activityEn);
  String get activityDetails =>
      _text('activity.details', activityId, activityEn);
  String get dataSource => _text('activity.source', activityId, activityEn);
  String get activityRecordId =>
      _text('activity.record_id', activityId, activityEn);
  String get recordedTitle =>
      _text('activity.recorded_title', activityId, activityEn);
  String get nordicWalking =>
      _text('activity.nordic_walking', activityId, activityEn);
  String get hiking => _text('activity.hiking', activityId, activityEn);
  String get roadCycling =>
      _text('activity.road_cycling', activityId, activityEn);
  String get mountainBiking =>
      _text('activity.mountain_biking', activityId, activityEn);
  String get indoorWalking =>
      _text('activity.indoor_walking', activityId, activityEn);
  String get indoorRunning =>
      _text('activity.indoor_running', activityId, activityEn);
  String get elliptical => _text('activity.elliptical', activityId, activityEn);
  String get stairStepper =>
      _text('activity.stair_stepper', activityId, activityEn);
  String get groupOutdoor =>
      _text('activity.group_outdoor', activityId, activityEn);
  String get groupIndoor => _text('activity.group_indoor', activityId, activityEn);
  String get groupWalkRun =>
      _text('activity.group_walk_run', activityId, activityEn);
  String get groupCycling =>
      _text('activity.group_cycling', activityId, activityEn);
}
