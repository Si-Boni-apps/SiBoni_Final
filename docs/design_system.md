# Design System — Sahabat Boni

> Dokumen ini menjawab: **bagaimana tampilan aplikasi?** Ditulis agar konsisten, bisa langsung dipakai sebagai referensi styling Flutter (`ThemeData`, widget kustom).

## 1. Prinsip Desain

Target pengguna adalah **Anak Berkebutuhan Khusus di SLB** — desain harus:

1. **Sangat sederhana** — satu fokus per layar, minim elemen dekoratif yang mengganggu.
2. **Prediktif & konsisten** — posisi tombol utama selalu sama di setiap layar (mengurangi beban kognitif).
3. **Multi-indra** — setiap informasi penting disampaikan lewat visual **dan** audio (TTS) sekaligus, tidak mengandalkan satu indra saja.
4. **Kontras tinggi & target sentuh besar** — mengakomodasi hambatan visual/motorik.
5. **Tidak menghakimi, tidak menakutkan** — termasuk pada Danger State: tegas dan jelas, tapi tetap menenangkan, bukan membuat trauma baru.
6. **Ramah orang dewasa pendamping** — layar Mode Pendamping boleh lebih informatif/padat karena penggunanya Guru/Orang Tua, bukan anak.

## 2. Color Palette

| Token | Hex | Penggunaan |
|---|---|---|
| `color.primary` | `#3E7CB1` (biru lembut) | Tombol utama, header, elemen navigasi |
| `color.primary.light` | `#AFDDE5` | Background kartu menu, highlight |
| `color.secondary` | `#F6C90E` (kuning hangat) | Bintang, reward, elemen game |
| `color.safe` | `#2E7D32` (hijau) | Respons "aman" pada hotspot |
| `color.danger` | `#D32F2F` | **Wajib** sesuai BR-02 — bingkai Danger State |
| `color.danger.bg` | `#FFEBEE` | Background pendukung layar danger (bukan pengganti bingkai merah) |
| `color.neutral.900` | `#212121` | Teks utama |
| `color.neutral.500` | `#757575` | Teks sekunder (Mode Pendamping saja) |
| `color.neutral.100` | `#F5F5F5` | Background layar netral |
| `color.surface` | `#FFFFFF` | Kartu, modal |

**Aturan kontras:** rasio teks-terhadap-background minimum **4.5:1** (WCAG AA) di semua layar Mode Anak; target 7:1 untuk teks instruksi utama.

## 3. Typography

| Style | Font | Size (Mode Anak) | Size (Mode Pendamping) | Weight |
|---|---|---|---|---|
| Display (judul halaman) | Baloo 2 (rounded, ramah anak) | 32sp | 24sp | Bold |
| Heading | Baloo 2 | 24sp | 20sp | SemiBold |
| Body / Instruksi | Nunito | 20sp (min.) | 16sp | Regular |
| Caption / label kecil | Nunito | 16sp | 12sp | Regular |

- Ukuran font Mode Anak **tidak boleh di bawah 18sp** untuk teks apa pun.
- Line-height minimum 1.4× untuk keterbacaan.
- Semua teks instruksi di Mode Anak **selalu didampingi audio TTS** (BR-01) — teks tidak pernah berdiri sendiri sebagai satu-satunya sumber informasi.

## 4. Layout & Spacing

- Grid dasar: **8pt spacing system** (4, 8, 16, 24, 32, 48).
- Target sentuh minimum: **64×64dp** untuk semua tombol/hotspot di Mode Anak (lebih besar dari standar Material 48dp, karena kebutuhan motorik ABK). Mode Pendamping boleh 48dp standar.
- Jarak antar elemen interaktif minimum 16dp untuk mencegah salah sentuh (mis-tap).
- Layout **portrait-only** untuk Mode Anak (menghindari disorientasi saat rotasi tidak sengaja).
- Maksimum 4 elemen interaktif per layar Mode Anak (kecuali layar hotspot tubuh, yang jumlahnya ditentukan anatomi).

## 5. Komponen Utama

### 5.1 `PrimaryMenuCard` (Beranda)
- Kartu besar bujursangkar dengan ikon ilustratif + label teks pendek + auto-TTS saat difokuskan/di-tap.
- State: default, pressed (scale 0.96 + shadow naik), disabled (opacity 40%, dipakai jika ada prasyarat belum terpenuhi).

### 5.2 `HotspotIndicator` (Game Tubuhku Rahasiaku)
- Lingkaran semi-transparan (`color.primary` 30% opacity) menandai area interaktif di ilustrasi karakter Boni.
- Tidak menampilkan garis besar tubuh secara eksplisit/detail anatomis — ilustrasi bergaya kartun sederhana, non-realistis, berpakaian.
- State sentuh: ripple lembut (bukan animasi tajam/mengagetkan).

### 5.3 `SafeResponseModal`
- Latar `color.safe.bg` (`#E8F5E9`), ikon centang bulat, 1 kalimat afirmatif pendek + audio.
- Auto-dismiss 2.5 detik ATAU tap "Lanjut".

### 5.4 `DangerStateOverlay` (BR-02 — komponen kritikal, non-negotiable)
- Bingkai **4dp solid `#D32F2F`** mengelilingi seluruh layar.
- Ikon peringatan besar di tengah (bukan gambar tubuh/kekerasan — simbol abstrak seperti tangan "stop").
- 1 kalimat afirmasi perlindungan singkat, tegas, tidak menakut-nakuti + audio berulang otomatis.
- Tombol kembali **secara visual terlihat tapi non-interaktif (disabled state)** selama 3 detik pertama, dengan indikator progres visual (mis. ring loading) agar anak paham ini bukan aplikasi macet.
- Tidak ada tombol "skip"/"lewati" dalam bentuk apa pun.

### 5.5 `VideoListItem` & `VideoPlayerFrame`
- Thumbnail + judul + ikon status (belum ditonton / sedang / selesai ✓).
- Player: kontrol minimal (play/pause, tanpa seek-bar bebas yang mengizinkan lompat ke depan drastis — opsional guard tambahan, lihat UCIC video_progress).

### 5.6 `StarProgressBadge`
- Ikon bintang `color.secondary`, dengan animasi "mengisi" singkat (< 1 detik, tidak berlebihan) saat bintang bertambah, dibarengi audio positif pendek.

### 5.7 `MiniGameCard`
- Sama struktur dengan `PrimaryMenuCard`, ditambah badge jumlah bintang yang sudah diperoleh di game tsb.

### 5.8 `SuccessConfirmationScreen`
- Elemen selebrasi ringan (confetti sederhana, non-flashing, durasi < 2 detik — hindari strobing untuk kenyamanan sensorik), pesan afirmatif, tombol "Main Lagi" & "Kembali".

### 5.9 Komponen Mode Pendamping
- `ReportCard` (ringkasan progres per anak/kelas), `PinInputKeypad` (numpad besar, 4 digit, dengan mask), `ExportButton` (ikon printer/download).

## 6. Ikonografi & Ilustrasi

- Gaya ilustrasi: **flat, rounded, kartun ramah anak**, karakter "Boni" konsisten di semua layar (maskot).
- **Tidak ada ilustrasi tubuh manusia realistis/anatomis** — karakter selalu berpakaian, area sensitif direpresentasikan sebagai zona pakaian/area yang ditutup, bukan digambarkan eksplisit.
- Ikon status universal: ✓ (selesai/aman, hijau), ⚠ (perhatian, kuning), ✕ (danger, merah) — selalu dengan bentuk + warna (tidak warna saja, untuk aksesibilitas buta warna).

## 7. Motion & Animasi

- Durasi transisi standar: 200–300ms, easing `ease-in-out`.
- **Tidak ada animasi berkedip cepat (flashing/strobing)** di layar mana pun, termasuk Danger State — kontras dengan "tegas" tapi tetap aman secara sensorik untuk anak dengan epilepsi fotosensitif atau sensitivitas sensorik.
- Danger State frame muncul dengan transisi cepat (100ms) agar terasa segera/tegas, tanpa efek berkedip berulang.

## 8. Aksesibilitas (ringkasan checklist)

- [ ] Semua teks instruksi disertai audio TTS (`flutter_tts`, Bahasa Indonesia, speechRate 0.4, pitch 1.3 — sesuai §3).
- [ ] Target sentuh ≥ 64dp di Mode Anak.
- [ ] Kontras warna ≥ 4.5:1.
- [ ] Tidak ada animasi flashing.
- [ ] Navigasi dapat sepenuhnya dilakukan lewat tap besar tunggal (tanpa gesture kompleks/multi-touch), **kecuali** drag & drop yang memang esensial untuk Matching Game & Puzzle Game — untuk dua game ini disediakan alternatif "tap-to-select, tap-to-place" sebagai opsi aksesibilitas.
- [ ] Portrait-lock di Mode Anak.
