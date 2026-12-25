import 'settings_content_item.dart';
import 'settings_content_point.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> accountFallback(bool en) {
  const page = 'account';
  return [
    fallbackItem(
      key: 'account.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: en ? 'Account settings' : 'Pengaturan akun',
      subtitle: en
          ? 'Manage your identity, preferences, and the way FitSense interacts with you.'
          : 'Kelola identitas, preferensi, dan cara FitSense berinteraksi denganmu.',
      body: en
          ? 'Use this page to keep account information accurate. A complete profile helps FitSense create more relevant recommendations without turning them into a medical diagnosis.'
          : 'Gunakan halaman ini untuk memastikan informasi akun tetap akurat. Profil yang lengkap membantu FitSense menyusun rekomendasi yang lebih relevan tanpa mengubahnya menjadi diagnosis medis.',
      points: [
        SettingsContentPoint(
          title: en ? 'Consistent profile' : 'Profil yang konsisten',
          body: en
              ? 'Your name, goals, and body data provide context for personalization.'
              : 'Nama, tujuan, dan data tubuh menjadi konteks personalisasi.',
        ),
        SettingsContentPoint(
          title: en ? 'You stay in control' : 'Kamu tetap memegang kendali',
          body: en
              ? 'Update your profile or sign out whenever you need.'
              : 'Perbarui profil atau keluar dari akun kapan pun kamu perlu.',
        ),
      ],
      order: 10,
    ),
    fallbackItem(
      key: 'account.profile',
      page: page,
      section: 'profile',
      type: 'item',
      title: en ? 'Edit profile' : 'Edit profil',
      subtitle: en
          ? 'Update your name, username, bio, body data, goals, and activity level.'
          : 'Perbarui nama, username, bio, data tubuh, tujuan, dan tingkat aktivitas.',
      body: en
          ? 'Complete information gradually. Unknown body data can remain empty; FitSense will not invent values you have not measured.'
          : 'Lengkapi informasi secara bertahap. Data tubuh yang belum diketahui boleh kosong; FitSense tidak akan menebak nilai yang belum kamu ukur.',
      points: [
        SettingsContentPoint(
          title: en ? 'Use current data' : 'Gunakan data terbaru',
          body: en
              ? 'Enter height and weight with the correct units.'
              : 'Masukkan tinggi dan berat dengan satuan yang benar.',
        ),
        SettingsContentPoint(
          title: en ? 'Review goals' : 'Tinjau tujuan',
          body: en
              ? 'Change goals when your priorities or routine change.'
              : 'Ubah tujuan saat prioritas atau rutinitasmu berubah.',
        ),
      ],
      order: 20,
    ),
    fallbackItem(
      key: 'account.email',
      page: page,
      section: 'profile',
      type: 'item',
      title: en ? 'Google account' : 'Akun Google',
      subtitle: en
          ? 'The Google account used to sign in to FitSense.'
          : 'Akun Google yang dipakai untuk masuk ke FitSense.',
      body: en
          ? 'Never share passwords, tokens, or verification codes. Use support if you lose access to the account.'
          : 'Jangan bagikan password, token, atau kode verifikasi. Gunakan dukungan jika kehilangan akses akun.',
      order: 30,
    ),
    fallbackItem(
      key: 'account.language',
      page: page,
      section: 'preferences',
      type: 'item',
      title: en ? 'Language' : 'Bahasa',
      subtitle: en
          ? 'Choose Bahasa Indonesia or English for the interface and backend content.'
          : 'Pilih Bahasa Indonesia atau English untuk antarmuka dan konten backend.',
      body: en
          ? 'The active locale is sent to the backend so database content can be returned in your chosen language.'
          : 'Locale aktif dikirim ke backend agar konten database dapat dikembalikan dalam bahasa pilihanmu.',
      order: 40,
    ),
    fallbackItem(
      key: 'account.appearance',
      page: page,
      section: 'preferences',
      type: 'item',
      title: en ? 'Appearance' : 'Tampilan',
      subtitle: en
          ? 'Choose system, light, or dark mode on this device.'
          : 'Pilih tema sistem, terang, atau gelap di perangkat ini.',
      body: en
          ? 'Appearance changes the local interface only. It does not change account or health data.'
          : 'Tampilan hanya mengubah antarmuka lokal. Pengaturan ini tidak mengubah data akun atau kesehatan.',
      order: 50,
    ),
    fallbackItem(
      key: 'account.security',
      page: page,
      section: 'security',
      type: 'note',
      title: en ? 'Account security' : 'Keamanan akun',
      subtitle: en
          ? 'Protect the connected account and the device.'
          : 'Jaga akun terhubung dan perangkatmu.',
      body: en
          ? 'FitSense never asks for your Google password inside the app. Sign out on a shared device so local cache and pending sync data are cleared.'
          : 'FitSense tidak pernah meminta password Google di dalam aplikasi. Keluar dari perangkat bersama agar cache dan antrean sinkronisasi dibersihkan.',
      points: [
        SettingsContentPoint(
          title: en ? 'Use a screen lock' : 'Gunakan kunci layar',
          body: en
              ? 'Avoid keeping a session on an unprotected device.'
              : 'Hindari menyimpan sesi di perangkat tanpa perlindungan.',
        ),
      ],
      order: 60,
    ),
  ];
}
