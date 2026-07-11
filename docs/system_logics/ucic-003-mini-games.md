# System Logic (UCIC) â€” UC-003 Mini Games

## 1. State Machine (berlaku umum untuk ketiga game)

```
IN_PROGRESS â†’ (kondisi selesai terpenuhi) â†’ COMPLETABLE â†’ (tap "SELESAI") â†’ SAVED + rewarded
```

| Game | Kondisi "selesai" (trigger ke `COMPLETABLE`) |
|---|---|
| Matching | Seluruh pasangan tubuhâ€“pakaian berhasil dihubungkan benar |
| Puzzle | Seluruh 4 grid terisi potongan yang benar |
| Warna | Seluruh area siluet yang wajib diwarnai sudah terisi warna (tidak harus 100% jika ada area dekoratif opsional â€” perlu diputuskan tim UI/UX area mana yang wajib) |

## 2. Kontrak Fungsi

```dart
// game_provider.dart (kontrak, generik untuk 3 tipe game)
void onDropZoneMatched(String gameId, String sourceId, String targetId) {
  // Validasi apakah sourceId-targetId adalah pasangan benar (lihat data statis level)
  // Update progress count; jika semua match terpenuhi -> emit state Completable
}

Future<void> onGameFinished(String userId, GameType type) async {
  // Persist GameProgress: is_completed = true, stars_earned = hitungBintang(...)
  // stars_earned HANYA ditulis setelah state Completable tercapai (BR-03)
}
```

## 3. Aturan Perhitungan Bintang (perlu diklarifikasi tim, draf awal)
- 3 bintang: selesai tanpa kesalahan (percobaan salah = 0).
- 2 bintang: selesai dengan 1-2 kali percobaan salah.
- 1 bintang: selesai dengan >2 kali percobaan salah.


## 4. Validasi & Aturan Wajib
- **V-007**: Percobaan salah (mis. drag potongan puzzle ke grid salah) **tidak** memicu
  Danger State â€” itu hanya berlaku untuk UC-001. Feedback cukup berupa animasi "coba lagi"
  netral, bukan merah/alarm, agar tidak membingungkan anak antara "salah main" dengan
  "menyentuh area sensitif".
- **V-008**: `GameProgress.is_completed` tidak boleh di-set `true` oleh event apa pun selain
  `onGameFinished` â€” mencegah bug "bintang bertambah padahal game belum selesai" (BR-03).

## 5. Error/Exception Handling
| Kondisi | Penanganan |
|---|---|
| Anak menutup aplikasi di tengah game | State game hilang (tidak ada auto-save mid-game), progres tetap `IN_PROGRESS` dan tidak tersimpan â€” sesuai BR-03 |
| Aset gambar potongan (puzzle) gagal dimuat | Tampilkan placeholder + retry, jangan biarkan layar kosong/blank |
