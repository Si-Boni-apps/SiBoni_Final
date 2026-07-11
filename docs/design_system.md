# Design System â€” Sahabat Boni

> Status: FINAL (v1.0)

## 1. Color Palette

| Warna | Hex | Kegunaan |
|---|---|---|
| Primary Blue | `#0066CC` | Tombol aksi utama, teks sapaan, tombol konfirmasi login |
| Accent Yellow | `#FFCC00` | Tombol speaker audio, tombol "MULAI", pemutar video, ikon bintang |
| Success Green | `#00C853` | Bingkai konfirmasi berhasil, tombol "SELESAI", indikator area aman |
| Danger Red | `#D32F2F` | Border tebal saat Danger State (area sensitif tersentuh) |
| Pastel Cards | Ungu/Hijau/Merah muda | Background card mini game (menghindari distraksi visual berlebih) |

## 2. Tipografi

- **Font family**: `Fredoka One` atau `Comic Neue` (membulat, tanpa sudut tajam, ramah anak)
- Judul utama / sapaan: `28â€“32px`, bold
- Sub-judul & keterangan card: `18â€“20px`
- Teks tombol navigasi: `16px`, all-caps / bold

## 3. Komponen UI Utama

| Komponen | Spesifikasi |
|---|---|
| Tombol Aksi Utama | Kapsul, `border-radius: 24px`, bayangan halus (elevasi) |
| Header Navigasi Atas | Tombol kembali (`<-`) kiri, tombol audio kotak kuning + ikon speaker hitam kanan |
| Card Menu Utama | Kotak vertikal besar, background putih, tepi halus, ikon ilustrasi tengah, tombol kapsul biru/hijau "MULAI" |

## 4. State Management Visual

| State | Spesifikasi |
|---|---|
| **Danger Overlay** | Border `12px solid #D32F2F` mengelilingi layar penuh, background tengah memutih, teks peringatan besar, tidak bisa di-dismiss selama 3 detik (BR-02) |
| **Success Gate** | Lingkaran besar berisi foto profil/avatar anak tersenyum, teks "YEYY KAMU BERHASIL MASUK", latar biru laut terpusat |

## 5. Prinsip Aksesibilitas (khusus ABK)
- Hindari gesture kompleks (swipe/scroll multi-arah) â€” gunakan navigasi linear dengan tombol
  besar dan jelas.
- Semua teks instruksi didampingi audio otomatis (BR-01) â€” jangan mengandalkan literasi teks.
- Kontras warna tinggi antar elemen interaktif untuk memudahkan anak tunagrahita/autis
  membedakan area yang bisa disentuh.
- Ukuran target sentuh (touch target) minimal direkomendasikan 48x48dp agar mudah dijangkau
  anak dengan keterbatasan motorik halus.
