# Information Architecture (IA) — Sahabat Boni

> Dokumen ini menjawab: **halaman apa saja yang ada, dan bagaimana hubungan antar halaman itu.**

## 0. Asumsi Tambahan (perlu dikonfirmasi PM/klien)

Karena arsitektur **local-only tanpa cloud & tanpa login username/password** (§3.1, §5), sementara Guru dan Orang Tua tetap butuh akses *read-only* ke progres (§2), diasumsikan:

- **A1 — Satu perangkat, dua mode.** Aplikasi punya **Mode Anak** (default, selalu terbuka) dan **Mode Pendamping** (Guru/Orang Tua), dikunci dengan **PIN sederhana 4 digit** yang di-set saat onboarding pertama (bukan username/password, agar tetap konsisten dengan §5 "tanpa login manual" — PIN hanya *gate*, bukan akun).
- **A2 — Guru menggunakan perangkat sekolah**, Orang Tua menggunakan perangkat rumah; masing-masing device menyimpan datanya sendiri (konsisten §3.1 local-only). Tidak ada sinkronisasi lintas device (out-of-scope, §5).
- **A3 — "Laporan Perkembangan Anak" (FR-02)** diwujudkan sebagai halaman di dalam Mode Pendamping pada device yang sama dengan Mode Anak, bukan dashboard terpisah.

---

## 1. Site Map

```
Sahabat Boni (App Root)
│
├── 00. Splash Screen
│
├── 01. Onboarding Flow (hanya muncul di first-launch)
│   ├── 01.1 Welcome Screen
│   ├── 01.2 Face Capture Screen (registrasi wajah)
│   ├── 01.3 Set PIN Pendamping Screen
│   └── 01.4 Onboarding Selesai / Transisi ke Beranda
│
├── 02. Beranda (Home) — Mode Anak
│   ├── 02.1 Menu: Tubuhku Rahasiaku
│   ├── 02.2 Menu: Game
│   └── 02.3 Menu: Video Animasi
│
├── 03. Tubuhku Rahasiaku (Game Karakter Boni)
│   ├── 03.1 Pilih Tampak Depan / Belakang
│   ├── 03.2 Layar Interaksi Hotspot
│   ├── 03.3 Modal Respons Aman
│   └── 03.4 Modal Danger State (BR-02, unskippable)
│
├── 04. Video Animasi
│   ├── 04.1 Daftar Video (terkunci, tanpa search bebas)
│   └── 04.2 Video Player Screen (YouTube embed)
│
├── 05. Mini Games (hub)
│   ├── 05.1 Matching Game
│   ├── 05.2 Puzzle Game
│   ├── 05.3 Warna Game
│   └── 05.4 Layar Konfirmasi Sukses (shared component, BR-03)
│
├── 06. Dashboard Progres — Mode Anak (read-only, milik sendiri)
│
├── 07. Gerbang Mode Pendamping
│   └── 07.1 Input PIN Screen
│
└── 08. Mode Pendamping (Guru / Orang Tua)
    ├── 08.1 Pilih Peran (Guru / Orang Tua) — menentukan scope data
    ├── 08.2 Laporan Perkembangan Anak (FR-02)
    ├── 08.3 Export / Cetak Laporan
    └── 08.4 Kembali ke Mode Anak
```

## 2. Daftar Halaman & Struktur Routing

| ID | Nama Halaman | Route | Parent | Aktor | Referensi |
|---|---|---|---|---|---|
| SPL-00 | Splash Screen | `/` | — | Semua | — |
| ONB-01 | Welcome Screen | `/onboarding/welcome` | SPL-00 | Sistem | — |
| ONB-02 | Face Capture Screen | `/onboarding/face-capture` | ONB-01 | Siswa (dibantu Guru/Ortu) | §4.1 |
| ONB-03 | Set PIN Pendamping | `/onboarding/set-pin` | ONB-02 | Guru/Ortu | Asumsi A1 |
| ONB-04 | Onboarding Selesai | `/onboarding/complete` | ONB-03 | Sistem | — |
| HOME-02 | Beranda | `/home` | root (setelah onboarding) | Siswa | §4.2 |
| BODY-03 | Tubuhku Rahasiaku | `/body-safety` | HOME-02 | Siswa | §4.3 |
| BODY-03.1 | Interaksi Hotspot | `/body-safety/interact?view={front\|back}` | BODY-03 | Siswa | §4.3, BR-02 |
| VID-04 | Daftar Video | `/videos` | HOME-02 | Siswa | §4.4 |
| VID-04.1 | Video Player | `/videos/:videoId` | VID-04 | Siswa | §4.4, BR-04 |
| GAME-05 | Hub Mini Games | `/games` | HOME-02 | Siswa | §4.5 |
| GAME-05.1 | Matching Game | `/games/matching` | GAME-05 | Siswa | §4.5, BR-03 |
| GAME-05.2 | Puzzle Game | `/games/puzzle` | GAME-05 | Siswa | §4.5, BR-03 |
| GAME-05.3 | Warna Game | `/games/coloring` | GAME-05 | Siswa | §4.5, BR-03 |
| DASH-06 | Dashboard Progres (Anak) | `/progress` | HOME-02 | Siswa | §4.6 |
| GATE-07 | Input PIN Pendamping | `/companion/pin` | HOME-02 (ikon kecil, non-mencolok) | Guru/Ortu | Asumsi A1 |
| COMP-08 | Pilih Peran Pendamping | `/companion/select-role` | GATE-07 | Guru/Ortu | Asumsi A1 |
| COMP-08.1 | Laporan Perkembangan | `/companion/report` | COMP-08 | Guru/Ortu | FR-02 |
| COMP-08.2 | Export/Cetak Laporan | `/companion/report/export` | COMP-08.1 | Guru/Ortu | FR-02 |

## 3. Navigation Hierarchy (Diagram)

```
Splash
  └─▶ (first launch?) ── Ya ──▶ Onboarding (Welcome → Face Capture → Set PIN → Complete)
       │                                                                        │
       └─ Tidak ────────────────────────────────────────────────────────────┐  │
                                                                              ▼  ▼
                                                                          Beranda (Home)
                                                          ┌───────────────────┼───────────────────┐
                                                          ▼                   ▼                   ▼
                                            Tubuhku Rahasiaku            Video Animasi         Hub Mini Games
                                            (hotspot depan/belakang)     (list → player)     ┌────┼────┐
                                                                                          Matching Puzzle Warna
                                                                                              └────┴────┘
                                                                                          (semua ▶ Konfirmasi Sukses)

Beranda ─▶ Dashboard Progres (Anak, read-only)
Beranda ─▶ [ikon kecil pojok] ─▶ Gerbang PIN ─▶ Pilih Peran ─▶ Laporan Perkembangan ─▶ Export/Cetak
```

## 4. Hubungan Antar Layar (Screen Relationships)

| Layar Asal | Aksi | Layar Tujuan | Catatan |
|---|---|---|---|
| Splash | Auto (first-launch true) | Onboarding: Welcome | Deteksi via local flag `is_onboarded` |
| Splash | Auto (first-launch false) | Beranda | — |
| Face Capture | Foto berhasil diambil | Set PIN Pendamping | Foto tersimpan lokal, lihat UCIC face_capture |
| Beranda | Tap "Tubuhku Rahasiaku" | Tubuhku Rahasiaku → pilih tampak | — |
| Interaksi Hotspot | Sentuh area aman | Modal respons aman → kembali ke layar hotspot | Non-blocking |
| Interaksi Hotspot | Sentuh area sensitif | Modal Danger State (BR-02) | **Unskippable** min. 3 detik |
| Beranda | Tap "Video Animasi" | Daftar Video | Tidak ada search bar (§5 out-of-scope) |
| Daftar Video | Tap salah satu video | Video Player | Autoplay narasi TTS tidak berlaku di sini (video punya audio sendiri) |
| Video Player | Tonton ≥80% & selesai/keluar | Kembali ke Daftar Video | Progres tersimpan (BR-04) |
| Video Player | Keluar < 80% | Kembali ke Daftar Video | Progres **tidak** tersimpan |
| Beranda | Tap "Game" | Hub Mini Games | — |
| Mini Game manapun | Selesai sampai layar konfirmasi | Layar Konfirmasi Sukses → Hub Mini Games | Bintang bertambah (BR-03) |
| Beranda | Tap ikon kecil "Untuk Pendamping" | Gerbang PIN | Ikon kecil, tidak mencolok agar anak tidak tereksplorasi keluar konteks belajar |
| Gerbang PIN | PIN benar | Pilih Peran | 3x gagal → cooldown 30 detik (lihat UCIC) |
| Pilih Peran: Guru | Pilih | Laporan Perkembangan (scope: kelas asuhnya) | Sesuai §2 hak akses Guru |
| Pilih Peran: Orang Tua | Pilih | Laporan Perkembangan (scope: anak yang terhubung) | Sesuai §2 hak akses Orang Tua |
| Laporan Perkembangan | Tap "Export/Cetak" | Export/Cetak Laporan | FR-02 |
| Mode Pendamping (mana pun) | Tap "Kembali ke Mode Anak" | Beranda | Tidak perlu PIN untuk keluar |

## 5. Prinsip IA

1. **Kedalaman navigasi anak maksimal 2 tap dari Beranda** ke semua fitur belajar inti — penting untuk ABK agar tidak kehilangan orientasi.
2. **Tidak ada jalan pintas tersembunyi ke konten sensitif** — semua rute menuju Danger State hanya dapat dipicu oleh interaksi eksplisit di dalam Game Tubuhku Rahasiaku, bukan navigasi bebas.
3. **Mode Pendamping terpisah tegas secara visual dan alur** dari Mode Anak, supaya anak tidak tersasar ke halaman laporan/administratif.
4. **Tidak ada back-button ke Onboarding** setelah selesai (one-way flow), karena Face Capture bersifat setup sekali di awal.
