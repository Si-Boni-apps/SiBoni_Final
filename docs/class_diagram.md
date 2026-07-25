# Class Diagram — Sahabat Boni

> **Catatan penting:** aplikasi ini **tidak menerapkan OOP berjenjang** (tidak ada
> inheritance/abstract class untuk aktor). "Class" di sini dipakai dalam pengertian **UML data
> class** yang merepresentasikan struktur entitas dari `erd.md`, ditambah metode akses data
> (setara *repository methods*) — bukan hierarki objek pengguna. Format tiap kotak class: **nama
> class di atas, atribut di tengah, metode di bawah** dalam satu tabel/kotak.

## 1. Diagram (notasi kotak UML)

```
┌───────────────────────────────┐
│             Materi              │
├───────────────────────────────┤
│ - id_materi: String             │
│ - judul: String                 │
│ - jenisMedia: JenisMedia (enum) │
│ - urlKonten: String             │
│ - durasiDetik: int?             │
│ - urutanTampil: int             │
├───────────────────────────────┤
│ + getAll(): List<Materi>        │
│ + getById(id: String): Materi?  │
│ + getByJenis(j: JenisMedia): List<Materi> │
└───────────────────────────────┘
                │ 1
                │
                │ 0..N
┌───────────────────────────────┐
│             Progres              │
├───────────────────────────────┤
│ - idProgres: int                │
│ - idMateri: String?              │
│ - idGame: String?                │
│ - persentase: double?            │
│ - jumlahBintang: int?            │
│ - jumlahPengulangan: int         │
│ - diperbaruiPada: DateTime       │
├───────────────────────────────┤
│ + create(p: Progres): void       │
│ + updateByMateri(id: String, persen: double): void │
│ + updateByGame(id: String, bintang: int): void      │
│ + getByMateri(id: String): Progres?                 │
│ + getByGame(id: String): Progres?                   │
│ + getRingkasanSemua(): RingkasanProgres              │
│ + hitungStatus(p: Progres): StatusProgres  «derived» │
└───────────────────────────────┘
                │ 0..N
                │
                │ 1
┌───────────────────────────────┐
│              Game                │
├───────────────────────────────┤
│ - id_game: String                │
│ - namaGame: String                │
│ - jenisGame: JenisGame (enum)     │
│ - urutanTampil: int               │
├───────────────────────────────┤
│ + getAll(): List<Game>            │
│ + getById(id: String): Game?      │
│ + getByJenis(j: JenisGame): List<Game> │
└───────────────────────────────┘
```

**Relasi:**
- `Materi "1" —— "0..N" Progres` : *memiliki progres*
- `Game "1" —— "0..N" Progres` : *memiliki progres*
- Tidak ada relasi langsung `Materi —— Game`.

## 2. Enum Pendukung

```
enum JenisMedia { video, interaktif }
enum JenisGame   { matching, puzzle, warna }
enum StatusProgres { belumMulai, sedangBerjalan, selesai }   // hasil turunan, TIDAK disimpan (BR-05)
```

Dengan enum, nilai valid terkunci di level tipe data — kesalahan terdeteksi
saat compile-time di Flutter, bukan saat runtime.

## 3. Detail Metode

### 3.1 `Materi` (baca dari `jsonserver`, lihat §3.3)
| Metode | Deskripsi |
|---|---|
| `getAll()` | Baca seluruh isi `materi.json`, kembalikan list `Materi` |
| `getById(id)` | Cari 1 Materi berdasar `id_materi` |
| `getByJenis(j)` | Filter Materi berdasarkan `JenisMedia` (dipakai membedakan tab Video vs Tubuhku Rahasiaku) |

### 3.2 `Game` (baca dari `jsonserver`)
| Metode | Deskripsi |
|---|---|
| `getAll()` | Baca seluruh isi `game.json` |
| `getById(id)` | Cari 1 Game |
| `getByJenis(j)` | Filter berdasarkan `JenisGame` (matching/puzzle/warna) |

### 3.3 `Progres` (baca/tulis SQLite via `sqflite`)
| Metode | Deskripsi | Dipanggil dari (System Logic) |
|---|---|---|
| `create(p)` | Insert baris baru jika belum ada progres untuk Materi/Game terkait | Interaksi pertama kali |
| `updateByMateri(id, persen)` | Upsert `persentase`; jika sebelumnya sudah ≥0.8, tidak turun kembali di bawah nilai lama (running max) | `video_progress_logic.md` (BR-04) |
| `updateByGame(id, bintang)` | Upsert `jumlahBintang` += 1, `jumlahPengulangan` += 1 | `star_scoring_logic.md` (BR-03) |
| `getByMateri(id)` | Ambil progres 1 Materi tertentu (untuk tampilkan status ✓ di Daftar Video) | — |
| `getByGame(id)` | Ambil progres 1 Game tertentu | — |
| `getRingkasanSemua()` | Agregat semua baris Progres untuk Dashboard/Laporan | `laporan_export_logic.md` |
| `hitungStatus(p)` *(derived, bukan query DB)* | Fungsi murni: `persentase >= 0.8` atau `jumlahBintang > 0` → `selesai`; jika ada aktivitas tapi belum capai itu → `sedangBerjalan`; jika belum ada baris → `belumMulai` | BR-05, dipakai di banyak layar UI |
