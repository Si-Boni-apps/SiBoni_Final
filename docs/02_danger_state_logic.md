# UCIC — Danger State Logic (BR-02)


## Precondition
- Anak berada di Layar Interaksi Hotspot (Game Tubuhku Rahasiaku).
- Hotspot yang disentuh memiliki flag `sensitivity = 'sensitive'` pada data konfigurasi hotspot (data statis, bagian dari konten aplikasi, bukan dinamis dari server).

## Trigger
- Event tap/touch pada `HotspotIndicator` dengan `sensitivity = 'sensitive'`.

## Logika Sistem (step-by-step, wajib berurutan)

1. **Immediate lock:** begitu event tap terdeteksi, sistem langsung merender `DangerStateOverlay` full-screen — tidak ada delay/loading state yang terlihat.
2. **Visual:** bingkai solid `#D32F2F` tebal 4dp mengelilingi seluruh layar (lihat Design System §5.4).
3. **Audio:** putar audio peringatan tegas; audio **berulang otomatis** (loop) selama overlay masih aktif — bukan sekali putar.
4. **Navigation lock:** nonaktifkan seluruh elemen navigasi (tombol Rumah, tombol kembali sistem/hardware back jika ada, gesture back) selama **minimal 3000ms**, dihitung dari saat overlay pertama kali dirender.
5. **Progress indicator:** tampilkan indikator visual (ring/progress bar) selama masa lock, agar anak memahami ini kondisi normal (bukan aplikasi hang).
6. Setelah 3000ms: aktifkan tombol "Saya Mengerti / Kembali" — **ini satu-satunya jalan keluar dari overlay**, tidak ada tombol skip/lewati/X close di posisi mana pun selama maupun sesudah 3 detik selain tombol resmi ini.
7. Tap tombol tersebut → tutup overlay → navigasi paksa kembali ke layar **Pilih Tampak** (reset context, bukan lanjut di titik sentuh yang sama).
8. Pencatatan frekuensi Danger State (dulu `logBodySafetyInteraction`)
   **tidak lagi punya tabel resmi** di skema 3-entitas final (`erd.md` hanya memuat `Materi`,
   `Game`, `Progres`). Untuk saat ini, event ini **tidak dicatat secara persisten** — murni efek visual/audio
   sesaat. Jika Pendamping perlu tahu seberapa sering anak menyentuh area sensitif (sinyal untuk
   perhatian ekstra), ini perlu diajukan ulang sebagai **entitas ke-4 eksplisit** di iterasi
   berikutnya, dikaji bersama isu privasi datanya.

## Kontrak Data (I/O)

**Input:** `{ hotspotId: string, sensitivity: 'sensitive' }`
**Output/Side-effect:** murni UI (overlay + audio), **tidak menulis ke database manapun**.
**Tidak ada skor/bintang yang berubah** — event ini terpisah total dari sistem reward (BR-03).

## Edge Cases & Error Handling

| Kondisi | Penanganan |
|---|---|
| Anak menekan tombol hardware back Android selama lock 3 detik | **Diabaikan sepenuhnya** (event di-intercept & suppressed), tidak keluar dari overlay |
| Anak menutup aplikasi paksa (kill app) saat overlay aktif | Saat dibuka kembali, sistem **tidak** membuka langsung ke layar hotspot yang sama — arahkan ke Beranda sebagai state aman default (mencegah anak "menghindari" konsekuensi edukatif dengan force-close berulang tanpa melalui closure yang tenang) |
| Multiple tap cepat pada hotspot sensitif sebelum overlay sempat render | Debounce: hanya trigger 1 overlay meski ada multiple tap events dalam <200ms |
| Audio device dalam mode silent/muted | Visual overlay & lock tetap berjalan penuh (visual adalah primary channel yang tidak boleh gagal meski audio gagal) |

## Prinsip Non-Negotiable

- Durasi lock **tidak boleh dikonfigurasi lebih pendek dari 3 detik** oleh developer/QA demi mempercepat testing di kode produksi — gunakan flag debug terpisah untuk keperluan development, jangan ubah default.
- Tidak boleh ada cara apa pun (tap area lain, gesture, tombol fisik) untuk menutup overlay lebih cepat dari 3 detik atau tanpa melalui tombol resmi.
