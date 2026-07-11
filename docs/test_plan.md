# Test Plan â€” Sahabat Boni

## 1. Tujuan
Memvalidasi bahwa implementasi memenuhi Business Rules (BR-01 s/d BR-05) dan Validasi
(V-001 s/d V-008) yang didefinisikan di `system_logics/`, bukan sekadar "terlihat berjalan".

## 2. Ruang Lingkup
- **In-scope**: seluruh UC-001, UC-002, UC-003; penyimpanan lokal; TTS autoplay; Danger/Success state.
- **Out-of-scope**: pengujian di perangkat low-end fisik (dijadwalkan terpisah oleh UI/UX
  Designer sesuai job desk usability testing lapangan).

## 3. Tipe Pengujian
| Tipe | Target |
|---|---|
| Unit Test | Fungsi provider (`onHotspotTapped`, `onPlaybackProgress`, `onDropZoneMatched`, dst) |
| Widget Test | Rendering Danger Overlay, Success Gate, Card Menu |
| Manual/Exploratory | Alur end-to-end tiap UC, audio autoplay, aksesibilitas |

## 4. Kriteria Lulus
Sesuai model CoT (Dok referensi metodologi): implementasi dianggap valid jika **100% test
case applicable frontend lulus**, dengan skenario backend-dependent (jika ada, mis. migrasi
storage) dikecualikan dan dicatat terpisah.

## 5. Rekomendasi Teknis Tambahan
- Pisahkan `progress_model.dart` menjadi model terpisah sesuai `data_model.md`
  (`GameProgress`, `VideoProgress`, `TouchInteractionLog`) agar setiap entitas bisa diuji unit
  secara independen, bukan satu model besar yang sulit di-mock saat testing.
