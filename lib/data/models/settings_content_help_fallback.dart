import 'settings_content_item.dart';
import 'settings_content_point.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> helpFallback(bool en) {
  const page = 'help';
  return [
    fallbackItem(
      key: 'help.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: en ? 'Help & about' : 'Bantuan & tentang',
      subtitle: en
          ? 'Find answers, contact support, and understand your FitSense build.'
          : 'Temukan jawaban, hubungi dukungan, dan pahami versi FitSense.',
      body: en
          ? 'The help center combines usage answers, screening limits, account support, licenses, and version information.'
          : 'Pusat bantuan menyatukan jawaban penggunaan, batasan skrining, dukungan akun, lisensi, dan informasi versi.',
      order: 10,
    ),
    fallbackItem(
      key: 'help.center',
      page: page,
      section: 'overview',
      type: 'section',
      title: en ? 'Help center' : 'Pusat bantuan',
      subtitle: en
          ? 'Read the answers below before contacting support.'
          : 'Baca jawaban di bawah sebelum menghubungi dukungan.',
      body: en
          ? 'Never include passwords, tokens, or another person’s medical data in a support message.'
          : 'Jangan sertakan password, token, atau data medis orang lain dalam pesan dukungan.',
      order: 15,
    ),
    fallbackItem(
      key: 'help.faq.heading',
      page: page,
      section: 'faq',
      type: 'section',
      title: en
          ? 'Frequently asked questions'
          : 'Pertanyaan yang sering ditanyakan',
      subtitle: en
          ? 'Structured answers for common account and health questions.'
          : 'Jawaban terstruktur untuk pertanyaan akun dan kesehatan.',
      order: 18,
    ),
    fallbackItem(
      key: 'help.faq.profile',
      page: page,
      section: 'faq',
      type: 'faq',
      title: en
          ? 'How do I change my profile?'
          : 'Bagaimana cara mengubah profil?',
      subtitle: en
          ? 'Open Profile, choose Edit profile, and save.'
          : 'Buka Profil, pilih Edit profil, lalu simpan.',
      body: en
          ? 'Complete the available fields and read the result message after saving.'
          : 'Lengkapi field yang tersedia dan baca pesan hasil setelah menyimpan.',
      points: [
        SettingsContentPoint(
          title: en ? 'Step 1' : 'Langkah 1',
          body: en
              ? 'Open Profile from main navigation.'
              : 'Buka Profil dari navigasi utama.',
        ),
        SettingsContentPoint(
          title: en ? 'Step 2' : 'Langkah 2',
          body: en
              ? 'Tap Edit profile and update the fields.'
              : 'Tekan Edit profil dan ubah field.',
        ),
        SettingsContentPoint(
          title: en ? 'Step 3' : 'Langkah 3',
          body: en ? 'Tap Save changes.' : 'Tekan Simpan perubahan.',
        ),
      ],
      order: 20,
    ),
    fallbackItem(
      key: 'help.faq.notifications',
      page: page,
      section: 'faq',
      type: 'faq',
      title: en
          ? 'Why are notifications not appearing?'
          : 'Mengapa notifikasi tidak muncul?',
      subtitle: en
          ? 'Check app switches, system permission, Do Not Disturb, battery, and connectivity.'
          : 'Periksa switch aplikasi, izin sistem, Jangan Ganggu, baterai, dan koneksi.',
      body: en
          ? 'An enabled preference does not guarantee that the operating system will show a notification.'
          : 'Preferensi aktif tidak menjamin sistem operasi akan menampilkan notifikasi.',
      order: 30,
    ),
    fallbackItem(
      key: 'help.faq.health',
      page: page,
      section: 'faq',
      type: 'faq',
      title: en
          ? 'Are health results diagnoses?'
          : 'Apakah hasil kesehatan adalah diagnosis?',
      subtitle: en
          ? 'No. FitSense results are screening and education.'
          : 'Tidak. Hasil FitSense adalah skrining dan edukasi.',
      body: en
          ? 'The system may abstain when evidence is insufficient. Seek medical help for severe or worsening symptoms.'
          : 'Sistem dapat abstain saat bukti tidak cukup. Cari bantuan medis untuk gejala berat atau memburuk.',
      order: 40,
    ),
    fallbackItem(
      key: 'help.faq.privacy',
      page: page,
      section: 'faq',
      type: 'faq',
      title: en ? 'How do I delete my data?' : 'Bagaimana cara menghapus data?',
      subtitle: en
          ? 'Use Export data before choosing Delete account.'
          : 'Gunakan Ekspor data sebelum memilih Hapus akun.',
      body: en
          ? 'Deletion requires confirmation and may require a recent Firebase login.'
          : 'Penghapusan memerlukan konfirmasi dan dapat meminta login ulang Firebase.',
      order: 50,
    ),
    fallbackItem(
      key: 'help.support',
      page: page,
      section: 'support',
      type: 'action',
      title: en ? 'Contact support' : 'Hubungi dukungan',
      subtitle: en
          ? 'Send your account email and the steps you already tried.'
          : 'Kirim email akun dan langkah yang sudah dicoba.',
      body: en
          ? 'Email support@fitsense.app. Remove passwords, tokens, and unnecessary personal information from attachments.'
          : 'Email support@fitsense.app. Hapus password, token, dan informasi pribadi yang tidak diperlukan dari lampiran.',
      order: 60,
    ),
    fallbackItem(
      key: 'help.licenses',
      page: page,
      section: 'about',
      type: 'action',
      title: en ? 'Open-source licenses' : 'Lisensi open source',
      subtitle: en
          ? 'View Flutter and dependency licenses used by the app.'
          : 'Lihat lisensi Flutter dan dependency yang digunakan aplikasi.',
      body: en
          ? 'Licenses are shown for transparent attribution of software components.'
          : 'Lisensi ditampilkan sebagai atribusi transparan komponen perangkat lunak.',
      order: 70,
    ),
    fallbackItem(
      key: 'help.version',
      page: page,
      section: 'about',
      type: 'action',
      title: en ? 'App version' : 'Versi aplikasi',
      subtitle: en
          ? 'Check the version when reporting a problem.'
          : 'Periksa versi saat melaporkan masalah.',
      body: en
          ? 'Include version, platform, and active language when contacting support.'
          : 'Sertakan versi, platform, dan bahasa aktif saat menghubungi dukungan.',
      order: 80,
    ),
  ];
}
