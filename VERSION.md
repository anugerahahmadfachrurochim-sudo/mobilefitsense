# VERSION — FitSense Mobile & Wear OS

Panduan lengkap versioning untuk **mobilefitsense** (aplikasi Flutter Android & Wear OS).

Aplikasi ini memakai **Semantic Versioning 2.0.0 (SemVer)** dengan format:

```text
MAJOR.MINOR.PATCH
  │     │     └── perbaikan bug / patch (tanpa fitur baru)
  │     └──────── fitur baru yang kompatibel ke belakang
  └────────────── perubahan besar / breaking change
```

Di Flutter, versi ditulis di `pubspec.yaml` dengan tambahan **build number**:

```text
version: MAJOR.MINOR.PATCH+BUILD
contoh:  version: 1.0.0+1
```

- `MAJOR.MINOR.PATCH` → `versionName` (Android) / `CFBundleShortVersionString` (iOS).
- `BUILD` (setelah tanda `+`) → `versionCode` (Android) / `CFBundleVersion` (iOS).
  Build number **bukan** bagian SemVer; naikkan setiap kali membuat build/rilis
  ke Play Store (misalnya `1.0.0+1 → 1.0.0+2`), walaupun versi aplikasinya sama.

## Versi saat ini

| Item | Nilai |
|---|---|
| Versi | **1.0.0+1** |
| Branch | `1.0.0` |
| Tag Git | `v1.0.0` |
| Sumber versi di kode | `pubspec.yaml` → `version: 1.0.0+1` |
| Panduan lengkap per bagian | folder [`version/`](version/README.md): `MAJOR.md`, `MINOR.md`, `PATCH.md` |
| Data versi mesin | [`version/version.json`](version/version.json) |

## Arti setiap angka

### 1. MAJOR — perubahan besar / breaking change

Naikkan **MAJOR** (dan reset MINOR & PATCH ke `0`) jika ada perubahan besar pada
aplikasi atau pengalaman pengguna yang tidak kompatibel dengan versi sebelumnya.

Contoh untuk mobile FitSense:

- Perubahan besar arsitektur aplikasi atau alur utama (misalnya alur login/onboarding
  dirombak total).
- Menghentikan dukungan platform/versi Android atau Wear OS lama.
- Mengubah format data lokal/cache/offline queue yang tidak bisa dibaca versi lama,
  sehingga butuh migrasi atau reset data.
- Mengubah kontrak sinkronisasi dengan backend secara tidak kompatibel.
- Perubahan besar pada izin aplikasi (misalnya izin Health Connect/sensor) yang
  mewajibkan pengguna mengatur ulang.

Efek: `1.4.2+7 → 2.0.0+8`

### 2. MINOR — fitur baru yang kompatibel

Naikkan **MINOR** (dan reset PATCH ke `0`) jika menambah fitur baru tanpa merusak
data atau alur yang sudah ada.

Contoh untuk mobile FitSense:

- Menambah halaman/fitur baru, misalnya ringkasan nutrisi atau riwayat mindfulness.
- Menambah jenis olahraga, metrik kesehatan, atau grafik progres baru.
- Menambah dukungan locale/bahasa baru (misalnya `id` dan `en`).
- Menambah integrasi wearable/perangkat baru yang bersifat aditif.
- Menambah komponen UI baru yang tidak mengubah data lama (misalnya widget Wear OS).
- Menambah field opsional pada model lokal yang tetap kompatibel dengan data lama.

Efek: `1.4.2+7 → 1.5.0+8`

### 3. PATCH — perbaikan bug

Naikkan **PATCH** jika hanya memperbaiki bug atau melakukan perbaikan internal
tanpa menambah fitur dan tanpa mengubah alur/data secara berarti.

Contoh untuk mobile FitSense:

- Memperbaiki crash saat membuka layar tertentu.
- Memperbaiki tampilan/format tanggal, angka, atau terjemahan yang salah.
- Memperbaiki bug sinkronisasi/antrean offline yang gagal terkirim.
- Memperbaiki bug kecil UI (layout terpotong, tombol tidak merespons).
- Memperbaiki bug pembacaan sensor atau Health Connect.
- Update dependensi keamanan (patch) tanpa mengubah perilaku.

Efek: `1.4.2+7 → 1.4.3+8`

## Aturan penting

1. Format SemVer selalu `MAJOR.MINOR.PATCH` dengan angka bulat non-negatif, tanpa
   awalan `v` di `pubspec.yaml` (`v1.0.0` hanya dipakai untuk tag Git).
2. Satu rilis hanya menaikkan **satu** angka SemVer:
   - Breaking → MAJOR naik, MINOR dan PATCH jadi `0`.
   - Fitur baru → MINOR naik, PATCH jadi `0`.
   - Bug fix → PATCH naik.
3. **Build number** (`+N`) dinaikkan pada setiap build yang diunggah/dibagikan,
   minimal +1 dari build sebelumnya; build number tidak boleh dipakai ulang.
4. **1.0.0** adalah rilis stabil pertama; setelah rilis, versi yang sudah
   dipublikasikan tidak boleh diubah — buat versi baru.
5. Sebelum 1.0.0 (`0.y.z`) aplikasi masih tahap awal; fitur dan UI boleh berubah
   kapan saja. PATCH untuk perbaikan, MINOR untuk fitur.
6. Pre-release ditulis dengan tanda hubung: `1.0.0-alpha.1+1`, `1.0.0-beta.1+2`,
   `1.0.0-rc.1+3`.
7. Urutan versi: `1.0.0-alpha.1 < 1.0.0-beta.1 < 1.0.0-rc.1 < 1.0.0 < 1.0.1 < 1.1.0 < 2.0.0`.

## Cara menentukan kenaikan versi

Tanyakan berurutan:

1. Apakah ada perubahan yang **merusak kompatibilitas** (data lokal, alur utama,
   platform, kontrak backend)? → **MAJOR**
2. Apakah ada **fitur/halaman/kemampuan baru** yang bisa dipakai pengguna? → **MINOR**
3. Apakah hanya **memperbaiki yang salah** tanpa fitur baru? → **PATCH**

Jika ragu antara dua pilihan, pilih yang lebih tinggi dampaknya bagi pengguna.

## Contoh riwayat versi

| Versi | Jenis | Perubahan |
|---|---|---|
| 1.0.0+1 | MAJOR awal | Rilis stabil pertama aplikasi FitSense |
| 1.0.1+2 | PATCH | Perbaiki crash pada layar tidur |
| 1.0.2+3 | PATCH | Perbaiki antrean offline yang gagal sinkron |
| 1.1.0+4 | MINOR | Tambah fitur ringkasan nutrisi |
| 1.1.1+5 | PATCH | Perbaiki terjemahan dan format tanggal |
| 1.2.0+6 | MINOR | Tambah dukungan metrik kesehatan baru |
| 2.0.0+7 | MAJOR | Ubah total alur onboarding dan format data lokal |

## Rilis, branch, dan tag Git

- Branch rilis aktif: `1.0.0` (mengikuti nomor MAJOR.MINOR.PATCH rilis berjalan).
- Setiap rilis stabil diberi tag: `v<MAJOR>.<MINOR>.<PATCH>` (contoh `v1.0.0`);
  build number tetap tercatat di `pubspec.yaml`.
- Pre-release boleh diberi tag `v1.0.0-rc.1`.
- Selalu samakan `pubspec.yaml`, riwayat di dokumen ini, dan tag Git.

## Kompatibilitas antar komponen FitSense

| Komponen | Versi saat ini | Catatan kompatibilitas |
|---|---|---|
| Mobile (`mobilefitsense`) | 1.0.0+1 | Klien untuk Android & Wear OS |
| Backend API (`backendfitsense`) | 1.0.0 | Sumber data utama aplikasi |
| ML (`machine-learning-fitsense`) | 1.0.0 | Prediksi diakses lewat backend |

- Mobile 1.x harus tetap berjalan dengan backend 1.x.
- Jika backend naik **MAJOR**, mobile wajib menyesuaikan dan menaikkan versi.
- Fitur baru mobile yang butuh endpoint baru sebaiknya dirilis setelah endpoint
  backend tersedia (MINOR backend).

## Checklist sebelum rilis

- [ ] Tentukan jenis perubahan (MAJOR / MINOR / PATCH).
- [ ] Update `version:` di `pubspec.yaml` (naikkan versi dan build number `+N`).
- [ ] Update tabel riwayat versi di dokumen ini.
- [ ] Pastikan `flutter analyze` dan `flutter test` lulus.
- [ ] Commit dan push ke branch rilis.
- [ ] Buat tag `vX.Y.Z` dan push tag.
