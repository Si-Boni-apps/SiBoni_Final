# UCIC — Video Progress Logic (BR-04)


## Precondition
- Anak membuka Video Player untuk salah satu video dalam Daftar Video.

## Trigger
- Playback video berjalan (progress event dari YouTube Player, biasanya tiap ~1 detik) **dan/atau** anak keluar dari Video Player (navigasi kembali, tekan tombol Rumah, app dikirim ke background).

## Logika Sistem

1. Selama playback, sistem menghitung `watchedPercent = currentPosition / totalDuration`, di-track sebagai **running maximum** dalam sesi tonton tsb (bukan posisi instan — agar anak yang mundur sedikit tidak "kehilangan" progres yang sudah dicapai).
2. Setiap kali `watchedPercent` naik dan melewati ambang **0.8 (80%)** untuk pertama kalinya dalam sesi:
   - Panggil `ProgresRepository.updateByMateri(idMateri, watchedPercent)` — upsert kolom `persentase` pada baris `Progres` terkait `idMateri` (buat baris baru jika belum ada).
   - `diperbaruiPada = now`.
   - Update UI status video di Daftar Video menjadi ✓ (dihitung via `hitungStatus()`, BR-05 — bukan kolom tersimpan).
3. Jika anak keluar sebelum mencapai 80% (`watchedPercent < 0.8` saat exit event terdeteksi):
   - **Tidak ada write ke database** untuk sesi ini (sesuai BR-04 "jika keluar sebelum itu, progres tidak disimpan").
   - Video akan dimulai dari awal (00:00) saat dibuka kembali — tidak mendukung resume-from-last-position untuk video yang belum selesai (kesederhanaan implementasi, dapat ditingkatkan di versi berikutnya).

## Kontrak Data (I/O)

**Input:** `{ idMateri: String, watchedPercent: float }` — tanpa `studentId` (dikirim dari player progress listener)
**Output:** baris `Progres` ter-upsert (`persentase` diperbarui jika ≥0.8) atau tidak ada perubahan (jika <0.8 saat exit).

## Edge Cases & Error Handling

| Kondisi | Penanganan |
|---|---|
| Anak mencapai 80% lalu terus menonton sampai 100% | Tetap tercatat selesai di 80% (tidak ada "extra credit" untuk menonton lebih); `watchedPercent` di DB tetap update ke nilai tertinggi untuk keperluan laporan akurat |
| Anak menonton video yang sama di sesi berbeda, gabungan waktu tonton (bukan kontinu) mencapai 80% | **Tidak dihitung** — BR-04 mengacu pada durasi tonton per-sesi kontinu sebagaimana dilaporkan player, bukan akumulasi lintas sesi terpisah (video restart dari 0 tiap sesi baru) |
| Player YouTube gagal load (tidak ada internet) | Tidak ada progress event sama sekali; tampilkan error state, tidak ada perubahan data |
| Video sangat pendek (< 5 detik) sehingga 80% tercapai hampir instan | Tetap berlaku sama; tidak ada pengecualian durasi minimum kecuali ditentukan lain oleh tim konten |
