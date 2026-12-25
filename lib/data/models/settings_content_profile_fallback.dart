import 'settings_content_item.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> profileFallback(bool en) {
  const page = 'profile';
  return [
    fallbackItem(
      key: 'profile.completion',
      page: page,
      section: 'overview',
      type: 'note',
      title: en ? 'Profile details' : 'Detail profil',
      body: en
          ? 'Complete the available fields to receive more personal recommendations.'
          : 'Lengkapi field yang tersedia untuk mendapatkan rekomendasi yang lebih personal.',
      order: 10,
    ),
    fallbackItem(
      key: 'profile.settings',
      page: page,
      section: 'settings',
      type: 'action',
      title: en ? 'All settings' : 'Semua pengaturan',
      subtitle: en
          ? 'Account, notifications, privacy, and help.'
          : 'Akun, notifikasi, privasi, dan bantuan.',
      order: 20,
    ),
    fallbackItem(
      key: 'profile.notifications',
      page: page,
      section: 'settings',
      type: 'action',
      title: en ? 'Notifications' : 'Notifikasi',
      subtitle: en
          ? 'Choose which reminders may appear on this device.'
          : 'Pilih pengingat yang boleh muncul di perangkat ini.',
      order: 30,
    ),
    fallbackItem(
      key: 'profile.privacy',
      page: page,
      section: 'settings',
      type: 'action',
      title: en ? 'Privacy and security' : 'Privasi dan keamanan',
      subtitle: en
          ? 'Manage permissions, data export, and account deletion.'
          : 'Kelola izin, ekspor data, dan penghapusan akun.',
      order: 40,
    ),
    fallbackItem(
      key: 'profile.help',
      page: page,
      section: 'settings',
      type: 'action',
      title: en ? 'Help center' : 'Pusat bantuan',
      subtitle: en
          ? 'Find answers and contact support safely.'
          : 'Temukan jawaban dan hubungi dukungan dengan aman.',
      order: 50,
    ),
  ];
}
