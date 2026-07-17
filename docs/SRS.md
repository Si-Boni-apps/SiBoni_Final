# Software Requirements Specification — Sahabat Boni

> **Status:** v2

## 1. Tujuan Sistem

Sahabat Boni adalah aplikasi mobile edukasi seksual dan perlindungan diri yang dirancang
khusus untuk Anak Berkebutuhan Khusus (ABK) di Sekolah Luar Biasa (SLB), dengan studi kasus
implementasi di SLB Negeri 2 Yogyakarta. Aplikasi membantu anak mengenali batasan tubuh,
memahami area tubuh yang bersifat pribadi, dan mempelajari cara melindungi diri melalui media
pembelajaran interaktif, aman, dan mudah dipahami — berbasis **konten statis (Materi & Game)**
yang disiapkan tim pengelola konten, dengan **progres belajar tersimpan lokal di perangkat**.

## 2. Aktor Pengguna

Sebelumnya tidak ada
aktor yang bertanggung jawab menyiapkan konten. Selain itu, karena sistem **belum menerapkan OOP**
(tidak ada hierarki class User → Siswa/Guru/OrangTua), aktor pada dokumen ini dimodelkan sebagai
**persona/peran akses**, bukan entitas data yang tersimpan (lihat §3.2 mengapa data pengguna tidak
dipersist). Guru dan Orang Tua sebelumnya dua baris terpisah dengan hak akses hampir identik →
**digabung menjadi satu persona "Pendamping"** dengan atribut `scope` yang membedakan cakupan data
yang bisa dilihat.

| No | Aktor/Persona | Deskripsi Peran | Tujuan (Goal) | Hak Akses | Data Tersimpan? |
|---|---|---|---|---|---|
| 1 | **Siswa** | Penerima manfaat utama; menggunakan aplikasi untuk belajar mengenali hak atas tubuh dan cara melindungi diri | Memperoleh kemandirian mengenali batasan tubuh, batasan sentuhan, dan cara melindungi diri | Mengakses Materi & Game, melihat Progres milik perangkat yang dipakai (*read-only*) | **Tidak** — tidak ada tabel/entitas "Siswa" (§3.2) |
| 2 | **Pendamping** (gabungan Guru + Orang Tua) | Fasilitator/pengawas yang memantau progres belajar melalui perangkat yang sama dengan anak | Memahami sejauh mana anak menguasai materi, mendapat literasi topik yang sebelumnya tabu | Melihat ringkasan Progres pada perangkat ini (*read-only*), export/cetak laporan | Tidak — hanya PIN gate (§3.2), bukan profil |
| 3 | **Tim Pengelola Konten** | Developer/tim materi yang menyiapkan dan memperbarui isi Materi & Game **sebelum aplikasi di-build/rilis** | Memastikan konten akurat, sesuai kurikulum SLB, dan dapat diperbarui tanpa mengubah kode logika aplikasi | Menulis/mengubah file data konten (`materi.json`, `game.json` — lihat §3.3 paket `jsonserver`) di luar runtime aplikasi | Ya — tapi di **repositori kode**, bukan di database aplikasi |

> Tim Pengelola Konten **bukan aktor pada use case runtime** (mereka tidak membuka aplikasi sebagai
> pengguna), tapi tetap didaftarkan karena keberadaan mereka menjelaskan **dari mana Materi & Game
> berasal**. Ini adalah *stakeholder
> pra-rilis*, dicatat terpisah dari 2 persona runtime di atas.

## 3. Tech Stack

| Komponen | Pilihan Sebelumnya | Pilihan Saat Ini | Alasan Perubahan |
|---|---|---|---|
| Client Framework | Flutter (Dart 3.x) | **Tetap** Flutter (Dart 3.x) | — |
| State Management | Provider (MVVM) | **Tetap** Provider (MVVM) | Sudah selaras dengan *separation of concerns*, lihat §3.4 |
| Database progres | SQLite/Hive/Isar (belum diputuskan) | **SQLite via `sqflite`** | Paket standar & terdokumentasi baik untuk mobile, cukup untuk skala data progres yang kecil (3 entitas) |
| Data konten (Materi, Game) | Tidak dijelaskan | **Bundled JSON assets**, package `jsonserver` (lihat §3.3) | Konten bersifat statis & fixed per rilis — tidak butuh overhead relational DB |
| Media Player | `youtube_player_flutter` | Tetap | — |
| Aksesibilitas | `flutter_tts` (id-ID, rate 0.4, pitch 1.3) | Tetap | — |

### 3.1 Keputusan Arsitektur: Local-Only, Dua Sumber Data Terpisah

Keputusan "seluruh data lokal" tetap berlaku, namun versi ini **memisahkan dua jenis data secara eksplisit**
sesuai prinsip *separation of concerns* (§3.4):

| Jenis Data | Sifat | Disimpan di | Siapa yang Mengubah |
|---|---|---|---|
| **Materi** & **Game** (konten) | Statis, fixed per versi rilis | JSON asset (`jsonserver` package, dibaca read-only oleh app) | Tim Pengelola Konten, sebelum build |
| **Progres** (hasil belajar) | Dinamis, berubah tiap sesi pemakaian | SQLite (`sqflite`) | Aplikasi saat runtime (siswa berinteraksi) |

Dengan pendekatan ini, konten dapat diperbarui
oleh tim pengelola konten dengan mengedit file JSON (tidak menyentuh kode logika aplikasi/UI), sehingga
menambah fleksibilitas pembaruan **tanpa** menambah kompleksitas backend/cloud.

### 3.2 Data Pengguna Tidak Dipersist

**Keputusan baru:** aplikasi **tidak menyimpan entitas "Siswa"** sebagai record relasional. Asumsi:
1 perangkat = 1 anak yang memakainya secara konsisten (device-bound, bukan account-bound).

- **Foto wajah tetap wajib diambil saat onboarding pertama kali** (bukan hanya isi nama),
  namun hasilnya disimpan sebagai **satu file gambar lokal tunggal** (`local_profile_photo.jpg`) +
  flag `is_onboarded = true` di `SharedPreferences`, **bukan** baris di tabel database relasional.
  Foto dipakai murni untuk sapaan personal di UI (mis. avatar kecil di Beranda), bukan sebagai
  foreign key ke entitas manapun.
- **Konsekuensi:** entitas `Progres` (§4) **tidak punya kolom `id_siswa`** — karena tidak ada tabel
  Siswa untuk direlasikan. Ini kebalikan dari draf sebelumnya (yang sempat meminta relasi ke Siswa)
  setelah dipertimbangkan ulang: menyimpan identitas relasional untuk kasus 1-device-1-anak menambah
  kompleksitas tanpa manfaat, dan meningkatkan risiko privasi data anak tanpa keperluan fungsional.
- **Batasan yang harus didokumentasikan jujur:** jika 1 perangkat dipakai bergantian oleh >1 anak
   (mis. di sekolah, satu tablet untuk beberapa siswa), progres akan tercampur. Ini **out-of-scope**
   dan perlu dokumen terpisah bila terjadi (skenario multi-anak per device), sama seperti keputusan
   no-cloud-sync sebelumnya.

### 3.3 Paket `jsonserver` — Mekanisme Pengelolaan Konten

```
lib/
└── data/
    └── jsonserver/              ← nama paket sesuai keputusan tim
        ├── materi.json          ← seed data Materi (video & interaktif Tubuhku Rahasiaku)
        ├── game.json            ← seed data Game (matching/puzzle/warna)
        └── content_repository.dart  ← kelas pembaca file JSON di atas (read-only, di-load saat app start)
```

- File `.json` di atas **diedit langsung oleh Tim Pengelola Konten** melalui repositori kode (Git),
  tanpa perlu memahami logika Flutter — cukup mengikuti skema JSON yang sudah ditentukan (lihat
  `erd.md` untuk skema kolom).
- Saat pengembangan, tim dapat memakai **json-server** (npm package) untuk mensimulasikan REST API
  dari file JSON yang sama, guna menguji layar dengan *dummy API calls* sebelum data di-bundle
  sebagai asset final ke aplikasi produksi.
- **Ini bukan CMS runtime** — perubahan konten tetap butuh build ulang aplikasi. Trade-off ini
  didokumentasikan sadar (bukan kelalaian): CMS runtime membutuhkan backend/cloud yang bertentangan
  dengan keputusan local-only §3.1, dan skala konten (jumlah video/game tetap) tidak membutuhkan
  update tanpa rilis ulang.

### 3.4 Separation of Concerns (SoC)

**Definisi:** prinsip desain perangkat lunak yang memisahkan program menjadi bagian-bagian berbeda,
masing-masing menangani satu tanggung jawab (*concern*) tertentu, sehingga perubahan di satu bagian
tidak merembet ke bagian lain.

Penerapan pada Sahabat Boni (memakai pola MVVM yang sudah dipilih di §3):

| Layer | Tanggung Jawab | Contoh di Sahabat Boni |
|---|---|---|
| **View (UI)** | Menampilkan tampilan, menangani gestur pengguna | Widget layar Beranda, Video Player, Danger State Overlay |
| **ViewModel (Provider)** | Menjembatani View dan data, menyimpan state UI sementara | `ProgresProvider`, `MateriProvider` |
| **Repository/Service** | Logika akses & aturan bisnis atas data (BR-01 s/d BR-04) | `ContentRepository` (baca `jsonserver`), `ProgresRepository` (baca/tulis SQLite) |
| **Data Source** | Penyimpanan fisik data | JSON asset (Materi, Game) vs SQLite (Progres) — lihat §3.1 |

Manfaat langsung untuk proyek ini: Tim Pengelola Konten bisa mengubah `materi.json` **tanpa
menyentuh** kode ViewModel/View; developer bisa mengubah UI **tanpa** mengubah struktur data konten;
dan aturan bisnis (BR-02 Danger State, BR-03 Skor, BR-04 Progres Video) terpusat di layer
Repository/Service, bukan tersebar di banyak Widget — memudahkan pengujian & audit logika.

## 4. Entitas Data

Terdapat **3 entitas inti**:

1. **Materi** — konten edukasi non-skor (Video Animasi, Game Tubuhku Rahasiaku), dengan `jenis_media`
   berupa **enum tetap** (bukan string bebas).
2. **Game** — 3 mini game berskor (Matching, Puzzle, Warna), dengan `jenis_game` juga enum tetap.
3. **Progres** — catatan hasil belajar, **berelasi ke Materi dan ke Game** (bukan Siswa, sesuai §3.2;
   dan bukan relasi Siswa→Game langsung seperti draf awal — relasi yang benar adalah
   **Progres yang menjadi penghubung**, bukan Siswa ke Game secara langsung).

Detail skema kolom, tipe data, dan diagram relasi ada di `erd.md`. Detail atribut + metode tiap
entitas untuk keperluan implementasi ada di `class_diagram.md`. Proses normalisasi data dijelaskan di `data_normalization.md`.

## 5. In-Scope Features

1. **Onboarding & Face Capture** — foto wajah wajib diambil di perangkat saat pertama kali dibuka
   (bukan sekadar isi nama); disimpan sebagai file lokal tunggal, bukan entitas relasional (§3.2).
2. **Beranda** — 3 menu utama: Tubuhku Rahasiaku, Game, Video Animasi (kedua yang pertama adalah
   `Materi` dengan `jenis_media` berbeda; yang ketiga adalah entitas `Game`).
3. **Materi: Tubuhku Rahasiaku** (`jenis_media = interaktif`) — karakter Boni dengan hotspot interaktif,
   memberi respons aman/tidak aman (BR-02).
4. **Materi: Video Animasi** (`jenis_media = video`) — daftar video edukasi terkunci, diputar via
   YouTube Player.
5. **Game: 3 Mini Games** (`jenis_game ∈ {matching, puzzle, warna}`).
6. **Dashboard Progres** — agregat dari entitas `Progres`, ditampilkan ke Siswa (ringkas) & Pendamping
   (detail + export).
7. **Penyiapan Konten Pra-Rilis** *(proses, bukan fitur runtime)* — Tim Pengelola Konten mengisi
   `materi.json` & `game.json` sebelum build (§3.3).

## 6. Out-of-Scope Features

- Pencarian video YouTube bebas.
- Autentikasi/server cloud apa pun; CMS/admin panel runtime untuk konten (§3.3 — trade-off sadar).
- Login manual username & password untuk Siswa.
- Entitas Siswa relasional / multi-anak per perangkat (§3.2).
- Sinkronisasi progres lintas-perangkat.

## 7. Business Rules **[disesuaikan ke entitas baru]**

| Aturan | Deskripsi |
|---|---|
| **BR-01 Audio Otomatis** | Setiap halaman memutar audio panduan otomatis (autoplay) segera setelah halaman dimuat. |
| **BR-02 Danger State** | Saat hotspot sensitif pada Materi `Tubuhku Rahasiaku` disentuh: bingkai merah `#D32F2F` mengunci layar, audio peringatan berulang, navigasi terkunci min. 3 detik, tidak bisa di-skip. |
| **BR-03 Pembaruan Skor Game** | `Progres.jumlah_bintang` bertambah **hanya** jika Game diselesaikan hingga layar konfirmasi sukses; tersimpan ke SQLite saat itu juga (upsert ke baris `Progres` terkait `id_game`). |
| **BR-04 Syarat Progres Materi Video** | `Progres.persentase` pada Materi video dianggap "selesai" jika ≥80% durasi ditonton; jika keluar sebelum itu, nilai tertinggi sesi tsb **tidak** disimpan. |
| **BR-05 Status Progres Diturunkan, Bukan Disimpan** | Kolom "status" (belum/sedang/selesai) **dihitung di application layer** dari `persentase`/`jumlah_bintang`, tidak disimpan sebagai kolom terpisah di tabel `Progres` — mencegah data redundan/anomali (lihat `data_normalization.md`). |

## 8. Kebutuhan Fungsional

| ID | Kebutuhan Fungsional | Aktor Terkait | Referensi | Prioritas |
|---|---|---|---|---|
| FR-01 | Sistem dapat menampilkan Materi (video & interaktif) kepada Siswa. | Siswa | §5.3, §5.4 | Tinggi |
| FR-02 | Sistem menyediakan Laporan Perkembangan berbasis agregat `Progres` pada perangkat, dapat diexport/cetak oleh Pendamping. | Pendamping | §5.6 | Tinggi |
| FR-03 | Sistem menyimpan `Progres` otomatis ke SQLite tanpa aksi simpan manual. | Siswa (sistem, background) | BR-03, BR-04 | Tinggi |
| FR-04 | Sistem menyediakan **Repeatable Learning** tanpa batas pengulangan Materi/Game. | Siswa | `jumlah_pengulangan` di `Progres` | Sedang |
| FR-05 | Sistem menyediakan Narator Suara (TTS) otomatis di setiap halaman. | Siswa | BR-01 | Tinggi |
| FR-06 | Sistem membaca konten `Materi` & `Game` dari paket `jsonserver` saat start-up, tanpa memerlukan koneksi internet. | Sistem | §3.3 | Tinggi |
| FR-07 | Sistem menghitung status ("belum/sedang/selesai") secara dinamis di application layer dari data `Progres`, bukan dari kolom tersimpan. | Sistem | BR-05 | Sedang |

## 9. Dokumen Turunan (Referensi Silang)

Berikut
peta keterlacakan dokumen:

| Dokumen | Menjawab | Diturunkan dari |
|---|---|---|
| `erd.md` | Struktur entitas & relasi | §4 |
| `class_diagram.md` | Atribut + metode tiap entitas | `erd.md` |
| `data_normalization.md` | Normalisasi data | `erd.md` |
| `information_architecture.md` | Halaman apa saja & navigasinya | §5 |
| `design_system.md` | Tampilan aplikasi | `information_architecture.md` |
| `user_flows/*.md` | Perilaku aplikasi (termasuk alur perhitungan progres, §user_flows/08) | §5–7 |
| `system_logics/*.md` | Logika di balik antarmuka, kontrak data | `user_flows/*.md` + `class_diagram.md` |
