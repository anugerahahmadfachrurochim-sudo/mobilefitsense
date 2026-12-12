import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  bool get isIndonesian => locale.languageCode.toLowerCase() == 'id';

  static const delegate = _AppLocalizationsDelegate();
  static const supportedLocales = [Locale('en'), Locale('id')];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('id'));
  }

  String _text(String id, String en) => isIndonesian ? id : en;

  String get appName => 'FitSense';
  String get tagline => 'Move smarter. Feel stronger.';
  String get goodMorning => _text('Selamat pagi,', 'Good morning,');
  String get today => _text('Hari ini', 'Today');
  String get snapshot => _text('Ringkasan hari ini', 'Today’s snapshot');
  String get smallSteps =>
      _text('Langkah kecil,\nmomentum besar.', 'Small steps,\nbig momentum.');
  String activityGoal(int percent) => _text(
    '$percent% dari target aktivitas harianmu',
    '$percent% of your daily activity goal',
  );
  String get yourMetrics => _text('Metrikmu', 'Your metrics');
  String get seeAll => _text('Lihat semua', 'See all');
  String get kcalBurned => _text('kalori terbakar', 'kcal burned');
  String get bpmAverage => _text('rata-rata bpm', 'bpm average');
  String get activeMinutes => _text('menit aktif', 'active minutes');
  String get workouts => _text('latihan', 'workouts');
  String get firstInsight => _text('Insight pertamamu', 'Your first insight');
  String get completeWorkout => _text(
    'Selesaikan latihan untuk membuka rekomendasi personal.',
    'Complete a workout to unlock a personalized recommendation.',
  );
  String get profile => _text('Profil', 'Profile');
  String get menu => _text('Menu', 'Menu');
  String get healthMenu => _text('Kesehatan', 'Health');
  String get trainingMenu => _text('Latihan', 'Training');
  String get accountMenu => _text('Akun', 'Account');
  String get appearance => _text('Tampilan', 'Appearance');
  String get appearanceDescription => _text(
    'Pilih tampilan FitSense di perangkat ini.',
    'Choose how FitSense looks on this device.',
  );
  String get followSystem => _text(
    'Mengikuti tema ponsel secara otomatis',
    'Automatically follows your phone theme',
  );
  String get system => 'System';
  String get light => 'Light';
  String get night => 'Night';
  String get yourWorkouts => _text('Latihanmu', 'Your workouts');
  String get plansSessions => _text(
    'Rencana dan sesi latihan akan tersedia di sini.',
    'Plans and sessions will live here.',
  );
  String get yourProgress => _text('Progresmu', 'Your progress');
  String get logActivity => _text(
    'Catat aktivitas untuk melihat progres dari waktu ke waktu.',
    'Log activity to see your progress over time.',
  );
  String get googleAccount => _text('Akun Google', 'Google account');
  String get language => _text('Bahasa', 'Language');
  String get english => 'English';
  String get indonesian => 'Bahasa Indonesia';
  String get units => _text('Satuan', 'Units');
  String get metric => 'Metric';
  String get imperial => 'Imperial';

  String get completeProfile => _text('Lengkapi profil', 'Complete profile');
  String get tellUsAboutYou =>
      _text('Ceritakan tentangmu', 'Tell us about you');
  String get profileSubtitle => _text(
    'Data ini digunakan untuk personalisasi rekomendasi FitSense.',
    'This data helps personalize your FitSense recommendations.',
  );
  String get firstName => _text('Nama depan', 'First name');
  String get middleName =>
      _text('Nama tengah (opsional)', 'Middle name (optional)');
  String get lastName => _text('Nama belakang', 'Last name');
  String get generatedFullName =>
      _text('Nama lengkap otomatis', 'Generated full name');
  String get fullNameAuto => _text(
    'Nama lengkap akan dibuat otomatis',
    'Full name will be generated automatically',
  );
  String get username => _text('Username', 'Username');
  String get birthPlace => _text('Tempat lahir', 'Birth place');
  String get birthDate => _text('Tanggal lahir', 'Birth date');
  String get gender => _text('Gender', 'Gender');
  String get height => _text('Tinggi (cm)', 'Height (cm)');
  String get weight => _text('Berat (kg)', 'Weight (kg)');
  String get activityLevel => _text('Level aktivitas', 'Activity level');
  String get fitnessGoal => _text('Tujuan fitness', 'Fitness goal');
  String get bioOptional => _text('Bio (opsional)', 'Bio (optional)');
  String get saveContinue => _text('Simpan dan lanjutkan', 'Save and continue');
  String get chooseBirthDate => _text(
    'Pilih tanggal lahir terlebih dahulu.',
    'Choose your birth date first.',
  );
  String get saveFailed => _text(
    'Data gagal disimpan. Coba lagi.',
    'We could not save your data. Try again.',
  );
  String get required => _text('Wajib diisi', 'Required');
  String get usernameNoSpace => _text(
    'Username tidak boleh memiliki spasi',
    'Username cannot contain spaces',
  );
  String get male => _text('Laki-laki', 'Male');
  String get female => _text('Perempuan', 'Female');
  String get other => _text('Lainnya', 'Other');
  String get sedentary => _text('Sedentari', 'Sedentary');
  String get lowActivity => _text('Ringan', 'Light');
  String get moderate => _text('Sedang', 'Moderate');
  String get active => _text('Aktif', 'Active');
  String get extreme => _text('Sangat aktif', 'Extreme');
  String get loseWeight => _text('Menurunkan berat badan', 'Lose weight');
  String get maintain => _text('Mempertahankan', 'Maintain');
  String get buildMuscle => _text('Membangun otot', 'Build muscle');
  String get endurance => _text('Meningkatkan endurance', 'Improve endurance');

  String get onboardingTitle =>
      _text('Fitness yang memahami dirimu.', 'Fitness that understands you.');
  String get onboardingSubtitle => _text(
    'Bangun kebiasaan yang terasa personal, terukur, dan berkelanjutan.',
    'Build habits that feel personal, measurable, and sustainable.',
  );
  String get continueWithGoogle =>
      _text('Lanjut dengan Google', 'Continue with Google');
  String get dataPrivate => _text(
    'Data kamu tetap privat dan aman.',
    'Your data stays private and secure.',
  );
  String get authTitle => _text('Selamat datang kembali', 'Welcome back');
  String get authSubtitle => _text(
    'Masuk untuk melanjutkan perjalanan fitness-mu.',
    'Sign in to continue your fitness journey.',
  );
  String get connecting => _text('Menghubungkan...', 'Connecting...');
  String get termsNotice => _text(
    'Dengan melanjutkan, kamu menyetujui Terms dan Privacy Policy kami.',
    'By continuing, you agree to our Terms and Privacy Policy.',
  );
  String get googleAccountUnavailable => _text(
    'Akun Google tidak dapat dibaca.',
    'Your Google account could not be read.',
  );
  String get loginFailed => _text(
    'Login gagal. Silakan coba lagi.',
    'Login failed. Please try again.',
  );
  String get loginNetworkFailed => _text(
    'Login gagal. Periksa koneksi internet kamu.',
    'Login failed. Check your internet connection.',
  );

  String get themeSystem => system;
  String get themeLight => light;
  String get themeNight => night;

  String get nextWorkout => _text('Latihan berikutnya', 'Next workout');
  String get fullBodyStrength => 'Full Body Strength';
  String get warmup => _text('Pemanasan', 'Warm-up');
  String get strength => _text('Kekuatan', 'Strength');
  String get minutes => _text('menit', 'min');
  String get startWorkout => _text('Mulai latihan', 'Start workout');
  String get exercises => _text('Gerakan', 'Exercises');
  String get viewPlan => _text('Lihat rencana', 'View plan');
  String get progressSummary => _text('Ringkasan progres', 'Progress summary');
  String get thisWeek => _text('Minggu ini', 'This week');
  String get consistency => _text('Konsistensi', 'Consistency');
  String get completed => _text('Selesai', 'Completed');
  String get calories => _text('Kalori', 'Calories');
  String get activeDays => _text('Hari aktif', 'Active days');
  String get weeklyActivity => _text('Aktivitas mingguan', 'Weekly activity');
  String get keepGoing => _text(
    'Pertahankan ritmemu. Konsistensi mengalahkan intensitas sesaat.',
    'Keep your rhythm. Consistency beats occasional intensity.',
  );
  String get activity => _text('Aktivitas', 'Activity');
  String get chooseSport => _text('Pilih olahraga', 'Choose a sport');
  String get jogging => _text('Joging', 'Jogging');
  String get fitness => 'Fitness';
  String get gym => 'Gym';
  String get homeWorkout => _text('Workout di rumah', 'Home workout');
  String get startSport => _text('Mulai olahraga', 'Start sport');
  String get startActivity => _text('Mulai aktivitas', 'Start activity');
  String get liveGpsFeature =>
      _text('GPS live dan pelacakan rute', 'Live GPS and route tracking');
  String get openStreetMapFeature =>
      _text('Peta OpenStreetMap gratis', 'Free OpenStreetMap map');
  String get routeLineFeature => _text(
    'Garis rute yang sudah dilewati',
    'Line for the route already covered',
  );
  String get distanceMeters => _text('meter', 'meters');
  String get distanceKilometers => _text('kilometer', 'kilometers');
  String get averageSpeed => _text('Kecepatan rata-rata', 'Average speed');
  String get maxSpeed => _text('Kecepatan maks', 'Max speed');
  String get mlIntensity => _text('Intensitas ML', 'ML intensity');
  String get mlScore => _text('Skor', 'Score');
  String get mlConfidence => _text('Keyakinan', 'Confidence');
  String get intensityHigh => _text('Tinggi', 'High');
  String get intensityModerate => _text('Sedang', 'Moderate');
  String get intensityLight => _text('Ringan', 'Light');
  String get recommendationHydrateRecover => _text(
    'Pertahankan hidrasi dan lakukan pemulihan setelah aktivitas.',
    'Stay hydrated and recover after the activity.',
  );
  String get recommendationIncreaseGradually => _text(
    'Tingkatkan durasi secara bertahap sesuai kemampuan.',
    'Increase duration gradually according to your ability.',
  );
  String get gpsSearching =>
      _text('Mencari sinyal GPS...', 'Searching for GPS signal...');
  String get gpsReady => _text('GPS aktif', 'GPS active');
  String get gpsPermissionDenied =>
      _text('Izin lokasi ditolak.', 'Location permission denied.');
  String get gpsServiceDisabled =>
      _text('Layanan lokasi tidak aktif.', 'Location service is disabled.');
  String get gpsUnavailable => _text('GPS tidak tersedia.', 'GPS unavailable.');
  String get activitySaved => _text('Aktivitas tersimpan.', 'Activity saved.');
  String get activitySaveFailed =>
      _text('Gagal menyimpan aktivitas.', 'Failed to save activity.');
  String get stravaLikeActivity =>
      _text('Aktivitas seperti Strava', 'Strava-style activity');
  String get distance => _text('Jarak', 'Distance');
  String get pace => 'Pace';
  String get speed => _text('Kecepatan', 'Speed');
  String get elevation => _text('Elevasi', 'Elevation');
  String get pause => _text('Jeda', 'Pause');
  String get resume => _text('Lanjutkan', 'Resume');
  String get finish => _text('Selesai', 'Finish');
  String get addActivity => _text('Tambah aktivitas', 'Add activity');
  String get recentActivity => _text('Aktivitas terbaru', 'Recent activity');
  String activityToday(int minutes) =>
      _text('Hari ini • $minutes menit', 'Today • $minutes min');
  String activityAverage(int bpm) =>
      _text('Rata-rata • $bpm bpm', 'Average • $bpm bpm');
  String get walking => _text('Jalan kaki', 'Walking');
  String get running => _text('Lari', 'Running');
  String get cycling => _text('Bersepeda', 'Cycling');
  String get duration => _text('Durasi', 'Duration');
  String get heartRate => _text('Denyut jantung', 'Heart rate');
  String get noActivity => _text(
    'Belum ada aktivitas yang dicatat.',
    'No activity has been logged yet.',
  );
  String get personalInsights => _text('Insight personal', 'Personal insights');
  String get recoveryCheckIn => 'Recovery check-in';
  String get viewDetail => _text('Lihat detail', 'View detail');
  String get insightDisclaimer => _text(
    'Bukan diagnosis medis. Gunakan sebagai panduan kebiasaan.',
    'Not a medical diagnosis. Use this as a habit guide.',
  );
  String get workoutDetail => _text('Detail latihan', 'Workout details');
  String get bodyweightSquat => 'Bodyweight Squat';
  String get dumbbellPress => 'Dumbbell Press';
  String get mountainClimbers => 'Mountain Climbers';
  String exerciseSetsReps(int sets, int reps) =>
      _text('$sets set • $reps repetisi', '$sets sets • $reps reps');
  String exerciseSetsSeconds(int sets, int seconds) =>
      _text('$sets set • $seconds detik', '$sets sets • $seconds sec');
  String get markComplete => _text('Tandai selesai', 'Mark complete');
  String get completedExercise => _text('Selesai', 'Completed');
  String get logActivityTitle => _text('Catat aktivitas', 'Log activity');
  String get activityType => _text('Jenis aktivitas', 'Activity type');
  String get saveActivity => _text('Simpan aktivitas', 'Save activity');
  String get selectActivity => _text('Pilih aktivitas', 'Select activity');
  String get date => _text('Tanggal', 'Date');
  String get durationMinutes => _text('Durasi (menit)', 'Duration (minutes)');
  String get caloriesBurned => _text('Kalori terbakar', 'Calories burned');
  String get optionalNotes => _text('Catatan (opsional)', 'Notes (optional)');
  String get cancel => _text('Batal', 'Cancel');
  String get accountInformation =>
      _text('Informasi akun', 'Account information');
  String get settings => _text('Pengaturan', 'Settings');
  String get editProfile => _text('Edit profil', 'Edit profile');
  String get saveChanges => _text('Simpan perubahan', 'Save changes');
  String get save => _text('Simpan', 'Save');
  String get signOut => _text('Keluar', 'Sign out');
  String get confirmSignOut => _text(
    'Apakah kamu yakin ingin keluar dari akun ini?',
    'Are you sure you want to sign out?',
  );
  String get profileUpdated =>
      _text('Profil berhasil diperbarui.', 'Profile updated.');
  String get fillRequired =>
      _text('Field ini wajib diisi.', 'This field is required.');
  String get chooseGender => _text('Pilih gender', 'Choose gender');
  String get profilePreferences =>
      _text('Preferensi profil', 'Profile preferences');
  String get notifications => _text('Notifikasi', 'Notifications');
  String get privacy => _text('Privasi dan keamanan', 'Privacy and security');
  String get helpCenter => _text('Pusat bantuan', 'Help center');
  String get settingsSubtitle => _text(
    'Akun, notifikasi, privasi, dan bantuan',
    'Account, notifications, privacy, and help',
  );
  String get settingsMenu => _text('Semua pengaturan', 'All settings');
  String get settingsEditProfileSubtitle => _text(
    'Ubah nama, bio, dan data tubuh',
    'Change name, bio, and body data',
  );
  String get settingsNotifyWorkout =>
      _text('Pengingat latihan', 'Workout reminders');
  String get settingsNotifyWorkoutSubtitle => _text(
    'Ingatkan sesi latihan dan istirahat.',
    'Remind you about sessions and rest.',
  );
  String get settingsNotifyHealth =>
      _text('Peringatan kesehatan', 'Health alerts');
  String get settingsNotifyHealthSubtitle => _text(
    'Hasil pengukuran dan tanda yang perlu ditinjau.',
    'Measurement results and signs worth reviewing.',
  );
  String get settingsNotifyInsights =>
      _text('Insight mingguan', 'Weekly insights');
  String get settingsNotifyInsightsSubtitle =>
      _text('Ringkasan progres setiap minggu.', 'A weekly progress summary.');
  String get settingsNotifyMarketing =>
      _text('Promosi dan produk', 'Promotions and product news');
  String get settingsNotifyMarketingSubtitle =>
      _text('Tips dan informasi fitur baru.', 'Tips and new feature updates.');
  String get settingsLocation => _text('Izin lokasi', 'Location permissions');
  String get settingsLocationSubtitle => _text(
    'Kelola akses GPS untuk pelacakan aktivitas.',
    'Manage GPS access for activity tracking.',
  );
  String get settingsPrivacyPolicy =>
      _text('Kebijakan privasi', 'Privacy policy');
  String get settingsPrivacyBody => _text(
    'FitSense menyimpan data kesehatan hanya untuk akun Anda. Data dikirim melalui koneksi terenkripsi, disimpan untuk menjalankan fitur, dan dapat diekspor atau dihapus. Hasil kesehatan bersifat skrining, bukan diagnosis medis.',
    'FitSense stores health data only for your account. Data travels over encrypted connections, is kept to run the features, and can be exported or deleted. Health results are screening, not a medical diagnosis.',
  );
  String get settingsTerms => _text('Syarat & ketentuan', 'Terms of service');
  String get settingsTermsBody => _text(
    'FitSense adalah alat bantu kebugaran dan skrining edukatif. Aplikasi tidak menggantikan tenaga kesehatan profesional. Gunakan sesuai kemampuan Anda dan hentikan aktivitas bila merasa nyeri atau sakit.',
    'FitSense is a fitness and educational screening aid. It does not replace professional healthcare. Use it within your ability and stop exercising if you feel pain or unwell.',
  );
  String get settingsExportData => _text('Ekspor data', 'Export data');
  String get settingsExportDataSubtitle => _text(
    'Minta salinan data akun Anda.',
    'Request a copy of your account data.',
  );
  String get settingsExportDataBody => _text(
    'Permintaan ekspor akan diproses lewat dukungan. Hubungi support@fitsense.app dari email akun Anda.',
    'Export requests are handled through support. Contact support@fitsense.app from your account email.',
  );
  String get settingsDeleteAccount => _text('Hapus akun', 'Delete account');
  String get settingsDeleteAccountSubtitle => _text(
    'Hapus akun dan data terkait secara permanen.',
    'Permanently remove your account and related data.',
  );
  String get settingsDeleteAccountConfirm => _text(
    'Hapus akun ini permanen? Tindakan ini tidak bisa dibatalkan.',
    'Delete this account permanently? This cannot be undone.',
  );
  String get settingsDeleteAccountFailed => _text(
    'Akun belum bisa dihapus. Masuk ulang lalu coba lagi, atau hubungi dukungan.',
    'The account could not be deleted. Sign in again and retry, or contact support.',
  );
  String get settingsDeleteAccountSuccess =>
      _text('Akun berhasil dihapus.', 'Account deleted.');
  String get settingsSupportAndAbout =>
      _text('Bantuan & tentang', 'Support & about');
  String get settingsHelpCenterBody => _text(
    'Butuh bantuan? Kirim pertanyaan ke support@fitsense.app dan kami akan membantu.',
    'Need help? Email support@fitsense.app and we will help.',
  );
  String get settingsLicenses =>
      _text('Lisensi open source', 'Open source licenses');
  String get settingsVersion => _text('Versi aplikasi', 'App version');
  String get settingsAboutBody => _text(
    'FitSense membantu Anda berolahraga, memantau tanda vital, dan memahami data tubuh dengan penjelasan yang jelas.',
    'FitSense helps you exercise, track vital signs, and understand your body data with clear explanations.',
  );
  String get settingsNotificationPreference => _text(
    'Preferensi notifikasi disimpan di perangkat ini.',
    'Notification preferences are saved on this device.',
  );
  String get email => 'Email';
  String get profileDetails => _text('Detail profil', 'Profile details');
  String get noProfileData => _text(
    'Lengkapi profil untuk mendapatkan rekomendasi yang lebih personal.',
    'Complete your profile to get more personal recommendations.',
  );
  String get healthSummary => _text('Ringkasan kesehatan', 'Health summary');
  String get restingHeartRate =>
      _text('Denyut nadi istirahat', 'Resting heart rate');
  String get lastMeasured => _text('Terakhir diukur', 'Last measured');
  String get healthSource => _text('Sumber data', 'Data source');
  String get readingsCount => _text('Jumlah pengukuran', 'Readings');
  String get noHealthData =>
      _text('Belum ada data kesehatan', 'No health data yet');
  String get noHealthDataMessage => _text(
    'Catat pengukuran pertama untuk melihat tren jantungmu.',
    'Log your first measurement to see your heart trends.',
  );
  String get addMeasurement => _text('Catat pengukuran', 'Log measurement');
  String get saveMeasurement => _text('Simpan pengukuran', 'Save measurement');
  String get measurementSaved =>
      _text('Pengukuran tersimpan', 'Measurement saved');
  String get healthAlerts => _text('Peringatan kesehatan', 'Health alerts');
  String get noHealthAlerts =>
      _text('Tidak ada peringatan aktif', 'No active alerts');
  String get noHealthAlertsMessage => _text(
    'Backend belum menemukan pola yang perlu perhatian.',
    'No patterns need attention yet.',
  );
  String get sleepMinutesLabel => _text('Tidur (menit)', 'Sleep (minutes)');
  String get homeLoadFailedTitle =>
      _text('Gagal memuat beranda', 'Could not load home');
  String get loadFailedTitle =>
      _text('Gagal memuat data', 'Could not load data');
  String get loadFailedMessage => _text(
    'Periksa koneksi internetmu, lalu coba lagi.',
    'Check your connection and try again.',
  );
  String get retry => _text('Coba lagi', 'Retry');
  String get invalidNumber =>
      _text('Masukkan angka yang valid', 'Enter a valid number');
  String get healthAndHeart => _text('Kesehatan & jantung', 'Health & heart');
  String get heartRateDetail =>
      _text('Detail denyut nadi', 'Heart rate detail');
  String get staleHealthData =>
      _text('Data mungkin tidak terbaru', 'Data may be stale');
  String get offlineCachedData => _text(
    'Menampilkan data tersimpan. Periksa koneksi internetmu.',
    'Showing saved data. Check your connection.',
  );
  String pendingSyncWrites(int count) => _text(
    '$count perubahan menunggu sinkronisasi.',
    '$count change${count == 1 ? '' : 's'} waiting to sync.',
  );
  String get measurementQueued => _text(
    'Pengukuran disimpan dan akan dikirim saat online.',
    'Measurement saved and will sync when you are online.',
  );
  String get changesQueued => _text(
    'Perubahan disimpan dan akan dikirim saat online.',
    'Changes saved and will sync when you are online.',
  );
  String get viewHeartRate => _text('Lihat denyut nadi', 'View heart rate');
  String get minHeartRateLabel => _text('Denyut minimum', 'Minimum heart rate');
  String get maxHeartRateLabel =>
      _text('Denyut maksimum', 'Maximum heart rate');

  // Health intelligence
  String get healthIntelligence =>
      _text('Kecerdasan kesehatan', 'Health intelligence');
  String get healthAssessment =>
      _text('Penilaian kesehatan', 'Health assessment');
  String get healthAssessmentSubtitle => _text(
    'Prediksi risiko, organ, dan tanda vital dari data tubuhmu.',
    'Risk, organ, and vital-sign screening from your body data.',
  );
  String get symptomChecker => _text('Pemeriksa gejala', 'Symptom checker');
  String get symptomCheckerSubtitle => _text(
    'Pilih gejala untuk melihat kemungkinan kondisi dan organ terkait.',
    'Pick symptoms to see possible conditions and affected organs.',
  );
  String symptomsCount(int count) =>
      _text('$count gejala', '$count symptom${count == 1 ? '' : 's'}');
  String get bodyComposition => _text('Komposisi tubuh', 'Body composition');
  String get bodyMetrics => _text('Data tubuh', 'Body metrics');
  String get bodyMetricsSubtitle => _text(
    'Berat, lemak tubuh, massa otot, dan lingkar pinggang.',
    'Weight, body fat, muscle mass, and waist.',
  );
  String get stravaSubtitle => _text(
    'Hubungkan dan sinkronkan aktivitas Strava.',
    'Connect and sync Strava activities.',
  );
  String get trainingAndHealth =>
      _text('Latihan & kesehatan', 'Training & health');
  String get bmiLabel => 'BMI';
  String get idealWeightLabel => _text('Berat ideal', 'Ideal weight');
  String get heartRateLabel =>
      _text('Detak jantung & nadi', 'Heart rate & pulse');
  String get bloodPressureLabel => _text('Tekanan darah', 'Blood pressure');
  String get bloodGlucoseLabel => _text('Gula darah', 'Blood glucose');
  String get oxygenSaturationLabel =>
      _text('Saturasi oksigen', 'Oxygen saturation');
  String get bodyTemperatureLabel => _text('Suhu tubuh', 'Body temperature');
  String heartRateDetailValue(int? resting, int? max) => _text(
    'istirahat ${resting ?? '-'} bpm · maks ${max ?? '-'}',
    'resting ${resting ?? '-'} bpm · max ${max ?? '-'}',
  );
  String percentValue(int value) => '$value%';
  String get useActivityForSports => _text(
    'Gunakan fitur Aktivitas untuk olahraga.',
    'Use the Activity feature for sports tracking.',
  );
  String get bodySystemSignals =>
      _text('Sinyal sistem tubuh', 'Body-system signals');
  String get riskPrediction => _text('Prediksi risiko', 'Risk prediction');
  String get cardiovascularRisk =>
      _text('Risiko kardiovaskular', 'Cardiovascular risk');
  String get diabetesRisk => _text('Risiko diabetes', 'Diabetes risk');
  String get organSystems => _text('Sistem organ', 'Organ systems');
  String get recommendations => _text('Rekomendasi', 'Recommendations');
  String get contributingFactors =>
      _text('Faktor yang memengaruhi', 'Contributing factors');
  String get notMeasuredYet => _text('Belum diukur', 'Not measured yet');
  String get riskLow => _text('Rendah', 'Low');
  String get riskModerate => _text('Sedang', 'Moderate');
  String get riskHigh => _text('Tinggi', 'High');
  String get riskVeryHigh => _text('Sangat tinggi', 'Very high');
  String get statusGood => _text('Baik', 'Good');
  String get statusAttention => _text('Perlu perhatian', 'Needs attention');
  String get statusWarning => _text('Peringatan', 'Warning');
  String get selectSymptoms =>
      _text('Pilih gejala yang kamu rasakan', 'Select the symptoms you feel');
  String get severity => _text('Tingkat keparahan', 'Severity');
  String get severityMild => _text('Ringan', 'Mild');
  String get severityModerate => _text('Sedang', 'Moderate');
  String get severitySevere => _text('Berat', 'Severe');
  String get durationDays => _text('Sudah berapa hari?', 'How many days?');
  String get analyzeSymptoms => _text('Analisis gejala', 'Analyze symptoms');
  String get possibleConditions =>
      _text('Kemungkinan kondisi', 'Possible conditions');
  String get redFlags => _text('Tanda bahaya', 'Red flags');
  String get affectedBodySystems =>
      _text('Bagian tubuh terkait', 'Affected body systems');
  String get urgencyEmergency =>
      _text('Segera cari bantuan darurat', 'Seek emergency help now');
  String get urgencyUrgent =>
      _text('Periksa ke dokter hari ini', 'See a doctor today');
  String get urgencyConsult =>
      _text('Jadwalkan konsultasi dokter', 'Schedule a doctor visit');
  String get urgencySelfCare =>
      _text('Istirahat & pantau di rumah', 'Rest and monitor at home');
  String get selectAtLeastOneSymptom =>
      _text('Pilih minimal satu gejala.', 'Select at least one symptom.');
  String get matchingPercent => _text('Kecocokan', 'Match');
  String get medicalDisclaimer => _text(
    'Bukan diagnosis medis. Selalu konsultasikan dengan tenaga kesehatan profesional.',
    'Not a medical diagnosis. Always consult a healthcare professional.',
  );
  String get intelligenceDataQuality => _text('Kualitas data', 'Data quality');
  String get intelligenceConfidence => _text('Tingkat keyakinan', 'Confidence');
  String get intelligenceSource =>
      _text('Sumber pengukuran', 'Measurement source');
  String get intelligenceLimitations =>
      _text('Batasan hasil', 'Result limitations');
  String get intelligenceInsufficientData => _text(
    'Data belum cukup untuk menghasilkan analisis yang andal.',
    'There is not enough data for a reliable analysis.',
  );
  String get intelligenceStaleData => _text(
    'Data sudah lama dan mungkin tidak mewakili kondisi saat ini.',
    'The data is stale and may not represent the current condition.',
  );

  // Intelligence status, quality, and vitals
  String get intelligenceFitness => _text('Fitness', 'Fitness');
  String get intelligenceGym => _text('Gym', 'Gym');
  String get intelligenceHomeWorkout =>
      _text('Workout di rumah', 'Home workout');
  String get intelligenceStatusOk => _text('Berhasil dianalisis', 'Analyzed');
  String get intelligenceStatusInsufficient =>
      _text('Data belum cukup', 'Insufficient data');
  String get intelligenceStatusStale => _text('Data lama', 'Stale data');
  String get intelligenceStatusInvalid =>
      _text('Data tidak valid', 'Invalid data');
  String get intelligenceStatusError =>
      _text('Terjadi kesalahan', 'Something went wrong');
  String get qualityHigh => _text('Tinggi', 'High');
  String get qualityMedium => _text('Sedang', 'Medium');
  String get qualityLow => _text('Rendah', 'Low');
  String get qualityInsufficient => _text('Tidak cukup', 'Insufficient');
  String get vitalHeartRate => _text('Denyut jantung', 'Heart rate');
  String get vitalRestingHeartRate =>
      _text('Denyut istirahat', 'Resting heart rate');
  String get vitalPulseRate => _text('Denyut nadi', 'Pulse rate');
  String get vitalBloodPressure => _text('Tekanan darah', 'Blood pressure');
  String get vitalOxygenSaturation =>
      _text('Saturasi oksigen', 'Oxygen saturation');
  String get vitalBodyTemperature => _text('Suhu tubuh', 'Body temperature');
  String get vitalFastingGlucose =>
      _text('Gula darah puasa', 'Fasting glucose');
  String get vitalHba1c => 'HbA1c';
  String get vitalTotalCholesterol =>
      _text('Kolesterol total', 'Total cholesterol');
  String get vitalHemoglobin => 'Hemoglobin';
  String get bandLow => _text('Rendah', 'Low');
  String get bandNormal => 'Normal';
  String get bandElevated => _text('Meningkat', 'Elevated');
  String get bandHigh => _text('Tinggi', 'High');
  String get bandCritical => _text('Kritis', 'Critical');
  String get bandBorderline => _text('Batas bawah', 'Borderline');
  String get bandFever => _text('Demam', 'Fever');
  String get bandHighFever => _text('Demam tinggi', 'High fever');
  String get bandPrediabetes => 'Prediabetes';
  String get bandVeryHigh => _text('Sangat tinggi', 'Very high');
  String get bandHypotension =>
      _text('Tekanan darah rendah', 'Low blood pressure');
  String get bandStage1 => _text('Hipertensi tahap 1', 'Hypertension stage 1');
  String get bandStage2 => _text('Hipertensi tahap 2', 'Hypertension stage 2');
  String get bandCrisis => _text('Krisis hipertensi', 'Hypertensive crisis');
  String get bmiUnderweight => _text('Berat badan kurang', 'Underweight');
  String get bmiIdeal => _text('Berat badan ideal', 'Healthy weight');
  String get bmiOverweight => _text('Berat badan berlebih', 'Overweight');
  String get bmiObese => _text('Obesitas', 'Obese');
  String get symptomRiskEmergency => _text('Darurat', 'Emergency');
  String get symptomRiskUrgent => _text('Perlu segera', 'Urgent');
  String get symptomRiskElevated => _text('Perlu perhatian', 'Needs attention');
  String get symptomRiskLow => _text('Rendah', 'Low');
  String get symptomRiskUnknown => _text('Belum diketahui', 'Unknown');
  String get safetyEmergency => _text(
    'Ada tanda bahaya. Segera cari bantuan darurat.',
    'A danger sign is present. Seek emergency help now.',
  );
  String get safetyUrgentConsult => _text(
    'Disarankan segera konsultasi dengan tenaga kesehatan.',
    'Prompt consultation with a healthcare professional is advised.',
  );
  String get safetyMentalHealth => _text(
    'Pertimbangkan dukungan kesehatan mental profesional.',
    'Consider professional mental-health support.',
  );
  String get limitationNotDiagnosis => _text(
    'Hasil ini skrining, bukan diagnosis medis.',
    'This is screening, not a medical diagnosis.',
  );
  String get limitationOrganInferred => _text(
    'Sistem organ disimpulkan dari data yang Anda berikan, bukan pemeriksaan langsung.',
    'Organ systems are inferred from the data you provided, not directly examined.',
  );
  String get limitationUserData => _text(
    'Kualitas hasil bergantung pada data yang dimasukkan.',
    'Result quality depends on the data entered.',
  );
  String get limitationMlNotValidated => _text(
    'Model ML medis belum divalidasi secara independen.',
    'Medical ML models have not been independently validated.',
  );
  String get systemCardiovascular => _text('Kardiovaskular', 'Cardiovascular');
  String get systemRespiratory => _text('Pernapasan', 'Respiratory');
  String get systemNervous => _text('Saraf', 'Nervous');
  String get systemDigestive => _text('Pencernaan', 'Digestive');
  String get systemMusculoskeletal =>
      _text('Muskuloskeletal', 'Musculoskeletal');
  String get systemSkin => _text('Kulit', 'Skin');
  String get systemUrinary => _text('Urinaria', 'Urinary');
  String get systemEndocrine => _text('Endokrin', 'Endocrine');
  String get systemImmune => _text('Imun', 'Immune');
  String get systemMental => _text('Kesehatan mental', 'Mental health');
  String get systemEyesEars => _text('Mata & telinga', 'Eyes & ears');
  String get systemReproductive => _text('Reproduksi', 'Reproductive');
  String get sourceManual => _text('Input manual', 'Manual entry');
  String get sourceSensor => _text('Sensor', 'Sensor');
  String get sourceWearable => 'Wearable';
  String get sourceGps => 'GPS';
  String get sourceStrava => 'Strava';
  String get sourceGlucometer => _text('Glukometer', 'Glucometer');
  String get sourceEcg => 'ECG';
  String get sourceLab => _text('Hasil lab', 'Lab result');
  String get sourceIntegration => _text('Integrasi', 'Integration');
  String get sourceBodyMetrics => _text('Data tubuh', 'Body metrics');
  String get sourceActivity => _text('Aktivitas', 'Activity');

  // Nutrition
  String get nutrition => _text('Nutrisi & kalori', 'Nutrition & calories');
  String get logMeal => _text('Catat makanan', 'Log meal');
  String get mealName => _text('Nama makanan', 'Food name');
  String get caloriesKcal => _text('Kalori (kcal)', 'Calories (kcal)');
  String get mealType => _text('Waktu makan', 'Meal type');
  String get breakfast => _text('Sarapan', 'Breakfast');
  String get lunch => _text('Makan siang', 'Lunch');
  String get dinner => _text('Makan malam', 'Dinner');
  String get snack => _text('Camilan', 'Snack');
  String get proteinGrams => _text('Protein (g)', 'Protein (g)');
  String get carbsGrams => _text('Karbo (g)', 'Carbs (g)');
  String get fatGrams => _text('Lemak (g)', 'Fat (g)');
  String get todayTotals => _text('Total hari ini', 'Today’s totals');
  String get noMealsYet => _text('Belum ada makanan', 'No meals yet');
  String get noMealsMessage => _text(
    'Catat makanan pertama untuk melihat total kalori dan makro hari ini.',
    'Log your first meal to see today’s calories and macros.',
  );
  String get mealSaved => _text('Makanan dicatat.', 'Meal logged.');
  String get nameRequired => _text('Nama wajib diisi', 'Name is required');
  String get invalidNumberInput =>
      _text('Angka tidak valid', 'Enter a valid number');
  String get activityCaloriesUnit => _text('Kalori', 'Calories');

  // Body metrics
  String get noBodyMetrics => _text('Belum ada data tubuh', 'No body data yet');
  String get noBodyMetricsMessage => _text(
    'Catat berat, lemak tubuh, massa otot, atau lingkar pinggang.',
    'Log weight, body fat, muscle mass, or waist.',
  );
  String get logBodyMetric => _text('Catat data tubuh', 'Log body metric');
  String get weightKg => _text('Berat (kg)', 'Weight (kg)');
  String get bodyFatPercent => _text('Lemak tubuh (%)', 'Body fat (%)');
  String get muscleMassKg => _text('Massa otot (kg)', 'Muscle mass (kg)');
  String get waistCm => _text('Lingkar pinggang (cm)', 'Waist (cm)');

  // Strava
  String get stravaConnected => _text('Strava terhubung', 'Strava connected');
  String get stravaNotConnected =>
      _text('Strava belum terhubung', 'Strava not connected');
  String get stravaConfiguredMessage => _text(
    'Sinkronisasi aktivitas dari Strava.',
    'Sync activities from Strava.',
  );
  String get stravaNotConfiguredMessage => _text(
    'Server belum dikonfigurasi dengan kredensial Strava.',
    'The server has no Strava credentials configured.',
  );
  String get connectStrava => _text('Hubungkan Strava', 'Connect Strava');
  String get syncActivities => _text('Sync aktivitas', 'Sync activities');
  String get disconnect => _text('Putuskan koneksi', 'Disconnect');
  String get lastSynced => _text('Sync terakhir', 'Last synced');
  String get stravaConnectInstructions => _text(
    'Buka URL berikut di browser, izinkan akses, lalu tempel kode otorisasi yang diterima.',
    'Open this URL in a browser, allow access, then paste the authorization code you receive.',
  );
  String get authorizationCode => _text('Kode otorisasi', 'Authorization code');
  String get close => _text('Tutup', 'Close');
  String get connect => _text('Hubungkan', 'Connect');

  // Goals
  String get goalsAndTargets => _text('Target & tujuan', 'Goals & targets');
  String get goalsSubtitle => _text(
    'Atur target harian dan mingguanmu.',
    'Set your daily and weekly targets.',
  );
  String get dailyCalorieTarget =>
      _text('Target kalori harian', 'Daily calorie target');
  String get dailyActiveMinutes =>
      _text('Menit aktif harian', 'Daily active minutes');
  String get dailyStepTarget =>
      _text('Target langkah harian', 'Daily step target');
  String get weeklyWorkoutTarget =>
      _text('Target workout mingguan', 'Weekly workout target');
  String get targetWeightLabel =>
      _text('Berat target (kg)', 'Target weight (kg)');
  String get saveGoals => _text('Simpan target', 'Save goals');
  String get goalsSaved => _text('Target berhasil disimpan.', 'Goals saved.');
  String get goalsSaveFailed =>
      _text('Gagal menyimpan target.', 'Could not save goals.');
  String get optionalField => _text('Opsional', 'Optional');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  SynchronousFuture<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
