part of 'app_localizations.dart';

const _wearId = <String, String>{
  'wear.today': 'Hari ini',
  'wear.active_minutes': 'Menit Aktif',
  'wear.calories': 'Kalori',
  'wear.heart_rate': 'Detak Jantung',
  'wear.streak': 'Beruntun',
  'wear.days': 'hari',
  'wear.day_singular': 'hari',
  'wear.start_workout': 'Mulai Olahraga',
  'wear.measure_hr': 'Ukur BPM',
  'wear.body_health': 'Kesehatan Tubuh',
  'wear.settings': 'Pengaturan',
  'wear.choose_workout': 'Pilih Olahraga',
  'wear.paused': 'Dijeda',
  'wear.resume': 'Lanjutkan',
  'wear.pause': 'Jeda',
  'wear.finish': 'Selesai',
  'wear.save': 'Simpan',
  'wear.discard': 'Buang',
  'wear.cancel': 'Batal',
  'wear.confirm_finish': 'Selesaikan olahraga?',
  'wear.confirm_discard': 'Buang sesi ini?',
  'wear.workout_summary': 'Ringkasan',
  'wear.workout_too_short': 'Minimal 1 menit untuk disimpan.',
  'wear.workout_saved': 'Olahraga tersimpan.',
  'wear.workout_queued': 'Tersimpan di jam, menunggu sinkron.',
  'wear.workout_save_failed': 'Gagal menyimpan olahraga.',
  'wear.duration': 'Durasi',
  'wear.distance': 'Jarak',
  'wear.steps': 'Langkah',
  'wear.avg_bpm': 'Rata-rata BPM',
  'wear.hr_searching': 'Mencari sinyal…',
  'wear.hr_measuring': 'Mengukur…',
  'wear.hr_hold_still': 'Kencangkan jam & diam sebentar',
  'wear.hr_permission_needed': 'Izin sensor detak jantung diperlukan.',
  'wear.hr_allow': 'Izinkan',
  'wear.hr_unsupported': 'Sensor detak jantung tidak tersedia.',
  'wear.hr_saved': 'Pengukuran tersimpan.',
  'wear.hr_invalid': 'Nilai BPM harus antara 1–300.',
  'wear.hr_zone_low': 'Rendah',
  'wear.hr_zone_normal': 'Normal',
  'wear.hr_zone_high': 'Tinggi',
  'wear.hr_zone_emergency': 'Darurat',
  'wear.medical_disclaimer':
      'Bukan diagnosis medis. Konsultasikan ke tenaga kesehatan.',
  'wear.sleep': 'Tidur',
  'wear.spo2': 'SpO2',
  'wear.weight': 'Berat',
  'wear.bmi': 'IMT',
  'wear.health_refresh': 'Baca Data Kesehatan',
  'wear.health_send': 'Kirim ke FitSense',
  'wear.health_unavailable': 'Health Connect tidak tersedia di jam ini.',
  'wear.health_empty': 'Belum ada data kesehatan hari ini.',
  'wear.sync_now': 'Sinkronkan',
  'wear.sync_pending': 'Antrean lokal: {count}',
  'wear.sync_done': 'Semua data tersinkron.',
  'wear.sync_need_login': 'Masuk untuk unggah ke akun.',
  'wear.sync_result': 'Tersinkron: {count}',
  'wear.account': 'Akun',
  'wear.sign_in': 'Masuk',
  'wear.sign_out': 'Keluar',
  'wear.signed_out_hint': 'Mode lokal aktif. Data disimpan di jam.',
  'wear.language': 'Bahasa',
  'wear.device': 'Perangkat',
  'wear.watch_mode': 'Mode Jam',
  'wear.round_screen': 'Layar Bulat',
  'wear.hr_sensor': 'Sensor BPM',
  'wear.step_sensor': 'Sensor Langkah',
  'wear.yes': 'Ya',
  'wear.no': 'Tidak',
  'wear.available': 'Tersedia',
  'wear.unavailable': 'Tidak ada',
  'wear.offline_hint': 'Data tersimpan lokal di jam.',
  'wear.ring_move': 'Gerak',
  'wear.ring_calories': 'Kalori',
  'wear.ring_steps': 'Langkah',
  'wear.sign_in_unavailable':
      'Login Google belum tersedia di jam ini. Masuk lewat HP yang terhubung, atau lanjutkan dalam mode lokal.',
  'wear.continue_local_mode': 'Lanjutkan mode lokal',
  'wear.synced_from_phone': 'Tersinkron dari HP',
  'wear.waiting_phone_sync': 'Menunggu sinkron akun dari HP...',
  'wear.connected_device': 'Perangkat Wear OS',
  'wear.connected': 'Terhubung',
  'wear.not_connected': 'Belum terhubung',
  'wear.sync_from_phone': 'Sinkron dari HP',
  'wear.pair_hint':
      'Pasangkan jam Wear OS dengan HP lewat aplikasi Wear OS / Device Manager agar akun & data otomatis tersinkron.',
  'wear.phone_account_hint':
      'Akun otomatis mengikuti aplikasi FitSense di HP yang terhubung tanpa perlu login Google di jam.',
  'wear.sync_watch_now': 'Sinkron Jam Sekarang',
  'wear.watch_synced': 'Jam tersinkron ({count} data baru).',
  'wear.link_with_code': 'Tautkan dengan Kode',
  'wear.generate_code': 'Buat Kode Tautan',
  'wear.pairing_code_title': 'Kode Tautan Wear OS',
  'wear.pairing_code_hint':
      'Masukkan kode 6 digit ini di aplikasi FitSense pada jam tangan Wear OS.',
  'wear.pairing_code_expires': 'Berlaku 10 menit • Sekali pakai',
  'wear.pairing_code_failed': 'Gagal membuat kode tautan. Coba lagi.',
  'wear.enter_code': 'Masukkan 6 digit kode dari HP',
  'wear.code_invalid': 'Kode salah atau kedaluwarsa.',
  'wear.link_success': 'Akun berhasil terhubung.',
  'wear.linked_devices': 'Jam Terhubung',
  'wear.linked_via_code': 'Terhubung ke akun HP',
  'wear.unlink': 'Putuskan',
  'wear.unlinked': 'Tautan jam diputuskan.',
  'wear.no_watch_connected':
      'Belum ada jam Wear OS terhubung. Pasangkan di Wear OS atau gunakan kode tautan 6 digit.',
  'wear.firebase_account': 'Akun Google/Firebase',
  'wear.sign_in_phone_first': 'Masuk Google di HP terlebih dahulu.',
  'wear.delete_digit': 'Hapus',
  'wear.connect': 'Hubungkan',
  'wear.sources': 'Sumber',
  'wear.source_sensor': 'Sensor',
  'wear.source_phone': 'HP',
  'wear.source_fitsense': 'FitSense',
  'wear.source_health_connect': 'Health Connect',
  'wear.source_watch_local': 'Jam',
  'wear.reading_health': 'Membaca data kesehatan…',
  'wear.resting_hr': 'BPM Istirahat',
  'wear.health_sync_hint': 'Ukur BPM di jam atau sinkron dari HP.',
  'wear.smartwatch_highlights': 'Sorotan dari Smartwatch',
  'wear.history': 'Riwayat Aktivitas',
  'wear.history_empty': 'Belum ada aktivitas tercatat.',
  'wear.history_pending_badge': 'Antrean',
  'wear.goals': 'Target & Tujuan',
  'wear.goal_calories': 'Target Kalori',
  'wear.goal_active_min': 'Menit Aktif / Hari',
  'wear.goal_steps': 'Target Langkah',
  'wear.goal_workouts_week': 'Latihan / Minggu',
  'wear.goal_target_weight': 'Berat Target',
  'wear.goals_empty': 'Atur targetmu di aplikasi HP untuk melihat progres.',
  'wear.insights': 'Insight & Peringatan',
  'wear.insights_empty': 'Belum ada insight baru. Terus bergerak!',
  'wear.alerts': 'Peringatan Kesehatan',
  'wear.no_alerts': 'Semua tanda vital normal.',
  'wear.settings_notifications': 'Notifikasi',
  'wear.settings_notify_workout': 'Pengingat Olahraga',
  'wear.settings_notify_health': 'Peringatan Kesehatan',
  'wear.settings_notify_insights': 'Insight Mingguan',
  'wear.settings_quiet_hours': 'Jam Tenang',
  'wear.settings_account_profile': 'Akun & Profil',
  'wear.settings_profile_summary': 'Profil Tubuh',
  'wear.settings_height': 'Tinggi',
  'wear.settings_goal': 'Tujuan',
  'wear.settings_activity_level': 'Aktivitas',
  'wear.settings_health_data': 'Kesehatan & Data',
  'wear.settings_clear_cache': 'Bersihkan Cache',
  'wear.settings_cache_cleared': 'Cache lokal dibersihkan.',
  'wear.settings_privacy_security': 'Privasi & Keamanan',
  'wear.settings_active_sessions': 'Sesi Perangkat Aktif',
  'wear.settings_no_sessions': 'Belum ada sesi aktif.',
  'wear.settings_privacy_summary':
      'Data hanya disinkronkan ke akun FitSense milikmu dengan kunci idempoten.',
  'wear.settings_help_about': 'Bantuan & Tentang',
  'wear.settings_app_version': 'Versi Aplikasi',
  'wear.settings_licenses': 'Lisensi Open Source',
  'wear.settings_licenses_count': '{count} lisensi paket',
  'wear.settings_appearance': 'Tampilan OLED',
  'wear.settings_appearance_desc':
      'Mode gelap hemat baterai aktif otomatis di jam.',
  'wear.settings_diagnostics': 'Diagnostik Perangkat',
  'wear.settings_faq_tip':
      'Ketuk cincin aktivitas untuk muat ulang data, dan gunakan layar Kode Tautan jika HP belum terhubung.',
  'wear.outdoor_gps': 'GPS Luar Ruang',
};

const _wearEn = <String, String>{
  'wear.today': 'Today',
  'wear.active_minutes': 'Active Minutes',
  'wear.calories': 'Calories',
  'wear.heart_rate': 'Heart Rate',
  'wear.streak': 'Streak',
  'wear.days': 'days',
  'wear.day_singular': 'day',
  'wear.start_workout': 'Start Workout',
  'wear.measure_hr': 'Measure BPM',
  'wear.body_health': 'Body Health',
  'wear.settings': 'Settings',
  'wear.choose_workout': 'Choose Workout',
  'wear.paused': 'Paused',
  'wear.resume': 'Resume',
  'wear.pause': 'Pause',
  'wear.finish': 'Finish',
  'wear.save': 'Save',
  'wear.discard': 'Discard',
  'wear.cancel': 'Cancel',
  'wear.confirm_finish': 'Finish workout?',
  'wear.confirm_discard': 'Discard this session?',
  'wear.workout_summary': 'Summary',
  'wear.workout_too_short': 'Record at least 1 minute to save.',
  'wear.workout_saved': 'Workout saved.',
  'wear.workout_queued': 'Saved on watch, pending sync.',
  'wear.workout_save_failed': 'Could not save workout.',
  'wear.duration': 'Duration',
  'wear.distance': 'Distance',
  'wear.steps': 'Steps',
  'wear.avg_bpm': 'Average BPM',
  'wear.hr_searching': 'Finding signal…',
  'wear.hr_measuring': 'Measuring…',
  'wear.hr_hold_still': 'Tighten watch & hold still',
  'wear.hr_permission_needed': 'Heart rate sensor permission required.',
  'wear.hr_allow': 'Allow',
  'wear.hr_unsupported': 'Heart rate sensor not available.',
  'wear.hr_saved': 'Measurement saved.',
  'wear.hr_invalid': 'BPM must be between 1 and 300.',
  'wear.hr_zone_low': 'Low',
  'wear.hr_zone_normal': 'Normal',
  'wear.hr_zone_high': 'High',
  'wear.hr_zone_emergency': 'Emergency',
  'wear.medical_disclaimer':
      'Not a medical diagnosis. Consult a healthcare professional.',
  'wear.sleep': 'Sleep',
  'wear.spo2': 'SpO2',
  'wear.weight': 'Weight',
  'wear.bmi': 'BMI',
  'wear.health_refresh': 'Read Health Data',
  'wear.health_send': 'Send to FitSense',
  'wear.health_unavailable': 'Health Connect is unavailable on this watch.',
  'wear.health_empty': 'No health data recorded today.',
  'wear.sync_now': 'Sync Now',
  'wear.sync_pending': 'Local queue: {count}',
  'wear.sync_done': 'All data synced.',
  'wear.sync_need_login': 'Sign in to upload to your account.',
  'wear.sync_result': 'Synced: {count}',
  'wear.account': 'Account',
  'wear.sign_in': 'Sign in',
  'wear.sign_out': 'Sign out',
  'wear.signed_out_hint': 'Local mode active. Data stays on watch.',
  'wear.language': 'Language',
  'wear.device': 'Device',
  'wear.watch_mode': 'Watch Mode',
  'wear.round_screen': 'Round Screen',
  'wear.hr_sensor': 'BPM Sensor',
  'wear.step_sensor': 'Step Sensor',
  'wear.yes': 'Yes',
  'wear.no': 'No',
  'wear.available': 'Available',
  'wear.unavailable': 'Unavailable',
  'wear.offline_hint': 'Data is saved locally on watch.',
  'wear.ring_move': 'Move',
  'wear.ring_calories': 'Calories',
  'wear.ring_steps': 'Steps',
  'wear.sign_in_unavailable':
      'Google Sign-In is unavailable on this watch. Sign in on your paired phone, or continue in local mode.',
  'wear.continue_local_mode': 'Continue in local mode',
  'wear.synced_from_phone': 'Synced from phone',
  'wear.waiting_phone_sync': 'Waiting for account sync from phone...',
  'wear.connected_device': 'Wear OS Device',
  'wear.connected': 'Connected',
  'wear.not_connected': 'Not connected',
  'wear.sync_from_phone': 'Sync from phone',
  'wear.pair_hint':
      'Pair your Wear OS watch with your phone via the Wear OS app / Device Manager so your account and data sync automatically.',
  'wear.phone_account_hint':
      'Your account automatically follows FitSense on your paired phone — no Google login needed on the watch.',
  'wear.sync_watch_now': 'Sync Watch Now',
  'wear.watch_synced': 'Watch synced ({count} new items).',
  'wear.link_with_code': 'Link with Code',
  'wear.generate_code': 'Create Pairing Code',
  'wear.pairing_code_title': 'Wear OS Pairing Code',
  'wear.pairing_code_hint':
      'Enter this 6-digit code in FitSense on your Wear OS watch.',
  'wear.pairing_code_expires': 'Valid for 10 minutes • Single use',
  'wear.pairing_code_failed': 'Failed to create pairing code. Try again.',
  'wear.enter_code': 'Enter 6-digit code from phone',
  'wear.code_invalid': 'Code is invalid or expired.',
  'wear.link_success': 'Account linked successfully.',
  'wear.linked_devices': 'Linked Watches',
  'wear.linked_via_code': 'Linked to phone account',
  'wear.unlink': 'Unlink',
  'wear.unlinked': 'Watch unlinked.',
  'wear.no_watch_connected':
      'No Wear OS watch connected. Pair via Wear OS or use a 6-digit pairing code.',
  'wear.firebase_account': 'Google/Firebase Account',
  'wear.sign_in_phone_first': 'Sign in with Google on phone first.',
  'wear.delete_digit': 'Del',
  'wear.connect': 'Connect',
  'wear.sources': 'Sources',
  'wear.source_sensor': 'Sensor',
  'wear.source_phone': 'Phone',
  'wear.source_fitsense': 'FitSense',
  'wear.source_health_connect': 'Health Connect',
  'wear.source_watch_local': 'Watch',
  'wear.reading_health': 'Reading health data…',
  'wear.resting_hr': 'Resting BPM',
  'wear.health_sync_hint': 'Measure BPM on watch or sync from phone.',
  'wear.smartwatch_highlights': 'Smartwatch Highlights',
  'wear.history': 'Activity History',
  'wear.history_empty': 'No activities recorded yet.',
  'wear.history_pending_badge': 'Queued',
  'wear.goals': 'Goals & Targets',
  'wear.goal_calories': 'Calorie Target',
  'wear.goal_active_min': 'Active Min / Day',
  'wear.goal_steps': 'Step Target',
  'wear.goal_workouts_week': 'Workouts / Week',
  'wear.goal_target_weight': 'Target Weight',
  'wear.goals_empty': 'Set your goals on the phone app to track progress.',
  'wear.insights': 'Insights & Alerts',
  'wear.insights_empty': 'No new insights yet. Keep moving!',
  'wear.alerts': 'Health Alerts',
  'wear.no_alerts': 'All vitals look normal.',
  'wear.settings_notifications': 'Notifications',
  'wear.settings_notify_workout': 'Workout Reminders',
  'wear.settings_notify_health': 'Health Alerts',
  'wear.settings_notify_insights': 'Weekly Insights',
  'wear.settings_quiet_hours': 'Quiet Hours',
  'wear.settings_account_profile': 'Account & Profile',
  'wear.settings_profile_summary': 'Body Profile',
  'wear.settings_height': 'Height',
  'wear.settings_goal': 'Goal',
  'wear.settings_activity_level': 'Activity Level',
  'wear.settings_health_data': 'Health & Data',
  'wear.settings_clear_cache': 'Clear Cache',
  'wear.settings_cache_cleared': 'Local cache cleared.',
  'wear.settings_privacy_security': 'Privacy & Security',
  'wear.settings_active_sessions': 'Active Device Sessions',
  'wear.settings_no_sessions': 'No active sessions.',
  'wear.settings_privacy_summary':
      'Data syncs only to your own FitSense account with idempotent keys.',
  'wear.settings_help_about': 'Help & About',
  'wear.settings_app_version': 'App Version',
  'wear.settings_licenses': 'Open-Source Licenses',
  'wear.settings_licenses_count': '{count} package licenses',
  'wear.settings_appearance': 'OLED Display',
  'wear.settings_appearance_desc':
      'Battery-saving dark mode is active automatically on watch.',
  'wear.settings_diagnostics': 'Device Diagnostics',
  'wear.settings_faq_tip':
      'Tap the activity rings to refresh data, or use Pairing Code if your phone is not linked yet.',
  'wear.outdoor_gps': 'Outdoor GPS',
};

extension WearText on AppLocalizations {
  String get wearToday => _text('wear.today', _wearId, _wearEn);
  String get wearActiveMinutes =>
      _text('wear.active_minutes', _wearId, _wearEn);
  String get wearCalories => _text('wear.calories', _wearId, _wearEn);
  String get wearHeartRate => _text('wear.heart_rate', _wearId, _wearEn);
  String get wearStreak => _text('wear.streak', _wearId, _wearEn);
  String get wearDays => _text('wear.days', _wearId, _wearEn);
  String wearDaysCount(int count) =>
      '$count ${count == 1 ? _text('wear.day_singular', _wearId, _wearEn) : wearDays}';
  String get wearStartWorkout => _text('wear.start_workout', _wearId, _wearEn);
  String get wearMeasureHr => _text('wear.measure_hr', _wearId, _wearEn);
  String get wearBodyHealth => _text('wear.body_health', _wearId, _wearEn);
  String get wearSettings => _text('wear.settings', _wearId, _wearEn);
  String get wearChooseWorkout =>
      _text('wear.choose_workout', _wearId, _wearEn);
  String get wearPaused => _text('wear.paused', _wearId, _wearEn);
  String get wearResume => _text('wear.resume', _wearId, _wearEn);
  String get wearPause => _text('wear.pause', _wearId, _wearEn);
  String get wearFinish => _text('wear.finish', _wearId, _wearEn);
  String get wearSave => _text('wear.save', _wearId, _wearEn);
  String get wearDiscard => _text('wear.discard', _wearId, _wearEn);
  String get wearCancel => _text('wear.cancel', _wearId, _wearEn);
  String get wearConfirmFinish =>
      _text('wear.confirm_finish', _wearId, _wearEn);
  String get wearConfirmDiscard =>
      _text('wear.confirm_discard', _wearId, _wearEn);
  String get wearWorkoutSummary =>
      _text('wear.workout_summary', _wearId, _wearEn);
  String get wearWorkoutTooShort =>
      _text('wear.workout_too_short', _wearId, _wearEn);
  String get wearWorkoutSaved => _text('wear.workout_saved', _wearId, _wearEn);
  String get wearWorkoutQueued =>
      _text('wear.workout_queued', _wearId, _wearEn);
  String get wearWorkoutSaveFailed =>
      _text('wear.workout_save_failed', _wearId, _wearEn);
  String get wearDuration => _text('wear.duration', _wearId, _wearEn);
  String get wearDistance => _text('wear.distance', _wearId, _wearEn);
  String get wearSteps => _text('wear.steps', _wearId, _wearEn);
  String get wearAvgBpm => _text('wear.avg_bpm', _wearId, _wearEn);
  String get wearHrSearching => _text('wear.hr_searching', _wearId, _wearEn);
  String get wearHrMeasuring => _text('wear.hr_measuring', _wearId, _wearEn);
  String get wearHrHoldStill => _text('wear.hr_hold_still', _wearId, _wearEn);
  String get wearHrPermissionNeeded =>
      _text('wear.hr_permission_needed', _wearId, _wearEn);
  String get wearHrAllow => _text('wear.hr_allow', _wearId, _wearEn);
  String get wearHrUnsupported =>
      _text('wear.hr_unsupported', _wearId, _wearEn);
  String get wearHrSaved => _text('wear.hr_saved', _wearId, _wearEn);
  String get wearHrInvalid => _text('wear.hr_invalid', _wearId, _wearEn);
  String get wearHrZoneLow => _text('wear.hr_zone_low', _wearId, _wearEn);
  String get wearHrZoneNormal => _text('wear.hr_zone_normal', _wearId, _wearEn);
  String get wearHrZoneHigh => _text('wear.hr_zone_high', _wearId, _wearEn);
  String get wearHrZoneEmergency =>
      _text('wear.hr_zone_emergency', _wearId, _wearEn);
  String get wearMedicalDisclaimer =>
      _text('wear.medical_disclaimer', _wearId, _wearEn);
  String get wearSleep => _text('wear.sleep', _wearId, _wearEn);
  String get wearSpo2 => _text('wear.spo2', _wearId, _wearEn);
  String get wearWeight => _text('wear.weight', _wearId, _wearEn);
  String get wearBmi => _text('wear.bmi', _wearId, _wearEn);
  String get wearHealthRefresh =>
      _text('wear.health_refresh', _wearId, _wearEn);
  String get wearHealthSend => _text('wear.health_send', _wearId, _wearEn);
  String get wearHealthUnavailable =>
      _text('wear.health_unavailable', _wearId, _wearEn);
  String get wearHealthEmpty => _text('wear.health_empty', _wearId, _wearEn);
  String get wearSyncNow => _text('wear.sync_now', _wearId, _wearEn);
  String wearSyncPending(int count) => _format(
    _text('wear.sync_pending', _wearId, _wearEn),
    {'count': '$count'},
  );
  String get wearSyncDone => _text('wear.sync_done', _wearId, _wearEn);
  String get wearSyncNeedLogin =>
      _text('wear.sync_need_login', _wearId, _wearEn);
  String wearSyncResult(int count) => _format(
    _text('wear.sync_result', _wearId, _wearEn),
    {'count': '$count'},
  );
  String get wearAccount => _text('wear.account', _wearId, _wearEn);
  String get wearSignIn => _text('wear.sign_in', _wearId, _wearEn);
  String get wearSignOut => _text('wear.sign_out', _wearId, _wearEn);
  String get wearSignedOutHint =>
      _text('wear.signed_out_hint', _wearId, _wearEn);
  String get wearLanguage => _text('wear.language', _wearId, _wearEn);
  String get wearDevice => _text('wear.device', _wearId, _wearEn);
  String get wearWatchMode => _text('wear.watch_mode', _wearId, _wearEn);
  String get wearRoundScreen => _text('wear.round_screen', _wearId, _wearEn);
  String get wearHrSensor => _text('wear.hr_sensor', _wearId, _wearEn);
  String get wearStepSensor => _text('wear.step_sensor', _wearId, _wearEn);
  String get wearYes => _text('wear.yes', _wearId, _wearEn);
  String get wearNo => _text('wear.no', _wearId, _wearEn);
  String get wearAvailable => _text('wear.available', _wearId, _wearEn);
  String get wearUnavailable => _text('wear.unavailable', _wearId, _wearEn);
  String get wearOfflineHint => _text('wear.offline_hint', _wearId, _wearEn);
  String get wearRingMove => _text('wear.ring_move', _wearId, _wearEn);
  String get wearRingCalories => _text('wear.ring_calories', _wearId, _wearEn);
  String get wearRingSteps => _text('wear.ring_steps', _wearId, _wearEn);
  String get wearSignInUnavailable =>
      _text('wear.sign_in_unavailable', _wearId, _wearEn);
  String get wearContinueLocalMode =>
      _text('wear.continue_local_mode', _wearId, _wearEn);
  String get wearSyncedFromPhone =>
      _text('wear.synced_from_phone', _wearId, _wearEn);
  String get wearWaitingPhoneSync =>
      _text('wear.waiting_phone_sync', _wearId, _wearEn);
  String get wearConnectedDevice =>
      _text('wear.connected_device', _wearId, _wearEn);
  String get wearConnected => _text('wear.connected', _wearId, _wearEn);
  String get wearNotConnected => _text('wear.not_connected', _wearId, _wearEn);
  String get wearSyncFromPhone =>
      _text('wear.sync_from_phone', _wearId, _wearEn);
  String get wearPairHint => _text('wear.pair_hint', _wearId, _wearEn);
  String get wearPhoneAccountHint =>
      _text('wear.phone_account_hint', _wearId, _wearEn);
  String get wearSyncWatchNow =>
      _text('wear.sync_watch_now', _wearId, _wearEn);
  String wearWatchSynced(int count) => _format(
    _text('wear.watch_synced', _wearId, _wearEn),
    {'count': '$count'},
  );
  String get wearLinkWithCode =>
      _text('wear.link_with_code', _wearId, _wearEn);
  String get wearGenerateCode =>
      _text('wear.generate_code', _wearId, _wearEn);
  String get wearPairingCodeTitle =>
      _text('wear.pairing_code_title', _wearId, _wearEn);
  String get wearPairingCodeHint =>
      _text('wear.pairing_code_hint', _wearId, _wearEn);
  String get wearPairingCodeExpires =>
      _text('wear.pairing_code_expires', _wearId, _wearEn);
  String get wearPairingCodeFailed =>
      _text('wear.pairing_code_failed', _wearId, _wearEn);
  String get wearEnterCode => _text('wear.enter_code', _wearId, _wearEn);
  String get wearCodeInvalid => _text('wear.code_invalid', _wearId, _wearEn);
  String get wearLinkSuccess => _text('wear.link_success', _wearId, _wearEn);
  String get wearLinkedDevices =>
      _text('wear.linked_devices', _wearId, _wearEn);
  String get wearLinkedViaCode =>
      _text('wear.linked_via_code', _wearId, _wearEn);
  String get wearUnlink => _text('wear.unlink', _wearId, _wearEn);
  String get wearUnlinked => _text('wear.unlinked', _wearId, _wearEn);
  String get wearNoWatchConnected =>
      _text('wear.no_watch_connected', _wearId, _wearEn);
  String get wearFirebaseAccount =>
      _text('wear.firebase_account', _wearId, _wearEn);
  String get wearSignInPhoneFirst =>
      _text('wear.sign_in_phone_first', _wearId, _wearEn);
  String get wearDeleteDigit => _text('wear.delete_digit', _wearId, _wearEn);
  String get wearConnect => _text('wear.connect', _wearId, _wearEn);
  String get wearSources => _text('wear.sources', _wearId, _wearEn);
  String get wearSourceSensor => _text('wear.source_sensor', _wearId, _wearEn);
  String get wearSourcePhone => _text('wear.source_phone', _wearId, _wearEn);
  String get wearSourceFitSense =>
      _text('wear.source_fitsense', _wearId, _wearEn);
  String get wearSourceHealthConnect =>
      _text('wear.source_health_connect', _wearId, _wearEn);
  String get wearSourceWatchLocal =>
      _text('wear.source_watch_local', _wearId, _wearEn);
  String get wearReadingHealth =>
      _text('wear.reading_health', _wearId, _wearEn);
  String get wearRestingHr => _text('wear.resting_hr', _wearId, _wearEn);
  String get wearHealthSyncHint =>
      _text('wear.health_sync_hint', _wearId, _wearEn);
  String get wearSmartwatchHighlights =>
      _text('wear.smartwatch_highlights', _wearId, _wearEn);
  String get wearHistory => _text('wear.history', _wearId, _wearEn);
  String get wearHistoryEmpty => _text('wear.history_empty', _wearId, _wearEn);
  String get wearHistoryPendingBadge =>
      _text('wear.history_pending_badge', _wearId, _wearEn);
  String get wearGoals => _text('wear.goals', _wearId, _wearEn);
  String get wearGoalCalories =>
      _text('wear.goal_calories', _wearId, _wearEn);
  String get wearGoalActiveMin =>
      _text('wear.goal_active_min', _wearId, _wearEn);
  String get wearGoalSteps => _text('wear.goal_steps', _wearId, _wearEn);
  String get wearGoalWorkoutsWeek =>
      _text('wear.goal_workouts_week', _wearId, _wearEn);
  String get wearGoalTargetWeight =>
      _text('wear.goal_target_weight', _wearId, _wearEn);
  String get wearGoalsEmpty => _text('wear.goals_empty', _wearId, _wearEn);
  String get wearInsights => _text('wear.insights', _wearId, _wearEn);
  String get wearInsightsEmpty =>
      _text('wear.insights_empty', _wearId, _wearEn);
  String get wearAlerts => _text('wear.alerts', _wearId, _wearEn);
  String get wearNoAlerts => _text('wear.no_alerts', _wearId, _wearEn);
  String get wearSettingsNotifications =>
      _text('wear.settings_notifications', _wearId, _wearEn);
  String get wearSettingsNotifyWorkout =>
      _text('wear.settings_notify_workout', _wearId, _wearEn);
  String get wearSettingsNotifyHealth =>
      _text('wear.settings_notify_health', _wearId, _wearEn);
  String get wearSettingsNotifyInsights =>
      _text('wear.settings_notify_insights', _wearId, _wearEn);
  String get wearSettingsQuietHours =>
      _text('wear.settings_quiet_hours', _wearId, _wearEn);
  String get wearSettingsAccountProfile =>
      _text('wear.settings_account_profile', _wearId, _wearEn);
  String get wearSettingsProfileSummary =>
      _text('wear.settings_profile_summary', _wearId, _wearEn);
  String get wearSettingsHeight =>
      _text('wear.settings_height', _wearId, _wearEn);
  String get wearSettingsGoal => _text('wear.settings_goal', _wearId, _wearEn);
  String get wearSettingsActivityLevel =>
      _text('wear.settings_activity_level', _wearId, _wearEn);
  String get wearSettingsHealthData =>
      _text('wear.settings_health_data', _wearId, _wearEn);
  String get wearSettingsClearCache =>
      _text('wear.settings_clear_cache', _wearId, _wearEn);
  String get wearSettingsCacheCleared =>
      _text('wear.settings_cache_cleared', _wearId, _wearEn);
  String get wearSettingsPrivacySecurity =>
      _text('wear.settings_privacy_security', _wearId, _wearEn);
  String get wearSettingsActiveSessions =>
      _text('wear.settings_active_sessions', _wearId, _wearEn);
  String get wearSettingsNoSessions =>
      _text('wear.settings_no_sessions', _wearId, _wearEn);
  String get wearSettingsPrivacySummary =>
      _text('wear.settings_privacy_summary', _wearId, _wearEn);
  String get wearSettingsHelpAbout =>
      _text('wear.settings_help_about', _wearId, _wearEn);
  String get wearSettingsAppVersion =>
      _text('wear.settings_app_version', _wearId, _wearEn);
  String get wearSettingsLicenses =>
      _text('wear.settings_licenses', _wearId, _wearEn);
  String wearSettingsLicensesCount(int count) => _format(
    _text('wear.settings_licenses_count', _wearId, _wearEn),
    {'count': '$count'},
  );
  String get wearSettingsAppearance =>
      _text('wear.settings_appearance', _wearId, _wearEn);
  String get wearSettingsAppearanceDesc =>
      _text('wear.settings_appearance_desc', _wearId, _wearEn);
  String get wearSettingsDiagnostics =>
      _text('wear.settings_diagnostics', _wearId, _wearEn);
  String get wearSettingsFaqTip =>
      _text('wear.settings_faq_tip', _wearId, _wearEn);
  String get wearOutdoorGps => _text('wear.outdoor_gps', _wearId, _wearEn);
}
