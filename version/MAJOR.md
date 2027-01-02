# MAJOR — Perubahan Besar / Breaking

Bagian **MAJOR** adalah angka pertama pada `MAJOR.MINOR.PATCH`.
Naikkan MAJOR jika perubahan membuat versi aplikasi lama tidak kompatibel lagi
dengan data, alur, platform, atau backend yang sudah ada.

```text
MAJOR.MINOR.PATCH+BUILD
  ▲
  └── angka ini
```

## Nilai saat ini

| Item | Nilai |
|---|---|
| MAJOR | **2** |
| Contoh versi | `2.0.0+4` |
| Jika naik | `2.0.0+4` → `3.0.0+5` |

## Kapan MAJOR harus naik

Naikkan MAJOR jika salah satu kondisi berikut benar:

1. **Format/struktur data lokal berubah tidak kompatibel** — database lokal,
   cache, atau antrean offline (queued writes) dari versi lama tidak bisa dibaca
   tanpa migrasi khusus.
2. **Alur utama berubah total** — onboarding, login, sinkronisasi, atau navigasi
   utama dirombak sehingga pengguna lama harus beradaptasi ulang.
3. **Kontrak backend berubah tidak kompatibel** — backend naik MAJOR dan mobile
   wajib menyesuaikan request/response.
4. **Dukungan platform dihentikan** — minimum versi Android/Wear OS dinaikkan
   atau perangkat lama tidak lagi didukung.
5. **Izin atau integrasi sistem berubah besar** — misalnya kebijakan izin Health
   Connect/sensor berubah dan pengguna wajib mengatur ulang.
6. **Fitur inti dihapus atau diganti** dengan perilaku yang tidak kompatibel.

## Bukan alasan menaikkan MAJOR

- Menambah halaman, metrik, bahasa, atau integrasi baru → **MINOR**.
- Memperbaiki bug, crash, atau tampilan → **PATCH**.
- Refactor internal, upgrade dependency, atau perubahan kode tanpa dampak
  kompatibilitas → **PATCH** (atau MINOR bila disertai fitur).
- Redesign warna/ikon kecil yang tidak mengubah alur → **MINOR/PATCH** sesuai dampak.

## Contoh nyata FitSense Mobile

| Perubahan | Alasan MAJOR |
|---|---|
| Mengganti format penyimpanan lokal aktivitas/tidur/nutrisi sehingga data lama tidak terbaca | Wajib migrasi data pengguna |
| Menghapus atau mengubah total alur onboarding dan pemilihan goal | Pengalaman pengguna lama berubah total |
| Menaikkan minimum Android/Wear OS yang didukung | Perangkat lama tidak bisa update |
| Mengubah struktur antrean offline sehingga data tertunda dari versi lama tidak bisa dikirim | Risiko kehilangan data |
| Backend merilis API 2.0 dan mobile lama tidak lagi didukung | Breaking kontrak API |
| Mengganti mekanisme autentikasi (misalnya Firebase Auth ke metode lain) | Semua pengguna harus login ulang/beradaptasi |

## Yang wajib dilakukan saat MAJOR naik

- [ ] Reset MINOR dan PATCH ke `0`: `X.0.0`.
- [ ] Naikkan BUILD minimal `+1`.
- [ ] Update `version/version.json`, `pubspec.yaml`, `VERSION.md`, dan README folder ini.
- [ ] Siapkan migrasi data lokal/pengguna bila format data berubah.
- [ ] Uji upgrade dari versi 1.x ke versi baru (bukan hanya instalasi bersih).
- [ ] Koordinasikan dengan backend/ML bila kontrak API berubah.
- [ ] Tulis catatan rilis yang menjelaskan perubahan breaking.
- [ ] Jalankan `pwsh version/bump.ps1 -Part major -Message "..."` agar branch rilis
      `X.0.0`, commit rilis, annotated tag `vX.0.0` di commit yang sama, verifikasi
      `version/verify.ps1 -Tag vX.0.0 -CheckGit`, serta push branch dan tag dibuat
      otomatis. Jika manual: commit di branch `X.0.0`, buat annotated tag `vX.0.0`
      di commit itu, push branch `X.0.0` lalu tag `vX.0.0`.

## Contoh urutan versi

```text
1.4.2+7  →  2.0.0+8   (breaking)
2.0.0+8  →  2.0.1+9   (patch)
2.0.1+9  →  2.1.0+10  (minor)
2.1.0+10 →  3.0.0+11  (breaking)
```
