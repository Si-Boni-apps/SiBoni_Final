# User Flow — Navigasi Beranda

**Aktor:** Siswa

## Happy Path

1. Anak masuk ke Beranda → audio sapaan otomatis diputar (BR-01): "Halo! Mau belajar apa hari ini?"
2. Beranda menampilkan 3 `PrimaryMenuCard`: **Tubuhku Rahasiaku**, **Game**, **Video Animasi**, plus badge kecil jumlah bintang total di pojok atas.
3. Anak menekan salah satu kartu → audio label diputar sebentar (mis. "Tubuhku Rahasiaku") lalu transisi ke halaman terkait.
4. Dari halaman manapun, anak dapat menekan tombol "Rumah" (selalu di posisi sama) untuk kembali ke Beranda kapan saja.

## Alternate Flows

- **A1 — Anak menekan badge bintang:** diarahkan ke Dashboard Progres (Anak).
- **A2 — Anak diam tanpa aksi > 20 detik di Beranda:** sistem mengulang audio sapaan sekali (bukan berulang terus, untuk menghindari kebisingan berlebih) sebagai reminder lembut.

## Exception Flows

- **E1 — Aplikasi dibuka dari background saat sedang di tengah Game/Video:** sistem kembali ke layar terakhir yang aktif (bukan otomatis ke Beranda), kecuali sesi sudah lebih dari 30 menit tidak aktif → kembali ke Beranda sebagai state aman default.

## Diagram Alur

```
Beranda
 ├─▶ Tubuhku Rahasiaku
 ├─▶ Hub Mini Games
 ├─▶ Daftar Video Animasi
 ├─▶ (badge bintang) Dashboard Progres
 └─▶ (ikon kecil pojok, non-mencolok) Gerbang PIN Pendamping
```
