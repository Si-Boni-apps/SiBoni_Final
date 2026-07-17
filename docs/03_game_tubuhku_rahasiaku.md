# User Flow — Game "Tubuhku Rahasiaku"

**Aktor:** Siswa

## Happy Path

1. Anak masuk dari Beranda → layar **Pilih Tampak** (Depan / Belakang) muncul, karakter Boni berpakaian sebagai ilustrasi.
2. Anak memilih salah satu tampak → masuk ke **Layar Interaksi Hotspot**, audio instruksi otomatis: "Sentuh bagian tubuh Boni untuk belajar ya."
3. Anak menyentuh salah satu `HotspotIndicator` di area **tidak sensitif** (mis. tangan, kepala, kaki):
   a. Sistem menampilkan `SafeResponseModal` dengan afirmasi ("Ini boleh disentuh orang yang kamu percaya untuk bersalaman ya!") + audio.
   b. Modal otomatis hilang setelah 2.5 detik atau tap "Lanjut" → kembali ke layar hotspot, anak bisa eksplorasi hotspot lain.
4. Anak dapat berpindah antara tampak Depan/Belakang kapan saja via tombol toggle.
5. Anak dapat keluar dari game kapan saja via tombol "Rumah" (kecuali saat Danger State aktif, lihat Exception Flow).

## Alternate Flows

- **A1 — Anak menyentuh hotspot yang sama berulang kali:** modal aman tetap muncul setiap kali (repeatable, FR-04), tidak ada batas pengulangan.
- **A2 — Anak belum menyentuh semua hotspot:** tidak ada requirement "harus selesai semua" untuk keluar dari game — sifatnya eksploratif bebas, bukan linear.

## Exception Flow — Danger State (BR-02, kritikal)

1. Anak menyentuh hotspot di area tubuh **sensitif/pribadi**.
2. Sistem **langsung** memicu `DangerStateOverlay`:
   - Bingkai merah tebal `#D32F2F` mengunci seluruh layar.
   - Audio peringatan tegas diputar, **berulang otomatis** selama overlay aktif.
   - Semua navigasi (termasuk tombol "Rumah") **dinonaktifkan minimal 3 detik**, ditandai indikator progres visual.
   - **Tidak ada tombol skip/lewati dalam bentuk apa pun.**
3. Setelah 3 detik, tombol "Saya Mengerti / Kembali" menjadi aktif.
4. Anak menekan tombol tersebut → overlay tertutup → sistem mengembalikan anak ke **layar Pilih Tampak** (bukan lanjut eksplorasi di titik yang sama), sebagai jeda transisi yang menenangkan.
5. Event ini **tidak** mengurangi bintang/skor — bukan hukuman, murni edukasi (di luar cakupan BR-03 penambahan skor).

## Diagram Alur

```
Pilih Tampak (Depan/Belakang)
        │
        ▼
Layar Interaksi Hotspot ──(sentuh area aman)──▶ SafeResponseModal ──▶ kembali ke Hotspot
        │
    (sentuh area sensitif)
        ▼
DangerStateOverlay (locked 3 detik, audio berulang, unskippable)
        │ (3 detik berlalu → tombol aktif)
        ▼
Tap "Saya Mengerti" ──▶ Pilih Tampak (reset)
```
