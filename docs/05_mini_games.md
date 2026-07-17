# User Flow — Mini Games (Matching, Puzzle, Warna)

**Aktor:** Siswa

## Happy Path (umum untuk ketiga game)

1. Anak masuk dari Beranda → **Hub Mini Games** menampilkan 3 `MiniGameCard`: Matching, Puzzle, Warna, masing-masing dengan badge bintang yang sudah didapat.
2. Anak memilih satu game → layar game terbuka dengan instruksi audio otomatis sesuai jenis game.
3. Anak menyelesaikan aktivitas game hingga mencapai **layar konfirmasi sukses**.
4. Sistem menambahkan bintang **hanya pada titik ini** (BR-03) dan langsung menyimpan ke database lokal.
5. `SuccessConfirmationScreen` tampil dengan selebrasi ringan + audio positif, tombol "Main Lagi" dan "Kembali ke Hub".

## Detail per Game

### Matching Game (tarik garis tubuh–pakaian)
- Anak menarik garis dari item pakaian ke bagian tubuh yang sesuai.
- **A1 (alternatif aksesibilitas):** anak dapat tap item pakaian lalu tap target tubuh (tap-to-select) sebagai pengganti drag jika kesulitan motorik (lihat Design System §8).
- Pasangan salah: item kembali ke posisi semula dengan animasi lembut + audio dorongan positif ("Coba lagi ya!") — bukan audio negatif/mengoreksi keras.
- Semua pasangan benar → lanjut ke konfirmasi sukses.

### Puzzle Game (susun 4 potongan gambar)
- Anak drag & drop 4 potongan ke slot yang sesuai (atau tap-to-select/tap-to-place, alternatif aksesibilitas).
- Potongan yang benar terkunci di tempat (snap), potongan salah bisa dicoba ulang tanpa batas.
- 4 potongan terpasang benar → lanjut ke konfirmasi sukses.

### Warna Game (mewarnai siluet tubuh)
- Anak memilih warna dari palet lalu tap area siluet untuk mewarnai (fill area).
- Tidak ada "jawaban benar/salah" — game bersifat ekspresif/bebas.
- Kondisi selesai: anak menekan tombol "Selesai" setelah mewarnai (minimal 1 area, tidak ada requirement kaku) → lanjut ke konfirmasi sukses.

## Alternate Flows

- **A2 — Anak mengulang game yang sudah pernah selesai:** diizinkan tanpa batas (FR-04); apakah bintang bertambah lagi setiap pengulangan atau hanya dihitung sekali per game **perlu keputusan bisnis eksplisit** — didokumentasikan sebagai open question di UCIC `star_scoring_logic.md`, bukan diasumsikan diam-diam.

## Exception Flows

- **E1 — Anak keluar dari game sebelum layar konfirmasi sukses:** tidak ada bintang ditambahkan, progres parsial tidak disimpan (konsisten BR-03 "hanya jika ... layar konfirmasi sukses muncul").
- **E2 — Anak menutup aplikasi paksa tepat setelah konfirmasi sukses tapi sebelum kembali ke Hub:** karena penyimpanan terjadi **saat itu juga** (BR-03), bintang tetap tersimpan meski aplikasi ditutup mendadak setelahnya.

## Diagram Alur

```
Hub Mini Games ──▶ [Matching | Puzzle | Warna]
                          │
                 (selesai sampai layar konfirmasi)
                          ▼
              Bintang +1, tersimpan lokal (BR-03)
                          ▼
                SuccessConfirmationScreen ──▶ "Main Lagi" (ulangi) / "Kembali" (Hub)
```
