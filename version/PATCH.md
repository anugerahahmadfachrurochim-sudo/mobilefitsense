# PATCH — Perbaikan Bug

Bagian **PATCH** adalah angka ketiga pada `MAJOR.MINOR.PATCH`.
Naikkan PATCH jika hanya memperbaiki bug atau melakukan perbaikan internal
tanpa menambah fitur dan tanpa mengubah kompatibilitas data/alur.

```text
MAJOR.MINOR.PATCH+BUILD
              ▲
              └── angka ini
```

## Nilai saat ini

| Item | Nilai |
|---|---|
| PATCH | **0** |
| Contoh versi | `2.0.0+4` |
| Jika naik | `2.0.0+4` → `2.0.1+5` |

## Kapan PATCH harus naik

Naikkan PATCH jika salah satu kondisi berikut benar:

1. **Perbaikan crash/error** — aplikasi berhenti atau error saat kondisi tertentu.
2. **Perbaikan tampilan/UI** — layout terpotong, tombol tidak merespons, teks salah.
3. **Perbaikan sinkronisasi** — antrean offline gagal terkirim, data tidak tersimpan,
   atau data ganda.
4. **Perbaikan sensor/wearable** — pembacaan Health Connect, sensor jam, atau
   Data Layer ponsel–jam tidak akurat.
5. **Perbaikan lokalisasi** — terjemahan salah, format tanggal/angka keliru.
6. **Perbaikan performa/keamanan** — update dependency patch, optimasi yang tidak
   mengubah perilaku.

## Bukan alasan menaikkan PATCH

- Menambah halaman, metrik, bahasa, atau integrasi baru → **MINOR**.
- Mengubah format data lokal atau alur utama secara tidak kompatibel → **MAJOR**.
- Perubahan perilaku yang disengaja dan terlihat pengguna sebagai fitur → **MINOR**.

## Contoh nyata FitSense Mobile

| Perubahan | Alasan PATCH |
|---|---|
| Memperbaiki crash saat membuka layar tidur | Perbaikan bug |
| Memperbaiki antrean offline yang gagal sinkron saat koneksi kembali | Perbaikan bug |
| Memperbaiki layout kartu aktivitas yang terpotong di layar kecil | Perbaikan UI |
| Memperbaiki format tanggal pada riwayat nutrisi | Perbaikan bug |
| Memperbaiki pembacaan langkah dari Health Connect | Perbaikan integrasi |
| Memperbaiki teks terjemahan `id`/`en` yang salah | Perbaikan lokalisasi |
| Update dependency keamanan versi patch | Perbaikan internal |

## Yang wajib dilakukan saat PATCH naik

- [ ] Naikkan angka PATCH: `X.Y.Z`.
- [ ] Naikkan BUILD minimal `+1`.
- [ ] Update `version/version.json`, `pubspec.yaml`, `VERSION.md`, dan README folder ini.
- [ ] Tambahkan baris perbaikan di tabel riwayat versi.
- [ ] Pastikan tidak ada perubahan data/fitur yang tidak disengaja.
- [ ] Jalankan `pwsh version/bump.ps1 -Part patch -Message "..."` agar branch rilis
      `X.Y.Z`, commit rilis, annotated tag `vX.Y.Z` di commit yang sama, verifikasi
      `version/verify.ps1 -Tag vX.Y.Z -CheckGit`, serta push branch dan tag dibuat
      otomatis. Jika manual: commit di branch `X.Y.Z`, buat annotated tag `vX.Y.Z`
      di commit itu, push branch `X.Y.Z` lalu tag `vX.Y.Z`.

## Contoh urutan versi

```text
1.0.0+1  →  1.0.1+2   (bug fix)
1.0.1+2  →  1.0.2+3   (bug fix)
1.0.2+3  →  1.1.0+4   (fitur baru / MINOR)
1.1.0+4  →  1.1.1+5   (bug fix)
```
