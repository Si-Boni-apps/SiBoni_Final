# System Logic (UCIC) â€” UC-002 Video Animasi

## 1. State Machine

```
LOADING â†’ PLAYING â†’ (progress >= 80%) â†’ COMPLETABLE â†’ (tap "SELESAI MENONTON") â†’ SAVED
                  â†’ (anak keluar sebelum 80%) â†’ DISCARDED (kembali ke list, tidak simpan)
```

## 2. Kontrak Fungsi

```dart
// video_provider.dart (kontrak)
void onPlaybackProgress(String videoId, double watchPercentage) {
  // Update local state watchPercentage
  // Jika watchPercentage >= 0.8 -> unlock tombol "SELESAI MENONTON" (BR-04)
}

Future<void> onVideoCompleted(String videoId) async {
  // Persist VideoProgress ke local DB HANYA jika watchPercentage >= 0.8
  // is_completed = true, last_watched_at = now()
}

void onExitBeforeCompletion(String videoId) {
  // TIDAK menulis ke database (BR-04) â€” cukup update in-memory state, discard on dispose
}
```

## 3. Validasi & Aturan Wajib
- **V-004**: `watchPercentage` dihitung dari posisi playback aktual (bukan dari asumsi
  "video sudah diputar sampai akhir"), agar anak yang skip-forward tidak keliru dianggap
  menonton penuh â€” namun karena tidak ada fitur seek untuk anak SLB (sesuai Design System,
  navigasi linear), risiko ini rendah dan cukup divalidasi lewat `onPositionChanged` player.
- **V-005**: Tombol "BACA" (TTS rangkuman) dapat ditekan kapan saja selama pemutaran,
  tidak memengaruhi `watchPercentage`.
- **V-006**: Data video (judul, URL YouTube, ringkasan teks) **statis**, dikunci di kode
  (sesuai out-of-scope "tidak ada pencarian bebas") â€” bukan hasil query API pencarian.

## 4. Error/Exception Handling
| Kondisi | Penanganan |
|---|---|
| Tidak ada koneksi internet (video YouTube tidak bisa dimuat) | Tampilkan pesan ramah anak + ilustrasi, arahkan kembali ke `/video-animasi` |
| Video ID tidak ditemukan/invalid | Fallback ke daftar video, log error lokal untuk keperluan debugging tim developer |
