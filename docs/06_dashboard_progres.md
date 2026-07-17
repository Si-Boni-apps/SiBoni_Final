# User Flow — Dashboard Progres (Mode Anak)

**Aktor:** Siswa

## Happy Path

1. Anak masuk dari Beranda (via badge bintang atau menu) → **Dashboard Progres** tampil.
2. Ditampilkan (read-only, visual besar & sederhana, minim angka mentah):
   - Total bintang terkumpul (ikon bintang + jumlah besar).
   - Persentase penyelesaian video (progress bar visual per video/keseluruhan).
   - Ringkasan hasil mini game (badge per game: Matching/Puzzle/Warna).
3. Audio ringkasan otomatis diputar saat halaman dibuka (BR-01), mis. "Kamu sudah dapat 12 bintang! Hebat!"
4. Anak menekan tombol "Rumah" untuk kembali ke Beranda.

## Alternate Flows

- **A1 — Belum ada progres sama sekali (anak baru):** tampilkan state kosong yang tetap positif ("Ayo mulai belajar untuk dapat bintang pertamamu!") bukan tampilan kosong/blank yang membingungkan.

## Exception Flows

- Tidak ada exception flow signifikan — halaman ini murni read-only dan tidak memiliki aksi yang bisa gagal.

## Diagram Alur

```
Beranda ──▶ Dashboard Progres (read-only) ──▶ kembali ke Beranda
```
