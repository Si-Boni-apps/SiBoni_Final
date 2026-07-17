# UCIC — TTS Narrator Logic (BR-01, FR-05)


## Precondition
- Setiap halaman Mode Anak memiliki teks instruksi/narasi terasosiasi yang telah didefinisikan di data konten (bukan digenerate dinamis oleh AI — TTS membaca teks statis yang sudah ditulis tim konten).

## Trigger
- Halaman baru selesai dimuat (`onPageLoad` lifecycle event) → **autoplay langsung**, tanpa memerlukan interaksi awal dari anak (BR-01 eksplisit menyebut ini).

## Logika Sistem

1. Saat layar dirender penuh, ambil string narasi terasosiasi layar tsb dari data konten lokal.
2. Panggil `flutter_tts.speak(text)` dengan konfigurasi tetap: `language = 'id-ID'`, `speechRate = 0.4`, `pitch = 1.3`.
3. Jika ada TTS lain yang masih berjalan dari layar sebelumnya (transisi cepat), **hentikan (stop) TTS sebelumnya** sebelum memulai yang baru — cegah audio tumpang tindih.
4. Modal/overlay yang muncul di atas layar (mis. `SafeResponseModal`, `DangerStateOverlay`) memiliki narasi sendiri yang **menginterupsi** narasi layar dasar (stop-then-speak), karena konteksnya lebih prioritas.
5. Setelah modal ditutup dan kembali ke layar dasar, narasi layar dasar **tidak diulang otomatis** (hindari pengulangan berlebihan yang mengganggu), kecuali eksplisit di-trigger ulang oleh aksi anak (mis. tombol "🔊 ulangi" jika disediakan).

## Kontrak Data (I/O)

**Input:** `{ screenId: string }` → lookup ke `contentNarration[screenId]` (map statis di aset aplikasi).
**Output:** side-effect audio playback, tidak ada perubahan state persisten.

## Edge Cases & Error Handling

| Kondisi | Penanganan |
|---|---|
| `flutter_tts` gagal init (device tidak punya TTS engine Bahasa Indonesia terpasang) | Tampilkan indikator visual kecil (ikon speaker dicoret) sebagai fallback notice ke pendamping saat setup; **konten visual/teks tetap tampil penuh** sehingga aplikasi tidak sepenuhnya blocked, meski ini mengurangi aksesibilitas untuk anak dengan hambatan penglihatan |
| Anak berpindah layar sangat cepat (spam tap navigasi) | TTS di-debounce mengikuti aturan step 3 (stop-then-speak), mencegah antrian audio menumpuk |
| Volume device di posisi 0 / silent mode | Sistem tidak memaksa mengubah volume device; ini adalah keterbatasan yang perlu dikomunikasikan ke pendamping saat pelatihan (pastikan volume aktif sebelum anak memakai aplikasi) — **exception ini eksplisit dicatat, bukan disembunyikan** |
| Halaman memiliki DangerStateOverlay aktif (BR-02) | Audio narasi **loop berulang** selama overlay aktif — berbeda dari perilaku default "sekali putar per load", sesuai kekhususan BR-02 |
