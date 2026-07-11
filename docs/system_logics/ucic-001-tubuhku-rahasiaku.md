# System Logic (UCIC) â€” UC-001 Tubuhku Rahasiaku

## 1. State Machine

```
IDLE
  â†’ (tap hotspot: zone_type = "aman")   â†’ SAFE_FEEDBACK â†’ IDLE
  â†’ (tap hotspot: zone_type = "sensitif") â†’ DANGER_LOCKED â†’ (3 detik + konfirmasi) â†’ IDLE
```

| State | Trigger Masuk | Perilaku UI | Trigger Keluar |
|---|---|---|---|
| `IDLE` | Awal / setelah feedback selesai | Karakter Boni ditampilkan, hotspot aktif | Tap hotspot |
| `SAFE_FEEDBACK` | Tap hotspot `zone_type == aman` | Indikator hijau + audio "Boleh dipegang", auto-dismiss 1.5 detik | Timer selesai |
| `DANGER_LOCKED` | Tap hotspot `zone_type == sensitif` | Border merah 12px, audio peringatan loop, tombol kembali `disabled` | Timer 3 detik selesai **dan** anak menekan tombol konfirmasi |

## 2. Kontrak Fungsi (Provider Layer)

```dart
// game_provider.dart (kontrak, bukan implementasi)
void onHotspotTapped(String bodyPart, ZoneType zoneType) {
  // 1. Catat TouchInteractionLog (data_model.md Â§4)
  // 2. Jika zoneType == aman  -> emit state SafeFeedback
  // 3. Jika zoneType == sensitif -> emit state DangerLocked, mulai timer 3 detik
}

bool canDismissDangerOverlay() {
  // return true HANYA jika timer 3 detik sudah selesai (BR-02)
}
```

## 3. Validasi & Aturan Wajib
- **V-001**: `DANGER_LOCKED` tidak boleh bisa di-dismiss sebelum 3 detik berlalu, walau anak
  menekan tombol berulang kali (guard di level provider, bukan hanya UI).
- **V-002**: Setiap hotspot **wajib** memiliki `zone_type` terdefinisi di data konfigurasi
  karakter Boni â€” tidak boleh ada hotspot tanpa klasifikasi (fallback aman/sensitif harus
  eksplisit, tidak default).
- **V-003**: Audio peringatan Danger State tidak boleh bisa di-mute otomatis oleh sistem;
  hanya berhenti saat overlay ditutup.

## 4. Error/Exception Handling
| Kondisi | Penanganan |
|---|---|
| TTS engine gagal load audio | Tampilkan feedback visual saja (jangan blokir interaksi), catat error ke log lokal |
| Tap ganda cepat (double tap) pada hotspot berbeda saat `DANGER_LOCKED` | Abaikan tap baru sampai overlay ditutup (state `DANGER_LOCKED` bersifat blocking) |
