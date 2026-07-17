# User Flow — Video Animasi

**Aktor:** Siswa

## Happy Path

1. Anak masuk dari Beranda → **Daftar Video** tampil (grid/list terkurasi, tanpa search bar — §5 out-of-scope).
2. Setiap item menampilkan thumbnail, judul, dan status (belum ditonton / sedang ditonton / selesai ✓).
3. Anak menekan salah satu video → **Video Player** terbuka, video mulai diputar via YouTube Player terintegrasi.
4. Anak menonton video hingga ≥80% durasi total.
5. Sistem menandai video sebagai **selesai** dan menyimpan progres ke database lokal (BR-04) → status berubah jadi ✓ di Daftar Video.
6. Anak menekan tombol kembali → kembali ke Daftar Video dengan status terbarui.

## Alternate Flows

- **A1 — Anak menonton ulang video yang sudah selesai:** diperbolehkan tanpa batas (FR-04 Repeatable Learning); status tetap ✓, tidak ada penambahan reward tambahan untuk tonton ulang.
- **A2 — Anak menjeda (pause) video di tengah:** progres waktu tonton tetap terhitung secara kumulatif dalam sesi tsb; jeda tidak mereset hitungan.

## Exception Flows

- **E1 — Anak keluar dari player sebelum mencapai 80%:** progres **tidak disimpan** (BR-04) — status tetap "belum ditonton" atau "sedang ditonton" (jika sistem membedakan level ini secara UI, opsional), video akan mulai dari awal saat dibuka kembali (bukan resume dari titik terakhir, untuk kesederhanaan implementasi).
- **E2 — Tidak ada koneksi internet (video via YouTube butuh koneksi):** sistem menampilkan pesan ramah "Video tidak bisa diputar sekarang, coba lagi nanti" — ini merupakan keterbatasan yang perlu dicatat, mengingat §3.1 menyebut konteks sekolah mungkin tidak punya internet stabil. **Catatan untuk tim produk:** video adalah satu-satunya fitur yang bergantung pada internet meski sisanya offline-first; perlu keputusan eksplisit (mis. video di-bundle lokal ke depannya) — didokumentasikan sebagai risiko, bukan diselesaikan diam-diam.

## Diagram Alur

```
Daftar Video ──▶ Video Player ──(tonton ≥80%)──▶ Progres tersimpan (✓) ──▶ kembali ke Daftar Video
                        │
                  (keluar < 80%)
                        ▼
              Progres TIDAK tersimpan ──▶ kembali ke Daftar Video (status tetap semula)
```
