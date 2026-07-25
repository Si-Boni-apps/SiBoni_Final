# User Flow — Mode Pendamping & Laporan Perkembangan

**Aktor:** Guru, Orang Tua

## Happy Path

1. Pendamping menekan ikon kecil "Untuk Pendamping" di pojok Beranda → **Gerbang PIN** tampil.
2. Pendamping memasukkan PIN 4 digit yang di-set saat onboarding.
3. PIN benar → **Pilih Peran**: Guru atau Orang Tua.
4. Pilih **Guru** → **Laporan Perkembangan** menampilkan data seluruh siswa di kelas asuhnya (scope kelas, §2 hak akses Guru).
   Pilih **Orang Tua** → **Laporan Perkembangan** menampilkan data anak yang terhubung ke akunnya saja (scope 1 anak, §2 hak akses Orang Tua).
5. Laporan menampilkan: bintang per siswa/anak, % video selesai, hasil per mini game — read-only, tanpa opsi edit apa pun.
6. Pendamping menekan "Export/Cetak Laporan" → **Export/Cetak Laporan** (FR-02) menghasilkan file (mis. PDF) atau memicu dialog cetak sistem.
7. Pendamping menekan "Kembali ke Mode Anak" → langsung ke Beranda tanpa perlu PIN ulang.

## Alternate Flows

- **A1 — Guru dengan lebih dari 1 kelas asuhan (jika berlaku):** tampilkan selector kelas sebelum masuk Laporan Perkembangan.
- **A2 — Orang Tua dengan lebih dari 1 anak terhubung di perangkat yang sama:** tampilkan selector anak.

## Exception Flows

- **E1 — PIN salah:** tampilkan pesan error ramah, hitung percobaan gagal. Setelah **3x gagal berturut-turut**, terapkan cooldown 30 detik sebelum input diizinkan lagi (mitigasi anak coba-coba PIN acak).
- **E2 — Lupa PIN:** karena tidak ada server/akun cloud (§3.1), reset PIN hanya bisa dilakukan via jalur reset lokal (mis. hapus data & onboarding ulang) — ini konsekuensi arsitektur local-only yang perlu dikomunikasikan eksplisit ke sekolah/orang tua saat pelatihan penggunaan aplikasi, bukan diselesaikan diam-diam dalam UI.
- **E3 — Belum ada data siswa/anak untuk ditampilkan:** tampilkan state kosong informatif, bukan halaman kosong/error.
- **E4 — Export gagal (mis. tidak ada printer terhubung untuk cetak):** tampilkan pesan error jelas dengan opsi "Coba Lagi" atau "Simpan sebagai File" sebagai fallback.

## Diagram Alur

```
Beranda ──▶ Gerbang PIN ──(salah, <3x)──▶ ulangi
                │ (salah, 3x) ──▶ Cooldown 30 detik ──▶ ulangi
                │ (benar)
                ▼
          Pilih Peran (Guru / Orang Tua)
                │
                ▼
        Laporan Perkembangan (scope sesuai peran)
                │
                ▼
        Export/Cetak Laporan
                │
                ▼
        Kembali ke Mode Anak (Beranda)
```
