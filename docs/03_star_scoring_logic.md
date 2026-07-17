# UCIC — Star Scoring Logic (BR-03)


## Precondition
- Anak sedang dalam sesi salah satu mini game (Matching / Puzzle / Warna).

## Trigger
- Anak mencapai kondisi selesai spesifik-game (lihat definisi "selesai" per game di bawah) **dan** layar konfirmasi sukses berhasil dirender.

## Definisi "Selesai" per Game (perlu eksplisit karena BR-03 generik)

| Game | Kondisi Selesai |
|---|---|
| Matching | Semua pasangan tubuh–pakaian tercocokkan dengan benar |
| Puzzle | Seluruh 4 potongan terpasang di slot yang benar |
| Warna | Anak menekan tombol "Selesai" secara eksplisit setelah mewarnai ≥1 area (tidak ada validasi "benar/salah" karena sifatnya ekspresif) |

## Logika Sistem

1. Deteksi kondisi selesai (per tabel di atas) di dalam state game.
2. Render `SuccessConfirmationScreen`.
3. **Hanya pada titik render berhasil ini**, panggil `ProgresRepository.updateByGame(idGame, +1)`:
   - Jika belum ada baris `Progres` untuk `idGame` ini → buat baris baru, `jumlahBintang = 1`.
   - Jika sudah ada → `jumlahBintang += 1`, `jumlahPengulangan += 1`.
   - Update `diperbaruiPada = now`.
4. Simpan **immediately/synchronous** ke SQLite (bukan di-defer/di-batch) — sesuai penekanan "data langsung tersimpan ke database lokal saat itu juga" (BR-03).

## Kontrak Data (I/O)

**Input:** `{ idGame: String }` — tanpa `studentId` (tidak ada entitas Siswa, §3.2).
**Output:** `{ jumlahBintang: int (updated), jumlahPengulangan: int (updated) }` → dipakai untuk animasi `StarProgressBadge` di UI.

## Open Question — perlu keputusan bisnis eksplisit (jangan diasumsikan diam-diam)

> **Catatan:** FR-04 mengizinkan pengulangan game tanpa batas. Apakah **setiap** pengulangan yang mencapai konfirmasi sukses menambah bintang lagi (skor bisa terus naik tanpa batas), atau bintang **hanya dihitung sekali** per game (pengulangan berikutnya tetap menampilkan konfirmasi sukses untuk kepuasan belajar, tapi `starsEarned` tidak bertambah lagi)?
>
> Rekomendasi default untuk implementasi awal (dapat diubah oleh PM): **bintang bertambah setiap penyelesaian**, karena filosofi aplikasi menekankan *repeatable learning* sebagai penguatan positif, bukan pencapaian sekali-jadi. Nilai `jumlahPengulangan` (kolom di `Progres`, lihat `erd.md`) tetap disimpan terpisah agar laporan Pendamping bisa membedakan "berapa bintang" vs "berapa kali berlatih". Kolom `jumlahPengulangan` ada di `erd.md` dan `class_diagram.md`.

## Edge Cases & Error Handling

| Kondisi | Penanganan |
|---|---|
| Anak keluar dari game tepat sebelum konfirmasi sukses ter-render (race condition) | Tidak ada bintang ditambahkan — write hanya terjadi setelah render sukses terkonfirmasi di lifecycle, bukan di awal deteksi "selesai" |
| Kegagalan write ke local DB saat proses simpan | Retry sekali secara silent; jika gagal lagi, tampilkan `SuccessConfirmationScreen` tetap (agar tidak merusak pengalaman anak) namun catat error di log developer untuk diperbaiki, dan tandai state sebagai "pending sync" untuk dicoba simpan ulang saat app dibuka berikutnya |
