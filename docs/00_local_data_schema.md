# UCIC — Skema Data Lokal

## Sumber Data

| Entitas | Sumber | Read/Write |
|---|---|---|
| `Materi` | `data/jsonserver/materi.json` (asset bundel) | Read-only saat runtime |
| `Game` | `data/jsonserver/game.json` (asset bundel) | Read-only saat runtime |
| `Progres` | SQLite (`sqflite`), file `sahabat_boni.db` | Read & Write saat runtime |
| Foto profil onboarding | 1 file lokal `local_profile_photo.jpg` + flag `is_onboarded` di `SharedPreferences` | Write sekali saat onboarding, read saat app start |
| PIN Pendamping | `SharedPreferences` (hashed) | Write sekali saat onboarding, read saat verifikasi |

## Kontrak Operasi

| Operasi | Trigger | Efek |
|---|---|---|
| `ContentRepository.loadMateri()` | App start | Parse `materi.json` → `List<Materi>` in-memory (read-only) |
| `ContentRepository.loadGame()` | App start | Parse `game.json` → `List<Game>` in-memory (read-only) |
| `ProgresRepository.updateByMateri(idMateri, persen)` | Selama & saat keluar Materi video | Upsert baris `Progres` (lihat `user_flows/08_perhitungan_progres.md`) |
| `ProgresRepository.updateByGame(idGame, bintang)` | Layar konfirmasi sukses Game | Upsert baris `Progres` |
| `ProgresRepository.getRingkasan()` | Buka Dashboard/Laporan | Join agregat `Progres` dengan judul dari `Materi`/`Game` (join dilakukan di application layer, karena `Materi`/`Game` ada di JSON bukan SQLite — **bukan SQL JOIN lintas sumber data**, melainkan digabung manual di kode Dart) |
| `saveOnboardingPhoto(path)` | Onboarding | Simpan file, set `is_onboarded = true` |
| `setPin(pin)` / `verifyPin(pin)` | Onboarding / Gerbang Pendamping | Simpan/bandingkan hash PIN |

