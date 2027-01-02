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
| [`version.json`](version.json) | Versi saat ini dalam format mesin (major/minor/patch/build/branch/gitTag) |
| [`bump.exe`](bump.exe) | Script bump otomatis: naikkan versi, siapkan branch rilis `X.Y.Z`, update semua file, test, commit di branch rilis, annotated tag `vX.Y.Z`, verifikasi, push branch dan tag, lalu jadikan `X.Y.Z` default branch GitHub |
| [`verify.exe`](verify.exe) | Script verifikasi: cocokkan versi di semua file, branch rilis `X.Y.Z`, tag `vX.Y.Z`, dan (dengan `-CheckGit`) keberadaan annotated tag serta branch rilis di Git |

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
7. **Default branch GitHub selalu mengikuti versi rilis penuh `MAJOR.MINOR.PATCH`**
   (tanpa build number). Setiap bump MAJOR/MINOR/PATCH otomatis mengubah default
   branch ke branch rilis baru `X.Y.Z`, sehingga nama default branch sama dengan
   versi aplikasi yang dirilis.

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

| Lokasi | Contoh (versi saat ini) |
|---|---|
| `version/version.json` | `"major": 2, "minor": 0, "patch": 0, "build": 4`, `"version": "2.0.0"`, `"fullVersion": "2.0.0+4"`, `"branch": "2.0.0"`, `"gitTag": "v2.0.0"` |
| `pubspec.yaml` | `version: 2.0.0+4` |
| `VERSION.md` | tabel "Versi saat ini", kompatibilitas mobile, dan riwayat versi |
| `version/README.md` | tabel "Versi saat ini" dan riwayat di bawah |
| `version/MAJOR.md`, `MINOR.md`, `PATCH.md` | angka saat ini, contoh versi, dan rencana kenaikan berikutnya |
| Branch rilis | `2.0.0` — selalu sama dengan `MAJOR.MINOR.PATCH` (tanpa build number) |
| Tag Git | `v2.0.0` — annotated tag di commit rilis yang sama dengan branch rilis |

Tampilan versi di aplikasi saat ini juga ditulis manual `'2.0.0'` di beberapa layar
(`help_about_screen.dart`, `licenses_screen.dart`, `support_form.dart`,
`technical_issue_screen.dart`, `wear_settings_pages.dart`) — perbarui nilainya saat
versi naik.

**Branch rilis dan tag rilis adalah bagian dari versioning, bukan sekadar
dokumentasi:**

- Nama branch rilis = `X.Y.Z` (misalnya versi `2.0.0+4` → branch `2.0.0`).
- Tag rilis = `vX.Y.Z` (misalnya `v2.0.0`), dibuat sebagai **annotated tag**
  (`git tag -a`) di commit rilis, yaitu commit yang sama di puncak branch rilis
  saat rilis dibuat.
- Push ke branch rilis `X.Y.Z` menjalankan workflow CI (filter branch memakai
  pola `[0-9]*.[0-9]*.[0-9]*`), dan push tag `vX.Y.Z` menjalankan workflow
  rilis SLSA (`slsa-generic.yml`) yang memverifikasi versi di tag lalu
  membangun APK dan menerbitkan rilis GitHub.
- `version/verify.exe` gagal (exit code 1) bila branch rilis atau tag tidak
  sesuai versi.

## Bump otomatis dengan script

Semua langkah checklist rilis bisa dijalankan otomatis dengan `version/bump.exe`
dari root repo `mobilefitsense`. Prasyarat: PowerShell 7+ (`pwsh`), Git, dan
Flutter tersedia di `PATH`.

```powershell
# Perbaikan bug  -> PATCH +1, BUILD +1
version/bump.exe -Part patch -Message "Perbaiki crash pada layar tidur"

# Fitur baru     -> MINOR +1, PATCH reset 0, BUILD +1
version/bump.exe -Part minor -Message "Tambah ringkasan nutrisi"

# Perubahan besar -> MAJOR +1, MINOR & PATCH reset 0, BUILD +1
version/bump.exe -Part major -Message "Ubah format data lokal"
```

Yang dikerjakan script:

1. Validasi konsistensi versioning saat ini (`version/verify.exe`), tag Git
   belum ada (lokal maupun `origin`), dan working tree bersih.
2. Menghitung versi baru sesuai `-Part` (major/minor/patch) dan BUILD `+1`;
   branch rilis tujuan = `X.Y.Z` (versi baru tanpa build number).
3. Menyiapkan branch rilis `X.Y.Z`: pindah ke branch itu bila sudah ada dan
   tidak punya commit di luar HEAD, atau membuat branch baru dari HEAD. Script
   menolak bila branch `X.Y.Z` sudah ada dengan commit yang tidak dimiliki HEAD.
4. Update `version/version.json` (termasuk `branch` = `X.Y.Z` dan `gitTag` =
   `vX.Y.Z`), `pubspec.yaml`, `VERSION.md`, `version/README.md`,
   `version/MAJOR.md`, `version/MINOR.md`, `version/PATCH.md`.
5. Update versi `'X.Y.Z'` yang ditampilkan di layar aplikasi:
   `help_about_screen.dart`, `licenses_screen.dart`, `support_form.dart`,
   `technical_issue_screen.dart`, `wear_settings_pages.dart`.
6. Menambah baris riwayat versi di `VERSION.md` dan `version/README.md`.
7. Menjalankan `flutter analyze` lalu `flutter test`.
8. Commit di branch rilis, membuat **annotated tag** `vX.Y.Z` di commit rilis,
   memverifikasi dengan `version/verify.exe -Tag vX.Y.Z -CheckGit`, lalu push
   branch rilis (`git push -u origin X.Y.Z`) dan push tag (`git push origin vX.Y.Z`).
   Setelah push berhasil, default branch GitHub diubah ke `X.Y.Z` lewat GitHub API
   (token diambil dari `GITHUB_TOKEN`/`GH_TOKEN` atau `git credential fill`).
   Jika test atau verifikasi gagal sebelum push, perubahan file, commit, tag,
   dan branch rilis yang dibuat script dikembalikan ke kondisi semula.

Opsi tambahan:

| Opsi | Fungsi |
|---|---|
| `-DryRun` | Tampilkan rencana perubahan (termasuk branch rilis tujuan) tanpa menulis file/test/git |
| `-SkipTests` | Lewati `flutter analyze` dan `flutter test` |
| `-NoCommit` | Update file saja di branch aktif; tanpa pindah/buat branch rilis, commit, push, atau tag |
| `-NoPush` | Siapkan branch rilis, commit, dan tag lokal, tanpa push ke remote |
| `-NoTag` | Jangan buat/push tag Git (branch rilis tetap dibuat dan di-push) |
| `-AllowDirty` | Izinkan script berjalan walau working tree tidak bersih |
| `-Message "<teks>"` | Deskripsi perubahan untuk baris riwayat versi |

## Verifikasi versioning

Jalankan dari root repo `mobilefitsense`:

```powershell
# Konsistensi versi di semua file (version.json, pubspec.yaml, dokumen, layar aplikasi)
version/verify.exe

# Pastikan tag yang disebut cocok dengan versi di version.json
version/verify.exe -Tag v2.0.0

# Verifikasi penuh: versi + annotated tag v2.0.0 + branch rilis 2.0.0
# (commit tag dan HEAD harus termasuk dalam branch rilis, lokal atau origin)
version/verify.exe -Tag v2.0.0 -CheckGit
```

Exit code `0` berarti semua pemeriksaan lulus; exit code `1` menampilkan daftar
kesalahan (misalnya `branch` di `version.json` bukan `X.Y.Z`, tag bukan
annotated tag, atau branch rilis `X.Y.Z` belum ada).

## Checklist rilis

Cara cepat: jalankan `version/bump.exe -Part <major|minor|patch> -Message "<deskripsi>"`.
Langkah manual yang setara dengan script:

- [ ] Tentukan jenis kenaikan: MAJOR / MINOR / PATCH.
- [ ] Siapkan/pindah ke branch rilis `X.Y.Z`.
- [ ] Update `version/version.json` (major, minor, patch, build, `branch`: `X.Y.Z`, `gitTag`: `vX.Y.Z`).
- [ ] Update `pubspec.yaml` (`version: X.Y.Z+N`).
- [ ] Update bagian "Versi saat ini" dan riwayat di folder ini serta `VERSION.md`.
- [ ] Perbarui versi yang ditampilkan di layar aplikasi dan `version/MAJOR.md`, `MINOR.md`, `PATCH.md`.
- [ ] Jalankan `flutter analyze` dan `flutter test`.
- [ ] Commit di branch rilis `X.Y.Z`.
- [ ] Buat annotated tag `vX.Y.Z` di commit rilis tersebut.
- [ ] Verifikasi dengan `version/verify.exe -Tag vX.Y.Z -CheckGit`.
- [ ] Push branch rilis (`git push -u origin X.Y.Z`) dan tag (`git push origin vX.Y.Z`).

## Riwayat versi

| Versi | Jenis | Perubahan |
|---|---|---|
| 2.0.0+4 | MAJOR | Perubahan besar |
| 1.1.0+3 | MINOR | Tambah fitur baru |
| 1.0.1+2 | PATCH | Perbaiki bug dan tingkatkan stabilitas |
| 1.0.0+1 | MAJOR awal | Rilis stabil pertama aplikasi FitSense |
