import 'settings_content_item.dart';
import 'settings_content_point.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> healthFallback(bool en) {
  const page = 'health';
  return [
    fallbackItem(
      key: 'health.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: en ? 'Health & data' : 'Kesehatan & data',
      subtitle: en
          ? 'One place to record, read, and review your body data.'
          : 'Satu tempat untuk mencatat, membaca, dan meninjau data tubuhmu.',
      body: en
          ? 'Use this hub for body metrics, measurement history, goals, screening, symptoms, and nutrition. FitSense provides supporting information and does not directly examine organs.'
          : 'Gunakan pusat ini untuk data tubuh, riwayat pengukuran, tujuan, skrining, gejala, dan nutrisi. FitSense hanya menyajikan informasi pendukung dan tidak memeriksa organ secara langsung.',
      order: 10,
    ),
    fallbackItem(
      key: 'health.center',
      page: page,
      section: 'overview',
      type: 'section',
      title: en ? 'Health data center' : 'Pusat data kesehatan',
      subtitle: en
          ? 'Open a domain below to record or review information.'
          : 'Buka domain di bawah untuk mencatat atau meninjau informasi.',
      body: en
          ? 'Use current, correctly measured data and keep context such as source and time.'
          : 'Gunakan data terbaru yang diukur dengan benar dan simpan konteks seperti sumber serta waktu.',
      order: 15,
    ),
    fallbackItem(
      key: 'health.body_metrics',
      page: page,
      section: 'records',
      type: 'action',
      title: en ? 'Body metrics' : 'Data tubuh',
      subtitle: en
          ? 'Weight, height, body composition, and waist measurements.'
          : 'Berat, tinggi, komposisi tubuh, dan lingkar pinggang.',
      body: en
          ? 'Derived metrics are estimates based on your input, not perfect direct measurements.'
          : 'Metrik turunan adalah estimasi berdasarkan input, bukan pengukuran langsung yang sempurna.',
      order: 20,
    ),
    fallbackItem(
      key: 'health.measurements',
      page: page,
      section: 'records',
      type: 'action',
      title: en ? 'Measurement history' : 'Riwayat pengukuran',
      subtitle: en ? 'Review vital signs, sleep, and health notes over time.' : 'Tinjau tanda vital, tidur, dan catatan kesehatan dari waktu ke waktu.',
      body: en
          ? 'Consider trends, time, context, and device quality rather than one value.'
          : 'Pertimbangkan tren, waktu, konteks, dan kualitas alat, bukan satu nilai saja.',
      order: 30,
    ),
    fallbackItem(
      key: 'health.goals',
      page: page,
      section: 'planning',
      type: 'action',
      title: en ? 'Goals and targets' : 'Goals dan target',
      subtitle: en
          ? 'Set training, activity, weight, and habit targets.'
          : 'Atur target latihan, aktivitas, berat, dan kebiasaan.',
      body: en
          ? 'Choose realistic targets and review them as your routine changes.'
          : 'Pilih target realistis dan tinjau saat rutinitasmu berubah.',
      order: 40,
    ),
    fallbackItem(
      key: 'health.assessment',
      page: page,
      section: 'screening',
      type: 'action',
      title: en ? 'Health assessment' : 'Penilaian kesehatan',
      subtitle: en
          ? 'A screening summary based on available profile and vital data.'
          : 'Ringkasan skrining berdasarkan profil dan data vital yang tersedia.',
      body: en
          ? 'The result includes data quality and may abstain when evidence is insufficient.'
          : 'Hasil menyertakan kualitas data dan dapat abstain saat bukti tidak cukup.',
      order: 50,
    ),
    fallbackItem(
      key: 'health.symptoms',
      page: page,
      section: 'screening',
      type: 'action',
      title: en ? 'Symptom checker' : 'Pemeriksa gejala',
      subtitle: en
          ? 'Record symptom duration and severity for educational screening.'
          : 'Catat durasi dan severity gejala untuk skrining edukatif.',
      body: en
          ? 'It does not examine organs, confirm disease, or prescribe treatment.'
          : 'Fitur ini tidak memeriksa organ, memastikan penyakit, atau memberi resep.',
      order: 60,
    ),
    fallbackItem(
      key: 'health.nutrition',
      page: page,
      section: 'planning',
      type: 'action',
      title: en ? 'Nutrition' : 'Nutrisi',
      subtitle: en
          ? 'Record food and drinks to understand daily habits.'
          : 'Catat makanan dan minuman untuk memahami kebiasaan harian.',
      body: en
          ? 'Logs support reflection and do not replace a dietitian.'
          : 'Catatan membantu refleksi dan tidak menggantikan ahli gizi.',
      order: 70,
    ),
    fallbackItem(
      key: 'health.quality',
      page: page,
      section: 'quality',
      type: 'note',
      title: en ? 'Data quality and sources' : 'Kualitas dan sumber data',
      subtitle: en
          ? 'Understand why results may be limited, stale, or unavailable.'
          : 'Pahami mengapa hasil dapat terbatas, stale, atau tidak tersedia.',
      body: en
          ? 'Quality depends on completeness, recency, source, units, consistency, and sync connectivity.'
          : 'Kualitas dipengaruhi kelengkapan, kebaruan, sumber, satuan, konsistensi, dan koneksi sinkronisasi.',
      points: [
        SettingsContentPoint(
          title: en ? 'Complete' : 'Lengkap',
          body: en
              ? 'Required fields are available.'
              : 'Field penting tersedia.',
        ),
        SettingsContentPoint(
          title: en ? 'Recent' : 'Terbaru',
          body: en
              ? 'Data is within the analysis window.'
              : 'Data masih berada dalam jendela analisis.',
        ),
        SettingsContentPoint(
          title: en ? 'Consistent' : 'Konsisten',
          body: en
              ? 'Values do not clearly conflict.'
              : 'Nilai tidak bertentangan secara jelas.',
        ),
      ],
      order: 80,
    ),
  ];
}
