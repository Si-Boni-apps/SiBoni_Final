# Software Requirements Specification (SRS) â€” Sahabat Boni

> Status: FINAL (v1.0) â€” direkonsiliasi dari 2 draf SoT sebelumnya.
> Perubahan dari draf awal dicatat di bagian **Change Log** di akhir dokumen.

## 1. Tujuan Sistem
Sahabat Boni adalah aplikasi mobile edukasi seksual dan perlindungan diri yang dirancang
khusus untuk Anak Berkebutuhan Khusus (ABK) di Sekolah Luar Biasa (SLB), dengan studi kasus
implementasi di SLB Negeri 2 Yogyakarta. Aplikasi ini membantu anak mengenali batasan tubuh,
memahami area tubuh yang bersifat pribadi, dan mempelajari cara melindungi diri melalui media
pembelajaran interaktif, aman, dan mudah dipahami.

## 2. Aktor Pengguna

| Aktor | Hak Akses |
|---|---|
| Anak SLB (Pengguna Utama) | Akses materi belajar, menonton video edukasi, bermain 3 mini game, melihat hasil belajar sendiri |
| Orang Tua / Guru | melihat progre progres anak, tidak mengubah data langsung |

## 3. Tech Stack

| Komponen | Pilihan |
|---|---|
| Client Framework | Flutter (Dart 3.x), target Android & iOS |
| State Management | Provider Pattern (arsitektur MVVM) |
| Animasi & Interaksi | `CustomPainter` + `GestureDetector` bawaan Flutter untuk drag & drop, sentuh |
| Media Player | `youtube_player_flutter` untuk video edukasi |
| Aksesibilitas | `flutter_tts` (Bahasa Indonesia, speechRate 0.4, pitch 1.3) |
| Database | **Lokal saja** â€” SQLite / Hive / Isar (lihat keputusan Â§3.1) |

### 3.1 Keputusan Arsitektur: Local-Only, Tanpa Cloud Backend

**Keputusan final: seluruh data disimpan lokal di perangkat (offline).** Alasan:
1. **Konsistensi dengan Business Rules** â€” aturan "verifikasi wajah diproses di sisi klien
   secara localhost" hanya masuk akal jika seluruh pipeline data juga lokal.
2. **Privasi & keamanan data anak** â€” data wajah dan riwayat interaksi terkait materi
   sensitif (perlindungan dari kekerasan seksual) adalah data yang sangat sensitif.
   Menyimpannya di cloud menambah permukaan risiko (kebocoran data, kepatuhan regulasi
   perlindungan data anak) tanpa manfaat fungsional yang jelas untuk use case ini.
3. **Konteks infrastruktur SLB** â€” sekolah target kemungkinan tidak punya koneksi internet
   stabil; ketergantungan pada cloud akan mengganggu keandalan aplikasi di lapangan.

Jika di masa depan dibutuhkan sinkronisasi multi-perangkat (mis. guru memantau banyak anak
dari satu dashboard terpusat), itu didefinisikan sebagai **fitur out-of-scope versi ini** dan
perlu SoT/SRS terpisah dengan kajian keamanan data anak yang lebih ketat.

## 4. In-Scope Features

1. **Registrasi Wajah (Face Capture)** â€” pengambilan foto wajah via kamera depan saat
   onboarding pertama kali, disimpan lokal sebagai identitas visual anak.
2. **Beranda** â€” 3 menu utama: Tubuhku Rahasiaku, Game, Video Animasi.
3. **Game "Tubuhku Rahasiaku"** â€” karakter Boni tampak depan/belakang dengan hotspot
   interaktif di tiap bagian tubuh, memberi respons aman/tidak aman.
4. **Video Animasi** â€” daftar video edukasi terkunci (tidak bisa cari bebas), diputar via
   YouTube Player terintegrasi.
5. **3 Mini Games**:
   - Matching Game (tarik garis, mencocokkan tubuhâ€“pakaian)
   - Puzzle Game (susun 4 potongan gambar, drag & drop)
   - Warna Game (mewarnai siluet tubuh)
6. **Dashboard Progres** â€” jumlah bintang, % penyelesaian video, hasil mini game
  

## 5. Out-of-Scope Features
- Pencarian video YouTube bebas.
- Autentikasi/server cloud apa pun.
- Login manual dengan username & password untuk Anak SLB.
- Sinkronisasi progres lintas-perangkat (lihat Â§3.1).

## 6. Business Rules

| Aturan | Deskripsi |
|---|---|
| **BR-01 Audio Otomatis** | Setiap halaman memutar audio panduan otomatis (autoplay) segera setelah halaman dimuat, tanpa perlu interaksi awal anak. |
| **BR-02 Danger State** | Saat area tubuh sensitif disentuh: bingkai merah tebal (`#D32F2F`) mengunci layar, audio peringatan tegas diputar berulang, tombol kembali terkunci minimal 3 detik, tidak bisa di-skip (unskippable). |
| **BR-03 Pembaruan Skor** | Bintang bertambah **hanya** jika anak menyelesaikan mini game hingga layar konfirmasi sukses muncul; data langsung tersimpan ke database lokal saat itu juga. |
| **BR-04 Syarat Progres Video** | Progres video dianggap selesai jika anak menonton **minimal 80%** durasi video; jika keluar sebelum itu, progres tidak disimpan. |
| **BR-05 Akses Dashboard Orang Tua** | Wajib melalui `/parent-gate` (verifikasi PIN numerik) sebelum masuk ke `/progres`. |

## 7. Change Log (dari draf sebelumnya)
- Menghapus duplikasi 2 versi SRS â†’ digabung jadi satu versi final.
- Menghapus referensi Supabase di UC-002 â†’ diganti database lokal (lihat Â§3.1).
- Menambahkan BR-04 dan BR-05 yang sebelumnya implisit di User Flow tapi tidak
  dinyatakan eksplisit sebagai Business Rule.
- Standarisasi nama produk menjadi **"Sahabat Boni"** (README repo sebelumnya memakai
  "Si Boni" sebagai nama pendek/nickname â€” direkomendasikan disamakan, lihat catatan di
  `information_architecture.md`).
