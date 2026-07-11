# UC-001: Simulasi Game Sentuh Anggota Tubuh (Tubuhku Rahasiaku)

**Aktor**: Anak SLB
**Pre-condition**: Anak berada di `/home`, menekan Card "Tubuhku Rahasiaku".
**Route**: `/tubuhku-rahasiaku`

## Main Flow â€” Sentuh Area Aman
1. Sistem menampilkan karakter 3D Boni (tampak depan) dengan hotspot samar di kepala,
   tangan, pundak, kaki.
2. Sistem memutar audio otomatis: "Yuk belajar bagian tubuh dan sentuh!" (BR-01).
3. Anak menekan hotspot area "Tangan".
4. Sistem menampilkan indikator hijau "Boleh Sentuh" + audio "Boleh dipegang".
5. Anak menekan panah navigasi untuk memutar Boni ke tampak belakang.

## Alternative Flow â€” Sentuh Area Sensitif
1. Anak menekan hotspot area sensitif (dada / area tertutup pakaian dalam).
2. Sistem mengunci navigasi, memunculkan bingkai merah tebal `#D32F2F` (Danger State,
   sesuai `design_system.md` Â§4).
3. Sistem memutar audio berulang: "Jangan dipegang oleh orang lain ya!"
4. Tombol kembali terkunci minimal 3 detik (BR-02, unskippable).
5. Anak menekan tombol konfirmasi untuk menutup peringatan.

## Post-condition
- Interaksi tercatat ke `TouchInteractionLog` (lihat `data_model.md` Â§4).
- Layar kembali ke kondisi normal.

## Referensi Logika Sistem
Lihat `system_logics/ucic-001-tubuhku-rahasiaku.md` untuk detail state machine & kontrak data.
