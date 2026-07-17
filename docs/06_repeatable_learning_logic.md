# UCIC — Repeatable Learning Logic (FR-04)


## Precondition
- Berlaku lintas fitur: Game Tubuhku Rahasiaku, Video Animasi, Mini Games.

## Prinsip Sistem

**Tidak ada mekanisme kunci/limit** yang membatasi frekuensi akses konten apa pun di aplikasi ini. Ini adalah *constraint negatif* yang perlu ditegaskan eksplisit ke tim developer agar tidak secara tidak sengaja menambahkan pola umum seperti "cooldown harian" atau "max attempts per day" yang lazim di aplikasi edukasi lain.

## Logika per Fitur

| Fitur | Perilaku Repeatable |
|---|---|
| Video Animasi | Video berstatus ✓ tetap dapat diputar ulang kapan pun; menonton ulang tidak mengubah `completedAt` awal (tanggal selesai pertama kali dipertahankan sebagai catatan historis di laporan) |
| Mini Games | Dapat dimainkan ulang tanpa batas; efek terhadap `starsEarned` mengikuti keputusan di `star_scoring_logic.md` |
| Game Tubuhku Rahasiaku | Sepenuhnya bebas dieksplorasi berulang; tidak ada state "selesai" sama sekali untuk fitur ini (sifatnya eksploratif, bukan berbasis penyelesaian) |

## Kontrak Data

Tidak ada entitas baru — fitur ini murni **ketiadaan logic pembatas** pada operasi yang sudah didefinisikan di `local_data_schema.md` (`recordVideoProgress`, `recordMiniGameCompletion`, `logBodySafetyInteraction`). Developer harus memastikan tidak ada validasi tambahan seperti `if (alreadyCompletedToday) return error` di layer manapun.

## Edge Case

| Kondisi | Penanganan |
|---|---|
| Anak sengaja mengulang Danger State berkali-kali secara berturut-turut untuk "iseng" | Sistem tetap memproses setiap trigger sesuai `danger_state_logic.md` tanpa pengecualian — **tidak ada pelunakan respons** meski berulang, karena konsistensi edukatif lebih penting daripada menghindari pengulangan. Namun ini baik dicatat sebagai insight untuk laporan Guru/Ortu (`dangerStateTriggeredCount` yang tinggi bisa jadi sinyal untuk perhatian lebih, bukan diabaikan sebagai "noise") |
