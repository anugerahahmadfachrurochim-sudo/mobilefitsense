import 'settings_content_item.dart';
import 'settings_content_point.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> notificationsFallback(bool en) {
  const page = 'notifications';
  return [
    fallbackItem(
      key: 'notifications.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: en ? 'Notification settings' : 'Pengaturan notifikasi',
      subtitle: en
          ? 'Choose which reminders and information may appear on this device.'
          : 'Pilih pengingat dan informasi yang boleh muncul di perangkat ini.',
      body: en
          ? 'Preferences are stored locally. System permission and push delivery still depend on device settings and available services.'
          : 'Preferensi disimpan secara lokal. Izin sistem dan pengiriman push tetap bergantung pada pengaturan perangkat dan layanan yang tersedia.',
      points: [
        SettingsContentPoint(
          title: en ? 'Change anytime' : 'Ubah kapan saja',
          body: en
              ? 'Turning off a category does not delete your history.'
              : 'Mematikan kategori tidak menghapus riwayatmu.',
        ),
      ],
      order: 10,
    ),
    fallbackItem(
      key: 'notifications.master',
      page: page,
      section: 'categories',
      type: 'switch',
      title: en ? 'Notification center' : 'Pusat notifikasi',
      subtitle: en
          ? 'Enable or disable notification categories.'
          : 'Aktifkan atau nonaktifkan kategori notifikasi.',
      body: en
          ? 'Category preferences remain saved when the master switch is off.'
          : 'Preferensi kategori tetap tersimpan saat switch utama dimatikan.',
      order: 20,
    ),
    fallbackItem(
      key: 'notifications.workout',
      page: page,
      section: 'categories',
      type: 'switch',
      title: en ? 'Workout reminders' : 'Pengingat latihan',
      subtitle: en
          ? 'Reminders for sessions, warm-ups, and rest.'
          : 'Pengingat sesi, pemanasan, dan istirahat.',
      body: en
          ? 'Use reminders to support consistency without forcing a target.'
          : 'Gunakan pengingat untuk menjaga konsistensi tanpa memaksa target.',
      order: 30,
    ),
    fallbackItem(
      key: 'notifications.health',
      page: page,
      section: 'categories',
      type: 'switch',
      title: en ? 'Health alerts' : 'Peringatan kesehatan',
      subtitle: en
          ? 'Reminders to review measurements and screening results.'
          : 'Pengingat untuk meninjau pengukuran dan hasil skrining.',
      body: en
          ? 'Alerts are informational, not diagnoses.'
          : 'Peringatan bersifat informasional, bukan diagnosis.',
      order: 40,
    ),
    fallbackItem(
      key: 'notifications.insights',
      page: page,
      section: 'categories',
      type: 'switch',
      title: en ? 'Weekly insights' : 'Insight mingguan',
      subtitle: en
          ? 'A weekly summary of habits and progress.'
          : 'Ringkasan kebiasaan dan progres mingguan.',
      body: en ? 'Sparse or stale data may produce a limited summary.' : 'Data yang sedikit atau stale dapat menghasilkan ringkasan terbatas.',
      order: 50,
    ),
    fallbackItem(
      key: 'notifications.marketing',
      page: page,
      section: 'categories',
      type: 'switch',
      title: en ? 'Promotions and product news' : 'Promosi dan produk',
      subtitle: en
          ? 'Product tips and new feature information.'
          : 'Tips produk dan informasi fitur baru.',
      body: en
          ? 'Turning it off does not affect core features.'
          : 'Mematikannya tidak memengaruhi fitur inti.',
      order: 60,
    ),
    fallbackItem(
      key: 'notifications.delivery',
      page: page,
      section: 'delivery',
      type: 'section',
      title: en ? 'How notifications are delivered' : 'Cara notifikasi dikirim',
      subtitle: en
          ? 'Understand app preferences and system permission.'
          : 'Pahami preferensi aplikasi dan izin sistem.',
      body: en
          ? 'The operating system can block or delay notifications to save battery.'
          : 'Sistem operasi dapat memblokir atau menunda notifikasi untuk menghemat baterai.',
      points: [
        SettingsContentPoint(
          title: en ? 'System permission' : 'Izin sistem',
          body: en
              ? 'Enable notifications in device settings.'
              : 'Aktifkan notifikasi pada pengaturan perangkat.',
        ),
        SettingsContentPoint(
          title: en ? 'Connectivity' : 'Koneksi',
          body: en
              ? 'Push delivery requires a connection and available service.'
              : 'Push memerlukan koneksi dan layanan yang tersedia.',
        ),
      ],
      order: 70,
    ),
    fallbackItem(
      key: 'notifications.quiet_hours',
      page: page,
      section: 'delivery',
      type: 'item',
      title: en ? 'Quiet hours' : 'Jam tenang',
      subtitle: en
          ? 'Delay non-urgent notifications during rest.'
          : 'Tunda notifikasi non-darurat saat istirahat.',
      body: en
          ? 'Quiet hours reduce interruptions and must never delay emergency care.'
          : 'Jam tenang mengurangi gangguan dan tidak boleh menunda pertolongan darurat.',
      order: 80,
    ),
    fallbackItem(
      key: 'notifications.storage',
      page: page,
      section: 'delivery',
      type: 'note',
      title: en ? 'Preference storage' : 'Penyimpanan preferensi',
      subtitle: en
          ? 'Preferences are stored on this device.'
          : 'Preferensi tersimpan di perangkat ini.',
      body: en
          ? 'Review all switches after changing devices or clearing app data.'
          : 'Periksa semua switch setelah mengganti perangkat atau menghapus data aplikasi.',
      order: 90,
    ),
  ];
}
