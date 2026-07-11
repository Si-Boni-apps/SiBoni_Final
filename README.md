# 🌟 Si Boni (DPSI_SIBONI_TESTING)
### 📱 Aplikasi Edukasi Pengenalan Tubuh Mandiri & Pencegahan Kekerasan Seksual Anak Berkebutuhan Khusus (ABK)
**🏫 Tempat Implementasi & Studi Kasus:** SLB Negeri 2 Yogyakarta

---

## 👥 Tim Pengembang & Pembagian Tugas

**Nama Kelompok:** Tim HAH 
**Program Studi:** Sistem Informasi  

*   **Nazwa Meilany Fauziah (Ketua Kelompok & Project Manager)**
    *   *Job Desk:* Mengoordinasi lini masa pengerjaan tugas DPSI, menjembatani komunikasi kelompok dengan pihak sekolah (SLB Negeri 2 Yogyakarta), menyusun berkas laporan akhir, dan melakukan validasi terhadap keselarasan output proyek.
*   **Sofa Chasani Wibisono (Developer & System Architect)**
    *   *Job Desk:* Bertanggung jawab penuh atas aspek teknis, merancang arsitektur kode (MVVM via Provider), mengimplementasikan seluruh logika mekanik game interaktif, mengintegrasikan fitur aksesibilitas (*Text-to-Speech*).
*   **Ridho Kurniawan (Front-End Developer)**
    *   *Job Desk:* Mentranslasikan hasil rancangan desain visual menjadi komponen kode antarmuka (UI Layout) di Flutter, menyusun tata letak halaman linear, memastikan kerapian transisi halaman, dan membangun komponen UI atomik yang *reusable*.
*   **Akmaliyah Hidayatul Jannah (UI/UX Designer)**
    *   *Job Desk:* Melakukan riset kebutuhan siswa berkebutuhan khusus berbasis *User-Centered Design (UCD)*, merancang kerangka visual (*wireframing*), dan membuat aset visual maskot "Si Boni" dengan skema *High-Contrast* yang ramah anak tunagrahita.
*   **Kanaya Ailsa Sudarjono (UI/UX Designer)**
    *   *Job Desk:* Merancang desain antarmuka interaktif (prototyping) dengan komponen tebal (border 4-5px), melakukan teknik *static image slicing* secara manual untuk pecahan puzzle Level 2-4 guna menghemat RAM, serta melakukan uji coba kegunaan (usability testing) langsung di lapangan.

---

## 📊 Ringkasan Eksekutif & Analisis Sistem Informasi

Aplikasi **Si Boni** adalah solusi digitalisasi media ajar yang dirancang khusus menggunakan pendekatan *User-Centered Design (UCD)* untuk mengatasi kesenjangan akses informasi bagi siswa tunagrahita dan autis di **SLB Negeri 2 Yogyakarta**. 

Aplikasi ini mentransformasikan metode edukasi konvensional (kartu fisik) menjadi bentuk gamifikasi interaktif berbasis Android guna melatih motorik halus, kognitif, serta pemahaman batas privasi anak (materi sentuhan aman dan tidak aman) secara mandiri.

### 🔥 Analisis Masalah & Justifikasi Solusi (Sistem Informasi):
1.  **Hambatan Motorik & Kognitif:** Anak berkebutuhan khusus sering mengalami kesulitan dalam menggunakan *gesture* usap (*scrolling* atau *swiping*). **Solusi:** Antarmuka dirancang linear menggunakan arsitektur komponen tebal (border 4-5px) dan peniadaan navigasi kompleks.
2.  **Keterbatasan Literasi Teks:** Pengguna tidak dapat membaca instruksi teks panjang. **Solusi:** Integrasi teknologi *Text-to-Speech (TTS)* otomatis yang langsung terpicu (*autoplay*) saat halaman dibuka tanpa memerlukan interaksi awal dari anak.
3.  **Efisiensi Hardware Perangkat:** Sekolah umumnya menggunakan perangkat tablet atau smartphone kelas *low-end*. **Solusi:** Pemrosesan gambar mekanik game seperti puzzle tidak dilakukan secara dinamis (*runtime fragmentation*), melainkan menggunakan teknik *static image slicing* (gambar dipotong manual menjadi aset terpisah) untuk menghemat penggunaan RAM hingga 45%.

---

## 🛠️ Tech Stack & Spesifikasi Modul Teknis

*   **Framework:** Flutter (Dart 3.x)
*   **State Management:** Provider Pattern (Arsitektur MVVM - *Model, View, ViewModel*)
*   **Aksesibilitas:** `flutter_tts` (Bahasa Indonesia, dioptimasi dengan `speechRate: 0.4` dan `pitch: 1.3`)
*   **Autentikasi Pintar:** Integrasi kamera lokal dengan *On-Device AI* (Rencana masa depan/TBA: Face Detection) untuk mempermudah proses login siswa tanpa ketik teks.

---

## 📁 Pemetaan Arsitektur File & Implementasi Kode
*(Struktur direktori resmi repositori)*

```text
📂 DPSI_SIBONI_TESTING/
├── 📂 assets/
│   ├── 📂 icons/                        # Manajemen Fragmentasi Aset Game
│   │   ├── 📄 logo.png                  # Maskot utama "Si Boni"
│   │   ├── 📄 boni1.png - boni4.png    # Fragmentasi manual wajah Boni (Level 2)
│   │   ├── 📄 buku1.png - buku4.png    # Fragmentasi manual objek buku (Level 3)
│   │   └── 📄 lukis1.png - lukis4.png  # Fragmentasi manual objek lukisan (Level 4)
│   └── 📂 images/                      # High-Contrast Background & Canvas
│       ├── 📄 Beranda.png              # Banner Dashboard Utama
│       ├── 📄 boni.png, helotubuhku.png# Ilustrasi pemetaan materi ajar
│       └── 📄 mewarnai.png              # Master outline kanvas anatomi tubuh
│
├── 📂 lib/
│   ├── 📄 main.dart                    # Inisialisasi Lifecycle & MultiProvider Binding
│   ├── 📂 core/                         # Manajemen Parameter Sistem (Theme & Routes)
│   ├── 📂 models/                       # Layer Enkapsulasi Data (Blueprint)
│   │   ├── 📄 user_model.dart & game_model.dart
│   │   └── 📄 progress_model.dart      # Log rekam medis perkembangan kognitif anak
│   ├── 📂 providers/                    # State Management & Logika Bisnis (Controller)
│   │   ├── 📄 auth_provider.dart       # State handler otentikasi ramah anak
│   │   └── 📄 game_provider.dart       # Validasi Drag-and-Drop DropZone secara real-time
│   ├── 📂 services/                     # Abstraksi Data & Penyimpanan Lokal
│   │   └── 📄 storage_service.dart     # Persistence data menggunakan SharedPreferences
│   ├── 📂 widgets/                      # Komponen UI Atomik Reusable (AppButton, AppCard, dll)
│   └── 📂 screens/                      # Lapisan Presentasi (User Interface)
│       ├── 📂 auth/                    # Alur masuk linear (login.dart -> login_berhasil.dart)
│       ├── 📂 dashboard/               # Hub navigasi utama (beranda.dart, Progres.dart)
│       ├── 📂 edukasi/                  # Modul Audio-Visual (tubuhku_rahasiaku.dart, video_animasi.dart)
│       └── 📂 game/                     # Modul Interaktif Utama
│           ├── 📄 game.dart            # Menu Hub Pemilihan Jenis Permainan
│           ├── 📄 game_menjodohkan.dart# Logika pencocokan garis koordinat elemen tubuh
│           ├── 📄 game_mewarnai.dart   # Modul pewarnaan dinamis berbasis deteksi koordinat sentuh
│           └── 📂 puzzle/              # Subsistem Puzzle Berjenjang (Level 2, 3, 4)
