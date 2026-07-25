# UCIC — Face Capture Logic
("verifikasi wajah diproses di sisi klien secara localhost")

## Precondition
- Aplikasi dalam state onboarding, `AppState.isOnboarded = false`.
- Izin kamera sudah diberikan (jika belum, lihat Exception).

## Trigger
- Anak/pendamping membuka Face Capture Screen.

## Logika Sistem

1. Buka kamera depan, tampilkan preview real-time.
2. Jalankan deteksi wajah **on-device** (mis. via ML Kit Face Detection, berjalan lokal — **tidak ada request ke server manapun**, sesuai "localhost" di §3.1).
3. Jika wajah terdeteksi berada dalam bounding box target selama **≥1000ms kontinu**:
   - Ambil frame → simpan sebagai **satu file gambar tunggal** di local app storage
     (`/app_data/local_profile_photo.jpg` — **bukan** per-`studentId`, karena tidak ada entitas
     Siswa yang dipersist, lihat §3.2).
   - Panggil `saveOnboardingPhoto(path)` (lihat `00_local_data_schema.md`) — hanya menulis file +
     set flag `is_onboarded = true`, **tidak** membuat baris di database manapun.
   - Transisi otomatis ke step berikutnya.
4. Jika wajah keluar dari frame sebelum 1000ms tercapai → counter reset ke 0, tidak ada penalti/error, cukup ulangi deteksi secara diam-diam.

## Kontrak Data (I/O)

**Input:** stream frame kamera (in-memory, tidak disimpan kecuali frame final).
**Output:** `{ photoPath: string, capturedAt: datetime }` 

## Edge Cases & Error Handling

| Kondisi | Penanganan |
|---|---|
| Izin kamera ditolak | Tampilkan prompt izin ulang; blokir progres onboarding hingga izin diberikan |
| Tidak ada kamera depan di device | Tampilkan pesan "perangkat tidak didukung"; hentikan onboarding |
| Deteksi wajah gagal terus > 15 detik | Tampilkan tips pencahayaan; tidak ada batas waktu keras (biarkan pendamping membantu) |
| Multiple wajah terdeteksi dalam frame (mis. pendamping ikut dalam frame) | Ambil wajah terbesar/paling dekat sebagai kandidat utama; **tidak memblokir** — ini bukan verifikasi identitas ketat, hanya capture identitas visual |
| Storage penuh | Tampilkan error jelas; sarankan bersihkan ruang penyimpanan |

## Non-Goals (perlu ditegaskan agar tidak salah scope saat implementasi)

- **Ini bukan face recognition/authentication login** — foto hanya identitas visual pasif yang muncul di profil anak/dashboard, **bukan** mekanisme buka-kunci aplikasi (login tetap "tanpa username & password", §5). Gate akses Mode Pendamping memakai PIN, bukan wajah.
- Tidak ada pengiriman foto ke server apa pun, sesuai keputusan arsitektur §3.1.
