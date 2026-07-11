# UC-003: Bermain Mini Game Interaktif (Matching, Puzzle, Warna)

**Aktor**: Anak SLB
**Pre-condition**: Anak berada di `/game-list` setelah menekan Card "Game" di beranda.

## Main Flow 1 â€” Matching Game (`/game-matching`)
1. Anak memilih "Matching".
2. Sistem menampilkan gambar anggota tubuh (kiri) dan perlengkapan (kanan).
3. Anak menarik garis dari "Kepala" ke "Topi".
4. Garis terhubung benar â†’ suara "Bagus!" â†’ anak menekan "SELESAI".

## Main Flow 2 â€” Puzzle Game (`/game-puzzle`)
1. Anak memilih "Puzzle".
2. Sistem menampilkan 4 grid kosong + potongan gambar Boni di bawah.
3. Anak menggeser (drag & drop) potongan ke grid yang sesuai.
4. Setelah 4 grid terisi benar, tombol "SELESAI" aktif & berwarna hijau.

## Main Flow 3 â€” Warna Game (`/game-warna`)
1. Anak memilih "Warna".
2. Sistem menampilkan siluet outline hitam-putih Boni + palet warna.
3. Anak menyentuh warna, lalu mengetuk bagian siluet untuk mewarnai.

## Post-condition (berlaku untuk ketiga game)
- Sistem menampilkan pop-up animasi keberhasilan + reward bintang.
- `GameProgress` diperbarui di database lokal, dengan `is_completed = true` **hanya jika**
  anak mencapai layar konfirmasi sukses (BR-03).
- Jumlah bintang pada dashboard **`/progres`** diperbarui.

> **Perbaikan dari draf sebelumnya**: post-condition semula merujuk rute
> `/dashboard-parents` yang tidak pernah didefinisikan di Route Map. Disamakan menjadi
> `/progres` sesuai `information_architecture.md`.

## Referensi Logika Sistem
Lihat `system_logics/ucic-003-mini-games.md`.
