# UCIC — Laporan Perkembangan & Export Logic (FR-02)


## Precondition
- Pendamping sudah melewati Gerbang PIN dan memilih peran (Guru/Orang Tua).

## Trigger
- Layar Laporan Perkembangan dibuka → `getStudentReport(studentId | classId)` dipanggil.
- Tombol "Export/Cetak Laporan" ditekan → `exportReport(...)`.

## Logika Sistem — Get Report

Karena skema ini tidak memiliki entitas Siswa (§3.2), Laporan Perkembangan **selalu
merepresentasikan 1 perangkat** (device yang dipakai) — baik dibuka oleh Guru maupun Orang Tua akan
melihat data agregat yang sama dari perangkat tsb, bukan data multi-siswa/multi-kelas.

1. Panggil `ProgresRepository.getRingkasan()` — ambil seluruh baris `Progres` di SQLite.
2. Gabungkan (di application layer, bukan SQL JOIN karena beda sumber data — lihat
   `00_local_data_schema_v2.md`) dengan judul dari `Materi`/`Game` (dari JSON) berdasarkan
   `id_materi`/`id_game` untuk menampilkan nama konten yang mudah dibaca.
3. Hitung ringkasan: total `jumlahBintang` semua Game, `% Materi video selesai` (`hitungStatus()`
   per baris terkait Materi video), daftar Game yang sudah/belum pernah dimainkan.
4. Render dalam `ReportCard` tunggal (bukan per-siswa) — murni read-only, tidak ada aksi edit
    (§2 hak akses eksplisit "read-only").

> **Catatan untuk pengembangan lanjutan:** jika di masa depan 1 perangkat dipakai bergantian oleh
> beberapa anak dan laporan per-anak dibutuhkan, ini memerlukan **menambah kembali entitas Siswa**
> secara sadar (bukan tambal sulam) — didokumentasikan sebagai *out-of-scope*, konsisten dengan
> keputusan §3.2.

## Logika Sistem — Export

1. Ambil data report yang sudah di-render (hasil step di atas).
2. Generate dokumen (format PDF direkomendasikan untuk kemudahan cetak fisik di lingkungan sekolah).
3. Simpan file ke local storage device (mis. folder Downloads) dan/atau trigger native print dialog OS.
4. Tampilkan konfirmasi sukses dengan lokasi file tersimpan.

## Kontrak Data (I/O)

**Input Get Report:** `{ role: 'guru'|'orangtua', scopeId: classId | parentAccountId }`
**Output Get Report:** `{ students: [{ studentId, name, totalStars, videoCompletionPercent, gameResults[], safetyInteractionSummary }] }`

**Input Export:** `{ reportData, format: 'pdf' }`
**Output Export:** `{ filePath: string, success: bool }`

## Edge Cases & Error Handling

| Kondisi | Penanganan |
|---|---|
| Guru/Orang Tua tidak punya siswa/anak terhubung di scope-nya | Tampilkan state kosong informatif ("Belum ada siswa terhubung ke kelas ini") |
| Generate PDF gagal (mis. storage penuh) | Tampilkan error jelas + opsi retry; jangan silent-fail |
| Data sangat banyak (kelas besar, Guru) | Paginasi atau scroll list di UI Laporan; export tetap menghasilkan 1 dokumen gabungan berisi seluruh scope |
| Print dialog dibatalkan pengguna | Tidak dianggap error — kembali normal ke layar Laporan tanpa pesan error yang mengagetkan |

## Catatan Keamanan

- Semua data laporan tetap **read-only** dan **tidak pernah keluar dari device** (tidak ada upload, tidak ada sharing ke cloud) — konsisten §3.1. Jika fitur "share file export via aplikasi lain" ditambahkan di masa depan, itu **perlu kajian privasi terpisah** karena berpotensi memindahkan data sensitif anak keluar dari boundary lokal — bukan keputusan yang boleh diambil diam-diam di level implementasi.
