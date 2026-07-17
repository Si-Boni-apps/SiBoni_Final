# User Flow — Onboarding & Face Capture

**Aktor:** Siswa (didampingi Guru/Orang Tua saat setup awal)

## Happy Path

1. Anak membuka aplikasi pertama kali → Splash Screen tampil (± 2 detik).
2. Sistem mendeteksi `is_onboarded = false` → arahkan ke **Welcome Screen**.
3. Welcome Screen memutar audio sapaan otomatis dari maskot Boni (BR-01), menampilkan tombol besar "Mulai".
4. Pendamping menekan "Mulai" → **Face Capture Screen** terbuka, meminta izin kamera.
5. Sistem menampilkan preview kamera depan dengan panduan bingkai wajah + instruksi audio "Ayo lihat ke kamera ya".
6. Wajah terdeteksi dalam bingkai selama ≥1 detik → sistem otomatis mengambil foto (tanpa perlu tombol shutter, mengurangi kebutuhan koordinasi motorik anak).
7. Foto diproses & disimpan lokal (lihat UCIC `face_capture_logic.md`) → transisi ke **Set PIN Pendamping**.
8. Pendamping (Guru/Orang Tua) memasukkan PIN 4 digit dua kali (set + konfirmasi).
9. PIN cocok → tersimpan lokal (hashed) → **Onboarding Selesai** → transisi ke **Beranda**.

## Alternate Flows

- **A1 — Izin kamera ditolak:** Sistem menampilkan pesan ramah + tombol "Buka Pengaturan" untuk memberi izin manual; onboarding tidak bisa lanjut tanpa foto (foto = identitas visual anak, §4.1).
- **A2 — Wajah tidak terdeteksi > 15 detik:** Sistem menampilkan tips ringan ("Coba di tempat lebih terang") tanpa membuat anak frustrasi; tidak ada batas percobaan.
- **A3 — Pendamping ingin ulangi foto:** Tombol "Ambil Ulang" tersedia sebelum konfirmasi lanjut ke step Set PIN.
- **A4 — PIN konfirmasi tidak cocok (step 8):** Sistem minta ulangi konfirmasi, maksimal ditampilkan tanpa batas percobaan (bukan area sensitif keamanan tinggi, hanya gate akses menu).

## Exception Flows

- **E1 — Aplikasi ditutup paksa di tengah onboarding:** Saat dibuka kembali, sistem melanjutkan dari step terakhir yang belum selesai (state onboarding disimpan incremental di local storage), bukan mengulang dari awal.
- **E2 — Kamera tidak tersedia di perangkat:** Tampilkan pesan bahwa perangkat tidak didukung; onboarding tidak dapat dilanjutkan (foto wajah adalah syarat wajib §4.1).

## Diagram Alur

```
Splash → Welcome → Face Capture ──(gagal izin)──▶ Prompt Izin Kamera ──▶ (kembali ke Face Capture)
                          │
                    (wajah terdeteksi)
                          ▼
                    Foto tersimpan
                          ▼
                    Set PIN Pendamping ──(tidak cocok)──▶ Ulangi Konfirmasi PIN
                          │ (cocok)
                          ▼
                  Onboarding Selesai → Beranda
```
