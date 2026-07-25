# Changelog — Dokumen Turunan

> Dipetakan langsung dari hasil evaluasi, agar mudah dicek
> satu-per-satu.

| # | Catatan Revisi | Ditindaklanjuti di | Ringkasan Perubahan |
|---|---|---|---|
| 1 | Identifikasi class, guru dijadikan satu | `SRS_Sahabat_Boni_v2.md` §2 | Guru + Orang Tua digabung jadi persona **Pendamping** |
| 2 | Jenis media diganti enum/array | `erd.md` §1.1–1.2, `class_diagram.md` §2 | `jenis_media`, `jenis_game` jadi `enum`, bukan string bebas |
| 3 | Class diagram: atribut & metode dalam 1 tabel | `class_diagram.md` §1 | Format kotak UML standar diterapkan |
| 4 | Aktor jadi persona | `SRS_Sahabat_Boni_v2.md` §2, `class_diagram.md` (catatan pembuka) | Tidak ada hierarki class User; aktor = peran akses, bukan objek |
| 5 | Progres belum ada id siswa | `erd.md` §1.3 → **kemudian dikoreksi lagi** | — |
| 6 | Relasi per tabel/class dibuat | `erd.md` §2 | Diagram relasi + kardinalitas eksplisit |
| 7 | Entity kurang, class diagram rancu | `erd.md`, `class_diagram.md` (seluruh dokumen) | Dirombak total jadi 3 entitas jelas |
| 8 | Siswa harusnya ke Progres, bukan ke Game | `erd.md` §3 | Progres jadi entitas penghubung, bukan Siswa→Game langsung |
| 9 | Cari tahu separation of concern | `SRS_Sahabat_Boni_v2.md` §3.4 | Penjelasan SoC + penerapan MVVM |
| 10 | ERD + normalisasi 3NF | `erd.md`, `data_normalization.md` | Dokumen baru, lengkap 1NF–3NF |
| 11 | Onboarding harus foto, bukan nama | `SRS_Sahabat_Boni_v2.md` §3.2, `user_flows/01_onboarding_face_capture.md` (tetap berlaku) | Ditegaskan ulang, foto tetap wajib |
| 12 | Mobile pakai SQLite | `SRS_Sahabat_Boni_v2.md` §3 | Ganti Hive/Isar → `sqflite` |
| 13 | Data siswa tidak usah disimpan | `SRS_Sahabat_Boni_v2.md` §3.2 | Entitas Siswa **dihapus total**; foto hanya file lokal tunggal |
| 14 | Game, Progres, Materi disimpan lokal | `SRS_Sahabat_Boni_v2.md` §3.1 | Materi & Game di JSON asset; Progres di SQLite — dua sumber data lokal terpisah sesuai sifatnya |
| 15 | Package nama `jsonserver` | `SRS_Sahabat_Boni_v2.md` §3.3 | Struktur folder `lib/data/jsonserver/` didefinisikan |

## Kesimpulan Dokumen Revisi (4 poin wajib)

1. ✅ Entitas final: **Materi, Progres, Game** — lihat `erd.md` §1.
2. ✅ ERD antar-entitas — `erd.md` §2.
3. ✅ Class diagram + metode tiap entitas — `class_diagram.md`.
4. ✅ Jenis media enum/array — `erd.md` §1.1, `class_diagram.md` §2.

## Tindak Lanjut Hasil Presentasi 09/07/2026

| Temuan | Ditindaklanjuti di |
|---|---|---|
| Siapa yang input materi? | `SRS_Sahabat_Boni_v2.md` §2 (aktor "Tim Pengelola Konten") |
| Mekanisme pengelolaan konten | `SRS_Sahabat_Boni_v2.md` §3.3 (paket `jsonserver`) |
| Kompleksitas tinggi, fleksibilitas rendah | §3.3 — trade-off didokumentasikan sadar, bukan dihindari |
| User flow perhitungan progres | `user_flows/08_perhitungan_progres.md` |
| Progres butuh database | SQLite (§3) |
| Desain sistem | IA/Design System → User Flow → System Logic → Class Diagram/ERD, saling mereferensikan (lihat `SRS_Sahabat_Boni_v2.md` §9) |

## Dokumen yang Digantikan/Dihapus

- `SRS_Sahabat_Boni.md` → digantikan `SRS_Sahabat_Boni_v2.md`.
- `system_logics/00_local_data_schema.md` (memuat entitas `Student`) → digantikan
  `system_logics/00_local_data_schema_v2.md`.
- Dokumen lain (`information_architecture.md`, `design_system.md`, `user_flows/01–07`,
   `system_logics/01,02,03,04,05,06,07`) **tetap dipakai**
  bagian yang terdampak perubahan skema data (lihat masing-masing file).
