# version/ — Versi Aplikasi FitSense Mobile

Folder ini adalah pusat informasi **versioning aplikasi FitSense Mobile** (Flutter Android & Wear OS).
Format versi mengikuti **Semantic Versioning 2.0.0 (SemVer)**:

```text
MAJOR.MINOR.PATCH+BUILD
  │     │     │     └── build number Flutter (versionCode Android / CFBundleVersion iOS)
  │     │     └──────── PATCH : perbaikan bug
  │     └────────────── MINOR : fitur baru yang kompatibel
  └──────────────────── MAJOR : perubahan besar / breaking
```

## Versi saat ini

| Bagian | Nilai | Keterangan |
|---|---|---|
| MAJOR | **2** | Angka major saat ini |
| MINOR | **0** | Angka minor saat ini |
| PATCH | **0** | Angka patch saat ini |
| BUILD | **4** | Build number Flutter |
| Versi lengkap | **2.0.0+4** | Ditulis di `pubspec.yaml` → `version: 2.0.0+4` |

## Isi folder ini

| File | Isi |
|---|---|
| [`README.md`](README.md) | Ringkasan aturan versioning (dokumen ini) |
| [`MAJOR.md`](MAJOR.md) | Panduan lengkap kapan & bagaimana menaikkan MAJOR |
| [`MINOR.md`](MINOR.md) | Panduan lengkap kapan & bagaimana menaikkan MINOR |
| [`PATCH.md`](PATCH.md) | Panduan lengkap kapan & bagaimana menaikkan PATCH |
| [`version.json`](version.json) | Versi saat ini dalam format mesin (major/minor/patch/build) |
| [`bump.ps1`](bump.ps1) | Script bump otomatis: naikkan versi, update semua file, test, commit, tag, push |

## Ringkasan MAJOR, MINOR, PATCH

| Bagian | Arti | Kapan naik | Efek ke angka lain | Contoh FitSense |
|---|---|---|---|---|
| **MAJOR** | Perubahan besar / breaking | Perubahan merusak kompatibilitas data lokal, alur utama, platform, atau kontrak backend | MINOR & PATCH reset ke `0` | Format database lokal berubah total, alur onboarding dirombak |
| **MINOR** | Fitur baru kompatibel | Menambah fitur/kemampuan baru tanpa merusak yang lama | PATCH reset ke `0` | Tambah halaman ringkasan nutrisi, tambah bahasa, tambah metrik kesehatan |
| **PATCH** | Perbaikan bug | Memperbaiki bug tanpa fitur baru | Tidak ada yang direset | Perbaiki crash, perbaiki antrean offline, perbaiki terjemahan |

## Aturan kenaikan versi

1. Satu rilis hanya menaikkan **satu** angka SemVer:
   - **MAJOR** → `1.4.2+7` menjadi `2.0.0+8`
   - **MINOR** → `1.4.2+7` menjadi `1.5.0+8`
   - **PATCH** → `1.4.2+7` menjadi `1.4.3+8`
2. **BUILD** (`+N`) selalu naik minimal `+1` setiap membuat build/rilis baru,
   walaupun versi SemVer tidak berubah.
3. Versi yang sudah dipublikasikan **tidak boleh diubah**; buat versi baru.
4. Sebelum `1.0.0` (`0.y.z`) aplikasi masih tahap awal; API lokal dan UI boleh
   berubah. PATCH untuk perbaikan, MINOR untuk fitur.
5. Pre-release memakai tanda hubung: `1.0.0-alpha.1+1`, `1.0.0-beta.1+2`,
   `1.0.0-rc.1+3`.
6. Urutan versi: `1.0.0-alpha.1 < 1.0.0-beta.1 < 1.0.0-rc.1 < 1.0.0 < 1.0.1 < 1.1.0 < 2.0.0`.

## Cara menentukan kenaikan versi

```text
Apakah perubahan merusak kompatibilitas
(data lokal, alur utama, platform, kontrak backend)?
   ├── Ya  → MAJOR (reset MINOR & PATCH ke 0)
   └── Tidak
        ├── Apakah ada fitur/kemampuan baru untuk pengguna?
        │     ├── Ya  → MINOR (reset PATCH ke 0)
        │     └── Tidak → PATCH (bug fix / perbaikan internal)
```

Jika ragu antara dua pilihan, pilih yang lebih tinggi dampaknya bagi pengguna.

## Sinkronisasi versi

Saat versi berubah, file berikut harus ikut diperbarui agar konsisten:

| Lokasi | Contoh |
|---|---|
| `version/version.json` | `"major": 1, "minor": 0, "patch": 0, "build": 1` |
| `pubspec.yaml` | `version: 1.0.0+1` |
| `VERSION.md` | tabel riwayat versi |
| `version/README.md` | tabel "Versi saat ini" dan riwayat di bawah |
| Tag Git | `v1.0.0` (tanpa build number) |
| Branch rilis | `1.0.0` |

Tampilan versi di aplikasi saat ini juga ditulis manual `'1.0.0'` di beberapa layar
(`help_about_screen.dart`, `licenses_screen.dart`, `support_form.dart`,
`technical_issue_screen.dart`, `wear_settings_pages.dart`) — perbarui nilainya saat
versi naik.

## Bump otomatis dengan script

Semua langkah checklist rilis bisa dijalankan otomatis dengan `version/bump.ps1`
dari root repo `mobilefitsense`. Prasyarat: PowerShell 7+ (`pwsh`), Git, dan
Flutter tersedia di `PATH`.

```powershell
# Perbaikan bug  -> PATCH +1, BUILD +1
pwsh version/bump.ps1 -Part patch -Message "Perbaiki crash pada layar tidur"

# Fitur baru     -> MINOR +1, PATCH reset 0, BUILD +1
pwsh version/bump.ps1 -Part minor -Message "Tambah ringkasan nutrisi"

# Perubahan besar -> MAJOR +1, MINOR & PATCH reset 0, BUILD +1
pwsh version/bump.ps1 -Part major -Message "Ubah format data lokal"
```

Yang dikerjakan script:

1. Validasi `version/version.json`, tag Git belum ada, dan working tree bersih.
2. Menghitung versi baru sesuai `-Part` (major/minor/patch) dan BUILD `+1`.
3. Update `version/version.json`, `pubspec.yaml`, `VERSION.md`,
   `version/README.md`, `version/MAJOR.md`, `version/MINOR.md`, `version/PATCH.md`.
4. Update versi `'X.Y.Z'` yang ditampilkan di layar aplikasi:
   `help_about_screen.dart`, `licenses_screen.dart`, `support_form.dart`,
   `technical_issue_screen.dart`, `wear_settings_pages.dart`.
5. Menambah baris riwayat versi di `VERSION.md` dan `version/README.md`.
6. Menjalankan `flutter analyze` lalu `flutter test`.
7. Commit, push ke branch aktif, buat tag `vX.Y.Z`, dan push tag.
   Jika test gagal, perubahan file otomatis dikembalikan.

Opsi tambahan:

| Opsi | Fungsi |
|---|---|
| `-DryRun` | Tampilkan rencana perubahan tanpa menulis file/test/git |
| `-SkipTests` | Lewati `flutter analyze` dan `flutter test` |
| `-NoCommit` | Update file saja, tanpa commit/push/tag |
| `-NoPush` | Commit dan tag lokal, tanpa push ke remote |
| `-NoTag` | Jangan buat/push tag Git |
| `-AllowDirty` | Izinkan script berjalan walau working tree tidak bersih |
| `-Message "<teks>"` | Deskripsi perubahan untuk baris riwayat versi |

## Checklist rilis

Cara cepat: jalankan `pwsh version/bump.ps1 -Part <major|minor|patch> -Message "<deskripsi>"`.
Langkah manual yang setara dengan script:

- [ ] Tentukan jenis kenaikan: MAJOR / MINOR / PATCH.
- [ ] Update `version/version.json` (major, minor, patch, build).
- [ ] Update `pubspec.yaml` (`version: X.Y.Z+N`).
- [ ] Update bagian "Versi saat ini" dan riwayat di folder ini serta `VERSION.md`.
- [ ] Perbarui versi yang ditampilkan di layar aplikasi.
- [ ] Jalankan `flutter analyze` dan `flutter test`.
- [ ] Commit dan push ke branch rilis.
- [ ] Buat tag `vX.Y.Z` dan push tag.

## Riwayat versi

| Versi | Jenis | Perubahan |
|---|---|---|
| 2.0.0+4 | MAJOR | Perubahan besar |
| 1.1.0+3 | MINOR | Tambah fitur baru |
| 1.0.1+2 | PATCH | Perbaiki bug dan tingkatkan stabilitas |
| 1.0.0+1 | MAJOR awal | Rilis stabil pertama aplikasi FitSense |
