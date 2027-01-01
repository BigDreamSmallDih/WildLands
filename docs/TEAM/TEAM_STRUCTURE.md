# Struktur Tim dan Kebutuhan Divisi

| Divisi | Wilayah | Butuh dari yang lain | Menyerahkan |
|---|---|---|---|
| Claude (lead, arsitektur) | `engine/core`, `engine/world`, kontrak, `docs/` | Persetujuan keputusan dari pemilik proyek; laporan QA | Kontrak, review, integrasi |
| Gemini (3D, aset) | `assets/` | Kontrak aset, daftar spesies dari Muse | `.glb`, tekstur, animasi, LOD |
| Muse (gameplay, ekosistem) | `game/` | `SimClock`, `SimRng`, `WorldQuery` | `SimSnapshot`, `WeatherState`, `SimEvents` |
| WorkBuddyAI (grafis) | `engine/rendering`, shader, material | `SimSnapshot`, aset uji | Render pipeline, preset kualitas |
| Today AI (QA, integrasi, dokumentasi) | `tests/`, `.github/`, `docs/QA/` | Kriteria selesai tiap fitur | Laporan test, bug, CI |

## Aturan
- Tiap divisi memutuskan hal teknis di wilayahnya sendiri.
- Keputusan lintas divisi dicatat di TECHNICAL_DECISIONS dan disetujui divisi terdampak.
- Jangan mengubah file divisi lain tanpa koordinasi.
- Para AI tidak bisa saling bicara langsung: pesan ditulis di PR atau dokumen, pemilik proyek meneruskannya.
