import 'settings_content_item.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> settingsFallback(bool en) {
  const page = 'settings';
  return [
    fallbackItem(
      key: 'settings.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: en ? 'Settings center' : 'Pusat pengaturan',
      subtitle: en
          ? 'Manage your FitSense account, preferences, and data controls.'
          : 'Kelola akun FitSense, preferensi, dan kontrol datamu.',
      body: en
          ? 'Local preferences remain on this device. Profile and account actions use the connected services when available.'
          : 'Preferensi lokal tersimpan di perangkat ini. Aksi profil dan akun memakai layanan terhubung saat tersedia.',
      order: 10,
    ),
    fallbackItem(
      key: 'settings.account',
      page: page,
      section: 'sections',
      type: 'action',
      title: en ? 'Account' : 'Akun',
      subtitle: en
          ? 'Edit profile, language, appearance, and account security.'
          : 'Edit profil, bahasa, tampilan, dan keamanan akun.',
      order: 20,
    ),
    fallbackItem(
      key: 'settings.notifications',
      page: page,
      section: 'sections',
      type: 'action',
      title: en ? 'Notifications' : 'Notifikasi',
      subtitle: en
          ? 'Save reminders and insight preferences on this device.'
          : 'Simpan preferensi pengingat dan insight di perangkat ini.',
      order: 30,
    ),
    fallbackItem(
      key: 'settings.health',
      page: page,
      section: 'sections',
      type: 'action',
      title: en ? 'Health & data' : 'Kesehatan & data',
      subtitle: en
          ? 'Open body metrics, history, screening, and nutrition.'
          : 'Buka data tubuh, riwayat, skrining, dan nutrisi.',
      order: 40,
    ),
    fallbackItem(
      key: 'settings.privacy',
      page: page,
      section: 'sections',
      type: 'action',
      title: en ? 'Privacy & security' : 'Privasi & keamanan',
      subtitle: en
          ? 'Review permissions, policy, export, and deletion.'
          : 'Tinjau izin, kebijakan, ekspor, dan penghapusan.',
      order: 50,
    ),
    fallbackItem(
      key: 'settings.help',
      page: page,
      section: 'sections',
      type: 'action',
      title: en ? 'Help & about' : 'Bantuan & tentang',
      subtitle: en
          ? 'Read FAQs, support details, licenses, and version information.'
          : 'Baca FAQ, dukungan, lisensi, dan informasi versi.',
      order: 60,
    ),
  ];
}
