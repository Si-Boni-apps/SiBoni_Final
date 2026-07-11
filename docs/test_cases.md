# Test Cases â€” Sahabat Boni

| ID | Terkait | Skenario | Expected Result |
|---|---|---|---|
| TC-001 | UC-001 / V-002 | Tap hotspot "Tangan" (aman) | Muncul indikator hijau + audio "Boleh dipegang" |
| TC-002 | UC-001 / BR-02 | Tap hotspot area sensitif | Border merah muncul, audio peringatan, tombol kembali disabled |
| TC-003 | UC-001 / V-001 | Tap tombol konfirmasi sebelum 3 detik saat Danger State | Overlay TIDAK tertutup (tetap locked) |
| TC-004 | UC-002 / BR-04 | Tonton video sampai 85% lalu keluar | Tombol "SELESAI MENONTON" aktif; progres tersimpan |
| TC-005 | UC-002 / BR-04 | Tonton video sampai 40% lalu keluar | Progres TIDAK tersimpan, kembali ke daftar video |
| TC-006 | UC-003 Puzzle / BR-03 | Isi 3 dari 4 grid puzzle, tidak selesaikan | `is_completed` tetap `false`, bintang tidak bertambah |
| TC-007 | UC-003 Puzzle / BR-03 | Isi 4 grid dengan benar, tekan SELESAI | `is_completed = true`, bintang bertambah, dashboard `/progres` update |
| TC-008 | UC-003 / V-007 | Drag potongan puzzle ke grid salah | Feedback netral "coba lagi" (bukan Danger State merah) |
| TC-009 | Global / BR-01 | Buka halaman mana pun | Audio instruksi otomatis diputar tanpa interaksi awal |
| TC-010 | IA / Route | Tekan menu "Progres" di bottom nav | Diarahkan ke `/parent-gate` dulu, baru ke `/progres` setelah PIN benar |
| TC-011 | SRS Â§3.1 | Uji aplikasi dalam mode pesawat (offline) | Seluruh fitur non-video (game, progres, profil) tetap berfungsi normal |

> Daftar ini adalah baseline awal; tambahkan test case baru setiap kali ditemukan Business
> Rule atau Validasi baru selama development â€” jangan menambah fitur tanpa menambah test
> case yang sesuai (prinsip validasi objektif dari model Chain of Truth).
