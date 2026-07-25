# Si Boni — Aplikasi Edukasi Pengenalan Tubuh untuk ABK

Aplikasi mobile edukasi seksual dan perlindungan diri yang dirancang khusus untuk Anak Berkebutuhan Khusus (ABK) di Sekolah Luar Biasa (SLB). Studi kasus implementasi di **SLB Negeri 2 Yogyakarta**. Aplikasi membantu anak mengenali batasan tubuh, memahami area pribadi, dan mempelajari cara melindungi diri melalui media pembelajaran interaktif berbasis gamifikasi — dengan progres belajar tersimpan lokal di perangkat.

## Anggota Tim

| Nama | Peran |
|------|-------|
| **Nazwa Meilany Fauziah** | Ketua Kelompok & Project Manager — Mengoordinasi pengerjaan, menjembatani komunikasi dengan SLB N 2 Yogyakarta, menyusun laporan akhir, validasi keselarasan output proyek. |
| **Sofa Chasani Wibisono** | Developer & System Architect — Merancang arsitektur MVVM via Provider, mengimplementasikan logika game interaktif, integrasi TTS dan database lokal. |
| **Ridho Kurniawan** | Front-End Developer — Menerjemahkan desain visual ke komponen Flutter, menyusun tata letak halaman, memastikan kerapian transisi dan UI yang reusable. |
| **Akmaliyah Hidayatul Jannah** | UI/UX Designer — Riset kebutuhan ABK berbasis UCD, wireframing, desain aset visual maskot Si Boni dengan skema high-contrast ramah tunagrahita. |
| **Kanaya Ailsa Sudarjono** | UI/UX Designer — Prototyping antarmuka, static image slicing untuk puzzle, usability testing langsung di lapangan. |

## Struktur Folder

```
lib/
├── backend/
│   ├── models/          — Blueprint data (User, Progress, Game)
│   ├── providers/       — State management & logika bisnis (MVVM)
│   └── services/        — Abstraksi database, auth, penyimpanan lokal
├── frontend/
│   ├── main.dart        — Entry point, routing, MultiProvider binding
│   └── screens/
│       ├── auth/        — Login, registrasi wajah, onboarding
│       ├── dashboad/    — Beranda, profil, progres, navigasi utama
│       ├── edukasi/     — Tubuhku Rahasiaku, video animasi
│       └── game/        — Mini games (menjodohkan, mewarnai, puzzle)
assets/
├── images/              — Gambar background, ilustrasi, canvas
└── icons/               — Aset maskot Boni & fragmentasi puzzle
```

## Fitur Utama

- **Onboarding & Face Capture** — Foto wajah sebagai identitas visual anak (tanpa login manual)
- **Tubuhku Rahasiaku** — Interaksi hotspot pada karakter Boni untuk belajar area aman/sensitif
- **Video Animasi** — Daftar video edukasi dengan tracking progres
- **Mini Games** — 3 game interaktif: mencocokkan, mewarnai, puzzle bergambar
- **Dashboard Progres** — Ringkasan bintang dan pencapaian belajar
- **Mode Pendamping** — Akses laporan perkembangan untuk guru/orang tua (dilindungi PIN)

## Teknologi yang Digunakan

| Komponen | Teknologi |
|----------|-----------|
| Framework | Flutter (Dart 3.x) |
| State Management | Provider (MVVM) |
| Database | SQLite (`sqflite`) |
| TTS | `flutter_tts` (Bahasa Indonesia, speechRate 0.4, pitch 1.3) |
| Video Player | `video_player` |
| Face Detection | Google ML Kit (on-device, tanpa server) |
| Camera | `camera` |
| Penyimpanan | `shared_preferences`, `path_provider` |
| Export Laporan | `excel` |

## URL Repository

[https://github.com/Si-Boni-apps/SiBoni_Final.git](https://github.com/Si-Boni-apps/SiBoni_Final.git)

## URL Deployment

APK rilis tersedia di **GitHub Releases**:  
[https://github.com/Si-Boni-apps/SiBoni_Final/releases](https://github.com/Si-Boni-apps/SiBoni_Final/releases)

## Cara Menjalankan

```bash
git clone https://github.com/Si-Boni-apps/SiBoni_Final.git
cd SiBoni_Final
flutter pub get
flutter run
```

> **Catatan**: Aplikasi hanya dapat dijalankan di perangkat Android (fisik atau emulator) karena menggunakan kamera, ML Kit, dan database lokal.
