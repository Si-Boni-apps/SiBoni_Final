# User Flow — Perhitungan Progres


## Progres Ini Milik Siapa?

Berdasarkan keputusan §3.2: **progres bukan milik "Siswa" sebagai entitas data** (karena Siswa tidak
dipersist), melainkan **milik perangkat (device) yang dipakai**, dengan asumsi 1 perangkat = 1 anak
konsisten. Progres selalu berelasi ke `Materi` atau `Game` (lihat `erd.md`), tidak pernah ke
identitas anak secara langsung.

## Happy Path — Progres Materi (Video / Tubuhku Rahasiaku)

1. Siswa membuka salah satu Materi (mis. Video Animasi).
2. Selama interaksi, sistem menghitung nilai kemajuan secara berkala (untuk video: `watchedPercent`
   dari player; untuk Materi interaktif Tubuhku Rahasiaku: tidak ada progres persentase karena
   sifatnya eksploratif — lihat catatan di bawah).
3. Sistem memanggil `Progres.updateByMateri(idMateri, persen)`:
   a. Jika belum ada baris `Progres` untuk `idMateri` ini → `create()` baris baru.
   b. Jika sudah ada → **upsert**: `persentase` diupdate hanya jika nilai baru **lebih besar**
      dari nilai lama (running max, bukan overwrite mentah — lihat `video_progress_logic.md`).
4. Jika `persentase` mencapai ≥0.8 untuk pertama kali → `diperbaruiPada` di-set, dan
   `jumlahPengulangan` tidak berubah (pengulangan hanya dihitung saat Materi dibuka **ulang** setelah
   sebelumnya sudah selesai — lihat Alternate Flow A1).
5. UI memanggil `Progres.hitungStatus(p)` (fungsi turunan, bukan kolom tersimpan — BR-05) untuk
   menentukan ikon status (✓ / sedang / belum) di Daftar Video.

## Happy Path — Progres Game (Matching/Puzzle/Warna)

1. Siswa memainkan salah satu Game hingga layar konfirmasi sukses.
2. Sistem memanggil `Progres.updateByGame(idGame, bintangBaru=1)`:
   a. Jika belum ada baris → `create()`, `jumlahBintang = 1`.
   b. Jika sudah ada → `jumlahBintang += 1`, `jumlahPengulangan += 1` (setiap penyelesaian dihitung,
      selaras FR-04 Repeatable Learning — lihat keputusan default di `star_scoring_logic.md`).
3. `diperbaruiPada` di-set ke waktu sekarang.
4. UI memanggil `hitungStatus(p)` → `jumlahBintang > 0` selalu berarti `selesai` untuk Game (tidak
   ada status "sedang" untuk Game karena sifatnya binary: sudah pernah selesai atau belum sama sekali).

## Alternate Flow

- **A1 — Materi/Game diulang setelah sebelumnya selesai (FR-04):** baris `Progres` yang sudah ada
  di-**update**, bukan insert baris baru (konsisten dengan keputusan "current-state upsert", bukan
  log riwayat per percobaan — lihat `erd.md` §2 kardinalitas). `jumlahPengulangan` bertambah setiap
  kali kondisi selesai tercapai lagi.

## Exception Flow

- **E1 — Interaksi terputus sebelum syarat selesai tercapai** (keluar video <80%, keluar game
  sebelum layar konfirmasi): **tidak ada pemanggilan `update*()` sama sekali** — baris `Progres`
  tetap dalam kondisi sebelumnya (atau tidak dibuat sama sekali jika ini interaksi pertama). Tidak
  ada "progres parsial" yang tersimpan, sesuai BR-03/BR-04.
- **E2 — Aplikasi ditutup paksa tepat setelah `update*()` dipanggil tapi sebelum UI sempat refresh:**
  karena `sqflite` menulis secara synchronous, data tetap tersimpan; saat app dibuka kembali, UI
  membaca ulang dari SQLite (bukan dari state di-memory) sehingga tetap akurat.

## Diagram Alur

```
Interaksi Materi/Game
        │
   syarat selesai tercapai? ──(tidak)──▶ tidak ada perubahan Progres
        │ (ya)
        ▼
Progres ada untuk id ini? ──(tidak)──▶ create() baris baru
        │ (ya)
        ▼
update*() — upsert nilai + jumlahPengulangan (jika relevan)
        │
        ▼
UI panggil hitungStatus() untuk render ✓ / sedang / belum
```
