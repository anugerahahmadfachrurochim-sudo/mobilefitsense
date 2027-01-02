# MINOR — Fitur Baru yang Kompatibel

Bagian **MINOR** adalah angka kedua pada `MAJOR.MINOR.PATCH`.
Naikkan MINOR jika menambah fitur atau kemampuan baru tanpa merusak data,
alur, atau kompatibilitas dengan versi sebelumnya.

```text
MAJOR.MINOR.PATCH+BUILD
        ▲
        └── angka ini
```

## Nilai saat ini

| Item | Nilai |
|---|---|
| MINOR | **0** |
| Contoh versi | `2.0.0+4` |
| Jika naik | `2.0.0+4` → `2.1.0+5` |

## Kapan MINOR harus naik

Naikkan MINOR jika salah satu kondisi berikut benar:

1. **Fitur baru untuk pengguna** — halaman, alur, atau kemampuan baru yang bisa
   dipakai tanpa mengubah data lama.
2. **Metrik atau jenis data baru** — dukungan metrik kesehatan, jenis olahraga,
   atau ringkasan baru yang bersifat opsional.
3. **Dukungan bahasa/locale baru** — menambah terjemahan `id`, `en`, atau lainnya.
4. **Integrasi perangkat baru** — dukungan wearable, sensor, atau Health Connect
   baru yang tidak memutus integrasi lama.
5. **Endpoint backend baru yang dipakai** — selama endpoint lama tetap berjalan
   (backend naik MINOR lebih dulu).
6. **Perubahan model data yang aditif** — menambah field opsional yang tetap
   kompatibel dengan data tersimpan versi lama.

## Bukan alasan menaikkan MINOR

- Hanya memperbaiki bug, crash, atau salah tampil → **PATCH**.
- Refactor internal, rename variabel, update dependency tanpa fitur → **PATCH**.
- Perubahan yang merusak data/alur lama → **MAJOR**.

## Contoh nyata FitSense Mobile

| Perubahan | Alasan MINOR |
|---|---|
| Menambah halaman ringkasan nutrisi | Fitur baru, data lama tetap jalan |
| Menambah grafik progres atau riwayat mindfulness | Fitur baru |
| Menambah dukungan jenis olahraga baru | Kemampuan baru bersifat aditif |
| Menambah metrik kesehatan baru (misalnya HbA1c) | Data opsional baru |
| Menambah widget Wear OS untuk ringkasan aktivitas | Fitur baru di jam |
| Menambah field opsional pada model lokal | Kompatibel dengan data lama |
| Menambah dukungan bahasa baru | Fitur lokal tambahan |

## Yang wajib dilakukan saat MINOR naik

- [ ] Reset PATCH ke `0`: `X.Y.0`.
- [ ] Naikkan BUILD minimal `+1`.
- [ ] Update `version/version.json`, `pubspec.yaml`, `VERSION.md`, dan README folder ini.
- [ ] Pastikan data/pengaturan lama tetap terbaca (uji upgrade dari versi sebelumnya).
- [ ] Jika butuh endpoint baru, pastikan backend sudah tersedia (MINOR backend).
- [ ] Tambah/perbarui dokumentasi fitur dan terjemahan `id`/`en`.
- [ ] Jalankan `pwsh version/bump.ps1 -Part minor -Message "..."` agar branch rilis
      `X.Y.0`, commit rilis, annotated tag `vX.Y.0` di commit yang sama, verifikasi
      `version/verify.ps1 -Tag vX.Y.0 -CheckGit`, serta push branch dan tag dibuat
      otomatis. Jika manual: commit di branch `X.Y.0`, buat annotated tag `vX.Y.0`
      di commit itu, push branch `X.Y.0` lalu tag `vX.Y.0`.

## Contoh urutan versi

```text
1.0.0+1  →  1.1.0+2   (fitur baru)
1.1.0+2  →  1.1.1+3   (patch)
1.1.1+3  →  1.2.0+4   (fitur baru)
1.2.0+4  →  2.0.0+5   (breaking / MAJOR)
```
