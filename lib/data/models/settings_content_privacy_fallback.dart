import 'settings_content_item.dart';
import 'settings_content_point.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> privacyFallback(bool en) {
  const page = 'privacy';
  return [
    fallbackItem(
      key: 'privacy.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: en ? 'Privacy & security' : 'Privasi & keamanan',
      subtitle: en
          ? 'Understand data use and control your account lifecycle.'
          : 'Pahami penggunaan data dan kendalikan siklus hidup akunmu.',
      body: en
          ? 'This page separates device permissions, privacy explanations, export requests, and account deletion.'
          : 'Halaman ini memisahkan izin perangkat, penjelasan privasi, ekspor, dan penghapusan akun.',
      order: 10,
    ),
    fallbackItem(
      key: 'privacy.location',
      page: page,
      section: 'permissions',
      type: 'action',
      title: en ? 'Location permission' : 'Izin lokasi',
      subtitle: en
          ? 'Manage GPS access for route activities.'
          : 'Kelola akses GPS untuk aktivitas dengan rute.',
      body: en
          ? 'Revoke permission from system settings at any time.'
          : 'Cabut izin dari pengaturan sistem kapan saja.',
      order: 20,
    ),
    fallbackItem(
      key: 'privacy.policy',
      page: page,
      section: 'documents',
      type: 'document',
      title: en ? 'Privacy policy' : 'Kebijakan privasi',
      subtitle: en
          ? 'How data is collected, used, stored, and deleted.'
          : 'Cara data dikumpulkan, digunakan, disimpan, dan dihapus.',
      body: en
          ? 'FitSense uses account, profile, activity, health, nutrition, and preference data to run the features you choose. Treat health data as sensitive information.'
          : 'FitSense memakai data akun, profil, aktivitas, kesehatan, nutrisi, dan preferensi untuk menjalankan fitur yang kamu pilih. Perlakukan data kesehatan sebagai informasi sensitif.',
      points: [
        SettingsContentPoint(
          title: en ? 'Minimize data' : 'Minimalkan data',
          body: en ? 'Enter only what you need for the features you use.' : 'Masukkan hanya data yang diperlukan untuk fitur yang digunakan.',
        ),
      ],
      order: 30,
    ),
    fallbackItem(
      key: 'privacy.terms',
      page: page,
      section: 'documents',
      type: 'document',
      title: en ? 'Terms of service' : 'Syarat & ketentuan',
      subtitle: en
          ? 'Rules for using FitSense as a fitness and screening tool.'
          : 'Aturan memakai FitSense sebagai alat kebugaran dan skrining.',
      body: en
          ? 'FitSense is not a diagnostic service, doctor replacement, or emergency tool.'
          : 'FitSense bukan layanan diagnosis, pengganti dokter, atau alat darurat.',
      points: [
        SettingsContentPoint(
          title: en ? 'Safety first' : 'Keselamatan utama',
          body: en
              ? 'Stop activity if you feel pain, dizziness, or breathlessness.'
              : 'Hentikan aktivitas jika merasa nyeri, pusing, atau sesak.',
        ),
      ],
      order: 40,
    ),
    fallbackItem(
      key: 'privacy.export',
      page: page,
      section: 'data',
      type: 'action',
      title: en ? 'Export data' : 'Ekspor data',
      subtitle: en
          ? 'Download a copy of your stored data.'
          : 'Unduh salinan data yang tersimpan.',
      body: en
          ? 'Profile, activity, health, nutrition, and preference data are bundled into one JSON file you can save or share.'
          : 'Data profil, aktivitas, kesehatan, nutrisi, dan preferensi digabung jadi satu file JSON yang bisa kamu simpan atau bagikan.',
      order: 50,
    ),
    fallbackItem(
      key: 'privacy.delete',
      page: page,
      section: 'data',
      type: 'destructive',
      title: en ? 'Delete account' : 'Hapus akun',
      subtitle: en
          ? 'Permanently remove the Firebase account and related data.'
          : 'Hapus akun Firebase dan data terkait secara permanen.',
      body: en
          ? 'Deletion requires confirmation and may require a recent Firebase login. It cannot be undone.'
          : 'Penghapusan memerlukan konfirmasi dan dapat meminta login ulang Firebase. Tindakan ini tidak dapat dibatalkan.',
      points: [
        SettingsContentPoint(
          title: en ? 'Export first' : 'Ekspor terlebih dahulu',
          body: en
              ? 'Save information you still need before deleting.'
              : 'Simpan informasi yang masih diperlukan sebelum menghapus.',
        ),
      ],
      order: 60,
    ),
    fallbackItem(
      key: 'privacy.security',
      page: page,
      section: 'security',
      type: 'note',
      title: en ? 'Security practices' : 'Praktik keamanan',
      subtitle: en
          ? 'Simple steps to protect your account and health data.'
          : 'Langkah sederhana menjaga akun dan data kesehatan.',
      body: en
          ? 'Use a screen lock, update the app, and avoid untrusted networks for sensitive data.'
          : 'Gunakan kunci layar, perbarui aplikasi, dan hindari jaringan tidak tepercaya untuk data sensitif.',
      order: 70,
    ),
  ];
}
