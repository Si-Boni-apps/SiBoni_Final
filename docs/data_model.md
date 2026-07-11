# Data Model â€” Sahabat Boni


## 0. Prinsip
Sesuai keputusan arsitektur di `srs.md` Â§3.1, seluruh data disimpan **lokal** di perangkat
(SQLite / Hive / Isar). Tidak ada tabel/koleksi yang terhubung ke layanan cloud.

## 1. Entitas: `UserProfile`
Merepresentasikan identitas anak (satu profil per perangkat, karena aplikasi single-user
per-device sesuai out-of-scope "tanpa login username/password").

| Field | Tipe | Keterangan |
|---|---|---|
| `id` | String (UUID) | Primary key lokal |
| `nama` | String | Nama anak, diisi saat onboarding |
| `foto_wajah_path` | String | Path lokal file hasil face capture |
| `created_at` | DateTime | Waktu profil dibuat |

## 2. Entitas: `GameProgress`
Merepresentasikan hasil satu sesi mini game (Matching / Puzzle / Warna).

| Field | Tipe | Keterangan |
|---|---|---|
| `id` | String (UUID) | Primary key |
| `user_id` | String (FK â†’ UserProfile.id) | Pemilik data |
| `game_type` | Enum: `matching` \| `puzzle` \| `warna` | Jenis mini game |
| `is_completed` | bool | Sesuai BR-03: true hanya jika mencapai layar konfirmasi sukses |
| `stars_earned` | int (0â€“3) | Jumlah bintang diraih pada sesi ini |
| `completed_at` | DateTime? | Null jika belum pernah diselesaikan |

## 3. Entitas: `VideoProgress`
Merepresentasikan progres menonton per video edukasi.

| Field | Tipe | Keterangan |
|---|---|---|
| `id` | String (UUID) | Primary key |
| `user_id` | String (FK) | Pemilik data |
| `video_id` | String | ID/slug video (referensi ke daftar video terkunci di kode, bukan input bebas) |
| `watch_percentage` | double (0.0â€“1.0) | Persentase tontonan; progres tersimpan hanya jika â‰¥ 0.8 (BR-04) |
| `is_completed` | bool | True jika `watch_percentage >= 0.8` |
| `last_watched_at` | DateTime | Timestamp tontonan terakhir |

## 4. Entitas: `TouchInteractionLog` (Tubuhku Rahasiaku)
Mencatat riwayat interaksi sentuh pada game edukasi tubuh â€” **bukan** untuk audit/pengawasan
punitif, melainkan sebagai indikator kemajuan pemahaman anak yang bisa dilihat guru/orang tua
secara agregat (bukan log detail per-sentuhan yang bersifat sensitif).

| Field | Tipe | Keterangan |
|---|---|---|
| `id` | String (UUID) | Primary key |
| `user_id` | String (FK) | Pemilik data |
| `body_part` | String | Bagian tubuh yang disentuh (mis. "tangan", "dada") |
| `zone_type` | Enum: `aman` \| `sensitif` | Klasifikasi hasil sesuai Design System Danger/Success state |
| `timestamp` | DateTime | Waktu interaksi |


## 5. Ringkasan Relasi

```
UserProfile (1) â”€â”€< (N) GameProgress
UserProfile (1) â”€â”€< (N) VideoProgress
UserProfile (1) â”€â”€< (N) TouchInteractionLog
```

## 6. Pemetaan ke Kode
| Entitas | File model terkait (repo) |
|---|---|
| `UserProfile` | `lib/models/user_model.dart` |
| `GameProgress` | `lib/models/game_model.dart` |
| `VideoProgress`, `TouchInteractionLog` | `lib/models/progress_model.dart` (perlu dipecah/diperluas â€” lihat rekomendasi di `test_plan.md`) |
