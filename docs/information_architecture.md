# Information Architecture (IA) â€” Sahabat Boni

> Status: FINAL (v1.0)

## 0. Catatan Penamaan
README repo saat ini menyebut aplikasi sebagai **"Si Boni"**, sementara seluruh dokumen SoT
menyebut **"Sahabat Boni"**. Untuk konsistensi traceability dokumen â†” kode â†” laporan akhir,
direkomendasikan:
- **Nama produk resmi**: "Sahabat Boni"
- **Nama maskot/karakter**: "Boni" (boleh dipakai standalone di UI, mis. "Ayo main sama Boni!")
- Update judul README repo dari "Si Boni" â†’ "Sahabat Boni" agar konsisten dengan dokumen ini.

## 1. Global Layout

| Konteks | Layout |
|---|---|
| Onboarding / Face Capture | Full screen, terpusat, tanpa navigasi |
| Halaman Aktivitas Anak | Header atas statis (tombol kembali kiri, tombol audio speaker kanan) + area konten bersih |
| Navigasi Pendamping (Orang Tua/Guru) | Bottom Navigation Bar ringkas: Beranda, Progres, Profil |

## 2. Route Map (Final)

| Route | Fungsi | Aktor |
|---|---|---|
| `/` | Splash screen, cek status login wajah | Sistem |
| `/login-camera` | Face capture pertama kali | Anak SLB |
| `/login-success` | Konfirmasi sukses login | Anak SLB |
| `/home` | Beranda, 3 menu utama | Anak SLB |
| `/tubuhku-rahasiaku` | Game sentuh avatar Boni | Anak SLB |
| `/video-animasi` | Daftar video edukasi | Anak SLB |
| `/video-player` | Pemutar video | Anak SLB |
| `/game-list` | Daftar 3 mini game | Anak SLB |
| `/game-matching` | Matching Game | Anak SLB |
| `/game-puzzle` | Puzzle Game | Anak SLB |
| `/game-warna` | Warna Game | Anak SLB |
| `/parent-gate` | Verifikasi PIN orang tua/guru | Orang Tua/Guru |
| `/progres` | Dashboard progres anak | Orang Tua/Guru |
| `/profil` | Profil anak (nama + foto) | Anak SLB / Orang Tua |


## 3. Navigasi Global (Bottom Navigation Bar)
Muncul di `/home`, `/progres`, `/profil`:

| Menu | Tujuan |
|---|---|
| Beranda | `/home` |
| Progres | `/parent-gate` â†’ (jika PIN benar) â†’ `/progres` |
| Profil | `/profil` |
