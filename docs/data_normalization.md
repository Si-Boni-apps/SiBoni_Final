# Data Normalization — Sahabat Boni

> Diturunkan dari `erd.md`. Fokus normalisasi pada tabel **`Progres`**, satu-satunya tabel yang
> ditulis secara dinamis di SQLite. `Materi` dan `Game` adalah data statis (JSON), tapi tetap
> diperiksa untuk kelengkapan.

## 0. Tabel Awal (sebelum normalisasi, gambaran naif)

Andaikan tim menyimpan semuanya dalam **satu tabel gabungan** (pola yang berisiko muncul kalau
langsung "nembak" implementasi tanpa desain skema):

| id | judul_konten | jenis | jenis_media | jenis_game | persentase | bintang | status | siswa_nama |
|---|---|---|---|---|---|---|---|---|
| 1 | Video Cuci Tangan | materi | video | — | 0.85 | — | selesai | (kosong, tak terpakai) |
| 2 | Matching Baju | game | — | matching | — | 3 | selesai | (kosong) |

Masalah yang terlihat: kolom `jenis_media`/`jenis_game` saling meng-null-kan tergantung `jenis`
(indikasi tabel ini sebenarnya 2 entitas berbeda dipaksa jadi 1), kolom `siswa_nama` tidak
terpakai (sisa asumsi lama), dan `status` adalah nilai yang **bisa dihitung ulang** dari
`persentase`/`bintang` — bukan fakta independen.

## 1. First Normal Form (1NF)

**Syarat:** setiap kolom bernilai atomik (tidak ada grup berulang / multi-nilai dalam 1 sel).

- ✅ Setelah dipisah menjadi 3 entitas (`Materi`, `Game`, `Progres` — lihat `erd.md`), tidak ada
  kolom yang menyimpan lebih dari satu nilai (tidak ada `"video,puzzle,warna"` dalam satu sel,
  misalnya).
- ✅ `jenis_media` dan `jenis_game` masing-masing sudah jadi **enum tunggal per baris**, bukan
  daftar — sudah atomik.
- **Hasil:** ketiga tabel (`Materi`, `Game`, `Progres`) sudah memenuhi 1NF.

## 2. Second Normal Form (2NF)

**Syarat:** sudah 1NF, dan **tidak ada dependensi parsial** — setiap atribut non-key bergantung
penuh pada **seluruh** primary key (relevan hanya jika primary key komposit).

- Ketiga tabel (`Materi.id_materi`, `Game.id_game`, `Progres.id_progres`) memakai **primary key
  tunggal** (bukan komposit) → dependensi parsial **tidak mungkin terjadi** secara definisi.
- **Hasil:** otomatis memenuhi 2NF.

## 3. Third Normal Form (3NF)

**Syarat:** sudah 2NF, dan **tidak ada dependensi transitif** — atribut non-key tidak boleh
bergantung pada atribut non-key lainnya (harus bergantung langsung ke primary key).

Ini bagian yang **menjadi temuan penting** revisi ini:

### 3.1 Kolom `status` — pelanggaran 3NF jika disimpan

Jika tabel `Progres` punya kolom `status` (`'belum' | 'sedang' | 'selesai'`) **sebagai kolom
tersimpan**, maka:

```
status  →  bergantung pada persentase (atau jumlah_bintang)
persentase  →  bergantung pada id_progres (PK)
```

`status` bergantung pada `persentase` (atribut non-key), bukan langsung pada `id_progres` →
**dependensi transitif**, melanggar 3NF. Risikonya: jika `persentase` diupdate tapi `status` lupa
diupdate mengikuti, data jadi **inkonsisten** (anomali update).

**Solusi (BR-05, sudah diterapkan di `erd.md`):** kolom `status` **dihapus dari skema tabel**,
digantikan fungsi turunan `hitungStatus()` di application layer (`class_diagram.md` §3.3). Ini
membuat `Progres` bebas dependensi transitif — **memenuhi 3NF penuh**.

### 3.2 Kolom `durasi_detik` pada `Materi` — diperiksa, bukan pelanggaran

`durasi_detik` hanya relevan ketika `jenis_media = video` (bernilai null untuk `interaktif`).
Ini **bukan dependensi transitif** (tidak ada atribut non-key lain yang bergantung padanya), hanya
*nullable pattern* biasa. Alternatif "lebih murni" adalah memecah jadi tabel `MateriVideo` terpisah
(subtype), namun ini akan menambah entitas keempat — bertentangan dengan keputusan final
"3 entitas: Materi, Game, Progres". **Trade-off ini didokumentasikan sadar**: nullable column
diterima demi kesederhanaan skema, dengan risiko minimal karena hanya 1 kolom terdampak.

### 3.3 Kolom `id_materi` / `id_game` pada `Progres` — diperiksa, bukan pelanggaran

Kedua kolom foreign key ini **independen satu sama lain secara fungsional** (constraint CHECK di
`erd.md` yang mengatur, bukan dependensi data) — tidak ada atribut yang bergantung transitif lewat
kombinasi keduanya. Aman secara 3NF.

## 4. Ringkasan Kepatuhan

| Tabel | 1NF | 2NF | 3NF | Catatan |
|---|---|---|---|---|
| `Materi` | ✅ | ✅ | ✅ | `durasi_detik` nullable diterima sebagai trade-off (§3.2) |
| `Game` | ✅ | ✅ | ✅ | — |
| `Progres` | ✅ | ✅ | ✅ *(setelah `status` dihapus, BR-05)* | Poin krusial hasil normalisasi |

**Kesimpulan:** skema final (`erd.md`) sudah berada pada **3NF**, dengan satu keputusan desain
eksplisit (drop kolom `status` tersimpan → dihitung di aplikasi) sebagai hasil langsung proses
normalisasi ini — bukan asumsi awal, melainkan temuan dari analisis dependensi fungsional.
