# Entity Relationship Diagram (ERD) — Sahabat Boni

> Diturunkan dari `SRS_Sahabat_Boni_v2.md` §4. Skema ini menjadi acuan pembuatan tabel di **SQLite**
> (untuk `Progres`) dan struktur file **JSON** (untuk `Materi` & `Game`), sesuai keputusan §3.1.

## 1. Entitas & Atribut

### 1.1 `Materi`
Sumber: `data/jsonserver/materi.json` (statis, dibaca read-only oleh aplikasi).

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id_materi` | STRING (PK) | Contoh: `"mat_001"` |
| `judul` | STRING | Judul materi ditampilkan di UI |
| `jenis_media` | **ENUM**(`video`, `interaktif`) | Bukan string bebas; hanya 2 nilai valid, mencerminkan Video Animasi & Game Tubuhku Rahasiaku |
| `url_konten` | STRING | Untuk `video`: ID YouTube; untuk `interaktif`: path aset ilustrasi Boni |
| `durasi_detik` | INTEGER, nullable | Hanya relevan untuk `jenis_media = video` (dipakai BR-04) |
| `urutan_tampil` | INTEGER | Urutan di daftar |

### 1.2 `Game`
Sumber: `data/jsonserver/game.json` (statis).

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id_game` | STRING (PK) | Contoh: `"game_001"` |
| `nama_game` | STRING | Nama ditampilkan di UI |
| `jenis_game` | **ENUM**(`matching`, `puzzle`, `warna`) | 3 nilai tetap sesuai jenis mini game, tidak bertambah tanpa rilis baru |
| `urutan_tampil` | INTEGER | Urutan di hub mini game |

### 1.3 `Progres`
Sumber: SQLite (`sqflite`), **satu-satunya data dinamis** yang ditulis saat runtime.

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id_progres` | INTEGER (PK, autoincrement) | — |
| `id_materi` | STRING (FK → `Materi.id_materi`), **nullable** | Diisi jika baris ini progres Materi |
| `id_game` | STRING (FK → `Game.id_game`), **nullable** | Diisi jika baris ini progres Game |
| `persentase` | REAL, nullable | 0.0–1.0, dipakai untuk Materi video (BR-04); null jika baris ini progres Game |
| `jumlah_bintang` | INTEGER, nullable | Dipakai untuk Game (BR-03); null jika baris ini progres Materi |
| `jumlah_pengulangan` | INTEGER, default 0 | FR-04 — dihitung setiap kali konten diselesaikan ulang |
| `diperbarui_pada` | DATETIME | Timestamp upsert terakhir |

**Constraint wajib (CHECK):**
```sql
CHECK (
  (id_materi IS NOT NULL AND id_game IS NULL)
  OR
  (id_materi IS NULL AND id_game IS NOT NULL)
)
```
Satu baris `Progres` **hanya boleh** menunjuk ke Materi **atau** Game, tidak dua-duanya — ini
menggantikan pendekatan sebelumnya yang salah relasi (Siswa → Game langsung). Sekarang **Progres**
yang menjadi entitas penghubung, bukan Siswa (karena Siswa tidak lagi dipersist, §3.2).

> **Catatan:** kolom `status` (belum/sedang/selesai) **sengaja tidak dibuat** sebagai kolom
> tersimpan — nilainya selalu bisa diturunkan dari `persentase` (≥0.8 → selesai) atau
> `jumlah_bintang` (>0 → selesai). Menyimpannya sebagai kolom akan melanggar 3NF (dependensi
> transitif) — lihat `data_normalization.md` §3.

## 2. Diagram Relasi

```
┌────────────────────┐          ┌──────────────────────┐          ┌────────────────────┐
│       Materi        │ 1      * │        Progres        │ *      1 │        Game         │
├────────────────────┤ ───────▶ ├──────────────────────┤ ◀─────── ├────────────────────┤
│ id_materi (PK)      │          │ id_progres (PK)        │          │ id_game (PK)        │
│ judul                │          │ id_materi (FK, null)   │          │ nama_game            │
│ jenis_media (ENUM)   │          │ id_game (FK, null)     │          │ jenis_game (ENUM)    │
│ url_konten           │          │ persentase (null-able) │          │ urutan_tampil        │
│ durasi_detik         │          │ jumlah_bintang (null)  │          └────────────────────┘
│ urutan_tampil        │          │ jumlah_pengulangan     │
└────────────────────┘          │ diperbarui_pada         │
                                   └──────────────────────┘
```

**Kardinalitas:**
- `Materi (1) — (0..N) Progres`: satu Materi berpotensi punya banyak baris Progres di masa depan
  (mis. bila riwayat per-percobaan ingin dicatat), namun **untuk saat ini dibatasi UNIQUE(id_materi)
  WHERE id_materi IS NOT NULL** — hanya 1 baris "progres berjalan" per Materi (pola upsert, selaras
  BR-03/BR-04 "tersimpan saat itu juga").
- `Game (1) — (0..N) Progres`: sama, dengan **UNIQUE(id_game) WHERE id_game IS NOT NULL** untuk saat ini.
- Tidak ada relasi `Materi — Game` langsung — keduanya entitas independen, disatukan hanya lewat
  `Progres` sebagai penghubung konseptual (untuk kebutuhan laporan gabungan).

## 3. Kenapa Bukan "Siswa → Game" Langsung

Draf awal sempat menggambarkan Siswa berelasi langsung ke Game (dan Materi terpisah tanpa
penghubung jelas ke Progres) — ini rancu karena progres adalah **hasil interaksi**, bukan atribut
langsung dari Siswa maupun dari Game. Pola yang benar (dan lazim di data model *"transaction
sebagai entitas penghubung"*): **entitas transaksi (`Progres`) yang merujuk ke entitas master
(`Materi`, `Game`)** — bukan entitas master saling terhubung langsung, dan bukan pula "Siswa"
sebagai pusat relasi karena Siswa sudah tidak dipersist (§3.2).
