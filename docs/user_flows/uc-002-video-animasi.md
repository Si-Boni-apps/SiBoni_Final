# UC-002: Menonton Video Animasi Edukasi Perlindungan Diri

**Aktor**: Anak SLB
**Pre-condition**: Anak berada di `/home`, menekan Card "Video Animasi".
**Route**: `/video-animasi` â†’ `/video-player`

## Main Flow
1. Sistem menampilkan daftar video (Card vertikal) di `/video-animasi`.
2. Sistem memutar audio otomatis: "Yuk, pilih dan tonton video bersamaku!" (BR-01).
3. Anak menekan "TONTON SEKARANG" pada salah satu video.
4. Sistem mengarahkan ke `/video-player`, video mulai autoplay.
5. Di bawah pemutar, tersedia tombol kuning "BACA" â€” saat ditekan, sistem membacakan
   rangkuman materi via TTS.
6. Setelah video mencapai â‰¥ 80% durasi (BR-04), tombol berubah aktif, hijau `#00C853`,
   bertuliskan "SELESAI MENONTON".
7. Anak menekan tombol tersebut.

## Alternative Flow â€” Keluar Sebelum Selesai
1. Anak menekan tombol kembali (`<-`) sebelum video mencapai 80% durasi.
2. Sistem menghentikan pemutaran, kembali ke `/video-animasi`.
3. Progres **tidak disimpan** (syarat 80% tidak terpenuhi â€” BR-04).

## Post-condition
- Sistem memperbarui `VideoProgress` di **database lokal** (SQLite/Hive/Isar â€” sesuai
  `srs.md` Â§3.1; **bukan** layanan cloud).
- Efek visual bintang sukses ditampilkan.
- Kembali ke `/video-animasi`.

## Referensi Logika Sistem
Lihat `system_logics/ucic-002-video-animasi.md`.
